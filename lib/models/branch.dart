import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

part 'branch.g.dart';

@JsonSerializable()
@HiveType(typeId: 2)
class Branch extends Equatable {
  @JsonKey(name: 'id')
  @HiveField(0)
  final String id;

  @JsonKey(name: 'company_id')
  @HiveField(1)
  final String companyId;

  @JsonKey(name: 'name')
  @HiveField(2)
  final String name;

  @JsonKey(name: 'city')
  @HiveField(3)
  final String city;

  @JsonKey(name: 'address')
  @HiveField(4)
  final String? address;

  @JsonKey(name: 'latitude')
  @HiveField(5)
  final double? latitude;

  @JsonKey(name: 'longitude')
  @HiveField(6)
  final double? longitude;

  @JsonKey(name: 'capacity')
  @HiveField(7)
  final int capacity;

  @JsonKey(name: 'level')
  @HiveField(8)
  final int level;

  @JsonKey(name: 'upgrade_cost')
  @HiveField(9)
  final int upgradeCost;

  @JsonKey(name: 'daily_revenue')
  @HiveField(10)
  final int dailyRevenue;

  @JsonKey(name: 'total_revenue')
  @HiveField(11)
  final int totalRevenue;

  @JsonKey(name: 'is_headquarters')
  @HiveField(12)
  final bool isHeadquarters;

  @JsonKey(name: 'created_at')
  @HiveField(13)
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  @HiveField(14)
  final DateTime updatedAt;

  const Branch({
    required this.id,
    required this.companyId,
    required this.name,
    required this.city,
    this.address,
    this.latitude,
    this.longitude,
    this.capacity = 50,
    this.level = 1,
    this.upgradeCost = 1000,
    this.dailyRevenue = 0,
    this.totalRevenue = 0,
    this.isHeadquarters = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Branch.fromJson(Map<String, dynamic> json) => _$BranchFromJson(json);

  Map<String, dynamic> toJson() => _$BranchToJson(this);

  Branch copyWith({
    String? id,
    String? companyId,
    String? name,
    String? city,
    String? address,
    double? latitude,
    double? longitude,
    int? capacity,
    int? level,
    int? upgradeCost,
    int? dailyRevenue,
    int? totalRevenue,
    bool? isHeadquarters,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Branch(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      name: name ?? this.name,
      city: city ?? this.city,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      capacity: capacity ?? this.capacity,
      level: level ?? this.level,
      upgradeCost: upgradeCost ?? this.upgradeCost,
      dailyRevenue: dailyRevenue ?? this.dailyRevenue,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      isHeadquarters: isHeadquarters ?? this.isHeadquarters,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get hasLocation => latitude != null && longitude != null;

  String get fullAddress {
    final parts = <String>[];
    if (address != null && address!.isNotEmpty) parts.add(address!);
    if (city.isNotEmpty) parts.add(city);
    return parts.join(', ');
  }

  int get nextUpgradeCost => (upgradeCost * 1.5).round();

  int get nextCapacity => capacity + 25;

  bool get canUpgrade => level < 10;

  double get utilizationRate {
    if (dailyRevenue == 0) return 0.0;
    return (dailyRevenue / (capacity * 100)).clamp(0.0, 1.0);
  }

  String get performanceRating {
    final rate = utilizationRate;
    if (rate >= 0.8) return 'Excellent';
    if (rate >= 0.6) return 'Good';
    if (rate >= 0.4) return 'Average';
    if (rate >= 0.2) return 'Poor';
    return 'Very Poor';
  }

  @override
  List<Object?> get props => [
        id,
        companyId,
        name,
        city,
        address,
        latitude,
        longitude,
        capacity,
        level,
        upgradeCost,
        dailyRevenue,
        totalRevenue,
        isHeadquarters,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'Branch(id: $id, name: $name, city: $city, level: $level, capacity: $capacity)';
  }
}