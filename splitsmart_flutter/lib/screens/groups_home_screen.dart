import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/animations.dart';
import '../core/app_config.dart';
import '../core/formatters.dart';
import '../core/illustrations.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../services/serverpod_client.dart';
import '../services/session_storage.dart';
import '../widgets/voice_assistant_sheet.dart';
import 'auth_screen.dart';
import 'group_chat_screen.dart';
import 'group_detail_screen.dart';
import 'join_group_screen.dart';
import 'new_group_screen.dart';
import 'receipt_scanner_screen.dart';

/// Matches PDF Pages 4 (Groups Home), 5 (Activity), and 7 (Profile).
class GroupsHomeScreen extends ConsumerStatefulWidget {
  const GroupsHomeScreen({super.key});

  @override
  ConsumerState<GroupsHomeScreen> createState() => _GroupsHomeScreenState();
}

class _GroupsHomeScreenState extends ConsumerState<GroupsHomeScreen> {
  int _navIndex = 0;

  Future<void> _refresh() async {
    final user = ref.read(currentUserProvider);
    if (user != null && AppConfig.useRemoteBackend) {
      await ref.read(appDataProvider.notifier).loadFromServer(user.id);
    }
  }

  void _showBalanceDetails({
    required bool showOwedToYou,
    required AppUser currentUser,
    required List<GroupModel> groups,
  }) {
    final items = <({GroupModel group, SimplifiedDebtModel debt})>[];
    for (final group in groups) {
      final debts = ref.read(groupSimplifiedDebtsProvider(group.id));
      for (final d in debts) {
        if (showOwedToYou && d.toUser.id == currentUser.id) {
          items.add((group: group, debt: d));
        } else if (!showOwedToYou && d.fromUser.id == currentUser.id) {
          items.add((group: group, debt: d));
        }
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cream,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.ink, width: 2)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  showOwedToYou ? 'FRIENDS OWE YOU' : 'YOU OWE FRIENDS',
                  style: AppTheme.displayTitle(size: 24),
                ),
                const HeaderSquares(),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              showOwedToYou
                  ? 'Tap Remind to email them, or Mark paid once received.'
                  : 'Pay via UPI or cash, then tap Mark paid.',
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      AppIllustrations.allSettled(size: 72),
                      const SizedBox(height: 12),
                      Text(
                        showOwedToYou
                            ? 'Nobody owes you right now.'
                            : 'You don\'t owe anyone!',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final entry = items[i];
                    final other = showOwedToYou
                        ? entry.debt.fromUser
                        : entry.debt.toUser;
                    return BrutalCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          smoothRoute(
                              GroupDetailScreen(groupId: entry.group.id)),
                        );
                      },
                      child: Row(
                        children: [
                          MemberAvatar(
                              name: other.name, colorSeed: i, radius: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  other.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  '${entry.group.name} • ${showOwedToYou ? 'owes you' : 'you owe'}',
                                  style: const TextStyle(
                                    color: AppTheme.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Formatters.money(entry.debt.amount),
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                  color: showOwedToYou
                                      ? AppTheme.owedGreen
                                      : AppTheme.oweRed,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (showOwedToYou) ...[
                                    GestureDetector(
                                      onTap: () async {
                                        try {
                                          if (AppConfig.useRemoteBackend) {
                                            await serverpodClient.settlement
                                                .sendPaymentReminder(
                                              groupId: entry.group.id,
                                              fromUserId:
                                                  entry.debt.fromUser.id,
                                              toUserId: entry.debt.toUser.id,
                                              amount: entry.debt.amount,
                                            );
                                          }
                                          if (!ctx.mounted) return;
                                          Navigator.pop(ctx);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Reminder email sent to ${other.name}!',
                                              ),
                                              backgroundColor:
                                                  AppTheme.owedGreen,
                                            ),
                                          );
                                        } catch (e) {
                                          if (!ctx.mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Could not send reminder: $e'),
                                              backgroundColor: AppTheme.oweRed,
                                            ),
                                          );
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                              color: AppTheme.ink, width: 1.5),
                                        ),
                                        child: const Text(
                                          'REMIND',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  GestureDetector(
                                    onTap: () async {
                                      await ref
                                          .read(appDataProvider.notifier)
                                          .recordSettlement(
                                            groupId: entry.group.id,
                                            fromUserId: entry.debt.fromUser.id,
                                            toUserId: entry.debt.toUser.id,
                                            amount: entry.debt.amount,
                                            method: 'UPI',
                                          );
                                      if (!ctx.mounted) return;
                                      Navigator.pop(ctx);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Marked ${Formatters.money(entry.debt.amount)} as paid!',
                                          ),
                                          backgroundColor: AppTheme.owedGreen,
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: AppTheme.gold,
                                        border: Border.all(
                                            color: AppTheme.ink, width: 1.5),
                                      ),
                                      child: const Text(
                                        'MARK PAID',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const AuthScreen();
    final state = ref.watch(appDataProvider);

    double totalOwedToYou = 0;
    double totalYouOwe = 0;
    for (final group in state.groups) {
      final balances = ref.watch(groupBalancesProvider(group.id));
      final myBal = balances.where((b) => b.user.id == user.id).firstOrNull;
      if (myBal != null) {
        if (myBal.netBalance > 0) {
          totalOwedToYou += myBal.netBalance;
        } else {
          totalYouOwe += -myBal.netBalance;
        }
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.bgOf(context),
      body: IndexedStack(
        index: _navIndex,
        children: [
          _buildGroupsBody(user, state, totalOwedToYou, totalYouOwe),
          _buildChatsBody(state),
          _buildActivityBody(state),
          state.groups.isNotEmpty
              ? ReceiptScannerScreen(
                  group: state.groups.first,
                  embeddedInNav: true,
                  onSaved: () => setState(() => _navIndex = 0),
                )
              : _buildScanEmptyBody(),
          _buildProfileBody(user, state),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _navIndex,
        onTap: (index) => setState(() => _navIndex = index),
      ),
    );
  }

  Widget _buildGroupsBody(
    AppUser user,
    AppDataState state,
    double totalOwedToYou,
    double totalYouOwe,
  ) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              color: AppTheme.ink,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HI, ${user.name.toUpperCase()}',
                              style: AppTheme.displayTitle(
                                size: 32,
                                color: AppTheme.textOf(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tap a balance card to see who owes whom',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.mutedOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const HeaderSquares(),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Voice AI Assistant Banner
                  ScaleOnTap(
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const VoiceAssistantSheet(),
                    ),
                    child: BrutalCard(
                      color: AppTheme.gold,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          AppIllustrations.voiceAgent(size: 38),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'VOICE AI AGENT',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                    color: AppTheme.ink,
                                  ),
                                ),
                                Text(
                                  'Speak to add expenses, create groups or remind',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.mic_rounded, color: AppTheme.ink),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ScaleOnTap(
                          onTap: () => _showBalanceDetails(
                            showOwedToYou: true,
                            currentUser: user,
                            groups: state.groups,
                          ),
                          child: _SummaryMiniCard(
                            label: 'Friends owe you ›',
                            amountValue: totalOwedToYou,
                            color: AppTheme.owedGreen,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ScaleOnTap(
                          onTap: () => _showBalanceDetails(
                            showOwedToYou: false,
                            currentUser: user,
                            groups: state.groups,
                          ),
                          child: _SummaryMiniCard(
                            label: 'You owe friends ›',
                            amountValue: totalYouOwe,
                            color: AppTheme.oweRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Quick Action Pills (SCAN BILL in gold, JOIN CODE, NEW GROUP)
                  Row(
                    children: [
                      _QuickActionPill(
                        label: 'SCAN BILL',
                        backgroundColor: AppTheme.gold,
                        onTap: () {
                          if (state.groups.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Create or join a group first to scan a bill.'),
                              ),
                            );
                            return;
                          }
                          Navigator.push(
                            context,
                            smoothRoute(
                                ReceiptScannerScreen(group: state.groups.first)),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      _QuickActionPill(
                        label: 'JOIN CODE',
                        backgroundColor: AppTheme.cardOf(context),
                        onTap: () => Navigator.push(
                          context,
                          smoothRoute(const JoinGroupScreen()),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _QuickActionPill(
                        label: 'NEW GROUP',
                        backgroundColor: AppTheme.cardOf(context),
                        onTap: () => Navigator.push(
                          context,
                          smoothRoute(const NewGroupScreen()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'YOUR GROUPS',
                    style: AppTheme.displayTitle(
                      size: 22,
                      color: AppTheme.textOf(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (state.isLoading && state.groups.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: Center(
                        child: AppLottieLoader(
                          size: 110,
                          label: 'SYNCING YOUR GROUPS...',
                        ),
                      ),
                    )
                  else if (state.groups.isEmpty)
                    BrutalCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          AppIllustrations.emptyGroups(size: 92),
                          const SizedBox(height: 12),
                          Text(
                            'NO GROUPS YET',
                            style: AppTheme.displayTitle(size: 20),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Create a group for a trip, flat, or dinner — or join one using a friend\'s invite code.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: AppTheme.textMuted, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  else
                    for (var i = 0; i < state.groups.length; i++) ...[
                      FadeSlideIn(
                        delay: Duration(milliseconds: 60 * i),
                        child: _GroupCard(
                          group: state.groups[i],
                          currentUserId: user.id,
                          colorSeed: i,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            child: BrutalActionButton(
              label: 'NEW GROUP',
              icon: Icons.add_rounded,
              onPressed: () => Navigator.push(
                context,
                smoothRoute(const NewGroupScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatsBody(AppDataState state) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CHATS',
                style: AppTheme.displayTitle(
                  size: 32,
                  color: AppTheme.textOf(context),
                ),
              ),
              const HeaderSquares(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Talk to everyone in your groups.',
            style: TextStyle(color: AppTheme.mutedOf(context), fontSize: 13),
          ),
          const SizedBox(height: 18),
          if (state.groups.isEmpty)
            BrutalCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  AppIllustrations.emptyGroups(size: 88),
                  const SizedBox(height: 12),
                  const Text(
                    'Join or create a group to start chatting.',
                    style: TextStyle(color: AppTheme.textMuted),
                  ),
                ],
              ),
            )
          else
            for (var i = 0; i < state.groups.length; i++) ...[
              FadeSlideIn(
                delay: Duration(milliseconds: 50 * i),
                child: BrutalCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => Navigator.push(
                    context,
                    smoothRoute(GroupChatScreen(groupId: state.groups[i].id)),
                  ),
                  child: Row(
                    children: [
                      MemberAvatar(
                        name: state.groups[i].name,
                        colorSeed: i,
                        radius: 22,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.groups[i].name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textOf(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.groups[i].members
                                  .map((m) => m.name)
                                  .join(', '),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.mutedOf(context),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 20,
                        color: AppTheme.coral,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Widget _buildScanEmptyBody() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('SCAN RECEIPT', style: AppTheme.displayTitle(size: 32)),
                const HeaderSquares(),
              ],
            ),
            const Spacer(),
            Center(child: AppIllustrations.emptyGroups(size: 100)),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'CREATE OR JOIN A GROUP FIRST',
                style: AppTheme.displayTitle(size: 20),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Once you are in a group, you can scan any bill here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textMuted),
            ),
            const SizedBox(height: 22),
            BrutalActionButton(
              label: 'NEW GROUP',
              icon: Icons.add_rounded,
              onPressed: () => Navigator.push(
                context,
                smoothRoute(const NewGroupScreen()),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityBody(AppDataState state) {
    final recent = state.expenses.take(25).toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ACTIVITY',
                style: AppTheme.displayTitle(
                  size: 32,
                  color: AppTheme.textOf(context),
                ),
              ),
              const HeaderSquares(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Recent expenses across all groups',
            style: TextStyle(color: AppTheme.mutedOf(context), fontSize: 13),
          ),
          const SizedBox(height: 16),
          if (recent.isEmpty)
            BrutalCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  AppIllustrations.receiptScanner(size: 84),
                  const SizedBox(height: 12),
                  const Text(
                    'No expenses recorded yet.',
                    style: TextStyle(color: AppTheme.textMuted),
                  ),
                ],
              ),
            )
          else
            for (var i = 0; i < recent.length; i++) ...[
              FadeSlideIn(
                delay: Duration(milliseconds: 35 * i),
                child: BrutalCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      AppIllustrations.activityLedger(size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recent[i].title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              Formatters.date(recent[i].createdAt),
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        Formatters.money(recent[i].amount),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Widget _buildProfileBody(AppUser user, AppDataState state) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                MemberAvatar(name: user.name, colorSeed: 0, radius: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name.toUpperCase(),
                        style: AppTheme.displayTitle(
                          size: 28,
                          color: AppTheme.textOf(context),
                        ),
                      ),
                      Text(
                        user.email,
                        style: TextStyle(
                          color: AppTheme.mutedOf(context),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerLeft,
              child: HeaderSquares(),
            ),
            const SizedBox(height: 18),
            BrutalCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Active groups',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  Text(
                    '${state.groups.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            BrutalCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Appearance',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                      Text(
                        ref.watch(isDarkModeProvider)
                            ? 'Dark mode'
                            : 'Light mode',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  AnimatedThemeToggle(
                    isDark: ref.watch(isDarkModeProvider),
                    onChanged: (dark) async {
                      ref.read(isDarkModeProvider.notifier).state = dark;
                      await SessionStorage.saveDarkMode(dark);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            BrutalActionButton(
              label: 'LOG OUT',
              icon: Icons.arrow_forward_rounded,
              onPressed: () async {
                await SessionStorage.clear();
                ref.read(currentUserProvider.notifier).state = null;
                if (!mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  smoothRoute(const AuthScreen()),
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMiniCard extends StatelessWidget {
  final String label;
  final double amountValue;
  final Color color;

  const _SummaryMiniCard({
    required this.label,
    required this.amountValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return BrutalCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedAmountText(
            amount: amountValue,
            formatter: Formatters.money,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends ConsumerWidget {
  final GroupModel group;
  final int currentUserId;
  final int colorSeed;

  const _GroupCard({
    required this.group,
    required this.currentUserId,
    required this.colorSeed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balances = ref.watch(groupBalancesProvider(group.id));
    final myBal = balances.where((b) => b.user.id == currentUserId).firstOrNull;
    final net = myBal?.netBalance ?? 0;

    final statusLabel = net.abs() < 0.01
        ? 'all settled'
        : (net > 0 ? 'you are owed' : 'you owe');
    final statusColor = net.abs() < 0.01
        ? AppTheme.owedGreen
        : (net > 0 ? AppTheme.owedGreen : AppTheme.oweRed);

    return ScaleOnTap(
      onTap: () => Navigator.push(
        context,
        smoothRoute(GroupDetailScreen(groupId: group.id)),
      ),
      child: BrutalCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            AppIllustrations.groupWallet(size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textOf(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${group.members.length} ${group.members.length == 1 ? 'person' : 'people'}, ${group.inviteCode}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.mutedOf(context),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  statusLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  net.abs() < 0.01 ? Formatters.money(0) : Formatters.money(net),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _QuickActionPill({
    required this.label,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final border = AppTheme.borderOf(context);
    final isGold = backgroundColor == AppTheme.gold;
    return Expanded(
      child: ScaleOnTap(
        onTap: onTap,
        child: Container(
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(color: border, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: border,
                offset: const Offset(2, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.3,
              color: isGold ? AppTheme.ink : AppTheme.textOf(context),
            ),
          ),
        ),
      ),
    );
  }
}
