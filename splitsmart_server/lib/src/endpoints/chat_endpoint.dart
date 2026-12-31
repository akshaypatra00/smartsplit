import 'package:serverpod/serverpod.dart';
import '../business/smtp_mailer.dart';
import '../generated/protocol.dart';

/// Real-time group chat endpoint + presence tracking + offline Brevo emails.
class ChatEndpoint extends Endpoint {
  /// Called periodically while the user has the app open in foreground.
  Future<void> pingPresence(Session session, int userId) async {
    final user = await AppUserRecord.db.findById(session, userId);
    if (user == null) return;
    await AppUserRecord.db.updateRow(
      session,
      user.copyWith(lastSeenAt: DateTime.now().toUtc()),
    );
  }

  /// Called when the app goes to background/paused so offline emails trigger.
  Future<void> markOffline(Session session, int userId) async {
    final user = await AppUserRecord.db.findById(session, userId);
    if (user == null) return;
    await AppUserRecord.db.updateRow(
      session,
      user.copyWith(
        lastSeenAt: DateTime.now().toUtc().subtract(const Duration(minutes: 5)),
      ),
    );
  }

  /// Saves a chat message, broadcasts it live to the group stream, and emails
  /// any group member whose app is currently closed (`lastSeenAt` > 45s ago).
  Future<ChatMessage> sendMessage(
    Session session, {
    required int groupId,
    required int senderUserId,
    required String senderName,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Message cannot be empty.');
    }

    final message = await ChatMessage.db.insertRow(
      session,
      ChatMessage(
        groupId: groupId,
        senderUserId: senderUserId,
        senderName: senderName,
        text: trimmed,
        createdAt: DateTime.now().toUtc(),
      ),
    );

    // Broadcast live to everyone currently viewing this group chat
    await session.messages.postMessage('chat_$groupId', message);

    // Notify offline group members via Brevo email
    await _notifyOfflineMembers(session, message);

    return message;
  }

  Future<List<ChatMessage>> listMessages(
    Session session, {
    required int groupId,
    int limit = 100,
  }) async {
    final rows = await ChatMessage.db.find(
      session,
      where: (m) => m.groupId.equals(groupId),
      orderBy: (m) => m.createdAt,
      orderDescending: true,
      limit: limit,
    );
    return rows.reversed.toList();
  }

  Stream<ChatMessage> watchMessages(Session session, int groupId) async* {
    final stream = session.messages.createStream<ChatMessage>('chat_$groupId');
    await for (final msg in stream) {
      yield msg;
    }
  }

  Future<void> _notifyOfflineMembers(
    Session session,
    ChatMessage message,
  ) async {
    final group = await Group.db.findById(session, message.groupId);
    if (group == null) return;

    final members = await GroupMember.db.find(
      session,
      where: (m) => m.groupId.equals(message.groupId),
    );

    final activeCutoff =
        DateTime.now().toUtc().subtract(const Duration(seconds: 45));
    final chatLink = 'https://splitsmart.serverpod.space/group/${group.id}';

    for (final member in members) {
      if (member.userId == message.senderUserId) continue;
      if (!member.email.contains('@')) continue;

      final userRecord = await AppUserRecord.db.findById(session, member.userId);
      final isOnline = userRecord?.lastSeenAt != null &&
          userRecord!.lastSeenAt!.isAfter(activeCutoff);
      if (isOnline) continue;

      try {
        await SmtpMailer.sendTransactionalEmail(
          session,
          toEmail: member.email,
          toName: member.displayName,
          subject: '${message.senderName} in ${group.name}: "${message.text}"',
          htmlContent: '''
<div style="font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; max-width: 480px; margin: 0 auto; background: #FAF6EE; border-radius: 16px; overflow: hidden; border: 2px solid #0B302E;">
  <div style="background: #E6C896; padding: 20px 24px; border-bottom: 2px solid #0B302E;">
    <h1 style="margin: 0; color: #0B302E; font-size: 22px;">SPLITSMART</h1>
    <p style="margin: 4px 0 0; color: #0B302E; font-size: 13px;">New message in ${group.name}</p>
  </div>
  <div style="padding: 24px;">
    <p style="margin: 0 0 10px; color: #0B302E; font-size: 15px;">Hi <strong>${member.displayName}</strong>,</p>
    <div style="background: #FFFFFF; border: 2px solid #0B302E; padding: 14px 16px; margin: 14px 0 20px;">
      <p style="margin: 0 0 4px; color: #5A6562; font-size: 12px; font-weight: 700;">${message.senderName}</p>
      <p style="margin: 0; color: #0B302E; font-size: 15px;">${message.text}</p>
    </div>
    <a href="$chatLink" style="display: inline-block; background: #F85A4B; color: #0B302E; border: 2px solid #0B302E; text-decoration: none; font-weight: 900; font-size: 13px; padding: 11px 20px;">
      OPEN GROUP CHAT
    </a>
  </div>
</div>
''',
        );
      } catch (e) {
        session.log(
          'Failed to email offline chat notification to ${member.email}: $e',
          level: LogLevel.warning,
        );
      }
    }
  }
}
