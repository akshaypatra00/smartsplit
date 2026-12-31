import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../core/animations.dart';
import '../core/app_config.dart';
import '../core/formatters.dart';
import '../core/illustrations.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../screens/group_detail_screen.dart';
import '../screens/receipt_scanner_screen.dart';
import '../services/serverpod_client.dart';
import '../services/split_engine.dart';

/// Deepgram + Gemini Voice AI Agent Bottom Sheet.
/// Records the user's spoken command, transcribes via Deepgram on Serverpod,
/// plans the SplitSmart action via Gemini, and executes it directly.
class VoiceAssistantSheet extends ConsumerStatefulWidget {
  const VoiceAssistantSheet({super.key});

  @override
  ConsumerState<VoiceAssistantSheet> createState() =>
      _VoiceAssistantSheetState();
}

class _VoiceAssistantSheetState extends ConsumerState<VoiceAssistantSheet> {
  final _recorder = AudioRecorder();
  bool _recording = false;
  bool _processing = false;
  String? _transcript;
  String? _reply;
  String? _error;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_processing) return;

    if (!_recording) {
      final hasPerm = await _recorder.hasPermission();
      if (!hasPerm) {
        setState(() => _error = 'Microphone permission is required.');
        return;
      }
      final dirPath = kIsWeb ? '' : (await getTemporaryDirectory()).path;
      final path = kIsWeb
          ? 'voice_cmd_${DateTime.now().millisecondsSinceEpoch}.m4a'
          : '$dirPath/voice_cmd_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000),
        path: path,
      );
      setState(() {
        _recording = true;
        _error = null;
        _transcript = null;
        _reply = null;
      });
    } else {
      final filePath = await _recorder.stop();
      setState(() {
        _recording = false;
        _processing = true;
      });
      if (filePath == null) {
        setState(() {
          _processing = false;
          _error = 'No audio recorded.';
        });
        return;
      }
      await _processAudio(filePath);
    }
  }

  Future<void> _processAudio(String path) async {
    try {
      final bytes = await XFile(path).readAsBytes();
      final audioB64 = base64Encode(bytes);
      final state = ref.read(appDataProvider);

      final contextJson = jsonEncode({
        'groups': state.groups
            .map(
              (g) => {
                'id': g.id,
                'name': g.name,
                'members': g.members.map((m) => m.name).toList(),
              },
            )
            .toList(),
      });

      final raw = await serverpodClient.ai.processVoiceCommand(
        audioBase64: audioB64,
        mimeType: 'audio/mp4',
        groupsContextJson: contextJson,
      );

      final result = jsonDecode(raw) as Map<String, dynamic>;
      final transcript = (result['transcript'] as String?) ?? '';
      final reply = (result['reply'] as String?) ?? '';
      final action = (result['action'] as String?) ?? 'unknown';

      if (!mounted) return;
      setState(() {
        _transcript = transcript;
        _reply = reply;
      });

      await _executeAction(action, result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _processing = false;
        _error = 'Voice AI failed: $e';
      });
    }
  }

  Future<void> _executeAction(
    String action,
    Map<String, dynamic> data,
  ) async {
    final user = ref.read(currentUserProvider);
    final state = ref.read(appDataProvider);
    if (user == null) {
      setState(() => _processing = false);
      return;
    }

    GroupModel? findGroup(String? name) {
      if (state.groups.isEmpty) return null;
      if (name == null || name.trim().isEmpty) return state.groups.first;
      final lower = name.toLowerCase();
      return state.groups.firstWhere(
        (g) => g.name.toLowerCase().contains(lower),
        orElse: () => state.groups.first,
      );
    }

    try {
      switch (action) {
        case 'add_expense':
          final group = findGroup(data['groupName'] as String?);
          final amount = (data['amount'] as num?)?.toDouble() ?? 0;
          final title = (data['title'] as String?) ?? 'Voice Expense';
          if (group == null || amount <= 0) {
            setState(() {
              _processing = false;
              _reply =
                  'Please specify an amount and group (e.g. "Add 500 for dinner in Office Launch").';
            });
            return;
          }

          final paidByName = (data['paidBy'] as String?)?.toLowerCase();
          final payer = paidByName != null
              ? group.members.firstWhere(
                  (m) => m.name.toLowerCase().contains(paidByName),
                  orElse: () => user,
                )
              : user;

          final splitNames = (data['splitAmong'] as List<dynamic>?)
                  ?.map((e) => e.toString().toLowerCase())
                  .toList() ??
              [];
          var participants = splitNames.isNotEmpty
              ? group.members
                  .where((m) =>
                      splitNames.any((n) => m.name.toLowerCase().contains(n)))
                  .map((m) => m.id)
                  .toList()
              : group.members.map((m) => m.id).toList();
          if (participants.isEmpty) {
            participants = group.members.map((m) => m.id).toList();
          }

          final shares = SplitEngine.computeEqualShares(amount, participants);
          await ref.read(appDataProvider.notifier).addExpense(
                groupId: group.id,
                paidByUserId: payer.id,
                title: title,
                amount: amount,
                category: ExpenseCategory.fromName(
                  (data['category'] as String?) ?? 'other',
                ),
                splitType: SplitType.equal,
                shares: shares,
              );
          if (!mounted) return;
          setState(() => _processing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Added "$title" (${Formatters.money(amount)}) to ${group.name}!',
              ),
              backgroundColor: AppTheme.owedGreen,
            ),
          );
          break;

        case 'create_group':
          final name = (data['groupName'] as String?)?.trim();
          if (name == null || name.isEmpty) {
            setState(() => _processing = false);
            return;
          }
          final created =
              await ref.read(appDataProvider.notifier).createGroupAsync(
                    name: name,
                    creator: user,
                  );
          if (!mounted) return;
          setState(() => _processing = false);
          Navigator.pop(context);
          Navigator.push(
            context,
            smoothRoute(GroupDetailScreen(groupId: created.id)),
          );
          break;

        case 'join_group':
          final code = (data['inviteCode'] as String?)?.trim();
          if (code != null && code.isNotEmpty) {
            final joined = await ref
                .read(appDataProvider.notifier)
                .joinGroupByCodeAsync(code, user);
            if (!mounted) return;
            setState(() => _processing = false);
            if (joined != null) {
              Navigator.pop(context);
              Navigator.push(
                context,
                smoothRoute(GroupDetailScreen(groupId: joined.id)),
              );
            }
          } else {
            setState(() => _processing = false);
          }
          break;

        case 'send_reminder':
          final group = findGroup(data['groupName'] as String?);
          if (group != null && AppConfig.useRemoteBackend) {
            final debts = ref.read(groupSimplifiedDebtsProvider(group.id));
            final target = (data['targetPerson'] as String?)?.toLowerCase();
            final debt = target != null
                ? debts.where((d) =>
                    d.fromUser.name.toLowerCase().contains(target)).firstOrNull
                : debts.firstOrNull;
            if (debt != null) {
              await serverpodClient.settlement.sendPaymentReminder(
                groupId: group.id,
                fromUserId: debt.fromUser.id,
                toUserId: debt.toUser.id,
                amount: debt.amount,
              );
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Reminder email sent to ${debt.fromUser.name}!'),
                  backgroundColor: AppTheme.owedGreen,
                ),
              );
            }
          }
          if (mounted) setState(() => _processing = false);
          break;

        case 'settle_up':
          final group = findGroup(data['groupName'] as String?);
          if (group != null) {
            final debts = ref.read(groupSimplifiedDebtsProvider(group.id));
            final target = (data['targetPerson'] as String?)?.toLowerCase();
            final debt = target != null
                ? debts.where((d) =>
                    d.fromUser.name.toLowerCase().contains(target) ||
                    d.toUser.name.toLowerCase().contains(target)).firstOrNull
                : debts.firstOrNull;
            if (debt != null) {
              await ref.read(appDataProvider.notifier).recordSettlement(
                    groupId: group.id,
                    fromUserId: debt.fromUser.id,
                    toUserId: debt.toUser.id,
                    amount: debt.amount,
                    method: 'UPI',
                  );
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Marked ${Formatters.money(debt.amount)} as paid!',
                  ),
                  backgroundColor: AppTheme.owedGreen,
                ),
              );
            }
          }
          if (mounted) setState(() => _processing = false);
          break;

        case 'open_scan':
          final group = findGroup(data['groupName'] as String?);
          if (!mounted) return;
          setState(() => _processing = false);
          if (group != null) {
            Navigator.pop(context);
            Navigator.push(
              context,
              smoothRoute(ReceiptScannerScreen(group: group)),
            );
          }
          break;

        default:
          setState(() => _processing = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _processing = false;
        _error = 'Action error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.cream,
        border: Border(top: BorderSide(color: AppTheme.ink, width: 2)),
      ),
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('VOICE AI AGENT', style: AppTheme.displayTitle(size: 24)),
              const HeaderSquares(secondColor: AppTheme.coral),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Speak a command to manage your groups & bills:',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          BrutalCard(
            color: AppTheme.sandTint,
            padding: const EdgeInsets.all(12),
            child: const Text(
              'Try: "Add 500 for dinner in Office Launch"\n'
              'or "Create a group called Goa Trip"\n'
              'or "Send reminder to Ravi"',
              style: TextStyle(fontSize: 12, height: 1.45, color: AppTheme.ink),
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: _processing
                ? const AppLottieLoader(
                    size: 96,
                    label: 'UNDERSTANDING YOUR COMMAND...',
                  )
                : Column(
                    children: [
                      AppIllustrations.voiceAgent(size: 76),
                      if (_recording) ...[
                        const SizedBox(height: 10),
                        const PulsingDots(color: AppTheme.coral, size: 10),
                        const SizedBox(height: 6),
                        const Text(
                          'Listening... tap Stop when done',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.coral,
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          if (_transcript != null && _transcript!.isNotEmpty) ...[
            const SizedBox(height: 14),
            BrutalCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOU SAID: "$_transcript"',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  if (_reply != null && _reply!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      _reply!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(
                color: AppTheme.oweRed,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 18),
          BrutalActionButton(
            label: _recording ? 'STOP & EXECUTE' : 'TAP TO SPEAK',
            icon: _recording ? Icons.stop_rounded : Icons.mic_rounded,
            backgroundColor: _recording ? AppTheme.gold : AppTheme.coral,
            loading: _processing,
            onPressed: _toggleRecording,
          ),
        ],
      ),
    );
  }
}
