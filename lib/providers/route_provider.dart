import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/route_model.dart';
import '../services/supabase_service.dart';

class RouteState {
  final List<RouteModel> routes;
  final bool isLoading;
  final String? error;

  const RouteState({
    this.routes = const [],
    this.isLoading = false,
    this.error,
  });

  RouteState copyWith({
    List<RouteModel>? routes,
    bool? isLoading,
    String? error,
  }) {
    return RouteState(
      routes: routes ?? this.routes,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class RouteNotifier extends StateNotifier<RouteState> {
  RouteNotifier(this._supabaseService) : super(const RouteState());

  final SupabaseService _supabaseService;

  Future<void> loadRoutes() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final routes = await _supabaseService.getUserRoutes(userId);

      state = state.copyWith(
        routes: routes,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createRoute({
    required String originBranchId,
    required String destinationBranchId,
    required String name,
    required int distanceKm,
    required int estimatedTimeMinutes,
    int difficultyLevel = 1,
    required int baseFare,
    int cargoFarePerKg = 0,
    List<String>? popularStops,
    String? mapImageUrl,
    String? videoPreviewUrl,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final route = await _supabaseService.createRoute(
        companyId: userId,
        originBranchId: originBranchId,
        destinationBranchId: destinationBranchId,
        name: name,
        distanceKm: distanceKm,
        estimatedTimeMinutes: estimatedTimeMinutes,
        difficultyLevel: difficultyLevel,
        baseFare: baseFare,
        cargoFarePerKg: cargoFarePerKg,
        popularStops: popularStops,
        mapImageUrl: mapImageUrl,
        videoPreviewUrl: videoPreviewUrl,
      );

      final updatedRoutes = [...state.routes, route];
      state = state.copyWith(
        routes: updatedRoutes,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateRoute({
    required String routeId,
    String? name,
    int? distanceKm,
    int? estimatedTimeMinutes,
    int? difficultyLevel,
    int? baseFare,
    int? cargoFarePerKg,
    List<String>? popularStops,
    String? mapImageUrl,
    String? videoPreviewUrl,
    bool? isActive,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedRoute = await _supabaseService.updateRoute(
        routeId: routeId,
        name: name,
        distanceKm: distanceKm,
        estimatedTimeMinutes: estimatedTimeMinutes,
        difficultyLevel: difficultyLevel,
        baseFare: baseFare,
        cargoFarePerKg: cargoFarePerKg,
        popularStops: popularStops,
        mapImageUrl: mapImageUrl,
        videoPreviewUrl: videoPreviewUrl,
        isActive: isActive,
      );

      final updatedRoutes = state.routes
          .map((route) => route.id == routeId ? updatedRoute : route)
          .toList();

      state = state.copyWith(
        routes: updatedRoutes,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteRoute(String routeId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _supabaseService.deleteRoute(routeId);

      final updatedRoutes = state.routes.where((route) => route.id != routeId).toList();

      state = state.copyWith(
        routes: updatedRoutes,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> activateRoute(String routeId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedRoute = await _supabaseService.activateRoute(routeId);

      final updatedRoutes = state.routes
          .map((route) => route.id == routeId ? updatedRoute : route)
          .toList();

      state = state.copyWith(
        routes: updatedRoutes,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deactivateRoute(String routeId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedRoute = await _supabaseService.deactivateRoute(routeId);

      final updatedRoutes = state.routes
          .map((route) => route.id == routeId ? updatedRoute : route)
          .toList();

      state = state.copyWith(
        routes: updatedRoutes,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  RouteModel? getRouteById(String routeId) {
    try {
      return state.routes.firstWhere((route) => route.id == routeId);
    } catch (e) {
      return null;
    }
  }

  List<RouteModel> getActiveRoutes() {
    return state.routes.where((route) => route.isActive).toList();
  }

  List<RouteModel> getRoutesByBranch(String branchId) {
    return state.routes
        .where((route) =>
            (route.originBranchId == branchId || route.destinationBranchId == branchId) &&
            route.isActive)
        .toList();
  }

  List<RouteModel> getShortRoutes() {
    return state.routes
        .where((route) => route.isShortRoute && route.isActive)
        .toList();
  }

  List<RouteModel> getMediumRoutes() {
    return state.routes
        .where((route) => route.isMediumRoute && route.isActive)
        .toList();
  }

  List<RouteModel> getLongRoutes() {
    return state.routes
        .where((route) => route.isLongRoute && route.isActive)
        .toList();
  }

  List<RouteModel> getEasyRoutes() {
    return state.routes
        .where((route) => route.isEasy && route.isActive)
        .toList();
  }

  List<RouteModel> getDifficultRoutes() {
    return state.routes
        .where((route) => route.isDifficult && route.isActive)
        .toList();
  }

  List<RouteModel> getCargoRoutes() {
    return state.routes
        .where((route) => route.supportsCargo && route.isActive)
        .toList();
  }

  List<RouteModel> getPassengerRoutes() {
    return state.routes.where((route) => route.isActive).toList();
  }

  int getTotalDistance() {
    return getActiveRoutes()
        .fold(0, (sum, route) => sum + route.distanceKm);
  }

  double getAverageDistance() {
    final activeRoutes = getActiveRoutes();
    if (activeRoutes.isEmpty) return 0.0;

    final totalDistance = getTotalDistance();
    return totalDistance / activeRoutes.length;
  }

  int getEstimatedTotalRevenue() {
    return getActiveRoutes()
        .fold(0, (sum, route) => sum + route.estimatedRevenuePerTrip);
  }

  double getAverageSpeed() {
    final activeRoutes = getActiveRoutes();
    if (activeRoutes.isEmpty) return 0.0;

    final totalSpeed = activeRoutes
        .fold(0.0, (sum, route) => sum + route.averageSpeed);
    return totalSpeed / activeRoutes.length;
  }

  void refreshRoutes() {
    loadRoutes();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final routeProvider = StateNotifierProvider<RouteNotifier, RouteState>((ref) {
  return RouteNotifier(ref.read(supabaseServiceProvider));
});

final routesProvider = Provider<List<RouteModel>>((ref) {
  return ref.watch(routeProvider).routes;
});

final activeRoutesProvider = Provider<List<RouteModel>>((ref) {
  return ref.read(routeProvider).getActiveRoutes();
});

final cargoRoutesProvider = Provider<List<RouteModel>>((ref) {
  return ref.read(routeProvider).getCargoRoutes();
});