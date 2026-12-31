import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_config.dart';
import '../core/formatters.dart';
import '../core/illustrations.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../services/serverpod_client.dart';

/// Matches PDF Page 12:
/// `←`, `SETTLE UP` + 2-square accent, `Record a payment once the money arrives.`,
/// Hard-shadow debtor summary card, `AMOUNT RECEIVED` input, `PAID WITH`
/// (`UPI`, `CASH`, `BANK` with gold active fill), and bottom stacked
/// `SEND REMINDER` (white) + `MARK AS PAID` (coral `✓`) buttons.
class SettleUpScreen extends ConsumerStatefulWidget {
  final int groupId;
  const SettleUpScreen({super.key, required this.groupId});

  @override
  ConsumerState<SettleUpScreen> createState() => _SettleUpScreenState();
}

class _SettleUpScreenState extends ConsumerState<SettleUpScreen> {
  int _selectedIndex = 0;
  String _method = 'UPI';
  final _amountCtrl = TextEditingController();
  bool _sendingReminder = false;
  bool _markingPaid = false;

  static const _methods = ['UPI', 'CASH', 'BANK'];

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  void _syncAmountField(List<SimplifiedDebtModel> debts) {
    if (debts.isEmpty) return;
    final idx = _selectedIndex.clamp(0, debts.length - 1);
    final expected = debts[idx].amount.toStringAsFixed(
          debts[idx].amount % 1 == 0 ? 0 : 2,
        );
    if (_amountCtrl.text.isEmpty) {
      _amountCtrl.text = '₹$expected';
    }
  }

  double _parseAmount(double fallback) {
    final cleaned = _amountCtrl.text.replaceAll('₹', '').replaceAll(',', '').trim();
    return double.tryParse(cleaned) ?? fallback;
  }

  @override
  Widget build(BuildContext context) {
    final group = ref.watch(groupByIdProvider(widget.groupId));
    if (group == null) {
      return const Scaffold(body: Center(child: Text('Group not found')));
    }
    final user = ref.watch(currentUserProvider) ?? group.members.first;
    final simplified = ref.watch(groupSimplifiedDebtsProvider(group.id));
    final settlements = ref.watch(groupSettlementsProvider(group.id));
    final nameById = {for (final m in group.members) m.id: m.name};

    if (simplified.isNotEmpty) {
      _syncAmountField(simplified);
    }

    final activeDebt = simplified.isNotEmpty
        ? simplified[_selectedIndex.clamp(0, simplified.length - 1)]
        : null;

    final paysYou = activeDebt != null && activeDebt.toUser.id == user.id;
    final youPay = activeDebt != null && activeDebt.fromUser.id == user.id;
    final otherPerson = activeDebt == null
        ? null
        : (paysYou ? activeDebt.fromUser : activeDebt.toUser);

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
                      Text('SETTLE UP', style: AppTheme.displayTitle(size: 32)),
                      const HeaderSquares(),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Record a payment once the money arrives.',
                    style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 22),
                  if (activeDebt == null)
                    BrutalCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          AppIllustrations.allSettled(size: 76),
                          const SizedBox(height: 12),
                          Text(
                            'ALL SETTLED UP',
                            style: AppTheme.displayTitle(size: 22),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'No pending payments in this group.',
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    if (simplified.length > 1) ...[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(simplified.length, (i) {
                            final d = simplified[i];
                            final active = i == _selectedIndex;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8, bottom: 12),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedIndex = i;
                                    _amountCtrl.text = Formatters.money(d.amount);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: active ? AppTheme.gold : Colors.white,
                                    border: Border.all(
                                        color: AppTheme.ink, width: 1.6),
                                  ),
                                  child: Text(
                                    '${d.fromUser.name} → ${d.toUser.name}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                    BrutalCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          MemberAvatar(
                            name: otherPerson!.name,
                            colorSeed: _selectedIndex,
                            radius: 24,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  paysYou
                                      ? '${activeDebt.fromUser.name} owes you'
                                      : (youPay
                                          ? 'You owe ${activeDebt.toUser.name}'
                                          : '${activeDebt.fromUser.name} owes ${activeDebt.toUser.name}'),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  Formatters.money(activeDebt.amount),
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'AMOUNT RECEIVED',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _amountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'PAID WITH',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: _methods.map((m) {
                        final active = m == _method;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                right: m == _methods.last ? 0 : 10),
                            child: GestureDetector(
                              onTap: () => setState(() => _method = m),
                              child: Container(
                                height: 46,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active ? AppTheme.gold : Colors.white,
                                  border: Border.all(
                                    color: AppTheme.ink,
                                    width: 1.8,
                                  ),
                                ),
                                child: Text(
                                  m,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                    color: AppTheme.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  if (settlements.isNotEmpty) ...[
                    const SizedBox(height: 26),
                    const Text(
                      'SETTLEMENT HISTORY',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final s in settlements) ...[
                      BrutalCard(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${nameById[s.fromUserId] ?? 'Member'} paid ${nameById[s.toUserId] ?? 'Member'} (${s.method})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                            ),
                            Text(
                              Formatters.money(s.amount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: AppTheme.owedGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ],
              ),
            ),
            if (activeDebt != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                child: Column(
                  children: [
                    BrutalActionButton(
                      label: 'SEND REMINDER',
                      icon: Icons.arrow_forward_rounded,
                      backgroundColor: Colors.white,
                      loading: _sendingReminder,
                      onPressed: () async {
                        setState(() => _sendingReminder = true);
                        try {
                          if (AppConfig.useRemoteBackend) {
                            await serverpodClient.settlement
                                .sendPaymentReminder(
                              groupId: group.id,
                              fromUserId: activeDebt.fromUser.id,
                              toUserId: activeDebt.toUser.id,
                              amount: activeDebt.amount,
                            );
                          }
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Reminder email sent to ${activeDebt.fromUser.name}!',
                              ),
                              backgroundColor: AppTheme.owedGreen,
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Could not send reminder: $e'),
                              backgroundColor: AppTheme.oweRed,
                            ),
                          );
                        } finally {
                          if (mounted) setState(() => _sendingReminder = false);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    BrutalActionButton(
                      label: 'MARK AS PAID',
                      icon: Icons.check_rounded,
                      loading: _markingPaid,
                      onPressed: () async {
                        final amount = _parseAmount(activeDebt.amount);
                        if (amount <= 0) return;
                        setState(() => _markingPaid = true);
                        try {
                          await ref
                              .read(appDataProvider.notifier)
                              .recordSettlement(
                                groupId: group.id,
                                fromUserId: activeDebt.fromUser.id,
                                toUserId: activeDebt.toUser.id,
                                amount: amount,
                                method: _method,
                              );
                          if (!context.mounted) return;
                          _amountCtrl.clear();
                          setState(() {
                            _selectedIndex = 0;
                            _markingPaid = false;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Marked ${Formatters.money(amount)} as paid via $_method!',
                              ),
                              backgroundColor: AppTheme.owedGreen,
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          setState(() => _markingPaid = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error: $e'),
                              backgroundColor: AppTheme.oweRed,
                            ),
                          );
                        }
                      },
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
