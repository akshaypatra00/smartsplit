import 'package:serverpod/serverpod.dart';
import '../business/bill_notification_service.dart';
import '../business/split_calculator.dart';
import '../generated/protocol.dart';

/// Handles adding, confirming, searching, and deleting group expenses.
class ExpenseEndpoint extends Endpoint {
  /// Adds an expense, validates split totals, broadcasts a live update,
  /// and triggers Brevo email notifications when `status == 'confirmed'`.
  Future<Expense> addExpense(
    Session session, {
    required int groupId,
    required int paidByUserId,
    required String title,
    required double amount,
    required String category,
    required String splitType,
    required Map<int, double> shares,
    String status = 'confirmed',
    String? receiptUrl,
    String? notes,
  }) async {
    if (title.trim().isEmpty) {
      throw ArgumentError('Expense title cannot be empty.');
    }
    if (status != 'confirmed' && status != 'draft') {
      throw ArgumentError('Expense status must be "confirmed" or "draft".');
    }

    final normalizedShares = SplitCalculator.computeShares(
      totalAmount: amount,
      splitType: splitType,
      memberIds: shares.keys.toList(),
      rawValues: splitType == 'equal' ? null : shares,
    );

    final expense = Expense(
      groupId: groupId,
      paidByUserId: paidByUserId,
      title: title.trim(),
      amount: amount,
      category: category,
      splitType: splitType,
      splitJson: SplitCalculator.encodeSplitJson(normalizedShares),
      status: status,
      notificationsSent: false,
      receiptUrl: receiptUrl,
      notes: notes,
      createdAt: DateTime.now().toUtc(),
    );

    final inserted = await Expense.db.insertRow(session, expense);

    if (inserted.status == 'confirmed') {
      await BillNotificationService.notifyConfirmedExpense(session, inserted);
    }

    await session.messages.postMessage(
      'group_$groupId',
      GroupUpdateEvent(
        groupId: groupId,
        eventType: 'expense_added',
        message:
            'Added "${inserted.title}" (${inserted.amount.toStringAsFixed(0)}).',
        timestamp: DateTime.now().toUtc(),
      ),
    );

    return inserted;
  }

  /// Confirms a draft expense and triggers Brevo email notifications once.
  Future<Expense> confirmExpense(
    Session session, {
    required int groupId,
    required int expenseId,
  }) async {
    final existing = await Expense.db.findFirstRow(
      session,
      where: (e) => e.id.equals(expenseId) & e.groupId.equals(groupId),
    );
    if (existing == null) {
      throw Exception('Expense $expenseId not found in group $groupId.');
    }

    final confirmed = existing.status == 'confirmed'
        ? existing
        : await Expense.db.updateRow(
            session,
            existing.copyWith(status: 'confirmed'),
          );

    await BillNotificationService.notifyConfirmedExpense(session, confirmed);
    return confirmed;
  }

  /// Lists expenses for a group, optionally filtered by search query or category.
  Future<List<Expense>> listExpenses(
    Session session, {
    required int groupId,
    String? searchQuery,
    String? category,
  }) async {
    final all = await Expense.db.find(
      session,
      where: (e) => e.groupId.equals(groupId),
      orderBy: (e) => e.createdAt,
      orderDescending: true,
    );

    return all.where((expense) {
      final matchesCategory = category == null ||
          category.isEmpty ||
          category == 'all' ||
          expense.category == category;
      final query = searchQuery?.trim().toLowerCase() ?? '';
      final matchesQuery = query.isEmpty ||
          expense.title.toLowerCase().contains(query) ||
          expense.category.toLowerCase().contains(query) ||
          (expense.notes?.toLowerCase().contains(query) ?? false);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  /// Deletes an expense and notifies group members to refresh live balances.
  Future<void> deleteExpense(
    Session session, {
    required int groupId,
    required int expenseId,
  }) async {
    await Expense.db.deleteWhere(
      session,
      where: (e) => e.id.equals(expenseId) & e.groupId.equals(groupId),
    );

    await session.messages.postMessage(
      'group_$groupId',
      GroupUpdateEvent(
        groupId: groupId,
        eventType: 'expense_deleted',
        message: 'An expense was removed.',
        timestamp: DateTime.now().toUtc(),
      ),
    );
  }
}
