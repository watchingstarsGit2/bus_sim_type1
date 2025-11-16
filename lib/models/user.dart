import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

part 'user.g.dart';

@JsonSerializable()
@HiveType(typeId: 0)
class User extends Equatable {
  @JsonKey(name: 'id')
  @HiveField(0)
  final String id;

  @JsonKey(name: 'email')
  @HiveField(1)
  final String email;

  @JsonKey(name: 'username')
  @HiveField(2)
  final String? username;

  @JsonKey(name: 'display_name')
  @HiveField(3)
  final String? displayName;

  @JsonKey(name: 'avatar_url')
  @HiveField(4)
  final String? avatarUrl;

  @JsonKey(name: 'bbucks_balance')
  @HiveField(5)
  final int bbucksBalance;

  @JsonKey(name: 'level')
  @HiveField(6)
  final int level;

  @JsonKey(name: 'total_revenue')
  @HiveField(7)
  final int totalRevenue;

  @JsonKey(name: 'created_at')
  @HiveField(8)
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  @HiveField(9)
  final DateTime updatedAt;

  @JsonKey(name: 'is_active')
  @HiveField(10)
  final bool isActive;

  const User({
    required this.id,
    required this.email,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.bbucksBalance = 0,
    this.level = 1,
    this.totalRevenue = 0,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    String? id,
    String? email,
    String? username,
    String? displayName,
    String? avatarUrl,
    int? bbucksBalance,
    int? level,
    int? totalRevenue,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bbucksBalance: bbucksBalance ?? this.bbucksBalance,
      level: level ?? this.level,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  String get displayNameOrEmail => displayName ?? username ?? email;

  bool get isBeginner => level <= 3;

  bool get isIntermediate => level > 3 && level <= 7;

  bool get isAdvanced => level > 7;

  @override
  List<Object?> get props => [
        id,
        email,
        username,
        displayName,
        avatarUrl,
        bbucksBalance,
        level,
        totalRevenue,
        createdAt,
        updatedAt,
        isActive,
      ];

  @override
  String toString() {
    return 'User(id: $id, email: $email, displayName: $displayName, bbucksBalance: $bbucksBalance, level: $level)';
  }
}