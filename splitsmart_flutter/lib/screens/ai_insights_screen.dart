import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';

class AiInsightsScreen extends ConsumerWidget {
  final int groupId;
  const AiInsightsScreen({super.key, required this.groupId});

  static Color _barColorFor(int index) {
    const colors = [
      AppTheme.ink,
      AppTheme.coral,
      AppTheme.goldDeep,
      AppTheme.owedGreen,
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(groupByIdProvider(groupId));
    if (group == null) {
      return const Scaffold(body: Center(child: Text('Group not found')));
    }
    final expenses = ref.watch(groupExpensesProvider(groupId));
    final balances = ref.watch(groupBalancesProvider(groupId));
    final total = expenses.fold<double>(0, (s, e) => s + e.amount);

    final byCategory = <ExpenseCategory, double>{};
    for (final e in expenses) {
      byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
    }
    final sorted = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.isNotEmpty ? sorted.first : null;
    final topPayer = balances.isNotEmpty
        ? (balances.toList()..sort((a, b) => b.totalPaid.compareTo(a.totalPaid)))
            .first
        : null;

    return Scaffold(
      backgroundColor: AppTheme.bgOf(context),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
          children: [
            const HeaderBackButton(),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('TRIP SUMMARY', style: AppTheme.displayTitle(size: 30)),
                const HeaderSquares(),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${group.name} • ${group.members.length} people',
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 18),
            BrutalCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL SPENT',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.money(total),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (var i = 0; i < sorted.length; i++) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          sorted[i].key.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          Formatters.money(sorted[i].value),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppTheme.sandTint,
                        border: Border.all(color: AppTheme.ink, width: 1.4),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor:
                            total > 0 ? (sorted[i].value / total).clamp(0, 1) : 0,
                        child: Container(color: _barColorFor(i)),
                      ),
                    ),
                    if (i != sorted.length - 1) const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            BrutalCard(
              color: AppTheme.gold,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI SUMMARY',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    top != null
                        ? '${top.key.label} was your biggest cost at '
                            '${((top.value / (total > 0 ? total : 1)) * 100).toStringAsFixed(0)}%. '
                            '${topPayer != null ? '${topPayer.user.name} paid the most upfront, ${Formatters.money(topPayer.totalPaid)}.' : ''}'
                        : 'Add expenses to generate a spending summary.',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: AppTheme.ink,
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
