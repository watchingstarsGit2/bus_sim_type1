import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/media_asset.dart';
import '../services/supabase_service.dart';

class MediaState {
  final List<MediaAsset> mediaAssets;
  final bool isLoading;
  final bool isUploading;
  final String? error;

  const MediaState({
    this.mediaAssets = const [],
    this.isLoading = false,
    this.isUploading = false,
    this.error,
  });

  MediaState copyWith({
    List<MediaAsset>? mediaAssets,
    bool? isLoading,
    bool? isUploading,
    String? error,
  }) {
    return MediaState(
      mediaAssets: mediaAssets ?? this.mediaAssets,
      isLoading: isLoading ?? this.isLoading,
      isUploading: isUploading ?? this.isUploading,
      error: error ?? this.error,
    );
  }
}

class MediaNotifier extends StateNotifier<MediaState> {
  MediaNotifier(this._supabaseService) : super(const MediaState());

  final SupabaseService _supabaseService;

  Future<void> loadMediaAssets() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final mediaAssets = await _supabaseService.getUserMediaAssets(userId);

      state = state.copyWith(
        mediaAssets: mediaAssets,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> uploadMedia({
    required EntityType entityType,
    required String entityId,
    required MediaType assetType,
    required String filePath,
    required String fileName,
    bool isPrimary = false,
  }) async {
    state = state.copyWith(isUploading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final mediaAsset = await _supabaseService.uploadMedia(
        userId: userId,
        entityType: entityType,
        entityId: entityId,
        assetType: assetType,
        filePath: filePath,
        fileName: fileName,
        isPrimary: isPrimary,
      );

      final updatedMediaAssets = [...state.mediaAssets, mediaAsset];

      state = state.copyWith(
        mediaAssets: updatedMediaAssets,
        isUploading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteMedia(String mediaId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _supabaseService.deleteMedia(mediaId);

      final updatedMediaAssets = state.mediaAssets
          .where((asset) => asset.id != mediaId)
          .toList();

      state = state.copyWith(
        mediaAssets: updatedMediaAssets,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> setPrimaryMedia(String mediaId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _supabaseService.setPrimaryMedia(mediaId);

      final updatedMediaAssets = state.mediaAssets.map((asset) {
        return asset.copyWith(
          isPrimary: asset.id == mediaId,
        );
      }).toList();

      state = state.copyWith(
        mediaAssets: updatedMediaAssets,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateMediaMetadata({
    required String mediaId,
    required Map<String, dynamic> metadata,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedMediaAsset =
          await _supabaseService.updateMediaMetadata(mediaId, metadata);

      final updatedMediaAssets = state.mediaAssets
          .map((asset) => asset.id == mediaId ? updatedMediaAsset : asset)
          .toList();

      state = state.copyWith(
        mediaAssets: updatedMediaAssets,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  MediaAsset? getMediaById(String mediaId) {
    try {
      return state.mediaAssets.firstWhere((asset) => asset.id == mediaId);
    } catch (e) {
      return null;
    }
  }

  List<MediaAsset> getMediaByEntity(EntityType entityType, String entityId) {
    return state.mediaAssets
        .where((asset) =>
            asset.entityType == entityType && asset.entityId == entityId)
        .toList();
  }

  List<MediaAsset> getImagesByEntity(EntityType entityType, String entityId) {
    return state.mediaAssets
        .where((asset) =>
            asset.entityType == entityType &&
            asset.entityId == entityId &&
            asset.isImage)
        .toList();
  }

  List<MediaAsset> getVideosByEntity(EntityType entityType, String entityId) {
    return state.mediaAssets
        .where((asset) =>
            asset.entityType == entityType &&
            asset.entityId == entityId &&
            asset.isVideo)
        .toList();
  }

  MediaAsset? getPrimaryMedia(EntityType entityType, String entityId) {
    try {
      return state.mediaAssets.firstWhere((asset) =>
          asset.entityType == entityType &&
          asset.entityId == entityId &&
          asset.isPrimary);
    } catch (e) {
      return null;
    }
  }

  List<MediaAsset> getAllImages() {
    return state.mediaAssets.where((asset) => asset.isImage).toList();
  }

  List<MediaAsset> getAllVideos() {
    return state.mediaAssets.where((asset) => asset.isVideo).toList();
  }

  List<MediaAsset> getBusMedia() {
    return state.mediaAssets
        .where((asset) => asset.entityType == EntityType.bus)
        .toList();
  }

  List<MediaAsset> getRouteMedia() {
    return state.mediaAssets
        .where((asset) => asset.entityType == EntityType.route)
        .toList();
  }

  List<MediaAsset> getBranchMedia() {
    return state.mediaAssets
        .where((asset) => asset.entityType == EntityType.branch)
        .toList();
  }

  List<MediaAsset> getLargeFiles() {
    return state.mediaAssets.where((asset) => asset.isLargeFile).toList();
  }

  int getTotalMediaSize() {
    return state.mediaAssets
        .fold(0, (sum, asset) => sum + asset.fileSizeBytes);
  }

  double getTotalMediaSizeMB() {
    final totalBytes = getTotalMediaSize();
    return totalBytes / (1024 * 1024);
  }

  int getMediaCountByType(MediaType type) {
    return state.mediaAssets
        .where((asset) => asset.assetType == type)
        .length;
  }

  int getMediaCountByEntity(EntityType entityType) {
    return state.mediaAssets
        .where((asset) => asset.entityType == entityType)
        .length;
  }

  void refreshMediaAssets() {
    loadMediaAssets();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final mediaProvider = StateNotifierProvider<MediaNotifier, MediaState>((ref) {
  return MediaNotifier(ref.read(supabaseServiceProvider));
});

final mediaAssetsProvider = Provider<List<MediaAsset>>((ref) {
  return ref.watch(mediaProvider).mediaAssets;
});

final imagesProvider = Provider<List<MediaAsset>>((ref) {
  return ref.read(mediaProvider).getAllImages();
});

final videosProvider = Provider<List<MediaAsset>>((ref) {
  return ref.read(mediaProvider).getAllVideos();
});