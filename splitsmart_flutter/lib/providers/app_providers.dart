import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_config.dart';
import '../models/models.dart';
import '../services/serverpod_client.dart';
import '../services/split_engine.dart';

/// Currently signed-in user (null when logged out).
final currentUserProvider = StateProvider<AppUser?>((ref) => null);

/// Persisted Dark / Light mode toggle state.
final isDarkModeProvider = StateProvider<bool>((ref) => false);

class AppDataState {
  final List<GroupModel> groups;
  final List<ExpenseModel> expenses;
  final List<SettlementModel> settlements;
  final bool isLoading;
  final String? lastLiveEvent;
  final int _nextGroupId;
  final int _nextExpenseId;
  final int _nextSettlementId;

  const AppDataState({
    required this.groups,
    required this.expenses,
    required this.settlements,
    this.isLoading = false,
    this.lastLiveEvent,
    required int nextGroupId,
    required int nextExpenseId,
    required int nextSettlementId,
  })  : _nextGroupId = nextGroupId,
        _nextExpenseId = nextExpenseId,
        _nextSettlementId = nextSettlementId;

  AppDataState copyWith({
    List<GroupModel>? groups,
    List<ExpenseModel>? expenses,
    List<SettlementModel>? settlements,
    bool? isLoading,
    String? lastLiveEvent,
    int? nextGroupId,
    int? nextExpenseId,
    int? nextSettlementId,
  }) {
    return AppDataState(
      groups: groups ?? this.groups,
      expenses: expenses ?? this.expenses,
      settlements: settlements ?? this.settlements,
      isLoading: isLoading ?? this.isLoading,
      lastLiveEvent: lastLiveEvent,
      nextGroupId: nextGroupId ?? _nextGroupId,
      nextExpenseId: nextExpenseId ?? _nextExpenseId,
      nextSettlementId: nextSettlementId ?? _nextSettlementId,
    );
  }
}

class AppDataNotifier extends StateNotifier<AppDataState> {
  AppDataNotifier()
      : super(
          AppConfig.useRemoteBackend
              ? const AppDataState(
                  groups: [],
                  expenses: [],
                  settlements: [],
                  nextGroupId: 1,
                  nextExpenseId: 1,
                  nextSettlementId: 1,
                )
              : _seedInitialData(),
        );

  /// Loads the preloaded Goa Trip demo dataset (for offline preview).
  void loadDemoData() {
    state = _seedInitialData();
  }

  /// Loads all groups, members, and expenses from PostgreSQL via Serverpod.
  Future<void> loadFromServer(int userId) async {
    if (!AppConfig.useRemoteBackend) return;
    state = state.copyWith(isLoading: true);
    try {
      final remoteGroups = await serverpodClient.group.getUserGroups(userId);
      final groups = <GroupModel>[];
      final expenses = <ExpenseModel>[];
      final settlements = <SettlementModel>[];

      for (final rg in remoteGroups) {
        final gid = rg.id!;
        final remoteMembers = await serverpodClient.group.getMembers(gid);
        groups.add(
          GroupModel(
            id: gid,
            name: rg.name,
            inviteCode: rg.inviteCode,
            createdBy: rg.createdBy,
            createdAt: rg.createdAt,
            members: remoteMembers
                .map(
                  (m) => AppUser(
                    id: m.userId,
                    name: m.displayName,
                    email: m.email,
                  ),
                )
                .toList(),
          ),
        );

        final remoteExpenses =
            await serverpodClient.expense.listExpenses(groupId: gid);
        for (final re in remoteExpenses) {
          final rawMap = jsonDecode(re.splitJson) as Map<String, dynamic>;
          final shares = rawMap.map(
            (k, v) => MapEntry(int.parse(k), (v as num).toDouble()),
          );
          expenses.add(
            ExpenseModel(
              id: re.id!,
              groupId: re.groupId,
              paidByUserId: re.paidByUserId,
              title: re.title,
              amount: re.amount,
              category: ExpenseCategory.fromName(re.category),
              splitType: SplitType.values.firstWhere(
                (t) => t.name == re.splitType,
                orElse: () => SplitType.equal,
              ),
              shares: shares,
              receiptUrl: re.receiptUrl,
              notes: re.notes,
              createdAt: re.createdAt,
            ),
          );
        }

        final remoteSettlements =
            await serverpodClient.settlement.listSettlements(gid);
        for (final rs in remoteSettlements) {
          settlements.add(
            SettlementModel(
              id: rs.id!,
              groupId: rs.groupId,
              fromUserId: rs.fromUserId,
              toUserId: rs.toUserId,
              amount: rs.amount,
              method: rs.method,
              createdAt: rs.createdAt,
            ),
          );
        }
      }

      state = state.copyWith(
        groups: groups,
        expenses: expenses,
        settlements: settlements,
        isLoading: false,
        lastLiveEvent: 'Synced with Serverpod',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        lastLiveEvent: 'Sync error: $e',
      );
    }
  }

