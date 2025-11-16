import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/booking.dart';
import '../services/supabase_service.dart';

class BookingState {
  final List<Booking> bookings;
  final bool isLoading;
  final String? error;

  const BookingState({
    this.bookings = const [],
    this.isLoading = false,
    this.error,
  });

  BookingState copyWith({
    List<Booking>? bookings,
    bool? isLoading,
    String? error,
  }) {
    return BookingState(
      bookings: bookings ?? this.bookings,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class BookingNotifier extends StateNotifier<BookingState> {
  BookingNotifier(this._supabaseService) : super(const BookingState());

  final SupabaseService _supabaseService;

  Future<void> loadBookings() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final bookings = await _supabaseService.getUserBookings(userId);

      state = state.copyWith(
        bookings: bookings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createBooking({
    required String routeId,
    required String scheduleId,
    required BookingType bookingType,
    int passengerCount = 0,
    int cargoWeightKg = 0,
    required Map<String, dynamic> contactInfo,
    String? specialRequirements,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final route = await _supabaseService.getRouteById(routeId);

      int totalFare = route.baseFare;
      if (bookingType == BookingType.passenger || bookingType == BookingType.mixed) {
        totalFare += passengerCount * route.baseFare;
      }
      if (bookingType == BookingType.cargo || bookingType == BookingType.mixed) {
        totalFare += cargoWeightKg * route.cargoFarePerKg;
      }

      final booking = await _supabaseService.createBooking(
        routeId: routeId,
        scheduleId: scheduleId,
        passengerId: userId,
        bookingType: bookingType,
        passengerCount: passengerCount,
        cargoWeightKg: cargoWeightKg,
        totalFare: totalFare,
        contactInfo: contactInfo,
        specialRequirements: specialRequirements,
      );

      final updatedBookings = [booking, ...state.bookings];

      state = state.copyWith(
        bookings: updatedBookings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> confirmBooking(String bookingId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final confirmedBooking = await _supabaseService.confirmBooking(bookingId);

      final updatedBookings = state.bookings
          .map((booking) => booking.id == bookingId ? confirmedBooking : booking)
          .toList();

      state = state.copyWith(
        bookings: updatedBookings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> startBooking(String bookingId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final startedBooking = await _supabaseService.startBooking(bookingId);

      final updatedBookings = state.bookings
          .map((booking) => booking.id == bookingId ? startedBooking : booking)
          .toList();

      state = state.copyWith(
        bookings: updatedBookings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> completeBooking(String bookingId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final completedBooking = await _supabaseService.completeBooking(bookingId);

      final updatedBookings = state.bookings
          .map((booking) => booking.id == bookingId ? completedBooking : booking)
          .toList();

      state = state.copyWith(
        bookings: updatedBookings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> cancelBooking(String bookingId, String reason) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final cancelledBooking = await _supabaseService.cancelBooking(bookingId, reason);

      final updatedBookings = state.bookings
          .map((booking) => booking.id == bookingId ? cancelledBooking : booking)
          .toList();

      state = state.copyWith(
        bookings: updatedBookings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Booking? getBookingById(String bookingId) {
    try {
      return state.bookings.firstWhere((booking) => booking.id == bookingId);
    } catch (e) {
      return null;
    }
  }

  List<Booking> getPendingBookings() {
    return state.bookings.where((booking) => booking.isPending).toList();
  }

  List<Booking> getConfirmedBookings() {
    return state.bookings.where((booking) => booking.isConfirmed).toList();
  }

  List<Booking> getInProgressBookings() {
    return state.bookings.where((booking) => booking.isInProgress).toList();
  }

  List<Booking> getCompletedBookings() {
    return state.bookings.where((booking) => booking.isCompleted).toList();
  }

  List<Booking> getCancelledBookings() {
    return state.bookings.where((booking) => booking.isCancelled).toList();
  }

  List<Booking> getPassengerBookings() {
    return state.bookings.where((booking) => booking.isPassengerBooking).toList();
  }

  List<Booking> getCargoBookings() {
    return state.bookings.where((booking) => booking.isCargoBooking).toList();
  }

  List<Booking> getMixedBookings() {
    return state.bookings.where((booking) => booking.isMixedBooking).toList();
  }

  List<Booking> getBookingsByRoute(String routeId) {
    return state.bookings
        .where((booking) => booking.routeId == routeId)
        .toList();
  }

  List<Booking> getActiveBookings() {
    return state.bookings
        .where((booking) =>
            booking.isPending || booking.isConfirmed || booking.isInProgress)
        .toList();
  }

  List<Booking> getOverdueBookings() {
    return state.bookings.where((booking) => booking.isOverdue).toList();
  }

  int getTotalRevenue() {
    return getCompletedBookings()
        .fold(0, (sum, booking) => sum + booking.totalFare);
  }

  int getTotalPassengers() {
    return getCompletedBookings()
        .fold(0, (sum, booking) => sum + booking.passengerCount);
  }

  int getTotalCargoWeight() {
    return getCompletedBookings()
        .fold(0, (sum, booking) => sum + booking.cargoWeightKg);
  }

  double getCompletionRate() {
    final totalBookings = state.bookings.length;
    if (totalBookings == 0) return 0.0;

    final completedCount = getCompletedBookings().length;
    return completedCount / totalBookings;
  }

  int getPendingBookingsCount() {
    return getPendingBookings().length;
  }

  int getActiveBookingsCount() {
    return getActiveBookings().length;
  }

  void refreshBookings() {
    loadBookings();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final bookingProvider = StateNotifierProvider<BookingNotifier, BookingState>((ref) {
  return BookingNotifier(ref.read(supabaseServiceProvider));
});

final bookingsProvider = Provider<List<Booking>>((ref) {
  return ref.watch(bookingProvider).bookings;
});

final activeBookingsProvider = Provider<List<Booking>>((ref) {
  return ref.read(bookingProvider).getActiveBookings();
});

final pendingBookingsProvider = Provider<List<Booking>>((ref) {
  return ref.read(bookingProvider).getPendingBookings();
});

final completedBookingsProvider = Provider<List<Booking>>((ref) {
  return ref.read(bookingProvider).getCompletedBookings();
});