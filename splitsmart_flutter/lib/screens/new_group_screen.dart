import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/animations.dart';
import '../core/theme.dart';
import '../providers/app_providers.dart';
import 'group_detail_screen.dart';

/// Matches PDF Page 8:
/// `←`, `NEW GROUP` + 2-square accent, `GROUP NAME`, `TYPE` (`TRIP`, `HOME`,
/// `COUPLE`, `OTHER`), sand info card, `GROUP CREATOR` hard-shadow card,
/// and bottom Coral `CREATE GROUP` button with dark `→` square.
class NewGroupScreen extends ConsumerStatefulWidget {
  const NewGroupScreen({super.key});

  @override
  ConsumerState<NewGroupScreen> createState() => _NewGroupScreenState();
}

class _NewGroupScreenState extends ConsumerState<NewGroupScreen> {
  final _nameCtrl = TextEditingController();
  String _selectedType = 'TRIP';
  bool _creating = false;

  static const _types = ['TRIP', 'HOME', 'COUPLE', 'OTHER'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _createGroup() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a group name.'),
          backgroundColor: AppTheme.oweRed,
        ),
      );
      return;
    }

    setState(() => _creating = true);
    try {
      final created = await ref.read(appDataProvider.notifier).createGroupAsync(
            name: name,
            creator: user,
          );

      if (!mounted) return;
      await Clipboard.setData(ClipboardData(text: created.inviteCode));
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Group "${created.name}" created! Code ${created.inviteCode} copied.',
          ),
          backgroundColor: AppTheme.owedGreen,
        ),
      );

      Navigator.of(context).pushReplacement(
        smoothRoute(GroupDetailScreen(groupId: created.id)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _creating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not create group: $e'),
          backgroundColor: AppTheme.oweRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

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
                      Text('NEW GROUP', style: AppTheme.displayTitle(size: 32)),
                      const HeaderSquares(),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Create a shared ledger and invite friends with a code.',
                    style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'GROUP NAME',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Goa Trip, Flat 302, Office Lunch',
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'TYPE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: _types.map((t) {
                      final active = t == _selectedType;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                              right: t == _types.last ? 0 : 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedType = t),
                            child: Container(
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active ? AppTheme.gold : Colors.white,
                                border: Border.all(
                                  color: AppTheme.ink,
                                  width: 1.8,
                                ),
                              ),
                              child: Text(
                                t,
                                style: const TextStyle(
                                  color: AppTheme.ink,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  BrutalCard(
                    color: AppTheme.sandTint,
                    padding: const EdgeInsets.all(14),
                    child: const Text(
                      'A unique invite code will be generated automatically. Share it with friends. They sign up with email OTP and enter the code under "Join group" to join this ledger.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppTheme.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'GROUP CREATOR',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  BrutalCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        MemberAvatar(
                          name: user?.name ?? 'You',
                          colorSeed: 0,
                          radius: 20,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'You',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                user?.email ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
              child: BrutalActionButton(
                label: 'CREATE GROUP',
                icon: Icons.arrow_forward_rounded,
                loading: _creating,
                onPressed: _createGroup,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
