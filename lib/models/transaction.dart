import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

enum TransactionType { income, expense, bonus, ad_reward, purchase }

@JsonSerializable()
@HiveType(typeId: 7)
class Transaction extends Equatable {
  @JsonKey(name: 'id')
  @HiveField(0)
  final String id;

  @JsonKey(name: 'user_id')
  @HiveField(1)
  final String userId;

  @JsonKey(name: 'company_id')
  @HiveField(2)
  final String companyId;

  @JsonKey(name: 'amount')
  @HiveField(3)
  final int amount;

  @JsonKey(name: 'type')
  @HiveField(4)
  final TransactionType type;

  @JsonKey(name: 'category')
  @HiveField(5)
  final String category;

  @JsonKey(name: 'description')
  @HiveField(6)
  final String description;

  @JsonKey(name: 'reference_id')
  @HiveField(7)
  final String? referenceId;

  @JsonKey(name: 'metadata')
  @HiveField(8)
  final Map<String, dynamic>? metadata;

  @JsonKey(name: 'created_at')
  @HiveField(9)
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  @HiveField(10)
  final DateTime updatedAt;

  const Transaction({
    required this.id,
    required this.userId,
    required this.companyId,
    required this.amount,
    required this.type,
    required this.category,
    required this.description,
    this.referenceId,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);

  Map<String, dynamic> toJson() => _$TransactionToJson(this);

  Transaction copyWith({
    String? id,
    String? userId,
    String? companyId,
    int? amount,
    TransactionType? type,
    String? category,
    String? description,
    String? referenceId,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      companyId: companyId ?? this.companyId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      description: description ?? this.description,
      referenceId: referenceId ?? this.referenceId,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isIncome => type == TransactionType.income;

  bool get isExpense => type == TransactionType.expense;

  bool get isBonus => type == TransactionType.bonus;

  bool get isAdReward => type == TransactionType.ad_reward;

  bool get isPurchase => type == TransactionType.purchase;

  bool get isPositive => isIncome || isBonus || isAdReward;

  bool get isNegative => isExpense || isPurchase;

  String get amountDisplay => '${isPositive ? '+' : '-'} ${amount.abs()} BBucks';

  String get typeDisplay {
    switch (type) {
      case TransactionType.income:
        return 'Income';
      case TransactionType.expense:
        return 'Expense';
      case TransactionType.bonus:
        return 'Bonus';
      case TransactionType.ad_reward:
        return 'Ad Reward';
      case TransactionType.purchase:
        return 'Purchase';
    }
  }

  String get categoryDisplay {
    switch (category.toLowerCase()) {
      case 'booking':
        return 'Booking Revenue';
      case 'maintenance':
        return 'Maintenance';
      case 'fuel':
        return 'Fuel';
      case 'salary':
        return 'Salary';
      case 'upgrade':
        return 'Upgrade';
      case 'purchase':
        return 'Asset Purchase';
      case 'reward':
        return 'Reward';
      default:
        return category;
    }
  }

  bool get isToday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final transactionDate = DateTime(
      createdAt.year,
      createdAt.month,
      createdAt.day,
    );
    return transactionDate.isAtSameMomentAs(today);
  }

  bool get isThisWeek {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final transactionDate = createdAt;
    return transactionDate.isAfter(weekStart.subtract(const Duration(days: 1)));
  }

  bool get isThisMonth {
    final now = DateTime.now();
    return createdAt.year == now.year && createdAt.month == now.month;
  }

  String get dateFormatted {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final transactionDate = DateTime(
      createdAt.year,
      createdAt.month,
      createdAt.day,
    );

    if (transactionDate.isAtSameMomentAs(today)) {
      return 'Today';
    } else if (transactionDate.isAtSameMomentAs(yesterday)) {
      return 'Yesterday';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }

  String get timeFormatted {
    return '${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        companyId,
        amount,
        type,
        category,
        description,
        referenceId,
        metadata,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'Transaction(id: $id, amount: $amountDisplay, type: $typeDisplay, category: $category)';
  }
}