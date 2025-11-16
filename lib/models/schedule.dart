import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

part 'schedule.g.dart';

@JsonSerializable()
@HiveType(typeId: 5)
class Schedule extends Equatable {
  @JsonKey(name: 'id')
  @HiveField(0)
  final String id;

  @JsonKey(name: 'route_id')
  @HiveField(1)
  final String routeId;

  @JsonKey(name: 'bus_id')
  @HiveField(2)
  final String busId;

  @JsonKey(name: 'departure_time')
  @HiveField(3)
  final String departureTime;

  @JsonKey(name: 'arrival_time')
  @HiveField(4)
  final String arrivalTime;

  @JsonKey(name: 'days_of_week')
  @HiveField(5)
  final List<int> daysOfWeek;

  @JsonKey(name: 'is_active')
  @HiveField(6)
  final bool isActive;

  @JsonKey(name: 'passenger_load_factor')
  @HiveField(7)
  final double passengerLoadFactor;

  @JsonKey(name: 'cargo_load_factor')
  @HiveField(8)
  final double cargoLoadFactor;

  @JsonKey(name: 'created_at')
  @HiveField(9)
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  @HiveField(10)
  final DateTime updatedAt;

  const Schedule({
    required this.id,
    required this.routeId,
    required this.busId,
    required this.departureTime,
    required this.arrivalTime,
    required this.daysOfWeek,
    this.isActive = true,
    this.passengerLoadFactor = 0.8,
    this.cargoLoadFactor = 0.6,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => _$ScheduleFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduleToJson(this);

  Schedule copyWith({
    String? id,
    String? routeId,
    String? busId,
    String? departureTime,
    String? arrivalTime,
    List<int>? daysOfWeek,
    bool? isActive,
    double? passengerLoadFactor,
    double? cargoLoadFactor,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Schedule(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      busId: busId ?? this.busId,
      departureTime: departureTime ?? this.departureTime,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      isActive: isActive ?? this.isActive,
      passengerLoadFactor: passengerLoadFactor ?? this.passengerLoadFactor,
      cargoLoadFactor: cargoLoadFactor ?? this.cargoLoadFactor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isDaily => daysOfWeek.length == 7;

  bool get isWeekdaysOnly =>
      daysOfWeek.length == 5 &&
      !daysOfWeek.contains(6) &&
      !daysOfWeek.contains(0);

  bool get isWeekendsOnly =>
      daysOfWeek.length == 2 &&
      daysOfWeek.contains(6) &&
      daysOfWeek.contains(0);

  String get scheduleType {
    if (isDaily) return 'Daily';
    if (isWeekdaysOnly) return 'Weekdays';
    if (isWeekendsOnly) return 'Weekends';
    return 'Custom';
  }

  List<String> get dayNames {
    const dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return daysOfWeek.map((day) => dayNames[day]).toList();
  }

  DateTime? parseTime(String time) {
    try {
      final parts = time.split(':');
      final now = DateTime.now();
      return DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
    } catch (e) {
      return null;
    }
  }

  Duration? get duration {
    final departure = parseTime(departureTime);
    final arrival = parseTime(arrivalTime);

    if (departure == null || arrival == null) return null;

    return arrival.difference(departure);
  }

  String get durationFormatted {
    final dur = duration;
    if (dur == null) return 'Unknown';

    final hours = dur.inHours;
    final minutes = dur.inMinutes % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  bool operatesOnDay(int dayOfWeek) {
    return daysOfWeek.contains(dayOfWeek);
  }

  @override
  List<Object?> get props => [
        id,
        routeId,
        busId,
        departureTime,
        arrivalTime,
        daysOfWeek,
        isActive,
        passengerLoadFactor,
        cargoLoadFactor,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'Schedule(id: $id, departure: $departureTime, arrival: $arrivalTime, type: $scheduleType)';
  }
}