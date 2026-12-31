import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant_rounded, Color(0xFFEA580C)),
  travel('Travel', Icons.directions_car_rounded, Color(0xFF2563EB)),
  stay('Stay', Icons.hotel_rounded, Color(0xFF7C3AED)),
  groceries('Groceries', Icons.shopping_basket_rounded, Color(0xFF16A34A)),
  utilities('Utilities', Icons.bolt_rounded, Color(0xFFD97706)),
  entertainment('Fun', Icons.celebration_rounded, Color(0xFFDB2777)),
  shopping('Shopping', Icons.shopping_bag_rounded, Color(0xFF0891B2)),
  other('Other', Icons.receipt_long_rounded, Color(0xFF64748B));

  final String label;
  final IconData icon;
  final Color color;
  const ExpenseCategory(this.label, this.icon, this.color);

  static ExpenseCategory fromName(String value) {
    final lower = value.toLowerCase();
    return ExpenseCategory.values.firstWhere(
      (c) => c.name == lower || c.label.toLowerCase() == lower,
      orElse: () => ExpenseCategory.other,
    );
  }
}

enum SplitType {
  equal('Equal'),
  custom('Custom'),
  percentage('Percent'),
  itemized('Items');

  final String label;
  const SplitType(this.label);
}

class AppUser {
  final int id;
  final String name;
  final String email;

  const AppUser({required this.id, required this.name, required this.email});
}

class GroupModel {
  final int id;
  final String name;
  final String inviteCode;
  final int createdBy;
  final DateTime createdAt;
  final List<AppUser> members;

  const GroupModel({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.createdBy,
    required this.createdAt,
    required this.members,
  });

  GroupModel copyWith({List<AppUser>? members}) {
    return GroupModel(
      id: id,
      name: name,
      inviteCode: inviteCode,
      createdBy: createdBy,
      createdAt: createdAt,
      members: members ?? this.members,
    );
  }
}

class ExpenseModel {
  final int id;
  final int groupId;
  final int paidByUserId;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final SplitType splitType;
  final Map<int, double> shares;
  final String? receiptUrl;
  final String? notes;
  final DateTime createdAt;

  const ExpenseModel({
    required this.id,
    required this.groupId,
    required this.paidByUserId,
    required this.title,
    required this.amount,
    required this.category,
    required this.splitType,
    required this.shares,
    this.receiptUrl,
    this.notes,
    required this.createdAt,
  });
}

class SettlementModel {
  final int id;
  final int groupId;
  final int fromUserId;
  final int toUserId;
  final double amount;
  final String method;
  final DateTime createdAt;

  const SettlementModel({
    required this.id,
    required this.groupId,
    required this.fromUserId,
    required this.toUserId,
    required this.amount,
    required this.method,
    required this.createdAt,
  });
}

class MemberBalanceModel {
  final AppUser user;
  final double totalPaid;
  final double totalShare;
  final double netBalance;

  const MemberBalanceModel({
    required this.user,
    required this.totalPaid,
    required this.totalShare,
    required this.netBalance,
  });
}

class SimplifiedDebtModel {
  final AppUser fromUser;
  final AppUser toUser;
  final double amount;

  const SimplifiedDebtModel({
    required this.fromUser,
    required this.toUser,
    required this.amount,
  });
}

class ReceiptItemDraft {
  final String id;
  String name;
  int quantity;
  double price;
  Set<int> assignedUserIds;

  ReceiptItemDraft({
    required this.id,
    required this.name,
    this.quantity = 1,
    required this.price,
    required this.assignedUserIds,
  });
}

class ReceiptDraft {
  String merchant;
  ExpenseCategory category;
  List<ReceiptItemDraft> items;
  double tax;
  double tip;

  ReceiptDraft({
    required this.merchant,
    required this.category,
    required this.items,
    this.tax = 0,
    this.tip = 0,
  });

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.price);
  double get total => subtotal + tax + tip;
}
