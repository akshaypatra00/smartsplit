import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/animations.dart';
import '../core/theme.dart';
import '../providers/app_providers.dart';
import 'group_detail_screen.dart';

/// Matches PDF Page 9:
/// `←`, `JOIN GROUP` + 2-square accent, `Enter the invite code your friend shared.`,
/// `INVITE CODE` input, gold info card, and bottom Coral `JOIN GROUP` button.
class JoinGroupScreen extends ConsumerStatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  ConsumerState<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends ConsumerState<JoinGroupScreen> {
  final _codeCtrl = TextEditingController();
  bool _joining = false;
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final code = _codeCtrl.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Please enter an invite code.');
      return;
    }

    setState(() {
      _joining = true;
      _error = null;
    });

    try {
      final joined = await ref
          .read(appDataProvider.notifier)
          .joinGroupByCodeAsync(code, user);

      if (!mounted) return;
      if (joined == null) {
        setState(() {
          _joining = false;
          _error = 'No group found for "$code".';
        });
        return;
      }

      Navigator.of(context).pushReplacement(
        smoothRoute(GroupDetailScreen(groupId: joined.id)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _joining = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgOf(context),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                children: [
                  const HeaderBackButton(),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('JOIN GROUP', style: AppTheme.displayTitle(size: 32)),
                      const HeaderSquares(),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Enter the invite code your friend shared.',
                    style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'INVITE CODE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _codeCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'e.g. OFF-XZVQ',
                    ),
                  ),
                  const SizedBox(height: 16),
                  BrutalCard(
                    color: AppTheme.gold,
                    padding: const EdgeInsets.all(14),
                    child: const Text(
                      "Ask the group creator for the code. You'll see the group as soon as you join.",
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppTheme.ink,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: AppTheme.oweRed,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
              child: BrutalActionButton(
                label: 'JOIN GROUP',
                icon: Icons.arrow_forward_rounded,
                loading: _joining,
                onPressed: _join,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
