/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'dart:async' as _i2;
import 'package:splitsmart_client/src/protocol/auth_response.dart' as _i3;
import 'package:splitsmart_client/src/protocol/chat_message.dart' as _i4;
import 'package:splitsmart_client/src/protocol/expense.dart' as _i5;
import 'package:splitsmart_client/src/protocol/protocol.dart' as _i6;
import 'package:splitsmart_client/src/protocol/group.dart' as _i7;
import 'package:splitsmart_client/src/protocol/group_member.dart' as _i8;
import 'package:splitsmart_client/src/protocol/group_update_event.dart' as _i9;
import 'package:splitsmart_client/src/protocol/member_balance.dart' as _i10;
import 'package:splitsmart_client/src/protocol/simplified_debt.dart' as _i11;
import 'package:splitsmart_client/src/protocol/settlement.dart' as _i12;
import 'protocol.dart' as _i13;

/// Server-side AI proxy endpoint powered by Google Gemini.
///
/// Security guarantee (Section 5.4 & Section 10):
/// The Gemini API key lives ONLY in `splitsmart_server/config/passwords.yaml`
/// (and Serverpod Cloud secrets) and is NEVER bundled inside the Flutter app.
/// {@category Endpoint}
class EndpointAi extends _i1.EndpointRef {
  EndpointAi(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'ai';

  /// Sends a base64-encoded receipt image to Gemini Vision and returns
  /// structured JSON (merchant, category, items, tax, tip, total).
  _i2.Future<String> parseReceiptImage({
    required String imageBase64,
    required String mimeType,
  }) => caller.callServerEndpoint<String>(
    'ai',
    'parseReceiptImage',
    {
      'imageBase64': imageBase64,
      'mimeType': mimeType,
    },
  );

  /// Parses natural-language input such as
  /// "Dinner 1200, split with Sita and Arjun" into structured JSON.
  _i2.Future<String> parseNaturalLanguageExpense({
    required String text,
    required List<String> memberNames,
  }) => caller.callServerEndpoint<String>(
    'ai',
    'parseNaturalLanguageExpense',
    {
      'text': text,
      'memberNames': memberNames,
    },
  );

  /// Transcribes recorded voice audio using Deepgram Nova-2, then uses Gemini
  /// to turn the spoken command into an executable SplitSmart action JSON.
  _i2.Future<String> processVoiceCommand({
    required String audioBase64,
    required String mimeType,
    required String groupsContextJson,
  }) => caller.callServerEndpoint<String>(
    'ai',
    'processVoiceCommand',
    {
      'audioBase64': audioBase64,
      'mimeType': mimeType,
      'groupsContextJson': groupsContextJson,
    },
  );
}

/// Real email/password + SMTP OTP verification endpoint backed by PostgreSQL.
///
/// Passwords are stored with a per-user random salt + SHA-256 digest.
/// Returns a typed [AuthResponse] (never returns passwordHash/salt).
/// {@category Endpoint}
class EndpointAuth extends _i1.EndpointRef {
  EndpointAuth(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'auth';

  /// Generates a 6-digit OTP, stores it in `email_otps` (5-min expiry),
  /// and sends it via Gmail SMTP (configured in `config/passwords.yaml`).
  ///
  /// Returns `true` if sent via SMTP, or `false` if SMTP isn't configured yet
  /// (in which case the OTP is logged on the Serverpod console for dev testing).
  _i2.Future<bool> sendOtp({required String email}) =>
      caller.callServerEndpoint<bool>(
        'auth',
        'sendOtp',
        {'email': email},
      );

  /// Verifies the 6-digit OTP code from PostgreSQL and creates the user account.
  _i2.Future<_i3.AuthResponse> verifyOtpAndSignUp({
    required String name,
    required String email,
    required String password,
    required String otpCode,
  }) => caller.callServerEndpoint<_i3.AuthResponse>(
    'auth',
    'verifyOtpAndSignUp',
    {
      'name': name,
      'email': email,
      'password': password,
      'otpCode': otpCode,
    },
  );

  _i2.Future<_i3.AuthResponse> signUp({
    required String name,
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_i3.AuthResponse>(
    'auth',
    'signUp',
    {
      'name': name,
      'email': email,
      'password': password,
    },
  );

  _i2.Future<_i3.AuthResponse> signIn({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_i3.AuthResponse>(
    'auth',
    'signIn',
    {
      'email': email,
      'password': password,
    },
  );
}

/// Real-time group chat endpoint + presence tracking + offline Brevo emails.
/// {@category Endpoint}
class EndpointChat extends _i1.EndpointRef {
  EndpointChat(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'chat';

  /// Called periodically while the user has the app open in foreground.
  _i2.Future<void> pingPresence(int userId) => caller.callServerEndpoint<void>(
    'chat',
    'pingPresence',
    {'userId': userId},
  );

  /// Called when the app goes to background/paused so offline emails trigger.
  _i2.Future<void> markOffline(int userId) => caller.callServerEndpoint<void>(
    'chat',
    'markOffline',
    {'userId': userId},
  );

  /// Saves a chat message, broadcasts it live to the group stream, and emails
  /// any group member whose app is currently closed (`lastSeenAt` > 45s ago).
  _i2.Future<_i4.ChatMessage> sendMessage({
    required int groupId,
    required int senderUserId,
    required String senderName,
    required String text,
  }) => caller.callServerEndpoint<_i4.ChatMessage>(
    'chat',
    'sendMessage',
    {
      'groupId': groupId,
      'senderUserId': senderUserId,
      'senderName': senderName,
      'text': text,
    },
  );

  _i2.Future<List<_i4.ChatMessage>> listMessages({
    required int groupId,
    required int limit,
  }) => caller.callServerEndpoint<List<_i4.ChatMessage>>(
    'chat',
    'listMessages',
    {
      'groupId': groupId,
      'limit': limit,
    },
  );

  _i2.Stream<_i4.ChatMessage> watchMessages(int groupId) =>
      caller.callStreamingServerEndpoint<
        _i2.Stream<_i4.ChatMessage>,
        _i4.ChatMessage
      >(
        'chat',
        'watchMessages',
        {'groupId': groupId},
        {},
      );
}

/// Handles adding, confirming, searching, and deleting group expenses.
/// {@category Endpoint}
class EndpointExpense extends _i1.EndpointRef {
  EndpointExpense(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'expense';

  /// Adds an expense, validates split totals, broadcasts a live update,
  /// and triggers Brevo email notifications when `status == 'confirmed'`.
  _i2.Future<_i5.Expense> addExpense({
    required int groupId,
    required int paidByUserId,
    required String title,
    required double amount,
    required String category,
    required String splitType,
    required Map<int, double> shares,
    required String status,
    String? receiptUrl,
    String? notes,
  }) => caller.callServerEndpoint<_i5.Expense>(
    'expense',
    'addExpense',
    {
      'groupId': groupId,
      'paidByUserId': paidByUserId,
      'title': title,
      'amount': amount,
      'category': category,
      'splitType': splitType,
      'shares': _i6.Protocol().mapContainerToJson(shares),
      'status': status,
      'receiptUrl': receiptUrl,
      'notes': notes,
    },
  );

  /// Confirms a draft expense and triggers Brevo email notifications once.
  _i2.Future<_i5.Expense> confirmExpense({
    required int groupId,
    required int expenseId,
  }) => caller.callServerEndpoint<_i5.Expense>(
    'expense',
    'confirmExpense',
    {
      'groupId': groupId,
      'expenseId': expenseId,
    },
  );

  /// Lists expenses for a group, optionally filtered by search query or category.
  _i2.Future<List<_i5.Expense>> listExpenses({
    required int groupId,
    String? searchQuery,
    String? category,
  }) => caller.callServerEndpoint<List<_i5.Expense>>(
    'expense',
    'listExpenses',
    {
      'groupId': groupId,
      'searchQuery': searchQuery,
      'category': category,
    },
  );

  /// Deletes an expense and notifies group members to refresh live balances.
  _i2.Future<void> deleteExpense({
    required int groupId,
    required int expenseId,
  }) => caller.callServerEndpoint<void>(
    'expense',
    'deleteExpense',
    {
      'groupId': groupId,
      'expenseId': expenseId,
    },
  );
}

/// Manages groups and membership via invite codes.
/// {@category Endpoint}
class EndpointGroup extends _i1.EndpointRef {
  EndpointGroup(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'group';

  /// Creates a new group and adds the creator as its first member.
  _i2.Future<_i7.Group> createGroup({
    required String name,
    required int creatorUserId,
    required String creatorName,
    required String creatorEmail,
  }) => caller.callServerEndpoint<_i7.Group>(
    'group',
    'createGroup',
    {
      'name': name,
      'creatorUserId': creatorUserId,
      'creatorName': creatorName,
      'creatorEmail': creatorEmail,
    },
  );

  /// Joins an existing group using its invite code.
  _i2.Future<_i7.Group> joinGroupByCode({
    required String inviteCode,
    required int userId,
    required String displayName,
    required String email,
  }) => caller.callServerEndpoint<_i7.Group>(
    'group',
    'joinGroupByCode',
    {
      'inviteCode': inviteCode,
      'userId': userId,
      'displayName': displayName,
      'email': email,
    },
  );

  /// Lists all groups a user belongs to.
  _i2.Future<List<_i7.Group>> getUserGroups(int userId) =>
      caller.callServerEndpoint<List<_i7.Group>>(
        'group',
        'getUserGroups',
        {'userId': userId},
      );

  /// Returns all members of a group.
  _i2.Future<List<_i8.GroupMember>> getMembers(int groupId) =>
      caller.callServerEndpoint<List<_i8.GroupMember>>(
        'group',
        'getMembers',
        {'groupId': groupId},
      );
}

/// Streams real-time group updates (new expenses, deletions, settlements)
/// so every member's balance screen refreshes instantly without pull-to-refresh.
/// {@category Endpoint}
class EndpointGroupStream extends _i1.EndpointRef {
  EndpointGroupStream(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'groupStream';

  _i2.Stream<_i9.GroupUpdateEvent> watchGroup(int groupId) =>
      caller.callStreamingServerEndpoint<
        _i2.Stream<_i9.GroupUpdateEvent>,
        _i9.GroupUpdateEvent
      >(
        'groupStream',
        'watchGroup',
        {'groupId': groupId},
        {},
      );
}

/// Computes live member balances, simplified debts, and records settlements.
/// {@category Endpoint}
class EndpointSettlement extends _i1.EndpointRef {
  EndpointSettlement(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'settlement';

  /// Returns each member's total paid, total share, and net balance.
  _i2.Future<List<_i10.MemberBalance>> getBalances(int groupId) =>
      caller.callServerEndpoint<List<_i10.MemberBalance>>(
        'settlement',
        'getBalances',
        {'groupId': groupId},
      );

  /// Runs the greedy debt simplification algorithm on the server so all
  /// clients see identical minimum transfer instructions.
  _i2.Future<List<_i11.SimplifiedDebt>> getSimplifiedDebts(int groupId) =>
      caller.callServerEndpoint<List<_i11.SimplifiedDebt>>(
        'settlement',
        'getSimplifiedDebts',
        {'groupId': groupId},
      );

  /// Lists all recorded settlements for a group.
  _i2.Future<List<_i12.Settlement>> listSettlements(int groupId) =>
      caller.callServerEndpoint<List<_i12.Settlement>>(
        'settlement',
        'listSettlements',
        {'groupId': groupId},
      );

  /// Records a settlement payment (e.g. cash, UPI, bank transfer).
  _i2.Future<_i12.Settlement> recordSettlement({
    required int groupId,
    required int fromUserId,
    required int toUserId,
    required double amount,
    required String method,
  }) => caller.callServerEndpoint<_i12.Settlement>(
    'settlement',
    'recordSettlement',
    {
      'groupId': groupId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'amount': amount,
      'method': method,
    },
  );

  /// Sends a real transactional payment reminder email via Brevo to [fromUserId]
  /// reminding them of the pending balance owed to [toUserId].
  _i2.Future<bool> sendPaymentReminder({
    required int groupId,
    required int fromUserId,
    required int toUserId,
    required double amount,
  }) => caller.callServerEndpoint<bool>(
    'settlement',
    'sendPaymentReminder',
    {
      'groupId': groupId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'amount': amount,
    },
  );
}

class Client extends _i1.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    @Deprecated(
      'Use authKeyProvider instead. This will be removed in future releases.',
    )
    super.authenticationKeyManager,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _i1.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_i1.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
  }) : super(
         host,
         _i13.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
       ) {
    ai = EndpointAi(this);
    auth = EndpointAuth(this);
    chat = EndpointChat(this);
    expense = EndpointExpense(this);
    group = EndpointGroup(this);
    groupStream = EndpointGroupStream(this);
    settlement = EndpointSettlement(this);
  }

  late final EndpointAi ai;

  late final EndpointAuth auth;

  late final EndpointChat chat;

  late final EndpointExpense expense;

  late final EndpointGroup group;

  late final EndpointGroupStream groupStream;

  late final EndpointSettlement settlement;

  @override
  Map<String, _i1.EndpointRef> get endpointRefLookup => {
    'ai': ai,
    'auth': auth,
    'chat': chat,
    'expense': expense,
    'group': group,
    'groupStream': groupStream,
    'settlement': settlement,
  };

  @override
  Map<String, _i1.ModuleEndpointCaller> get moduleLookup => {};
}
