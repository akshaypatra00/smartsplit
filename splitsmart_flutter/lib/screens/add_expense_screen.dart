import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/animations.dart';
import '../core/app_config.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../services/ai_parser.dart';
import '../services/serverpod_client.dart';
import '../services/split_engine.dart';
import 'receipt_scanner_screen.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  final GroupModel group;
  final String? initialTitle;
  final double? initialAmount;
  final ExpenseCategory? initialCategory;
  final int? initialPaidByUserId;
  final Set<int>? initialParticipantIds;

  const AddExpenseScreen({
    super.key,
    required this.group,
    this.initialTitle,
    this.initialAmount,
    this.initialCategory,
    this.initialPaidByUserId,
    this.initialParticipantIds,
  });

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _titleCtrl;
  final _nlCtrl = TextEditingController();
  late int _paidByUserId;
  late Set<int> _selectedIds;
  SplitType _splitType = SplitType.equal;
  final Map<int, TextEditingController> _customCtrls = {};
  bool _saving = false;
  bool _parsingAi = false;

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(
      text: widget.initialAmount != null && widget.initialAmount! > 0
          ? widget.initialAmount!.toStringAsFixed(0)
          : '',
    );
    _titleCtrl = TextEditingController(text: widget.initialTitle ?? '');
    final user = ref.read(currentUserProvider);
    _paidByUserId =
        widget.initialPaidByUserId ?? user?.id ?? widget.group.members.first.id;
    _selectedIds = widget.initialParticipantIds ??
        widget.group.members.map((m) => m.id).toSet();
    for (final m in widget.group.members) {
      _customCtrls[m.id] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    _nlCtrl.dispose();
    for (final c in _customCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  double get _total =>
      double.tryParse(_amountCtrl.text.replaceAll(',', '').trim()) ?? 0;

  Future<void> _parseWithAi() async {
    final text = _nlCtrl.text.trim();
    if (text.isEmpty) return;

    setState(() => _parsingAi = true);
    try {
      if (AppConfig.useRemoteBackend) {
        final raw = await serverpodClient.ai.parseNaturalLanguageExpense(
          text: text,
          memberNames: widget.group.members.map((m) => m.name).toList(),
        );
        final parsed = jsonDecode(raw) as Map<String, dynamic>;
        final amount = (parsed['amount'] as num?)?.toDouble();
        final title = parsed['title'] as String?;
        final splitAmong = (parsed['splitAmong'] as List<dynamic>?)
                ?.map((e) => e.toString().toLowerCase())
                .toSet() ??
            {};

        if (!mounted) return;
        setState(() {
          if (title != null && title.isNotEmpty) _titleCtrl.text = title;
          if (amount != null && amount > 0) {
            _amountCtrl.text = amount.toStringAsFixed(0);
          }
          if (splitAmong.isNotEmpty) {
            final matched = widget.group.members
                .where((m) => splitAmong.contains(m.name.toLowerCase()))
                .map((m) => m.id)
                .toSet();
            if (matched.isNotEmpty) _selectedIds = matched;
          }
          _parsingAi = false;
        });
        return;
      }
    } catch (_) {}

    final draft = LocalAiParser.parseNaturalLanguage(text, widget.group.members);
    if (!mounted) return;
    setState(() {
      _titleCtrl.text = draft.title;
      if (draft.amount > 0) _amountCtrl.text = draft.amount.toStringAsFixed(0);
      _selectedIds = draft.participantIds;
      _parsingAi = false;
    });
  }

  Future<void> _save() async {
    if (_total <= 0 || _titleCtrl.text.trim().isEmpty || _selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Please enter an amount, description, and at least one member.'),
          backgroundColor: AppTheme.oweRed,
        ),
      );
      return;
    }

    Map<int, double> shares;
    if (_splitType == SplitType.custom) {
      shares = {};
      var sum = 0.0;
      for (final id in _selectedIds) {
        final v = double.tryParse(_customCtrls[id]!.text.trim()) ?? 0;
        shares[id] = v;
        sum += v;
      }
      if ((sum - _total).abs() > 0.05) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Custom shares (${Formatters.money(sum)}) must equal ${Formatters.money(_total)}.',
            ),
            backgroundColor: AppTheme.oweRed,
          ),
        );
        return;
      }
    } else {
      shares = SplitEngine.computeEqualShares(_total, _selectedIds.toList());
    }

    setState(() => _saving = true);
    try {
      await ref.read(appDataProvider.notifier).addExpense(
            groupId: widget.group.id,
            paidByUserId: _paidByUserId,
            title: _titleCtrl.text,
            amount: _total,
            category: widget.initialCategory ??
                LocalAiParser.inferCategory(_titleCtrl.text),
            splitType: _splitType,
            shares: shares,
          );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save expense: $e'),
          backgroundColor: AppTheme.oweRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final perPerson = _selectedIds.isNotEmpty ? _total / _selectedIds.length : 0.0;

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
                      Text('ADD EXPENSE', style: AppTheme.displayTitle(size: 32)),
                      const HeaderSquares(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  BrutalCard(
                    color: AppTheme.gold,
                    padding: const EdgeInsets.all(14),
                    onTap: () => Navigator.pushReplacement(
                      context,
                      smoothRoute(ReceiptScannerScreen(group: widget.group)),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SCAN A RECEIPT WITH AI',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                'Photo in, items and total out',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_rounded, color: AppTheme.ink),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nlCtrl,
                    onSubmitted: (_) => _parseWithAi(),
                    decoration: InputDecoration(
                      hintText: 'AI quick fill: "Dinner 1200 split with Sita"',
                      hintStyle: const TextStyle(fontSize: 13),
                      suffixIcon: _parsingAi
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : IconButton(
                              onPressed: _parseWithAi,
                              icon: const Icon(Icons.auto_awesome_rounded,
                                  color: AppTheme.ink),
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'AMOUNT',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                    decoration: const InputDecoration(
                      hintText: '0',
                      prefixText: '₹ ',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'WHAT WAS IT FOR?',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Dinner, Cab, Groceries',
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'PAID BY',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.group.members.map((m) {
                      final active = m.id == _paidByUserId;
                      return GestureDetector(
                        onTap: () => setState(() => _paidByUserId = m.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: active ? AppTheme.ink : Colors.white,
                            border: Border.all(color: AppTheme.ink, width: 1.6),
                          ),
                          child: Text(
                            m.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: active ? Colors.white : AppTheme.ink,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'SPLIT BETWEEN',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.group.members.map((m) {
                      final active = _selectedIds.contains(m.id);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (active && _selectedIds.length > 1) {
                              _selectedIds.remove(m.id);
                            } else {
                              _selectedIds.add(m.id);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: active ? AppTheme.gold : Colors.white,
                            border: Border.all(color: AppTheme.ink, width: 1.6),
                          ),
                          child: Text(
                            active ? '✓ ${m.name}' : m.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _SplitTab(
                        label: 'EQUAL',
                        active: _splitType == SplitType.equal,
                        onTap: () =>
                            setState(() => _splitType = SplitType.equal),
                      ),
                      const SizedBox(width: 8),
                      _SplitTab(
                        label: 'CUSTOM',
                        active: _splitType == SplitType.custom,
                        onTap: () =>
                            setState(() => _splitType = SplitType.custom),
                      ),
                      const SizedBox(width: 8),
                      _SplitTab(
                        label: 'BY ITEM',
                        active: _splitType == SplitType.itemized,
                        onTap: () => Navigator.pushReplacement(
                          context,
                          smoothRoute(
                              ReceiptScannerScreen(group: widget.group)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_splitType == SplitType.equal)
                    Center(
                      child: Text(
                        '${Formatters.money(perPerson)} each',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    )
                  else if (_splitType == SplitType.custom)
                    BrutalCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: widget.group.members
                            .where((m) => _selectedIds.contains(m.id))
                            .map(
                              (m) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        m.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 100,
                                      child: TextField(
                                        controller: _customCtrls[m.id],
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(
                                          prefixText: '₹ ',
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
              child: BrutalActionButton(
                label: 'SAVE EXPENSE',
                icon: Icons.check_rounded,
                loading: _saving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplitTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SplitTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppTheme.gold : Colors.white,
            border: Border.all(color: AppTheme.ink, width: 1.8),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 12,
              color: AppTheme.ink,
            ),
          ),
        ),
      ),
    );
  }
}
