import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/animations.dart';
import '../core/formatters.dart';
import '../core/illustrations.dart';
import '../core/theme.dart';
import '../providers/app_providers.dart';
import 'add_expense_screen.dart';
import 'ai_insights_screen.dart';
import 'settle_up_screen.dart';

/// Matches PDF Page 11:
/// `←`, `<GROUP NAME>` + 2-square accent, `X people, invite code <CODE>`,
/// Gold hard-shadow balance card, `EXPENSES` list of hard-shadow rows,
/// and bottom stacked `ADD EXPENSE` (`+`) + `SETTLE UP` (`→`).
class GroupDetailScreen extends ConsumerWidget {
  final int groupId;
  const GroupDetailScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(groupByIdProvider(groupId));
    if (group == null) {
      return const Scaffold(body: Center(child: Text('Group not found')));
    }
    final user = ref.watch(currentUserProvider) ?? group.members.first;
    final expenses = ref.watch(groupExpensesProvider(group.id));
    final balances = ref.watch(groupBalancesProvider(group.id));
    final myBal = balances.where((b) => b.user.id == user.id).firstOrNull;
    final net = myBal?.netBalance ?? 0;

    final statusLabel = net.abs() < 0.01
        ? 'All settled up'
        : (net > 0 ? 'You are owed' : 'You owe');

    return Scaffold(
      backgroundColor: AppTheme.bgOf(context),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const HeaderBackButton(),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          smoothRoute(AiInsightsScreen(groupId: group.id)),
                        ),
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppTheme.ink, width: 1.8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.bar_chart_rounded,
                                  size: 18, color: AppTheme.ink),
                              SizedBox(width: 4),
                              Text(
                                'SUMMARY',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          group.name.toUpperCase(),
                          style: AppTheme.displayTitle(
                            size: 30,
                            color: AppTheme.textOf(context),
                          ),
                        ),
                      ),
                      const HeaderSquares(),
                    ],
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: group.inviteCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Invite code ${group.inviteCode} copied!',
                          ),
                        ),
                      );
                    },
                    child: Text(
                      '${group.members.length} ${group.members.length == 1 ? 'person' : 'people'}, invite code ${group.inviteCode}  (tap to copy)',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  BrutalCard(
                    color: AppTheme.gold,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          statusLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          net.abs() < 0.01
                              ? Formatters.money(0)
                              : Formatters.money(net),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'EXPENSES',
                    style: AppTheme.displayTitle(
                      size: 20,
                      color: AppTheme.textOf(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (expenses.isEmpty)
                    BrutalCard(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          AppIllustrations.receiptScanner(size: 80),
                          const SizedBox(height: 10),
                          const Text(
                            'No expenses yet. Tap ADD EXPENSE below!',
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    )
                  else
                    for (var i = 0; i < expenses.length; i++) ...[
                      FadeSlideIn(
                        delay: Duration(milliseconds: 40 * i),
                        child: BrutalCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  expenses[i].title,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textOf(context),
                                  ),
                                ),
                              ),
                              Text(
                                Formatters.money(expenses[i].amount),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.textOf(context),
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
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
              child: Column(
                children: [
                  BrutalActionButton(
                    label: 'ADD EXPENSE',
                    icon: Icons.add_rounded,
                    backgroundColor: Colors.white,
                    onPressed: () => Navigator.push(
                      context,
                      smoothRoute(AddExpenseScreen(group: group)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  BrutalActionButton(
                    label: 'SETTLE UP',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => Navigator.push(
                      context,
                      smoothRoute(SettleUpScreen(groupId: group.id)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
