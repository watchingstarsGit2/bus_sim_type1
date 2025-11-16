import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

enum BookingType { passenger, cargo, mixed }

enum BookingStatus { pending, confirmed, in_progress, completed, cancelled }

@JsonSerializable()
@HiveType(typeId: 6)
class Booking extends Equatable {
  @JsonKey(name: 'id')
  @HiveField(0)
  final String id;

  @JsonKey(name: 'route_id')
  @HiveField(1)
  final String routeId;

  @JsonKey(name: 'schedule_id')
  @HiveField(2)
  final String scheduleId;

  @JsonKey(name: 'passenger_id')
  @HiveField(3)
  final String? passengerId;

  @JsonKey(name: 'booking_type')
  @HiveField(4)
  final BookingType bookingType;

  @JsonKey(name: 'passenger_count')
  @HiveField(5)
  final int passengerCount;

  @JsonKey(name: 'cargo_weight_kg')
  @HiveField(6)
  final int cargoWeightKg;

  @JsonKey(name: 'total_fare')
  @HiveField(7)
  final int totalFare;

  @JsonKey(name: 'status')
  @HiveField(8)
  final BookingStatus status;

  @JsonKey(name: 'booking_reference')
  @HiveField(9)
  final String bookingReference;

  @JsonKey(name: 'contact_info')
  @HiveField(10)
  final Map<String, dynamic>? contactInfo;

  @JsonKey(name: 'special_requirements')
  @HiveField(11)
  final String? specialRequirements;

  @JsonKey(name: 'confirmed_at')
  @HiveField(12)
  final DateTime? confirmedAt;

  @JsonKey(name: 'completed_at')
  @HiveField(13)
  final DateTime? completedAt;

  @JsonKey(name: 'cancelled_at')
  @HiveField(14)
  final DateTime? cancelledAt;

  @JsonKey(name: 'created_at')
  @HiveField(15)
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  @HiveField(16)
  final DateTime updatedAt;

  const Booking({
    required this.id,
    required this.routeId,
    required this.scheduleId,
    this.passengerId,
    required this.bookingType,
    this.passengerCount = 0,
    this.cargoWeightKg = 0,
    required this.totalFare,
    this.status = BookingStatus.pending,
    required this.bookingReference,
    this.contactInfo,
    this.specialRequirements,
    this.confirmedAt,
    this.completedAt,
    this.cancelledAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => _$BookingFromJson(json);

  Map<String, dynamic> toJson() => _$BookingToJson(this);

  Booking copyWith({
    String? id,
    String? routeId,
    String? scheduleId,
    String? passengerId,
    BookingType? bookingType,
    int? passengerCount,
    int? cargoWeightKg,
    int? totalFare,
    BookingStatus? status,
    String? bookingReference,
    Map<String, dynamic>? contactInfo,
    String? specialRequirements,
    DateTime? confirmedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Booking(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      scheduleId: scheduleId ?? this.scheduleId,
      passengerId: passengerId ?? this.passengerId,
      bookingType: bookingType ?? this.bookingType,
      passengerCount: passengerCount ?? this.passengerCount,
      cargoWeightKg: cargoWeightKg ?? this.cargoWeightKg,
      totalFare: totalFare ?? this.totalFare,
      status: status ?? this.status,
      bookingReference: bookingReference ?? this.bookingReference,
      contactInfo: contactInfo ?? this.contactInfo,
      specialRequirements: specialRequirements ?? this.specialRequirements,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isPassengerBooking => bookingType == BookingType.passenger;

  bool get isCargoBooking => bookingType == BookingType.cargo;

  bool get isMixedBooking => bookingType == BookingType.mixed;

  bool get isPending => status == BookingStatus.pending;

  bool get isConfirmed => status == BookingStatus.confirmed;

  bool get isInProgress => status == BookingStatus.in_progress;

  bool get isCompleted => status == BookingStatus.completed;

  bool get isCancelled => status == BookingStatus.cancelled;

  bool get canBeCancelled => isPending || isConfirmed;

  bool get hasPassengers => passengerCount > 0;

  bool get hasCargo => cargoWeightKg > 0;

  bool get isOverdue {
    if (completedAt != null || cancelledAt != null) return false;

    final now = DateTime.now();
    final bookingDate = createdAt.add(const Duration(days: 1));
    return now.isAfter(bookingDate);
  }

  String get statusDisplay {
    switch (status) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.in_progress:
        return 'In Progress';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get typeDisplay {
    switch (bookingType) {
      case BookingType.passenger:
        return 'Passenger';
      case BookingType.cargo:
        return 'Cargo';
      case BookingType.mixed:
        return 'Mixed';
    }
  }

  String get contactName {
    if (contactInfo == null) return 'Unknown';
    return contactInfo!['name'] as String? ?? 'Unknown';
  }

  String get contactPhone {
    if (contactInfo == null) return '';
    return contactInfo!['phone'] as String? ?? '';
  }

  String get contactEmail {
    if (contactInfo == null) return '';
    return contactInfo!['email'] as String? ?? '';
  }

  @override
  List<Object?> get props => [
        id,
        routeId,
        scheduleId,
        passengerId,
        bookingType,
        passengerCount,
        cargoWeightKg,
        totalFare,
        status,
        bookingReference,
        contactInfo,
        specialRequirements,
        confirmedAt,
        completedAt,
        cancelledAt,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'Booking(id: $id, reference: $bookingReference, type: $typeDisplay, status: $statusDisplay)';
  }
}