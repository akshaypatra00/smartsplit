import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

/// Streams real-time group updates (new expenses, deletions, settlements)
/// so every member's balance screen refreshes instantly without pull-to-refresh.
class GroupStreamEndpoint extends Endpoint {
  Stream<GroupUpdateEvent> watchGroup(
    Session session,
    int groupId,
  ) async* {
    final stream = session.messages.createStream<GroupUpdateEvent>(
      'group_$groupId',
    );
    await for (final event in stream) {
      yield event;
    }
  }
}