  /// Preloads the worked example from Section 5.2 (used when demo mode is on).
  static AppDataState _seedInitialData() {
    const ravi = AppUser(id: 4, name: 'Ravi', email: 'ravi@email.com');
    const sita = AppUser(id: 2, name: 'Sita', email: 'sita@example.com');
    const arjun = AppUser(id: 3, name: 'Arjun', email: 'arjun@example.com');
    const meera = AppUser(id: 1, name: 'Meera', email: 'meera@example.com');

    final now = DateTime.now();
    final goaTrip = GroupModel(
      id: 1,
      name: 'Goa Trip',
      inviteCode: 'GOA-4821',
      createdBy: 4,
      createdAt: now.subtract(const Duration(days: 3)),
      members: const [ravi, sita, arjun, meera],
    );

    final memberIds = [4, 2, 3, 1];

    return AppDataState(
      groups: [goaTrip],
      expenses: [
        ExpenseModel(
          id: 1,
          groupId: 1,
          paidByUserId: 4,
          title: 'Hotel',
          amount: 4000,
          category: ExpenseCategory.stay,
          splitType: SplitType.equal,
          shares: SplitEngine.computeEqualShares(4000, memberIds),
          createdAt: now.subtract(const Duration(days: 2)),
        ),
        ExpenseModel(
          id: 2,
          groupId: 1,
          paidByUserId: 2,
          title: 'Dinner, Beach Shack',
          amount: 1292,
          category: ExpenseCategory.food,
          splitType: SplitType.equal,
          shares: SplitEngine.computeEqualShares(1292, memberIds),
          createdAt: now.subtract(const Duration(days: 1)),
        ),
        ExpenseModel(
          id: 3,
          groupId: 1,
          paidByUserId: 3,
          title: 'Petrol',
          amount: 800,
          category: ExpenseCategory.travel,
          splitType: SplitType.equal,
          shares: SplitEngine.computeEqualShares(800, memberIds),
          createdAt: now.subtract(const Duration(hours: 8)),
        ),
      ],
      settlements: const [],
      nextGroupId: 2,
      nextExpenseId: 4,
      nextSettlementId: 1,
    );
  }

  Future<GroupModel> createGroupAsync({
    required String name,
    required AppUser creator,
    List<AppUser> extraMembers = const [],
  }) async {
    if (AppConfig.useRemoteBackend) {
      final remote = await serverpodClient.group.createGroup(
        name: name,
        creatorUserId: creator.id,
        creatorName: creator.name,
        creatorEmail: creator.email,
      );
      final group = GroupModel(
        id: remote.id!,
        name: remote.name,
        inviteCode: remote.inviteCode,
        createdBy: remote.createdBy,
        createdAt: remote.createdAt,
        members: [creator, ...extraMembers],
      );
      state = state.copyWith(
        groups: [group, ...state.groups],
        lastLiveEvent: 'Created "${group.name}" in PostgreSQL',
      );
      return group;
    }
    return createGroup(
      name: name,
      creator: creator,
      extraMembers: extraMembers,
    );
  }

  GroupModel createGroup({
    required String name,
    required AppUser creator,
    List<AppUser> extraMembers = const [],
  }) {
    final group = GroupModel(
      id: state._nextGroupId,
      name: name.trim(),
      inviteCode: SplitEngine.generateInviteCode(name),
      createdBy: creator.id,
      createdAt: DateTime.now(),
      members: [creator, ...extraMembers],
    );
    state = state.copyWith(
      groups: [group, ...state.groups],
      nextGroupId: state._nextGroupId + 1,
      lastLiveEvent: 'Created group "${group.name}" (${group.inviteCode})',
    );
    return group;
  }

  Future<GroupModel?> joinGroupByCodeAsync(
    String inviteCode,
    AppUser user,
  ) async {
    if (AppConfig.useRemoteBackend) {
      await serverpodClient.group.joinGroupByCode(
        inviteCode: inviteCode.trim().toUpperCase(),
        userId: user.id,
        displayName: user.name,
        email: user.email,
      );
      await loadFromServer(user.id);
      return state.groups
          .where((g) => g.inviteCode.toUpperCase() == inviteCode.trim().toUpperCase())
          .firstOrNull;
    }
    return joinGroupByCode(inviteCode, user);
  }

  GroupModel? joinGroupByCode(String inviteCode, AppUser user) {
    final code = inviteCode.trim().toUpperCase();
    final idx = state.groups.indexWhere((g) => g.inviteCode.toUpperCase() == code);
    if (idx == -1) return null;

    final group = state.groups[idx];
    if (group.members.any((m) => m.id == user.id)) return group;

    final updated = group.copyWith(members: [...group.members, user]);
    final newGroups = [...state.groups]..[idx] = updated;
    state = state.copyWith(
      groups: newGroups,
      lastLiveEvent: '${user.name} joined "${updated.name}"',
    );
    return updated;
  }

