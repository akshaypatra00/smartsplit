import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import '../core/app_config.dart';
import '../core/formatters.dart';
import '../core/illustrations.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../services/ai_parser.dart';
import '../services/serverpod_client.dart';

/// Matches PDF Page 6 (`SCAN RECEIPT`) & Page 10 (`REVIEW BILL`):
/// - Paid by & Split between controls
/// - Individual hard-shadow item cards showing item name + who shares it + ₹price
/// - Tax card + Gold `Paid by <Name>` total card
/// - Coral `SPLIT BILL` button with dark `→` square.
class ReceiptScannerScreen extends ConsumerStatefulWidget {
  final GroupModel group;
  final bool embeddedInNav;
  final VoidCallback? onSaved;

  const ReceiptScannerScreen({
    super.key,
    required this.group,
    this.embeddedInNav = false,
    this.onSaved,
  });

  @override
  ConsumerState<ReceiptScannerScreen> createState() =>
      _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends ConsumerState<ReceiptScannerScreen> {
  final _picker = ImagePicker();
  ReceiptDraft? _draft;
  late int _selectedGroupId;
  late int _paidByUserId;
  late Set<int> _splitBetweenIds;
  bool _scanning = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedGroupId = widget.group.id;
    final user = ref.read(currentUserProvider);
    _paidByUserId = user?.id ?? widget.group.members.first.id;
    _splitBetweenIds = widget.group.members.map((m) => m.id).toSet();
  }

  GroupModel get _activeGroup =>
      ref.read(groupByIdProvider(_selectedGroupId)) ?? widget.group;

  void _selectGroup(GroupModel group) {
    final user = ref.read(currentUserProvider);
    setState(() {
      _selectedGroupId = group.id;
      _paidByUserId = group.members.any((m) => m.id == user?.id)
          ? user!.id
          : group.members.first.id;
      _splitBetweenIds = group.members.map((m) => m.id).toSet();
      if (_draft != null) {
        for (final item in _draft!.items) {
          item.assignedUserIds = {..._splitBetweenIds};
        }
      }
    });
  }

  Future<void> _pickAndScan(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 55,
        maxWidth: 1200,
      );
      if (file == null) return;
      setState(() {
        _scanning = true;
        _error = null;
      });

