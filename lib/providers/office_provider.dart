import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/branch.dart';
import '../models/company.dart';
import '../services/supabase_service.dart';

class OfficeState {
  final List<Branch> branches;
  final Company? company;
  final bool isLoading;
  final String? error;

  const OfficeState({
    this.branches = const [],
    this.company,
    this.isLoading = false,
    this.error,
  });

  OfficeState copyWith({
    List<Branch>? branches,
    Company? company,
    bool? isLoading,
    String? error,
  }) {
    return OfficeState(
      branches: branches ?? this.branches,
      company: company ?? this.company,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class OfficeNotifier extends StateNotifier<OfficeState> {
  OfficeNotifier(this._supabaseService) : super(const OfficeState());

  final SupabaseService _supabaseService;

  Future<void> loadOffices() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final company = await _supabaseService.getUserCompany(userId);
      final branches = await _supabaseService.getCompanyBranches(company.id);

      state = state.copyWith(
        company: company,
        branches: branches,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createOffice({
    required String name,
    required String city,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    if (state.company == null) {
      throw Exception('No company loaded');
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final branch = await _supabaseService.createBranch(
        companyId: state.company!.id,
        name: name,
        city: city,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );

      final updatedBranches = [...state.branches, branch];
      state = state.copyWith(
        branches: updatedBranches,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateOffice({
    required String branchId,
    String? name,
    String? city,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedBranch = await _supabaseService.updateBranch(
        branchId: branchId,
        name: name,
        city: city,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );

      final updatedBranches = state.branches
          .map((branch) => branch.id == branchId ? updatedBranch : branch)
          .toList();

      state = state.copyWith(
        branches: updatedBranches,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteOffice(String branchId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _supabaseService.deleteBranch(branchId);

      final updatedBranches =
          state.branches.where((branch) => branch.id != branchId).toList();

      state = state.copyWith(
        branches: updatedBranches,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> upgradeOffice(String branchId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final upgradedBranch = await _supabaseService.upgradeBranch(branchId);

      final updatedBranches = state.branches
          .map((branch) => branch.id == branchId ? upgradedBranch : branch)
          .toList();

      state = state.copyWith(
        branches: updatedBranches,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> setHeadquarters(String branchId) async {
    if (state.company == null) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      await _supabaseService.setCompanyHeadquarters(
        state.company!.id,
        branchId,
      );

      final updatedBranches = state.branches.map((branch) {
        return branch.copyWith(
          isHeadquarters: branch.id == branchId,
        );
      }).toList();

      final updatedCompany = state.company!.copyWith(
        headquartersId: branchId,
      );

      state = state.copyWith(
        branches: updatedBranches,
        company: updatedCompany,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Branch? getOfficeById(String branchId) {
    try {
      return state.branches.firstWhere((branch) => branch.id == branchId);
    } catch (e) {
      return null;
    }
  }

  Branch? getHeadquarters() {
    try {
      return state.branches.firstWhere((branch) => branch.isHeadquarters);
    } catch (e) {
      return null;
    }
  }

  List<Branch> getActiveOffices() {
    return state.branches.where((branch) => branch.isActive).toList();
  }

  int getTotalCapacity() {
    return state.branches.fold(0, (sum, branch) => sum + branch.capacity);
  }

  int getTotalDailyRevenue() {
    return state.branches.fold(0, (sum, branch) => sum + branch.dailyRevenue);
  }

  void refreshOffices() {
    loadOffices();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final officeProvider = StateNotifierProvider<OfficeNotifier, OfficeState>((ref) {
  return OfficeNotifier(ref.read(supabaseServiceProvider));
});

final branchesProvider = Provider<List<Branch>>((ref) {
  return ref.watch(officeProvider).branches;
});

final companyProvider = Provider<Company?>((ref) {
  return ref.watch(officeProvider).company;
});

final headquartersProvider = Provider<Branch?>((ref) {
  return ref.read(officeProvider).getHeadquarters();
});