  Future<void> addExpense({
    required int groupId,
    required int paidByUserId,
    required String title,
    required double amount,
    required ExpenseCategory category,
    required SplitType splitType,
    required Map<int, double> shares,
    String? notes,
  }) async {
    if (AppConfig.useRemoteBackend) {
      final remote = await serverpodClient.expense.addExpense(
        groupId: groupId,
        paidByUserId: paidByUserId,
        title: title,
        amount: amount,
        category: category.name,
        splitType: splitType.name,
        shares: shares,
        status: 'confirmed',
        notes: notes,
      );
      final expense = ExpenseModel(
        id: remote.id!,
        groupId: remote.groupId,
        paidByUserId: remote.paidByUserId,
        title: remote.title,
        amount: remote.amount,
        category: category,
        splitType: splitType,
        shares: shares,
        notes: remote.notes,
        createdAt: remote.createdAt,
      );
      state = state.copyWith(
        expenses: [expense, ...state.expenses],
        lastLiveEvent: 'Saved "${expense.title}" to PostgreSQL',
      );
      return;
    }

    final expense = ExpenseModel(
      id: state._nextExpenseId,
      groupId: groupId,
      paidByUserId: paidByUserId,
      title: title.trim(),
      amount: amount,
      category: category,
      splitType: splitType,
      shares: shares,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      expenses: [expense, ...state.expenses],
      nextExpenseId: state._nextExpenseId + 1,
      lastLiveEvent: 'Live update: added "${expense.title}"',
    );
  }

  Future<void> deleteExpense(int groupId, int expenseId) async {
    if (AppConfig.useRemoteBackend) {
      await serverpodClient.expense.deleteExpense(
        groupId: groupId,
        expenseId: expenseId,
      );
    }
    state = state.copyWith(
      expenses: state.expenses.where((e) => e.id != expenseId).toList(),
      lastLiveEvent: 'Live update: expense removed',
    );
  }

  Future<void> recordSettlement({
    required int groupId,
    required int fromUserId,
    required int toUserId,
    required double amount,
    String method = 'UPI',
  }) async {
    if (AppConfig.useRemoteBackend) {
      final remote = await serverpodClient.settlement.recordSettlement(
        groupId: groupId,
        fromUserId: fromUserId,
        toUserId: toUserId,
        amount: amount,
        method: method,
      );
      final settlement = SettlementModel(
        id: remote.id!,
        groupId: remote.groupId,
        fromUserId: remote.fromUserId,
        toUserId: remote.toUserId,
        amount: remote.amount,
        method: remote.method,
        createdAt: remote.createdAt,
      );
      state = state.copyWith(
        settlements: [settlement, ...state.settlements],
        lastLiveEvent: 'Settlement saved via $method',
      );
      return;
    }

    final settlement = SettlementModel(
      id: state._nextSettlementId,
      groupId: groupId,
      fromUserId: fromUserId,
      toUserId: toUserId,
      amount: amount,
      method: method,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      settlements: [settlement, ...state.settlements],
      nextSettlementId: state._nextSettlementId + 1,
      lastLiveEvent: 'Live update: payment settled via $method',
    );
  }
}

final appDataProvider =
    StateNotifierProvider<AppDataNotifier, AppDataState>((ref) {
  return AppDataNotifier();
});

final groupByIdProvider = Provider.family<GroupModel?, int>((ref, groupId) {
  final groups = ref.watch(appDataProvider).groups;
  try {
    return groups.firstWhere((g) => g.id == groupId);
  } catch (_) {
    return null;
  }
});

final groupExpensesProvider =
    Provider.family<List<ExpenseModel>, int>((ref, groupId) {
  return ref
      .watch(appDataProvider)
      .expenses
      .where((e) => e.groupId == groupId)
      .toList();
});

final groupSettlementsProvider =
    Provider.family<List<SettlementModel>, int>((ref, groupId) {
  return ref
      .watch(appDataProvider)
      .settlements
      .where((s) => s.groupId == groupId)
      .toList();
});

final groupBalancesProvider =
    Provider.family<List<MemberBalanceModel>, int>((ref, groupId) {
  final group = ref.watch(groupByIdProvider(groupId));
  if (group == null) return [];
  return SplitEngine.calculateBalances(
    members: group.members,
    expenses: ref.watch(groupExpensesProvider(groupId)),
    settlements: ref.watch(groupSettlementsProvider(groupId)),
  );
});

final groupSimplifiedDebtsProvider =
    Provider.family<List<SimplifiedDebtModel>, int>((ref, groupId) {
  final balances = ref.watch(groupBalancesProvider(groupId));
  return SplitEngine.simplifyDebts(balances);
});
