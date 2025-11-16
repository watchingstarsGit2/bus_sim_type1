import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

part 'route_model.g.dart';

@JsonSerializable()
@HiveType(typeId: 4)
class RouteModel extends Equatable {
  @JsonKey(name: 'id')
  @HiveField(0)
  final String id;

  @JsonKey(name: 'company_id')
  @HiveField(1)
  final String companyId;

  @JsonKey(name: 'origin_branch_id')
  @HiveField(2)
  final String originBranchId;

  @JsonKey(name: 'destination_branch_id')
  @HiveField(3)
  final String destinationBranchId;

  @JsonKey(name: 'name')
  @HiveField(4)
  final String name;

  @JsonKey(name: 'distance_km')
  @HiveField(5)
  final int distanceKm;

  @JsonKey(name: 'estimated_time_minutes')
  @HiveField(6)
  final int estimatedTimeMinutes;

  @JsonKey(name: 'difficulty_level')
  @HiveField(7)
  final int difficultyLevel;

  @JsonKey(name: 'base_fare')
  @HiveField(8)
  final int baseFare;

  @JsonKey(name: 'cargo_fare_per_kg')
  @HiveField(9)
  final int cargoFarePerKg;

  @JsonKey(name: 'is_active')
  @HiveField(10)
  final bool isActive;

  @JsonKey(name: 'popular_stops')
  @HiveField(11)
  final List<String>? popularStops;

  @JsonKey(name: 'map_image_url')
  @HiveField(12)
  final String? mapImageUrl;

  @JsonKey(name: 'video_preview_url')
  @HiveField(13)
  final String? videoPreviewUrl;

  @JsonKey(name: 'created_at')
  @HiveField(14)
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  @HiveField(15)
  final DateTime updatedAt;

  const RouteModel({
    required this.id,
    required this.companyId,
    required this.originBranchId,
    required this.destinationBranchId,
    required this.name,
    required this.distanceKm,
    required this.estimatedTimeMinutes,
    this.difficultyLevel = 1,
    required this.baseFare,
    this.cargoFarePerKg = 0,
    this.isActive = true,
    this.popularStops,
    this.mapImageUrl,
    this.videoPreviewUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RouteModel.fromJson(Map<String, dynamic> json) => _$RouteModelFromJson(json);

  Map<String, dynamic> toJson() => _$RouteModelToJson(this);

  RouteModel copyWith({
    String? id,
    String? companyId,
    String? originBranchId,
    String? destinationBranchId,
    String? name,
    int? distanceKm,
    int? estimatedTimeMinutes,
    int? difficultyLevel,
    int? baseFare,
    int? cargoFarePerKg,
    bool? isActive,
    List<String>? popularStops,
    String? mapImageUrl,
    String? videoPreviewUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RouteModel(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      originBranchId: originBranchId ?? this.originBranchId,
      destinationBranchId: destinationBranchId ?? this.destinationBranchId,
      name: name ?? this.name,
      distanceKm: distanceKm ?? this.distanceKm,
      estimatedTimeMinutes: estimatedTimeMinutes ?? this.estimatedTimeMinutes,
      difficultyLevel: difficultyLevel ?? this.difficultyLevel,
      baseFare: baseFare ?? this.baseFare,
      cargoFarePerKg: cargoFarePerKg ?? this.cargoFarePerKg,
      isActive: isActive ?? this.isActive,
      popularStops: popularStops ?? this.popularStops,
      mapImageUrl: mapImageUrl ?? this.mapImageUrl,
      videoPreviewUrl: videoPreviewUrl ?? this.videoPreviewUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isShortRoute => distanceKm <= 50;

  bool get isMediumRoute => distanceKm > 50 && distanceKm <= 150;

  bool get isLongRoute => distanceKm > 150;

  bool get isEasy => difficultyLevel <= 2;

  bool get isModerate => difficultyLevel > 2 && difficultyLevel <= 4;

  bool get isDifficult => difficultyLevel > 4;

  bool get supportsCargo => cargoFarePerKg > 0;

  double get averageSpeed {
    if (estimatedTimeMinutes == 0) return 0.0;
    return (distanceKm / (estimatedTimeMinutes / 60)).toDouble();
  }

  String get routeType {
    if (isShortRoute) return 'Local';
    if (isMediumRoute) return 'Regional';
    return 'Long Distance';
  }

  String get difficultyRating {
    if (isEasy) return 'Easy';
    if (isModerate) return 'Moderate';
    return 'Difficult';
  }

  int get estimatedRevenuePerTrip {
    return baseFare + (distanceKm * 5);
  }

  int get estimatedCargoRevenue(int cargoWeightKg) {
    if (!supportsCargo) return 0;
    return cargoWeightKg * cargoFarePerKg;
  }

  String get durationFormatted {
    final hours = estimatedTimeMinutes ~/ 60;
    final minutes = estimatedTimeMinutes % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  @override
  List<Object?> get props => [
        id,
        companyId,
        originBranchId,
        destinationBranchId,
        name,
        distanceKm,
        estimatedTimeMinutes,
        difficultyLevel,
        baseFare,
        cargoFarePerKg,
        isActive,
        popularStops,
        mapImageUrl,
        videoPreviewUrl,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'RouteModel(id: $id, name: $name, distance: ${distanceKm}km, difficulty: $difficultyLevel)';
  }
}