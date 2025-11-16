import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

part 'bus.g.dart';

enum BusStatus { active, maintenance, retired }

@JsonSerializable()
@HiveType(typeId: 3)
class Bus extends Equatable {
  @JsonKey(name: 'id')
  @HiveField(0)
  final String id;

  @JsonKey(name: 'company_id')
  @HiveField(1)
  final String companyId;

  @JsonKey(name: 'branch_id')
  @HiveField(2)
  final String? branchId;

  @JsonKey(name: 'model')
  @HiveField(3)
  final String model;

  @JsonKey(name: 'license_plate')
  @HiveField(4)
  final String? licensePlate;

  @JsonKey(name: 'passenger_capacity')
  @HiveField(5)
  final int passengerCapacity;

  @JsonKey(name: 'cargo_capacity_kg')
  @HiveField(6)
  final int cargoCapacityKg;

  @JsonKey(name: 'purchase_cost')
  @HiveField(7)
  final int purchaseCost;

  @JsonKey(name: 'maintenance_cost')
  @HiveField(8)
  final int maintenanceCost;

  @JsonKey(name: 'fuel_efficiency')
  @HiveField(9)
  final double fuelEfficiency;

  @JsonKey(name: 'status')
  @HiveField(10)
  final BusStatus status;

  @JsonKey(name: 'current_route_id')
  @HiveField(11)
  final String? currentRouteId;

  @JsonKey(name: 'image_url')
  @HiveField(12)
  final String? imageUrl;

  @JsonKey(name: 'video_url')
  @HiveField(13)
  final String? videoUrl;

  @JsonKey(name: 'maintenance_last_at')
  @HiveField(14)
  final DateTime? maintenanceLastAt;

  @JsonKey(name: 'maintenance_next_at')
  @HiveField(15)
  final DateTime? maintenanceNextAt;

  @JsonKey(name: 'created_at')
  @HiveField(16)
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  @HiveField(17)
  final DateTime updatedAt;

  const Bus({
    required this.id,
    required this.companyId,
    this.branchId,
    required this.model,
    this.licensePlate,
    required this.passengerCapacity,
    this.cargoCapacityKg = 0,
    required this.purchaseCost,
    this.maintenanceCost = 100,
    this.fuelEfficiency = 1.0,
    this.status = BusStatus.active,
    this.currentRouteId,
    this.imageUrl,
    this.videoUrl,
    this.maintenanceLastAt,
    this.maintenanceNextAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Bus.fromJson(Map<String, dynamic> json) => _$BusFromJson(json);

  Map<String, dynamic> toJson() => _$BusToJson(this);

  Bus copyWith({
    String? id,
    String? companyId,
    String? branchId,
    String? model,
    String? licensePlate,
    int? passengerCapacity,
    int? cargoCapacityKg,
    int? purchaseCost,
    int? maintenanceCost,
    double? fuelEfficiency,
    BusStatus? status,
    String? currentRouteId,
    String? imageUrl,
    String? videoUrl,
    DateTime? maintenanceLastAt,
    DateTime? maintenanceNextAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Bus(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      branchId: branchId ?? this.branchId,
      model: model ?? this.model,
      licensePlate: licensePlate ?? this.licensePlate,
      passengerCapacity: passengerCapacity ?? this.passengerCapacity,
      cargoCapacityKg: cargoCapacityKg ?? this.cargoCapacityKg,
      purchaseCost: purchaseCost ?? this.purchaseCost,
      maintenanceCost: maintenanceCost ?? this.maintenanceCost,
      fuelEfficiency: fuelEfficiency ?? this.fuelEfficiency,
      status: status ?? this.status,
      currentRouteId: currentRouteId ?? this.currentRouteId,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      maintenanceLastAt: maintenanceLastAt ?? this.maintenanceLastAt,
      maintenanceNextAt: maintenanceNextAt ?? this.maintenanceNextAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isActive => status == BusStatus.active;

  bool get needsMaintenance {
    if (maintenanceNextAt == null) return false;
    return DateTime.now().isAfter(maintenanceNextAt!);
  }

  bool get isAssignedToRoute => currentRouteId != null;

  bool get isAtBranch => branchId != null;

  bool get isCargoBus => cargoCapacityKg > 0;

  bool get isPassengerBus => passengerCapacity > 0;

  bool get isHybrid => isCargoBus && isPassengerBus;

  String get busType {
    if (isHybrid) return 'Mixed';
    if (isCargoBus) return 'Cargo';
    return 'Passenger';
  }

  double get utilizationRate {
    if (status == BusStatus.retired) return 0.0;
    if (isAssignedToRoute) return 0.8;
    return 0.0;
  }

  String get performanceRating {
    final rate = utilizationRate;
    if (rate >= 0.8) return 'Excellent';
    if (rate >= 0.6) return 'Good';
    if (rate >= 0.4) return 'Average';
    if (rate >= 0.2) return 'Poor';
    return 'Idle';
  }

  int get dailyOperatingCost {
    return (maintenanceCost / 30).round() + (purchaseCost * 0.001).round();
  }

  DateTime? get nextMaintenanceDate {
    if (maintenanceLastAt == null) return null;
    return maintenanceLastAt!.add(const Duration(days: 30));
  }

  @override
  List<Object?> get props => [
        id,
        companyId,
        branchId,
        model,
        licensePlate,
        passengerCapacity,
        cargoCapacityKg,
        purchaseCost,
        maintenanceCost,
        fuelEfficiency,
        status,
        currentRouteId,
        imageUrl,
        videoUrl,
        maintenanceLastAt,
        maintenanceNextAt,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'Bus(id: $id, model: $model, status: $status, capacity: $passengerCapacity)';
  }
}