import 'package:serverpod/serverpod.dart';
import '../business/debt_simplifier.dart';
import '../business/smtp_mailer.dart';
import '../business/split_calculator.dart';
import '../generated/protocol.dart';

/// Computes live member balances, simplified debts, and records settlements.
class SettlementEndpoint extends Endpoint {
  /// Returns each member's total paid, total share, and net balance.
  Future<List<MemberBalance>> getBalances(Session session, int groupId) async {
    final members = await GroupMember.db.find(
      session,
      where: (m) => m.groupId.equals(groupId),
    );
    final expenses = await Expense.db.find(
      session,
      where: (e) => e.groupId.equals(groupId),
    );
    final settlements = await Settlement.db.find(
      session,
      where: (s) => s.groupId.equals(groupId),
    );

    final paidMap = <int, double>{for (final m in members) m.userId: 0.0};
    final shareMap = <int, double>{for (final m in members) m.userId: 0.0};

    for (final expense in expenses) {
      paidMap[expense.paidByUserId] =
          (paidMap[expense.paidByUserId] ?? 0.0) + expense.amount;
      final shares = SplitCalculator.decodeSplitJson(expense.splitJson);
      shares.forEach((userId, share) {
        shareMap[userId] = (shareMap[userId] ?? 0.0) + share;
      });
    }

    for (final s in settlements) {
      paidMap[s.fromUserId] = (paidMap[s.fromUserId] ?? 0.0) + s.amount;
      shareMap[s.toUserId] = (shareMap[s.toUserId] ?? 0.0) + s.amount;
    }

    return members.map((m) {
      final paid = paidMap[m.userId] ?? 0.0;
      final share = shareMap[m.userId] ?? 0.0;
      return MemberBalance(
        userId: m.userId,
        displayName: m.displayName,
        totalPaid: _round2(paid),
        totalShare: _round2(share),
        netBalance: _round2(paid - share),
      );
    }).toList();
  }

  /// Runs the greedy debt simplification algorithm on the server so all
  /// clients see identical minimum transfer instructions.
  Future<List<SimplifiedDebt>> getSimplifiedDebts(
    Session session,
    int groupId,
  ) async {
    final balances = await getBalances(session, groupId);
    final nameById = {for (final b in balances) b.userId: b.displayName};
    final netMap = {for (final b in balances) b.userId: b.netBalance};

    final transfers = DebtSimplifier.simplify(netMap);
    return transfers
        .map(
          (t) => SimplifiedDebt(
            fromUserId: t.fromUserId,
            fromUserName: nameById[t.fromUserId] ?? 'Member',
            toUserId: t.toUserId,
            toUserName: nameById[t.toUserId] ?? 'Member',
            amount: t.amount,
          ),
        )
        .toList();
  }

  /// Lists all recorded settlements for a group.
  Future<List<Settlement>> listSettlements(
    Session session,
    int groupId,
  ) async {
    return Settlement.db.find(
      session,
      where: (s) => s.groupId.equals(groupId),
      orderBy: (s) => s.createdAt,
      orderDescending: true,
    );
  }

  /// Records a settlement payment (e.g. cash, UPI, bank transfer).
  Future<Settlement> recordSettlement(
    Session session, {
    required int groupId,
    required int fromUserId,
    required int toUserId,
    required double amount,
    String method = 'UPI',
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Settlement amount must be greater than zero.');
    }

    final settlement = Settlement(
      groupId: groupId,
      fromUserId: fromUserId,
      toUserId: toUserId,
      amount: _round2(amount),
      method: method,
      createdAt: DateTime.now().toUtc(),
    );

    final inserted = await Settlement.db.insertRow(session, settlement);

    await session.messages.postMessage(
      'group_$groupId',
      GroupUpdateEvent(
        groupId: groupId,
        eventType: 'settlement_recorded',
        message: 'Settlement of ${inserted.amount.toStringAsFixed(0)} recorded ($method).',
        timestamp: DateTime.now().toUtc(),
      ),
    );

    return inserted;
  }

  /// Sends a real transactional payment reminder email via Brevo to [fromUserId]
  /// reminding them of the pending balance owed to [toUserId].
  Future<bool> sendPaymentReminder(
    Session session, {
    required int groupId,
    required int fromUserId,
    required int toUserId,
    required double amount,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Reminder amount must be greater than zero.');
    }

    final group = await Group.db.findById(session, groupId);
    if (group == null) {
      throw Exception('Group not found.');
    }

    final debtor = await GroupMember.db.findFirstRow(
      session,
      where: (m) => m.groupId.equals(groupId) & m.userId.equals(fromUserId),
    );
    final creditor = await GroupMember.db.findFirstRow(
      session,
      where: (m) => m.groupId.equals(groupId) & m.userId.equals(toUserId),
    );

    if (debtor == null || !debtor.email.contains('@')) {
      throw Exception('Recipient email not found for this group member.');
    }
    final creditorName = creditor?.displayName ?? 'your friend';
    final formattedAmount =
        '₹${amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2)}';
    final billLink = 'https://splitsmart.serverpod.space/group/$groupId';
    final templateId = int.tryParse(
      session.serverpod.getPassword('brevoReminderTemplateId') ?? '',
    );

    await SmtpMailer.sendTransactionalEmail(
      session,
      toEmail: debtor.email,
      toName: debtor.displayName,
      subject:
          'Reminder: $formattedAmount pending for ${group.name} (to $creditorName)',
      templateId: templateId,
      params: {
        'name': debtor.displayName,
        'groupName': group.name,
        'amount': formattedAmount,
        'paidTo': creditorName,
        'billLink': billLink,
      },
      htmlContent: '''
<div style="font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; max-width: 480px; margin: 0 auto; background: #FAF6EE; border-radius: 18px; overflow: hidden; border: 1px solid #EAE2D2;">
  <div style="background: #E8D7A7; padding: 24px 28px;">
    <h1 style="margin: 0; color: #0F1B33; font-size: 24px;">SplitSmart</h1>
    <p style="margin: 4px 0 0; color: #141B29; font-size: 13px;">${group.name}</p>
  </div>
  <div style="padding: 28px;">
    <p style="margin: 0 0 12px; color: #141B29; font-size: 16px;">Hi <strong>${debtor.displayName}</strong>,</p>
    <p style="margin: 0 0 18px; color: #6B655B; font-size: 14px; line-height: 1.55;">
      Quick friendly reminder from <strong>${group.name}</strong> — you have a pending payment to <strong>$creditorName</strong>.
    </p>
    <div style="background: #FFFFFF; border: 1px solid #EAE2D2; border-radius: 14px; padding: 18px; margin-bottom: 20px;">
      <p style="margin: 0; color: #6B655B; font-size: 12px;">Pending amount to <strong>$creditorName</strong></p>
      <p style="margin: 6px 0 0; color: #A82433; font-size: 28px; font-weight: 800;">$formattedAmount</p>
    </div>
    <p style="margin: 0 0 18px; color: #6B655B; font-size: 13px;">
      Once you pay via UPI or cash, open SplitSmart and mark it as paid.
    </p>
    <a href="$billLink" style="display: inline-block; background: #0F1B33; color: #FFFFFF; text-decoration: none; font-weight: 700; font-size: 14px; padding: 12px 22px; border-radius: 12px;">
      View Group Details
    </a>
  </div>
</div>
''',
    );

    session.log('[REMINDER] Sent payment reminder to ${debtor.email}');
    return true;
  }

  double _round2(double value) => (value * 100).roundToDouble() / 100;
}
