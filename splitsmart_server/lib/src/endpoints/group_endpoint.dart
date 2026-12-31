import 'package:serverpod/serverpod.dart';
import '../business/helpers.dart';
import '../generated/protocol.dart';

/// Manages groups and membership via invite codes.
class GroupEndpoint extends Endpoint {
  /// Creates a new group and adds the creator as its first member.
  Future<Group> createGroup(
    Session session, {
    required String name,
    required int creatorUserId,
    required String creatorName,
    required String creatorEmail,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Group name cannot be empty.');
    }

    final group = Group(
      name: trimmed,
      inviteCode: generateInviteCode(trimmed),
      createdBy: creatorUserId,
      createdAt: DateTime.now().toUtc(),
    );

    final inserted = await Group.db.insertRow(session, group);

    await GroupMember.db.insertRow(
      session,
      GroupMember(
        groupId: inserted.id!,
        userId: creatorUserId,
        displayName: creatorName,
        email: creatorEmail,
        joinedAt: DateTime.now().toUtc(),
      ),
    );

    return inserted;
  }

  /// Joins an existing group using its invite code.
  Future<Group> joinGroupByCode(
    Session session, {
    required String inviteCode,
    required int userId,
    required String displayName,
    required String email,
  }) async {
    final code = inviteCode.trim().toUpperCase();
    final group = await Group.db.findFirstRow(
      session,
      where: (g) => g.inviteCode.equals(code),
    );
    if (group == null) {
      throw Exception('No group found for invite code "$code".');
    }

    final existing = await GroupMember.db.findFirstRow(
      session,
      where: (m) => m.groupId.equals(group.id!) & m.userId.equals(userId),
    );
    if (existing == null) {
      await GroupMember.db.insertRow(
        session,
        GroupMember(
          groupId: group.id!,
          userId: userId,
          displayName: displayName,
          email: email,
          joinedAt: DateTime.now().toUtc(),
        ),
      );

      await session.messages.postMessage(
        'group_${group.id}',
        GroupUpdateEvent(
          groupId: group.id!,
          eventType: 'member_joined',
          message: '$displayName joined ${group.name}.',
          timestamp: DateTime.now().toUtc(),
        ),
      );
    }

    return group;
  }

  /// Lists all groups a user belongs to.
  Future<List<Group>> getUserGroups(Session session, int userId) async {
    final memberships = await GroupMember.db.find(
      session,
      where: (m) => m.userId.equals(userId),
    );
    if (memberships.isEmpty) return [];

    final groupIds = memberships.map((m) => m.groupId).toSet();
    return Group.db.find(
      session,
      where: (g) => g.id.inSet(groupIds),
      orderBy: (g) => g.createdAt,
      orderDescending: true,
    );
  }

  /// Returns all members of a group.
  Future<List<GroupMember>> getMembers(Session session, int groupId) async {
    return GroupMember.db.find(
      session,
      where: (m) => m.groupId.equals(groupId),
      orderBy: (m) => m.joinedAt,
    );
  }
}
