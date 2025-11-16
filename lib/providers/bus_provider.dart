import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/bus.dart';
import '../services/supabase_service.dart';

class BusState {
  final List<Bus> buses;
  final bool isLoading;
  final String? error;

  const BusState({
    this.buses = const [],
    this.isLoading = false,
    this.error,
  });

  BusState copyWith({
    List<Bus>? buses,
    bool? isLoading,
    String? error,
  }) {
    return BusState(
      buses: buses ?? this.buses,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class BusNotifier extends StateNotifier<BusState> {
  BusNotifier(this._supabaseService) : super(const BusState());

  final SupabaseService _supabaseService;

  Future<void> loadBuses() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final buses = await _supabaseService.getUserBuses(userId);

      state = state.copyWith(
        buses: buses,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createBus({
    required String model,
    String? licensePlate,
    required int passengerCapacity,
    int cargoCapacityKg = 0,
    required int purchaseCost,
    int maintenanceCost = 100,
    double fuelEfficiency = 1.0,
    String? branchId,
    String? imageUrl,
    String? videoUrl,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final bus = await _supabaseService.createBus(
        companyId: userId,
        model: model,
        licensePlate: licensePlate,
        passengerCapacity: passengerCapacity,
        cargoCapacityKg: cargoCapacityKg,
        purchaseCost: purchaseCost,
        maintenanceCost: maintenanceCost,
        fuelEfficiency: fuelEfficiency,
        branchId: branchId,
        imageUrl: imageUrl,
        videoUrl: videoUrl,
      );

      final updatedBuses = [...state.buses, bus];
      state = state.copyWith(
        buses: updatedBuses,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateBus({
    required String busId,
    String? model,
    String? licensePlate,
    int? passengerCapacity,
    int? cargoCapacityKg,
    int? maintenanceCost,
    double? fuelEfficiency,
    String? branchId,
    String? imageUrl,
    String? videoUrl,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedBus = await _supabaseService.updateBus(
        busId: busId,
        model: model,
        licensePlate: licensePlate,
        passengerCapacity: passengerCapacity,
        cargoCapacityKg: cargoCapacityKg,
        maintenanceCost: maintenanceCost,
        fuelEfficiency: fuelEfficiency,
        branchId: branchId,
        imageUrl: imageUrl,
        videoUrl: videoUrl,
      );

      final updatedBuses = state.buses
          .map((bus) => bus.id == busId ? updatedBus : bus)
          .toList();

      state = state.copyWith(
        buses: updatedBuses,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteBus(String busId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _supabaseService.deleteBus(busId);

      final updatedBuses = state.buses.where((bus) => bus.id != busId).toList();

      state = state.copyWith(
        buses: updatedBuses,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> assignToRoute(String busId, String routeId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedBus = await _supabaseService.assignBusToRoute(busId, routeId);

      final updatedBuses = state.buses
          .map((bus) => bus.id == busId ? updatedBus : bus)
          .toList();

      state = state.copyWith(
        buses: updatedBuses,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> unassignFromRoute(String busId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedBus = await _supabaseService.unassignBusFromRoute(busId);

      final updatedBuses = state.buses
          .map((bus) => bus.id == busId ? updatedBus : bus)
          .toList();

      state = state.copyWith(
        buses: updatedBuses,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> performMaintenance(String busId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedBus = await _supabaseService.performBusMaintenance(busId);

      final updatedBuses = state.buses
          .map((bus) => bus.id == busId ? updatedBus : bus)
          .toList();

      state = state.copyWith(
        buses: updatedBuses,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Bus? getBusById(String busId) {
    try {
      return state.buses.firstWhere((bus) => bus.id == busId);
    } catch (e) {
      return null;
    }
  }

  List<Bus> getActiveBuses() {
    return state.buses.where((bus) => bus.isActive).toList();
  }

  List<Bus> getBusesByBranch(String branchId) {
    return state.buses
        .where((bus) => bus.branchId == branchId && bus.isActive)
        .toList();
  }

  List<Bus> getBusesByRoute(String routeId) {
    return state.buses
        .where((bus) => bus.currentRouteId == routeId && bus.isActive)
        .toList();
  }

  List<Bus> getMaintenanceNeededBuses() {
    return state.buses.where((bus) => bus.needsMaintenance).toList();
  }

  List<Bus> getPassengerBuses() {
    return state.buses
        .where((bus) => bus.isPassengerBus && bus.isActive)
        .toList();
  }

  List<Bus> getCargoBuses() {
    return state.buses
        .where((bus) => bus.isCargoBus && bus.isActive)
        .toList();
  }

  List<Bus> getHybridBuses() {
    return state.buses
        .where((bus) => bus.isHybrid && bus.isActive)
        .toList();
  }

  int getTotalPassengerCapacity() {
    return getActiveBuses()
        .fold(0, (sum, bus) => sum + bus.passengerCapacity);
  }

  int getTotalCargoCapacity() {
    return getActiveBuses()
        .fold(0, (sum, bus) => sum + bus.cargoCapacityKg);
  }

  int getTotalBusesByStatus(BusStatus status) {
    return state.buses.where((bus) => bus.status == status).length;
  }

  double getAverageFuelEfficiency() {
    final activeBuses = getActiveBuses();
    if (activeBuses.isEmpty) return 0.0;

    final totalEfficiency = activeBuses
        .fold(0.0, (sum, bus) => sum + bus.fuelEfficiency);
    return totalEfficiency / activeBuses.length;
  }

  void refreshBuses() {
    loadBuses();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final busProvider = StateNotifierProvider<BusNotifier, BusState>((ref) {
  return BusNotifier(ref.read(supabaseServiceProvider));
});

final busesProvider = Provider<List<Bus>>((ref) {
  return ref.watch(busProvider).buses;
});

final activeBusesProvider = Provider<List<Bus>>((ref) {
  return ref.read(busProvider).getActiveBuses();
});

final maintenanceNeededBusesProvider = Provider<List<Bus>>((ref) {
  return ref.read(busProvider).getMaintenanceNeededBuses();
});