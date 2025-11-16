import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

part 'company.g.dart';

@JsonSerializable()
@HiveType(typeId: 1)
class Company extends Equatable {
  @JsonKey(name: 'id')
  @HiveField(0)
  final String id;

  @JsonKey(name: 'owner_id')
  @HiveField(1)
  final String ownerId;

  @JsonKey(name: 'name')
  @HiveField(2)
  final String name;

  @JsonKey(name: 'logo_url')
  @HiveField(3)
  final String? logoUrl;

  @JsonKey(name: 'headquarters_id')
  @HiveField(4)
  final String? headquartersId;

  @JsonKey(name: 'total_offices')
  @HiveField(5)
  final int totalOffices;

  @JsonKey(name: 'total_buses')
  @HiveField(6)
  final int totalBuses;

  @JsonKey(name: 'total_routes')
  @HiveField(7)
  final int totalRoutes;

  @JsonKey(name: 'level')
  @HiveField(8)
  final int level;

  @JsonKey(name: 'achievements')
  @HiveField(9)
  final Map<String, dynamic>? achievements;

  @JsonKey(name: 'created_at')
  @HiveField(10)
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  @HiveField(11)
  final DateTime updatedAt;

  const Company({
    required this.id,
    required this.ownerId,
    required this.name,
    this.logoUrl,
    this.headquartersId,
    this.totalOffices = 1,
    this.totalBuses = 0,
    this.totalRoutes = 0,
    this.level = 1,
    this.achievements,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) => _$CompanyFromJson(json);

  Map<String, dynamic> toJson() => _$CompanyToJson(this);

  Company copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? logoUrl,
    String? headquartersId,
    int? totalOffices,
    int? totalBuses,
    int? totalRoutes,
    int? level,
    Map<String, dynamic>? achievements,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Company(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      headquartersId: headquartersId ?? this.headquartersId,
      totalOffices: totalOffices ?? this.totalOffices,
      totalBuses: totalBuses ?? this.totalBuses,
      totalRoutes: totalRoutes ?? this.totalRoutes,
      level: level ?? this.level,
      achievements: achievements ?? this.achievements,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get hasHeadquarters => headquartersId != null;

  bool get isStartup => level <= 2;

  bool get isSmallBusiness => level > 2 && level <= 5;

  bool get isMediumBusiness => level > 5 && level <= 8;

  bool get isLargeBusiness => level > 8;

  int get totalAssets => totalOffices + totalBuses + totalRoutes;

  List<String> get achievementList {
    if (achievements == null) return [];
    return achievements!.entries
        .where((entry) => entry.value == true)
        .map((entry) => entry.key)
        .toList();
  }

  @override
  List<Object?> get props => [
        id,
        ownerId,
        name,
        logoUrl,
        headquartersId,
        totalOffices,
        totalBuses,
        totalRoutes,
        level,
        achievements,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'Company(id: $id, name: $name, level: $level, totalAssets: $totalAssets)';
  }
}