import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:splitsmart_client/splitsmart_client.dart';
import '../core/app_config.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../providers/app_providers.dart';
import '../services/serverpod_client.dart';

/// WhatsApp-style real-time Group Chat screen backed by PostgreSQL (`chat_messages`).
class GroupChatScreen extends ConsumerStatefulWidget {
  final int groupId;
  const GroupChatScreen({super.key, required this.groupId});

  @override
  ConsumerState<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends ConsumerState<GroupChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  Timer? _pollTimer;
  StreamSubscription<ChatMessage>? _streamSub;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _subscribeLive();
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _loadMessages(silent: true);
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _streamSub?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMessages({bool silent = false}) async {
    if (!AppConfig.useRemoteBackend) {
      if (!silent && mounted) setState(() => _loading = false);
      return;
    }
    try {
      final rows = await serverpodClient.chat.listMessages(
        groupId: widget.groupId,
        limit: 100,
      );
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(rows);
        _loading = false;
      });
      if (!silent) _scrollToBottom();
    } catch (e) {
      if (mounted && !silent) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not load messages: $e'),
            backgroundColor: AppTheme.oweRed,
          ),
        );
      }
    }
  }

  void _subscribeLive() {
    if (!AppConfig.useRemoteBackend) return;
    try {
      _streamSub = serverpodClient.chat
          .watchMessages(widget.groupId)
          .listen((msg) {
        if (!mounted) return;
        if (_messages.any((x) => x.id == msg.id && msg.id != null)) return;
        setState(() => _messages.add(msg));
        _scrollToBottom();
      }, onError: (_) {});
    } catch (_) {}
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    _msgCtrl.clear();
    setState(() => _sending = true);

    if (!AppConfig.useRemoteBackend) {
      setState(() {
        _messages.add(ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch,
          groupId: widget.groupId,
          senderUserId: user.id,
          senderName: user.name,
          text: text,
          createdAt: DateTime.now(),
        ));
        _sending = false;
      });
      _scrollToBottom();
      return;
    }

    try {
      final msg = await serverpodClient.chat.sendMessage(
        groupId: widget.groupId,
        senderUserId: user.id,
        senderName: user.name,
        text: text,
      );
      if (!mounted) return;
      if (!_messages.any((x) => x.id == msg.id)) {
        setState(() => _messages.add(msg));
      }
      setState(() => _sending = false);
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not send message: $e'),
          backgroundColor: AppTheme.oweRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final group = ref.watch(groupByIdProvider(widget.groupId));
    if (group == null) {
      return const Scaffold(body: Center(child: Text('Group not found')));
    }
    final user = ref.watch(currentUserProvider) ?? group.members.first;
    final expenses = ref.watch(groupExpensesProvider(group.id));
    final debts = ref.watch(groupSimplifiedDebtsProvider(group.id));
    final latestExpense = expenses.isNotEmpty ? expenses.first : null;
    final memberNames = group.members.map((m) => m.name).join(', ');
    final timeFmt = DateFormat('h:mm a');

    return Scaffold(
      backgroundColor: AppTheme.bgOf(context),
      body: Column(
        children: [
          CurvedGoldHeader(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                const HeaderBackButton(),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name.toUpperCase(),
                        style: AppTheme.displayTitle(size: 24),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        memberNames,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.ink,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (latestExpense != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: AppTheme.ink,
              child: Text(
                debts.isEmpty
                    ? 'All settled up ✓ (last bill: ${latestExpense.title}, ${Formatters.money(latestExpense.amount)})'
                    : 'New expense: ${latestExpense.title}, ${Formatters.money(latestExpense.amount)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: AppLottieLoader(size: 86))
                : _messages.isEmpty
                    ? Center(
                        child: Text(
                          'Say hi to ${group.name}!',
                          style: TextStyle(
                            color: AppTheme.mutedOf(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                        itemCount: _messages.length,
                        itemBuilder: (_, i) {
                          final msg = _messages[i];
                          final isMe = msg.senderUserId == user.id;
                          return Align(
                            alignment: isMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.74,
                              ),
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: isMe
                                    ? AppTheme.gold
                                    : AppTheme.cardOf(context),
                                border: Border.all(
                                  color: AppTheme.borderOf(context),
                                  width: 1.8,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.borderOf(context),
                                    offset: const Offset(2, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!isMe) ...[
                                    Text(
                                      msg.senderName,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.textOf(context),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                  ],
                                  Text(
                                    msg.text,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: isMe
                                          ? AppTheme.ink
                                          : AppTheme.textOf(context),
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        timeFmt.format(msg.createdAt.toLocal()),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isMe
                                              ? AppTheme.ink
                                                  .withValues(alpha: 0.7)
                                              : AppTheme.mutedOf(context),
                                        ),
                                      ),
                                      if (isMe) ...[
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.done_all_rounded,
                                          size: 13,
                                          color: AppTheme.ink,
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Type a message',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppTheme.coral,
                        border: Border.all(
                          color: AppTheme.borderOf(context),
                          width: 1.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.borderOf(context),
                            offset: const Offset(2, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppTheme.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
