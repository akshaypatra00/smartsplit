import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'smtp_mailer.dart';
import 'split_calculator.dart';

/// Sends transactional Brevo email notifications when a bill split is confirmed.
///
/// Reuses [SmtpMailer] and existing Brevo configuration (`brevoApiKey`,
/// `brevoSenderEmail`, plus optional `brevoOweTemplateId` /
/// `brevoReceiveTemplateId`).
class BillNotificationService {
  static const _baseWebUrl = 'https://splitsmart.serverpod.space';

  /// Sends Type A (owes money) and Type B (should receive money) emails for
  /// [expense] only if:
  /// - `expense.status == 'confirmed'`
  /// - `expense.notificationsSent != true` (prevents duplicate notifications)
  static Future<void> notifyConfirmedExpense(
    Session session,
    Expense expense,
  ) async {
    if (expense.status != 'confirmed' || expense.notificationsSent == true) {
      return;
    }

    final group = await Group.db.findById(session, expense.groupId);
    if (group == null) return;

    final members = await GroupMember.db.find(
      session,
      where: (m) => m.groupId.equals(expense.groupId),
    );
    final memberById = {for (final m in members) m.userId: m};
    final payer = memberById[expense.paidByUserId];
    if (payer == null) return;

    final shares = SplitCalculator.decodeSplitJson(expense.splitJson);
    final billLink = '$_baseWebUrl/group/${group.id}';

    final oweTemplateId = int.tryParse(
      session.serverpod.getPassword('brevoOweTemplateId') ?? '',
    );
    final receiveTemplateId = int.tryParse(
      session.serverpod.getPassword('brevoReceiveTemplateId') ?? '',
    );

    final owedByList = <Map<String, String>>[];
    var totalToReceive = 0.0;

    // Type A: Notify each member who owes money to the payer.
    for (final entry in shares.entries) {
      final memberId = entry.key;
      final shareAmount = entry.value;
      if (memberId == payer.userId || shareAmount <= 0.01) continue;

      final debtor = memberById[memberId];
      if (debtor == null || !debtor.email.contains('@')) continue;

      final formattedAmount = _formatRupees(shareAmount);
      owedByList.add({
        'name': debtor.displayName,
        'amount': formattedAmount,
      });
      totalToReceive += shareAmount;

      try {
        await SmtpMailer.sendTransactionalEmail(
          session,
          toEmail: debtor.email,
          toName: debtor.displayName,
          subject:
              '${group.name}: You owe ${payer.displayName} $formattedAmount for ${expense.title}',
          templateId: oweTemplateId,
          params: {
            'name': debtor.displayName,
            'groupName': group.name,
            'amount': formattedAmount,
            'paidTo': payer.displayName,
            'billTitle': expense.title,
            'billTotal': _formatRupees(expense.amount),
            'billLink': billLink,
          },
          htmlContent: _buildOweHtml(
            name: debtor.displayName,
            groupName: group.name,
            amount: formattedAmount,
            paidTo: payer.displayName,
            billTitle: expense.title,
            billTotal: _formatRupees(expense.amount),
            billLink: billLink,
          ),
        );
      } catch (e) {
        session.log(
          'Failed to send owe notification to ${debtor.email}: $e',
          level: LogLevel.warning,
        );
      }
    }

    // Type B: Notify the payer summarizing who owes them and total expected.
    if (owedByList.isNotEmpty && payer.email.contains('@')) {
      final formattedTotal = _formatRupees(totalToReceive);
      final owedByText =
          owedByList.map((e) => '${e['amount']} from ${e['name']}').join(', ');

      try {
        await SmtpMailer.sendTransactionalEmail(
          session,
          toEmail: payer.email,
          toName: payer.displayName,
          subject:
              '${group.name}: You are owed $formattedTotal for ${expense.title}',
          templateId: receiveTemplateId,
          params: {
            'name': payer.displayName,
            'groupName': group.name,
            'amount': formattedTotal,
            'owedBy': owedByText,
            'owedByList': owedByList,
            'billTitle': expense.title,
            'billTotal': _formatRupees(expense.amount),
            'billLink': billLink,
          },
          htmlContent: _buildReceiveHtml(
            name: payer.displayName,
            groupName: group.name,
            totalExpected: formattedTotal,
            owedByList: owedByList,
            billTitle: expense.title,
            billTotal: _formatRupees(expense.amount),
            billLink: billLink,
          ),
        );
      } catch (e) {
        session.log(
          'Failed to send receive notification to ${payer.email}: $e',
          level: LogLevel.warning,
        );
      }
    }

    // Mark notificationsSent = true to prevent duplicate emails on retries.
    await Expense.db.updateRow(
      session,
      expense.copyWith(notificationsSent: true),
    );
  }