      if (AppConfig.useRemoteBackend) {
        final bytes = await file.readAsBytes();
        final b64 = base64Encode(bytes);
        final rawJson = await serverpodClient.ai.parseReceiptImage(
          imageBase64: b64,
          mimeType: 'image/jpeg',
        );
        final parsed = jsonDecode(rawJson) as Map<String, dynamic>;
        final rawItems = (parsed['items'] as List<dynamic>? ?? []);

        final items = rawItems.asMap().entries.map((entry) {
          final m = entry.value as Map<String, dynamic>;
          return ReceiptItemDraft(
            id: 'g_${entry.key}',
            name: (m['name'] as String?) ?? 'Item',
            quantity: (m['quantity'] as num?)?.toInt() ?? 1,
            price: (m['price'] as num?)?.toDouble() ?? 0,
            assignedUserIds: {..._splitBetweenIds},
          );
        }).toList();

        if (!mounted) return;
        if (items.isEmpty) {
          setState(() {
            _scanning = false;
            _error =
                'Could not read items from this bill. Please try a clearer photo.';
          });
          return;
        }
        setState(() {
          _draft = ReceiptDraft(
            merchant: (parsed['merchant'] as String?) ?? 'Scanned Receipt',
            category: ExpenseCategory.fromName(
              (parsed['category'] as String?) ?? 'food',
            ),
            items: items,
            tax: (parsed['tax'] as num?)?.toDouble() ?? 0,
            tip: (parsed['tip'] as num?)?.toDouble() ?? 0,
          );
          _scanning = false;
        });
        return;
      }

      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() {
        _draft = LocalAiParser.sampleReceiptDraft(_activeGroup.members);
        _scanning = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _error = 'Scan failed: $e';
      });
    }
  }

  void _toggleGlobalMember(int userId) {
    setState(() {
      if (_splitBetweenIds.contains(userId)) {
        if (_splitBetweenIds.length <= 1) return;
        _splitBetweenIds.remove(userId);
      } else {
        _splitBetweenIds.add(userId);
      }
      if (_draft != null) {
        for (final item in _draft!.items) {
          item.assignedUserIds = {..._splitBetweenIds};
        }
      }
    });
  }

  void _editMerchant(ReceiptDraft draft) {
    final ctrl = TextEditingController(text: draft.merchant);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgOf(context),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Text('EDIT MERCHANT', style: AppTheme.displayTitle(size: 20, color: AppTheme.textOf(context))),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Merchant / Bill Title'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final val = ctrl.text.trim();
              if (val.isNotEmpty) setState(() => draft.merchant = val);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editTax(ReceiptDraft draft) {
    final ctrl = TextEditingController(text: draft.tax.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgOf(context),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Text('EDIT TAX / GST', style: AppTheme.displayTitle(size: 20, color: AppTheme.textOf(context))),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(prefixText: '₹ ', labelText: 'Tax Amount'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text.trim());
              if (val != null && val >= 0) setState(() => draft.tax = val);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _addNewItem(ReceiptDraft draft) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgOf(context),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Text('ADD ITEM', style: AppTheme.displayTitle(size: 20, color: AppTheme.textOf(context))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Item Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(prefixText: '₹ ', labelText: 'Price'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
              if (name.isNotEmpty && price > 0) {
                setState(() {
                  draft.items.add(ReceiptItemDraft(
                    id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    price: price,
                    assignedUserIds: {..._splitBetweenIds},
                  ));
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _cycleMemberAssignment(ReceiptDraft draft, ReceiptItemDraft item) {
    final members = _activeGroup.members;
    final nameCtrl = TextEditingController(text: item.name);
    final priceCtrl = TextEditingController(
      text: item.price.toStringAsFixed(item.price % 1 == 0 ? 0 : 2),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgOf(context),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: AppTheme.borderOf(context), width: 2)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'EDIT ITEM',
                    style: AppTheme.displayTitle(
                      size: 20,
                      color: AppTheme.textOf(context),
                    ),
                  ),
                  if (draft.items.length > 1)
                    TextButton.icon(
                      onPressed: () {
                        setState(() => draft.items.remove(item));
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.delete_outline, color: AppTheme.oweRed, size: 18),
                      label: const Text('Delete', style: TextStyle(color: AppTheme.oweRed, fontWeight: FontWeight.w800)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Item Name'),
                      onChanged: (v) {
                        if (v.trim().isNotEmpty) item.name = v.trim();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(prefixText: '₹ ', labelText: 'Price'),
                      onChanged: (v) {
                        final p = double.tryParse(v.trim());
                        if (p != null && p >= 0) item.price = p;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'SHARED BY',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: members.map((m) {
                  final active = item.assignedUserIds.contains(m.id);
                  return GestureDetector(
                    onTap: () {
                      setSheetState(() {
                        if (!active) {
                          item.assignedUserIds.add(m.id);
                        } else if (item.assignedUserIds.length > 1) {
                          item.assignedUserIds.remove(m.id);
                        }
                      });
                      setState(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: active ? AppTheme.gold : AppTheme.cardOf(context),
                        border: Border.all(color: AppTheme.borderOf(context), width: 1.8),
                      ),
                      child: Text(
                        active ? '✓ ${m.name}' : m.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: active ? AppTheme.ink : AppTheme.textOf(context),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              BrutalActionButton(
                label: 'DONE',
                icon: Icons.check_rounded,
                onPressed: () {
                  setState(() {});
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<int, double> _calculateShares(ReceiptDraft draft) {
    final members = _activeGroup.members;
    final shares = <int, double>{for (final m in members) m.id: 0};
    final subtotal = draft.subtotal;
    for (final item in draft.items) {
      if (item.assignedUserIds.isEmpty) continue;
      final split = item.price / item.assignedUserIds.length;
      for (final uid in item.assignedUserIds) {
        shares[uid] = (shares[uid] ?? 0) + split;
      }
    }
    final extras = draft.tax + draft.tip;
    if (extras > 0 && subtotal > 0) {
      for (final m in members) {
        shares[m.id] =
            (shares[m.id] ?? 0) + extras * ((shares[m.id] ?? 0) / subtotal);
      }
    }
    shares.removeWhere((_, v) => v <= 0.001);
    return shares.map((k, v) => MapEntry(k, (v * 100).roundToDouble() / 100));
  }

  Future<void> _confirmAndSplit() async {
    final draft = _draft;
    if (draft == null) return;

    setState(() => _saving = true);
    try {
      await ref.read(appDataProvider.notifier).addExpense(
            groupId: _activeGroup.id,
            paidByUserId: _paidByUserId,
            title: draft.merchant,
            amount: draft.total,
            category: draft.category,
            splitType: SplitType.itemized,
            shares: _calculateShares(draft),
            notes: 'AI scanned receipt (${draft.items.length} items)',
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved "${draft.merchant}" (${Formatters.money(draft.total)})!',
          ),
          backgroundColor: AppTheme.owedGreen,
        ),
      );
      if (widget.embeddedInNav) {
        setState(() {
          _draft = null;
          _saving = false;
        });
        widget.onSaved?.call();
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Save failed: $e'),
          backgroundColor: AppTheme.oweRed,
        ),
      );
    }
  }

  String _sharingLabel(ReceiptItemDraft item, Map<int, AppUser> memberById) {
    if (item.assignedUserIds.length == _activeGroup.members.length) {
      return _activeGroup.members.length == 2 ? 'Both' : 'All';
    }
    return item.assignedUserIds
        .map((id) => memberById[id]?.name ?? 'Member')
        .join(', ');
  }

  Widget _buildGroupSelector(List<GroupModel> groups) {
    if (groups.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'GROUP TO SPLIT IN',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: groups.map((g) {
            final active = g.id == _activeGroup.id;
            return GestureDetector(
              onTap: () => _selectGroup(g),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: active ? AppTheme.gold : AppTheme.cardOf(context),
                  border:
                      Border.all(color: AppTheme.borderOf(context), width: 1.6),
                ),
                child: Text(
                  '${g.name} (${g.members.length})',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: active ? AppTheme.ink : AppTheme.textOf(context),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final allGroups = ref.watch(appDataProvider).groups;
    final activeGroup = ref.watch(groupByIdProvider(_selectedGroupId)) ??
        (allGroups.isNotEmpty ? allGroups.first : widget.group);
    final members = activeGroup.members;
    final memberById = {for (final m in members) m.id: m};
    final payerName = memberById[_paidByUserId]?.name ?? 'You';
    final draft = _draft;

    return Scaffold(
      backgroundColor: AppTheme.bgOf(context),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _scanning
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Lottie.asset(
                            'assets/animations/bill_scan.json',
                            width: 240,
                            height: 240,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'SCANNING RECEIPT...',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              letterSpacing: 0.5,
                              color: AppTheme.ink,
                            ),
                          ),
                        ],
                      ),
                    )
                  : draft == null
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!widget.embeddedInNav) ...[
                                const HeaderBackButton(),
                                const SizedBox(height: 18),
                              ],
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'SCAN RECEIPT',
                                    style: AppTheme.displayTitle(
                                      size: 32,
                                      color: AppTheme.textOf(context),
                                    ),
                                  ),
                                  const HeaderSquares(),
                                ],
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Snap any bill. AI extracts items & tax.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              if (allGroups.length > 1) ...[
                                const SizedBox(height: 16),
                                _buildGroupSelector(allGroups),
                              ],
                              const Spacer(),
                              Center(
                                child: AppIllustrations.receiptScanner(
                                    size: 120),
                              ),
                              const SizedBox(height: 22),
                              Center(
                                child: Text(
                                  'UPLOAD OR CAPTURE A BILL',
                                  style: AppTheme.displayTitle(
                                    size: 22,
                                    color: AppTheme.textOf(context),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Review items, choose who paid, and split fairly in seconds.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 14,
                                ),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 14),
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppTheme.oweRed,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 26),
                              BrutalActionButton(
                                label: 'TAKE PHOTO',
                                icon: Icons.arrow_forward_rounded,
                                onPressed: () =>
                                    _pickAndScan(ImageSource.camera),
                              ),
                              const SizedBox(height: 12),
                              BrutalActionButton(
                                label: 'CHOOSE FROM GALLERY',
                                icon: Icons.arrow_forward_rounded,
                                backgroundColor: Colors.white,
                                onPressed: () =>
                                    _pickAndScan(ImageSource.gallery),
                              ),
                              if (allGroups.length > 1) ...[
                                const SizedBox(height: 16),
                                _buildGroupSelector(allGroups),
                              ],
                              const Spacer(),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                          children: [
                            const HeaderBackButton(),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'REVIEW BILL',
                                  style: AppTheme.displayTitle(size: 32),
                                ),
                                const HeaderSquares(),
                              ],
                            ),
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: () => _editMerchant(draft),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${draft.merchant} — tap any item or tax to edit',
                                      style: TextStyle(
                                          fontSize: 13, color: AppTheme.mutedOf(context)),
                                    ),
                                  ),
                                  const Icon(Icons.edit_outlined, size: 16, color: AppTheme.coral),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (allGroups.length > 1) ...[
                              _buildGroupSelector(allGroups),
                              const SizedBox(height: 14),
                            ],
                            const Text(
                              'PAID BY',
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: members.map((m) {
                                final active = m.id == _paidByUserId;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _paidByUserId = m.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color:
                                          active ? AppTheme.ink : Colors.white,
                                      border: Border.all(
                                          color: AppTheme.ink, width: 1.6),
                                    ),
                                    child: Text(
                                      m.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        color: active
                                            ? Colors.white
                                            : AppTheme.ink,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'SPLIT BETWEEN',
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: members.map((m) {
                                final active = _splitBetweenIds.contains(m.id);
                                return GestureDetector(
                                  onTap: () => _toggleGlobalMember(m.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? AppTheme.gold
                                          : Colors.white,
                                      border: Border.all(
                                          color: AppTheme.ink, width: 1.6),
                                    ),
                                    child: Text(
                                      active ? '✓ ${m.name}' : m.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),
                            for (final item in draft.items) ...[
                              BrutalCard(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                onTap: () => _cycleMemberAssignment(draft, item),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: AppTheme.textOf(context),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${_sharingLabel(item, memberById)} • tap to edit',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.mutedOf(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      Formatters.money(item.price),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.textOf(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () => _addNewItem(draft),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text(
                                  'ADD ITEM',
                                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            BrutalCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              onTap: () => _editTax(draft),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Tax / GST',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.textOf(context),
                                          ),
                                        ),
                                        Text(
                                          'Shared • tap to edit',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.mutedOf(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    Formatters.money(draft.tax),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: AppTheme.textOf(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            BrutalCard(
                              color: AppTheme.gold,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Paid by $payerName',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    Formatters.money(draft.total),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
            ),
            if (draft != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                child: BrutalActionButton(
                  label: 'SPLIT BILL',
                  icon: Icons.arrow_forward_rounded,
                  loading: _saving,
                  onPressed: _confirmAndSplit,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
