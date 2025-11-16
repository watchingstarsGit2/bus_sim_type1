import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/booking.dart';
import '../models/branch.dart';
import '../models/bus.dart';
import '../models/company.dart';
import '../models/media_asset.dart';
import '../models/route_model.dart';
import '../models/schedule.dart';
import '../models/transaction.dart';
import '../models/user.dart';

class SupabaseService {
  SupabaseService._();

  static final SupabaseService _instance = SupabaseService._();
  static SupabaseService get instance => _instance;

  final client = Supabase.instance.client;

  Future<AuthResponse> signIn(String email, String password) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp(String email, String password) async {
    return await client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  Future<User> createUserProfile(
    String userId,
    String email,
    String displayName,
  ) async {
    final userData = {
      'id': userId,
      'email': email,
      'display_name': displayName,
      'bbucks_balance': 5000,
      'level': 1,
      'total_revenue': 0,
      'is_active': true,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    final response = await client
        .from('users')
        .insert(userData)
        .select()
        .single();

    return User.fromJson(response);
  }

  Future<User> getUserProfile(String userId) async {
    final response = await client
        .from('users')
        .select()
        .eq('id', userId)
        .single();

    return User.fromJson(response);
  }

  Future<User> updateUserProfile(
    String userId, {
    String? displayName,
    String? username,
    String? avatarUrl,
  }) async {
    final updateData = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (displayName != null) updateData['display_name'] = displayName;
    if (username != null) updateData['username'] = username;
    if (avatarUrl != null) updateData['avatar_url'] = avatarUrl;

    final response = await client
        .from('users')
        .update(updateData)
        .eq('id', userId)
        .select()
        .single();

    return User.fromJson(response);
  }

  Future<void> updateUserBalance(String userId, int amountChange) async {
    await client.rpc('update_user_balance', params: {
      'p_user_id': userId,
      'p_amount_change': amountChange,
    });
  }

  Future<Company> getUserCompany(String userId) async {
    final response = await client
        .from('companies')
        .select()
        .eq('owner_id', userId)
        .single();

    return Company.fromJson(response);
  }

  Future<List<Branch>> getCompanyBranches(String companyId) async {
    final response = await client
        .from('branches')
        .select()
        .eq('company_id', companyId)
        .order('created_at');

    return (response as List)
        .map((json) => Branch.fromJson(json))
        .toList();
  }

  Future<Branch> createBranch({
    required String companyId,
    required String name,
    required String city,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    final branchData = {
      'id': const Uuid().v4(),
      'company_id': companyId,
      'name': name,
      'city': city,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'capacity': 50,
      'level': 1,
      'upgrade_cost': 1000,
      'daily_revenue': 0,
      'total_revenue': 0,
      'is_headquarters': false,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    final response = await client
        .from('branches')
        .insert(branchData)
        .select()
        .single();

    return Branch.fromJson(response);
  }

  Future<Branch> updateBranch({
    required String branchId,
    String? name,
    String? city,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    final updateData = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (name != null) updateData['name'] = name;
    if (city != null) updateData['city'] = city;
    if (address != null) updateData['address'] = address;
    if (latitude != null) updateData['latitude'] = latitude;
    if (longitude != null) updateData['longitude'] = longitude;

    final response = await client
        .from('branches')
        .update(updateData)
        .eq('id', branchId)
        .select()
        .single();

    return Branch.fromJson(response);
  }

  Future<void> deleteBranch(String branchId) async {
    await client.from('branches').delete().eq('id', branchId);
  }

  Future<Branch> upgradeBranch(String branchId) async {
    final response = await client
        .from('branches')
        .update({
          'level': client.rpc('increment', params: {'p_val': 1}),
          'capacity': client.rpc('increment', params: {'p_val': 25}),
          'upgrade_cost': client.rpc('multiply', params: {'p_val': 1.5}),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', branchId)
        .select()
        .single();

    return Branch.fromJson(response);
  }

  Future<void> setCompanyHeadquarters(String companyId, String branchId) async {
    await client
        .from('companies')
        .update({
          'headquarters_id': branchId,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', companyId);

    await client
        .from('branches')
        .update({'is_headquarters': false})
        .eq('company_id', companyId);

    await client
        .from('branches')
        .update({'is_headquarters': true})
        .eq('id', branchId);
  }

  Future<List<Bus>> getUserBuses(String userId) async {
    final response = await client
        .from('buses')
        .select()
        .eq('company_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Bus.fromJson(json))
        .toList();
  }

  Future<Bus> createBus({
    required String companyId,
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
    final busData = {
      'id': const Uuid().v4(),
      'company_id': companyId,
      'branch_id': branchId,
      'model': model,
      'license_plate': licensePlate,
      'passenger_capacity': passengerCapacity,
      'cargo_capacity_kg': cargoCapacityKg,
      'purchase_cost': purchaseCost,
      'maintenance_cost': maintenanceCost,
      'fuel_efficiency': fuelEfficiency,
      'status': 'active',
      'image_url': imageUrl,
      'video_url': videoUrl,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    final response = await client
        .from('buses')
        .insert(busData)
        .select()
        .single();

    return Bus.fromJson(response);
  }

  Future<Bus> updateBus({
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
    final updateData = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (model != null) updateData['model'] = model;
    if (licensePlate != null) updateData['license_plate'] = licensePlate;
    if (passengerCapacity != null) updateData['passenger_capacity'] = passengerCapacity;
    if (cargoCapacityKg != null) updateData['cargo_capacity_kg'] = cargoCapacityKg;
    if (maintenanceCost != null) updateData['maintenance_cost'] = maintenanceCost;
    if (fuelEfficiency != null) updateData['fuel_efficiency'] = fuelEfficiency;
    if (branchId != null) updateData['branch_id'] = branchId;
    if (imageUrl != null) updateData['image_url'] = imageUrl;
    if (videoUrl != null) updateData['video_url'] = videoUrl;

    final response = await client
        .from('buses')
        .update(updateData)
        .eq('id', busId)
        .select()
        .single();

    return Bus.fromJson(response);
  }

  Future<void> deleteBus(String busId) async {
    await client.from('buses').delete().eq('id', busId);
  }

  Future<Bus> assignBusToRoute(String busId, String routeId) async {
    final response = await client
        .from('buses')
        .update({
          'current_route_id': routeId,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', busId)
        .select()
        .single();

    return Bus.fromJson(response);
  }

  Future<Bus> unassignBusFromRoute(String busId) async {
    final response = await client
        .from('buses')
        .update({
          'current_route_id': null,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', busId)
        .select()
        .single();

    return Bus.fromJson(response);
  }

  Future<Bus> performBusMaintenance(String busId) async {
    final now = DateTime.now();
    final response = await client
        .from('buses')
        .update({
          'status': 'maintenance',
          'maintenance_last_at': now.toIso8601String(),
          'maintenance_next_at': now.add(const Duration(days: 30)).toIso8601String(),
          'updated_at': now.toIso8601String(),
        })
        .eq('id', busId)
        .select()
        .single();

    return Bus.fromJson(response);
  }

  Future<List<RouteModel>> getUserRoutes(String userId) async {
    final response = await client
        .from('routes')
        .select()
        .eq('company_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => RouteModel.fromJson(json))
        .toList();
  }

  Future<RouteModel> getRouteById(String routeId) async {
    final response = await client
        .from('routes')
        .select()
        .eq('id', routeId)
        .single();

    return RouteModel.fromJson(response);
  }

  Future<RouteModel> createRoute({
    required String companyId,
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
    final routeData = {
      'id': const Uuid().v4(),
      'company_id': companyId,
      'origin_branch_id': originBranchId,
      'destination_branch_id': destinationBranchId,
      'name': name,
      'distance_km': distanceKm,
      'estimated_time_minutes': estimatedTimeMinutes,
      'difficulty_level': difficultyLevel,
      'base_fare': baseFare,
      'cargo_fare_per_kg': cargoFarePerKg,
      'popular_stops': popularStops,
      'map_image_url': mapImageUrl,
      'video_preview_url': videoPreviewUrl,
      'is_active': true,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    final response = await client
        .from('routes')
        .insert(routeData)
        .select()
        .single();

    return RouteModel.fromJson(response);
  }

  Future<RouteModel> updateRoute({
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
    final updateData = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (name != null) updateData['name'] = name;
    if (distanceKm != null) updateData['distance_km'] = distanceKm;
    if (estimatedTimeMinutes != null) updateData['estimated_time_minutes'] = estimatedTimeMinutes;
    if (difficultyLevel != null) updateData['difficulty_level'] = difficultyLevel;
    if (baseFare != null) updateData['base_fare'] = baseFare;
    if (cargoFarePerKg != null) updateData['cargo_fare_per_kg'] = cargoFarePerKg;
    if (popularStops != null) updateData['popular_stops'] = popularStops;
    if (mapImageUrl != null) updateData['map_image_url'] = mapImageUrl;
    if (videoPreviewUrl != null) updateData['video_preview_url'] = videoPreviewUrl;
    if (isActive != null) updateData['is_active'] = isActive;

    final response = await client
        .from('routes')
        .update(updateData)
        .eq('id', routeId)
        .select()
        .single();

    return RouteModel.fromJson(response);
  }

  Future<void> deleteRoute(String routeId) async {
    await client.from('routes').delete().eq('id', routeId);
  }

  Future<RouteModel> activateRoute(String routeId) async {
    final response = await client
        .from('routes')
        .update({
          'is_active': true,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', routeId)
        .select()
        .single();

    return RouteModel.fromJson(response);
  }

  Future<RouteModel> deactivateRoute(String routeId) async {
    final response = await client
        .from('routes')
        .update({
          'is_active': false,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', routeId)
        .select()
        .single();

    return RouteModel.fromJson(response);
  }

  Future<List<Booking>> getUserBookings(String userId) async {
    final response = await client
        .from('bookings')
        .select('*, routes(*)')
        .eq('passenger_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Booking.fromJson(json))
        .toList();
  }

  Future<Booking> createBooking({
    required String routeId,
    required String scheduleId,
    String? passengerId,
    required BookingType bookingType,
    int passengerCount = 0,
    int cargoWeightKg = 0,
    required int totalFare,
    required Map<String, dynamic> contactInfo,
    String? specialRequirements,
  }) async {
    final bookingData = {
      'id': const Uuid().v4(),
      'route_id': routeId,
      'schedule_id': scheduleId,
      'passenger_id': passengerId,
      'booking_type': bookingType.name,
      'passenger_count': passengerCount,
      'cargo_weight_kg': cargoWeightKg,
      'total_fare': totalFare,
      'status': 'pending',
      'booking_reference': _generateBookingReference(),
      'contact_info': contactInfo,
      'special_requirements': specialRequirements,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    final response = await client
        .from('bookings')
        .insert(bookingData)
        .select()
        .single();

    return Booking.fromJson(response);
  }

  Future<Booking> confirmBooking(String bookingId) async {
    final response = await client
        .from('bookings')
        .update({
          'status': 'confirmed',
          'confirmed_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId)
        .select()
        .single();

    return Booking.fromJson(response);
  }

  Future<Booking> startBooking(String bookingId) async {
    final response = await client
        .from('bookings')
        .update({
          'status': 'in_progress',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId)
        .select()
        .single();

    return Booking.fromJson(response);
  }

  Future<Booking> completeBooking(String bookingId) async {
    final response = await client
        .from('bookings')
        .update({
          'status': 'completed',
          'completed_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId)
        .select()
        .single();

    return Booking.fromJson(response);
  }

  Future<Booking> cancelBooking(String bookingId, String reason) async {
    final response = await client
        .from('bookings')
        .update({
          'status': 'cancelled',
          'cancelled_at': DateTime.now().toIso8601String(),
          'special_requirements': reason,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId)
        .select()
        .single();

    return Booking.fromJson(response);
  }

  Future<List<Transaction>> getUserTransactions(
    String userId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await client
        .from('transactions')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return (response as List)
        .map((json) => Transaction.fromJson(json))
        .toList();
  }

  Future<Transaction> createTransaction({
    required String userId,
    required String companyId,
    required int amount,
    required TransactionType type,
    required String category,
    required String description,
    String? referenceId,
    Map<String, dynamic>? metadata,
  }) async {
    final transactionData = {
      'id': const Uuid().v4(),
      'user_id': userId,
      'company_id': companyId,
      'amount': amount,
      'type': type.name,
      'category': category,
      'description': description,
      'reference_id': referenceId,
      'metadata': metadata,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    final response = await client
        .from('transactions')
        .insert(transactionData)
        .select()
        .single();

    return Transaction.fromJson(response);
  }

  Future<List<MediaAsset>> getUserMediaAssets(String userId) async {
    final response = await client
        .from('media_assets')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => MediaAsset.fromJson(json))
        .toList();
  }

  Future<MediaAsset> uploadMedia({
    required String userId,
    required EntityType entityType,
    required String entityId,
    required MediaType assetType,
    required String filePath,
    required String fileName,
    bool isPrimary = false,
  }) async {
    final file = File(filePath);
    final fileExtension = fileName.split('.').last.toLowerCase();
    final bucketName = _getBucketName(entityType);

    final storagePath = '$userId/$entityType/${const Uuid().v4()}.$fileExtension';

    final uploadResponse = await client.storage
        .from(bucketName)
        .upload(storagePath, file);

    if (uploadResponse.isEmpty) {
      throw Exception('Upload failed');
    }

    final publicUrl = client.storage.from(bucketName).getPublicUrl(storagePath);

    final mediaData = {
      'id': const Uuid().v4(),
      'entity_type': entityType.name,
      'entity_id': entityId,
      'asset_type': assetType.name,
      'file_name': fileName,
      'storage_path': storagePath,
      'url': publicUrl,
      'file_size_bytes': file.lengthSync(),
      'mime_type': _getMimeType(fileExtension),
      'is_primary': isPrimary,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    final response = await client
        .from('media_assets')
        .insert(mediaData)
        .select()
        .single();

    return MediaAsset.fromJson(response);
  }

  Future<void> deleteMedia(String mediaId) async {
    final mediaAsset = await getMediaAssetById(mediaId);

    if (mediaAsset != null) {
      final bucketName = _getBucketName(mediaAsset.entityType);
      await client.storage.from(bucketName).remove([mediaAsset.storagePath]);
    }

    await client.from('media_assets').delete().eq('id', mediaId);
  }

  Future<MediaAsset> setPrimaryMedia(String mediaId) async {
    final mediaAsset = await getMediaAssetById(mediaId);
    if (mediaAsset == null) {
      throw Exception('Media asset not found');
    }

    await client
        .from('media_assets')
        .update({'is_primary': false})
        .eq('entity_type', mediaAsset.entityType.name)
        .eq('entity_id', mediaAsset.entityId);

    final response = await client
        .from('media_assets')
        .update({'is_primary': true, 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', mediaId)
        .select()
        .single();

    return MediaAsset.fromJson(response);
  }

  Future<MediaAsset> updateMediaMetadata(
    String mediaId,
    Map<String, dynamic> metadata,
  ) async {
    final response = await client
        .from('media_assets')
        .update({
          'metadata': metadata,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', mediaId)
        .select()
        .single();

    return MediaAsset.fromJson(response);
  }

  Future<MediaAsset?> getMediaAssetById(String mediaId) async {
    try {
      final response = await client
          .from('media_assets')
          .select()
          .eq('id', mediaId)
          .single();

      return MediaAsset.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  String _generateBookingReference() {
    final chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    String reference = 'BB';

    for (int i = 0; i < 8; i++) {
      reference += chars[(random + i) % chars.length];
    }

    return reference;
  }

  String _getBucketName(EntityType entityType) {
    switch (entityType) {
      case EntityType.bus:
        return 'bus-images';
      case EntityType.route:
        return 'route-images';
      case EntityType.branch:
        return 'branch-images';
    }
  }

  String _getMimeType(String fileExtension) {
    final mimeTypes = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'webp': 'image/webp',
      'mp4': 'video/mp4',
      'mov': 'video/quicktime',
      'avi': 'video/x-msvideo',
    };

    return mimeTypes[fileExtension.toLowerCase()] ?? 'application/octet-stream';
  }
}

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService.instance;
});