  static String _formatRupees(double value) {
    final rounded = value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
    return '₹$rounded';
  }

  static String _buildOweHtml({
    required String name,
    required String groupName,
    required String amount,
    required String paidTo,
    required String billTitle,
    required String billTotal,
    required String billLink,
  }) {
    return '''
<div style="font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; max-width: 480px; margin: 0 auto; background: #FAF6EE; border-radius: 18px; overflow: hidden; border: 1px solid #EAE2D2;">
  <div style="background: #E8D7A7; padding: 24px 28px;">
    <h1 style="margin: 0; color: #0F1B33; font-size: 24px;">SplitSmart</h1>
    <p style="margin: 4px 0 0; color: #141B29; font-size: 13px;">$groupName</p>
  </div>
  <div style="padding: 28px;">
    <p style="margin: 0 0 12px; color: #141B29; font-size: 16px;">Hi <strong>$name</strong>,</p>
    <p style="margin: 0 0 18px; color: #6B655B; font-size: 14px; line-height: 1.55;">
      A bill split was confirmed in <strong>$groupName</strong> for <strong>$billTitle</strong> (total $billTotal).
    </p>
    <div style="background: #FFFFFF; border: 1px solid #EAE2D2; border-radius: 14px; padding: 18px; margin-bottom: 20px;">
      <p style="margin: 0; color: #6B655B; font-size: 12px;">Your share to pay <strong>$paidTo</strong></p>
      <p style="margin: 6px 0 0; color: #A82433; font-size: 28px; font-weight: 800;">$amount</p>
    </div>
    <a href="$billLink" style="display: inline-block; background: #0F1B33; color: #FFFFFF; text-decoration: none; font-weight: 700; font-size: 14px; padding: 12px 22px; border-radius: 12px;">
      View Group Details
    </a>
  </div>
</div>
''';
  }

  static String _buildReceiveHtml({
    required String name,
    required String groupName,
    required String totalExpected,
    required List<Map<String, String>> owedByList,
    required String billTitle,
    required String billTotal,
    required String billLink,
  }) {
    final rows = owedByList
        .map(
          (item) =>
              '<li style="margin: 6px 0; color: #141B29; font-size: 14px;"><strong>${item['amount']}</strong> from ${item['name']}</li>',
        )
        .join();

    return '''
<div style="font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; max-width: 480px; margin: 0 auto; background: #FAF6EE; border-radius: 18px; overflow: hidden; border: 1px solid #EAE2D2;">
  <div style="background: #E8D7A7; padding: 24px 28px;">
    <h1 style="margin: 0; color: #0F1B33; font-size: 24px;">SplitSmart</h1>
    <p style="margin: 4px 0 0; color: #141B29; font-size: 13px;">$groupName</p>
  </div>
  <div style="padding: 28px;">
    <p style="margin: 0 0 12px; color: #141B29; font-size: 16px;">Hi <strong>$name</strong>,</p>
    <p style="margin: 0 0 18px; color: #6B655B; font-size: 14px; line-height: 1.55;">
      Your bill for <strong>$billTitle</strong> (total $billTotal) was confirmed in <strong>$groupName</strong>.
    </p>
    <div style="background: #FFFFFF; border: 1px solid #EAE2D2; border-radius: 14px; padding: 18px; margin-bottom: 18px;">
      <p style="margin: 0; color: #6B655B; font-size: 12px;">Total you are owed</p>
      <p style="margin: 6px 0 12px; color: #0E7C52; font-size: 28px; font-weight: 800;">$totalExpected</p>
      <ul style="margin: 0; padding-left: 18px;">$rows</ul>
    </div>
    <a href="$billLink" style="display: inline-block; background: #0F1B33; color: #FFFFFF; text-decoration: none; font-weight: 700; font-size: 14px; padding: 12px 22px; border-radius: 12px;">
      View Group Details
    </a>
  </div>
</div>
''';
  }
}
