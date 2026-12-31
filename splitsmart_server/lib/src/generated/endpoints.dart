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
import 'package:serverpod/serverpod.dart' as _i1;
import '../endpoints/ai_endpoint.dart' as _i2;
import '../endpoints/auth_endpoint.dart' as _i3;
import '../endpoints/chat_endpoint.dart' as _i4;
import '../endpoints/expense_endpoint.dart' as _i5;
import '../endpoints/group_endpoint.dart' as _i6;
import '../endpoints/group_stream_endpoint.dart' as _i7;
import '../endpoints/settlement_endpoint.dart' as _i8;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'ai': _i2.AiEndpoint()
        ..initialize(
          server,
          'ai',
          null,
        ),
      'auth': _i3.AuthEndpoint()
        ..initialize(
          server,
          'auth',
          null,
        ),
      'chat': _i4.ChatEndpoint()
        ..initialize(
          server,
          'chat',
          null,
        ),
      'expense': _i5.ExpenseEndpoint()
        ..initialize(
          server,
          'expense',
          null,
        ),
      'group': _i6.GroupEndpoint()
        ..initialize(
          server,
          'group',
          null,
        ),
      'groupStream': _i7.GroupStreamEndpoint()
        ..initialize(
          server,
          'groupStream',
          null,
        ),
      'settlement': _i8.SettlementEndpoint()
        ..initialize(
          server,
          'settlement',
          null,
        ),
    };
    connectors['ai'] = _i1.EndpointConnector(
      name: 'ai',
      endpoint: endpoints['ai']!,
      methodConnectors: {
        'parseReceiptImage': _i1.MethodConnector(
          name: 'parseReceiptImage',
          params: {
            'imageBase64': _i1.ParameterDescription(
              name: 'imageBase64',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'mimeType': _i1.ParameterDescription(
              name: 'mimeType',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ai'] as _i2.AiEndpoint).parseReceiptImage(
                session,
                imageBase64: params['imageBase64'],
                mimeType: params['mimeType'],
              ),
        ),
        'parseNaturalLanguageExpense': _i1.MethodConnector(
          name: 'parseNaturalLanguageExpense',
          params: {
            'text': _i1.ParameterDescription(
              name: 'text',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'memberNames': _i1.ParameterDescription(
              name: 'memberNames',
              type: _i1.getType<List<String>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ai'] as _i2.AiEndpoint)
                  .parseNaturalLanguageExpense(
                    session,
                    text: params['text'],
                    memberNames: params['memberNames'],
                  ),
        ),
        'processVoiceCommand': _i1.MethodConnector(
          name: 'processVoiceCommand',
          params: {
            'audioBase64': _i1.ParameterDescription(
              name: 'audioBase64',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'mimeType': _i1.ParameterDescription(
              name: 'mimeType',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'groupsContextJson': _i1.ParameterDescription(
              name: 'groupsContextJson',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ai'] as _i2.AiEndpoint).processVoiceCommand(
                    session,
                    audioBase64: params['audioBase64'],
                    mimeType: params['mimeType'],
                    groupsContextJson: params['groupsContextJson'],
                  ),
        ),
      },
    );
    connectors['auth'] = _i1.EndpointConnector(
      name: 'auth',
      endpoint: endpoints['auth']!,
      methodConnectors: {
        'sendOtp': _i1.MethodConnector(
          name: 'sendOtp',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _i3.AuthEndpoint).sendOtp(
                session,
                email: params['email'],
              ),
        ),
        'verifyOtpAndSignUp': _i1.MethodConnector(
          name: 'verifyOtpAndSignUp',
          params: {
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'otpCode': _i1.ParameterDescription(
              name: 'otpCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _i3.AuthEndpoint).verifyOtpAndSignUp(
                    session,
                    name: params['name'],
                    email: params['email'],
                    password: params['password'],
                    otpCode: params['otpCode'],
                  ),
        ),
        'signUp': _i1.MethodConnector(
          name: 'signUp',
          params: {
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _i3.AuthEndpoint).signUp(
                session,
                name: params['name'],
                email: params['email'],
                password: params['password'],
              ),
        ),
        'signIn': _i1.MethodConnector(
          name: 'signIn',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _i3.AuthEndpoint).signIn(
                session,
                email: params['email'],
                password: params['password'],
              ),
        ),
      },
    );
    connectors['chat'] = _i1.EndpointConnector(
      name: 'chat',
      endpoint: endpoints['chat']!,
      methodConnectors: {
        'pingPresence': _i1.MethodConnector(
          name: 'pingPresence',
          params: {
            'userId': _i1.ParameterDescription(
              name: 'userId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _i4.ChatEndpoint).pingPresence(
                session,
                params['userId'],
              ),
        ),
        'markOffline': _i1.MethodConnector(
          name: 'markOffline',
          params: {
            'userId': _i1.ParameterDescription(
              name: 'userId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _i4.ChatEndpoint).markOffline(
                session,
                params['userId'],
              ),
        ),
        'sendMessage': _i1.MethodConnector(
          name: 'sendMessage',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'senderUserId': _i1.ParameterDescription(
              name: 'senderUserId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'senderName': _i1.ParameterDescription(
              name: 'senderName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'text': _i1.ParameterDescription(
              name: 'text',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _i4.ChatEndpoint).sendMessage(
                session,
                groupId: params['groupId'],
                senderUserId: params['senderUserId'],
                senderName: params['senderName'],
                text: params['text'],
              ),
        ),
        'listMessages': _i1.MethodConnector(
          name: 'listMessages',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'limit': _i1.ParameterDescription(
              name: 'limit',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _i4.ChatEndpoint).listMessages(
                session,
                groupId: params['groupId'],
                limit: params['limit'],
              ),
        ),
        'watchMessages': _i1.MethodStreamConnector(
          name: 'watchMessages',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _i1.MethodStreamReturnType.streamType,
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['chat'] as _i4.ChatEndpoint).watchMessages(
                session,
                params['groupId'],
              ),
        ),
      },
    );
    connectors['expense'] = _i1.EndpointConnector(
      name: 'expense',
      endpoint: endpoints['expense']!,
      methodConnectors: {
        'addExpense': _i1.MethodConnector(
          name: 'addExpense',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'paidByUserId': _i1.ParameterDescription(
              name: 'paidByUserId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'title': _i1.ParameterDescription(
              name: 'title',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'amount': _i1.ParameterDescription(
              name: 'amount',
              type: _i1.getType<double>(),
              nullable: false,
            ),
            'category': _i1.ParameterDescription(
              name: 'category',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'splitType': _i1.ParameterDescription(
              name: 'splitType',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'shares': _i1.ParameterDescription(
              name: 'shares',
              type: _i1.getType<Map<int, double>>(),
              nullable: false,
            ),
            'status': _i1.ParameterDescription(
              name: 'status',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'receiptUrl': _i1.ParameterDescription(
              name: 'receiptUrl',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'notes': _i1.ParameterDescription(
              name: 'notes',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['expense'] as _i5.ExpenseEndpoint).addExpense(
                    session,
                    groupId: params['groupId'],
                    paidByUserId: params['paidByUserId'],
                    title: params['title'],
                    amount: params['amount'],
                    category: params['category'],
                    splitType: params['splitType'],
                    shares: params['shares'],
                    status: params['status'],
                    receiptUrl: params['receiptUrl'],
                    notes: params['notes'],
                  ),
        ),
        'confirmExpense': _i1.MethodConnector(
          name: 'confirmExpense',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'expenseId': _i1.ParameterDescription(
              name: 'expenseId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['expense'] as _i5.ExpenseEndpoint).confirmExpense(
                    session,
                    groupId: params['groupId'],
                    expenseId: params['expenseId'],
                  ),
        ),
        'listExpenses': _i1.MethodConnector(
          name: 'listExpenses',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'searchQuery': _i1.ParameterDescription(
              name: 'searchQuery',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'category': _i1.ParameterDescription(
              name: 'category',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['expense'] as _i5.ExpenseEndpoint).listExpenses(
                    session,
                    groupId: params['groupId'],
                    searchQuery: params['searchQuery'],
                    category: params['category'],
                  ),
        ),
        'deleteExpense': _i1.MethodConnector(
          name: 'deleteExpense',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'expenseId': _i1.ParameterDescription(
              name: 'expenseId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['expense'] as _i5.ExpenseEndpoint).deleteExpense(
                    session,
                    groupId: params['groupId'],
                    expenseId: params['expenseId'],
                  ),
        ),
      },
    );
    connectors['group'] = _i1.EndpointConnector(
      name: 'group',
      endpoint: endpoints['group']!,
      methodConnectors: {
        'createGroup': _i1.MethodConnector(
          name: 'createGroup',
          params: {
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'creatorUserId': _i1.ParameterDescription(
              name: 'creatorUserId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'creatorName': _i1.ParameterDescription(
              name: 'creatorName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'creatorEmail': _i1.ParameterDescription(
              name: 'creatorEmail',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['group'] as _i6.GroupEndpoint).createGroup(
                session,
                name: params['name'],
                creatorUserId: params['creatorUserId'],
                creatorName: params['creatorName'],
                creatorEmail: params['creatorEmail'],
              ),
        ),
        'joinGroupByCode': _i1.MethodConnector(
          name: 'joinGroupByCode',
          params: {
            'inviteCode': _i1.ParameterDescription(
              name: 'inviteCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'userId': _i1.ParameterDescription(
              name: 'userId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'displayName': _i1.ParameterDescription(
              name: 'displayName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['group'] as _i6.GroupEndpoint).joinGroupByCode(
                    session,
                    inviteCode: params['inviteCode'],
                    userId: params['userId'],
                    displayName: params['displayName'],
                    email: params['email'],
                  ),
        ),
        'getUserGroups': _i1.MethodConnector(
          name: 'getUserGroups',
          params: {
            'userId': _i1.ParameterDescription(
              name: 'userId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['group'] as _i6.GroupEndpoint).getUserGroups(
                    session,
                    params['userId'],
                  ),
        ),
        'getMembers': _i1.MethodConnector(
          name: 'getMembers',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['group'] as _i6.GroupEndpoint).getMembers(
                session,
                params['groupId'],
              ),
        ),
      },
    );
    connectors['groupStream'] = _i1.EndpointConnector(
      name: 'groupStream',
      endpoint: endpoints['groupStream']!,
      methodConnectors: {
        'watchGroup': _i1.MethodStreamConnector(
          name: 'watchGroup',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _i1.MethodStreamReturnType.streamType,
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['groupStream'] as _i7.GroupStreamEndpoint)
                  .watchGroup(
                    session,
                    params['groupId'],
                  ),
        ),
      },
    );
    connectors['settlement'] = _i1.EndpointConnector(
      name: 'settlement',
      endpoint: endpoints['settlement']!,
      methodConnectors: {
        'getBalances': _i1.MethodConnector(
          name: 'getBalances',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['settlement'] as _i8.SettlementEndpoint)
                  .getBalances(
                    session,
                    params['groupId'],
                  ),
        ),
        'getSimplifiedDebts': _i1.MethodConnector(
          name: 'getSimplifiedDebts',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['settlement'] as _i8.SettlementEndpoint)
                  .getSimplifiedDebts(
                    session,
                    params['groupId'],
                  ),
        ),
        'listSettlements': _i1.MethodConnector(
          name: 'listSettlements',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['settlement'] as _i8.SettlementEndpoint)
                  .listSettlements(
                    session,
                    params['groupId'],
                  ),
        ),
        'recordSettlement': _i1.MethodConnector(
          name: 'recordSettlement',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'fromUserId': _i1.ParameterDescription(
              name: 'fromUserId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'toUserId': _i1.ParameterDescription(
              name: 'toUserId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'amount': _i1.ParameterDescription(
              name: 'amount',
              type: _i1.getType<double>(),
              nullable: false,
            ),
            'method': _i1.ParameterDescription(
              name: 'method',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['settlement'] as _i8.SettlementEndpoint)
                  .recordSettlement(
                    session,
                    groupId: params['groupId'],
                    fromUserId: params['fromUserId'],
                    toUserId: params['toUserId'],
                    amount: params['amount'],
                    method: params['method'],
                  ),
        ),
        'sendPaymentReminder': _i1.MethodConnector(
          name: 'sendPaymentReminder',
          params: {
            'groupId': _i1.ParameterDescription(
              name: 'groupId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'fromUserId': _i1.ParameterDescription(
              name: 'fromUserId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'toUserId': _i1.ParameterDescription(
              name: 'toUserId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'amount': _i1.ParameterDescription(
              name: 'amount',
              type: _i1.getType<double>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['settlement'] as _i8.SettlementEndpoint)
                  .sendPaymentReminder(
                    session,
                    groupId: params['groupId'],
                    fromUserId: params['fromUserId'],
                    toUserId: params['toUserId'],
                    amount: params['amount'],
                  ),
        ),
      },
    );
  }
}
