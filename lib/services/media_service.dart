import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

import '../constants/app_constants.dart';
import '../models/media_asset.dart';
import 'supabase_service.dart';

class MediaService {
  MediaService._();

  static final MediaService _instance = MediaService._();
  static MediaService get instance => _instance;

  final ImagePicker _imagePicker = ImagePicker();
  final SupabaseService _supabaseService = SupabaseService.instance;

  Future<List<MediaAsset>?> pickImages({
    int maxImages = 5,
    bool allowMultiple = true,
  }) async {
    try {
      final List<XFile> images = allowMultiple
          ? await _imagePicker.pickMultiImage(
              imageQuality: 80,
              maxWidth: 1920,
              maxHeight: 1080,
            )
          : (await _imagePicker.pickImage(
              imageQuality: 80,
              maxWidth: 1920,
              maxHeight: 1080,
            )) != null
              ? [await _imagePicker.pickImage(
                  imageQuality: 80,
                  maxWidth: 1920,
                  maxHeight: 1080,
                )!]
              : [];

      if (images.isEmpty) return null;

      if (images.length > maxImages) {
        images = images.sublist(0, maxImages);
      }

      return await _processImages(images);
    } catch (e) {
      debugPrint('Error picking images: $e');
      return null;
    }
  }

  Future<MediaAsset?> pickVideo({Duration? maxDuration}) async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        maxDuration: maxDuration ?? const Duration(minutes: 2),
      );

      if (video == null) return null;

      return await _processVideo(video);
    } catch (e) {
      debugPrint('Error picking video: $e');
      return null;
    }
  }

  Future<String?> generateThumbnail(String videoPath) async {
    try {
      final VideoPlayerController controller = VideoPlayerController.file(File(videoPath));
      await controller.initialize();

      final thumbnail = await controller.videoPlayer.getThumbnail();

      if (thumbnail == null) return null;

      final directory = await getTemporaryDirectory();
      final thumbnailPath = path.join(
        directory.path,
        'thumbnail_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      final file = File(thumbnailPath);
      await file.writeAsBytes(Uint8List.fromList(thumbnail)));

      await controller.dispose();

      return thumbnailPath;
    } catch (e) {
      debugPrint('Error generating thumbnail: $e');
      return null;
    }
  }

  Future<String?> createVideoPreview(String videoPath) async {
    try {
      final VideoPlayerController controller = VideoPlayerController.file(File(videoPath));
      await controller.initialize();

      final duration = controller.value.duration;
      final previewDuration = Duration(
        seconds: duration.inSeconds > AppConstants.videoPreviewDurationSeconds
            ? AppConstants.videoPreviewDurationSeconds
            : duration.inSeconds ~/ 2,
      );

      final thumbnailPath = await generateThumbnail(videoPath);
      if (thumbnailPath == null) return null;

      await controller.dispose();

      return thumbnailPath;
    } catch (e) {
      debugPrint('Error creating video preview: $e');
      return null;
    }
  }

  Future<void> optimizeImage(String filePath) async {
    try {
      final file = File(filePath);
      final fileSize = await file.length();

      if (fileSize > 5 * 1024 * 1024) {
        debugPrint('Image too large for optimization');
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final optimizedPath = path.join(
        tempDir.path,
        'optimized_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      await file.copy(optimizedPath);
      await file.delete();
      await File(optimizedPath).rename(filePath);
    } catch (e) {
      debugPrint('Error optimizing image: $e');
    }
  }

  Future<bool> validateFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return false;

      final fileSize = await file.length();
      final maxSizeBytes = AppConstants.maxFileSizeMB * 1024 * 1024;

      if (fileSize > maxSizeBytes) {
        debugPrint('File size exceeds maximum allowed size');
        return false;
      }

      final fileExtension = path.extension(filePath).toLowerCase();
      final allSupportedFormats = [
        ...AppConstants.supportedImageFormats,
        ...AppConstants.supportedVideoFormats,
      ];

      if (!allSupportedFormats.contains(fileExtension.substring(1))) {
        debugPrint('Unsupported file format: $fileExtension');
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('Error validating file: $e');
      return false;
    }
  }

  Future<void> cleanupTempFiles() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final files = await tempDir.list().toList();

      for (final file in files) {
        if (file is File &&
            (file.path.contains('thumbnail_') || file.path.contains('optimized_'))) {
          try {
            await file.delete();
          } catch (e) {
            debugPrint('Error deleting temp file: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('Error cleaning up temp files: $e');
    }
  }

  Future<String?> uploadToSupabase({
    required String userId,
    required EntityType entityType,
    required String entityId,
    required String filePath,
    String? fileName,
    bool isPrimary = false,
  }) async {
    try {
      final isValid = await validateFile(filePath);
      if (!isValid) return null;

      final finalFileName = fileName ?? path.basename(filePath);
      final fileExtension = path.extension(filePath).toLowerCase();

      if (AppConstants.supportedImageFormats.contains(fileExtension.substring(1))) {
        await optimizeImage(filePath);
      }

      final mediaAsset = await _supabaseService.uploadMedia(
        userId: userId,
        entityType: entityType,
        entityId: entityId,
        assetType: AppConstants.supportedImageFormats.contains(fileExtension.substring(1))
            ? MediaType.image
            : MediaType.video,
        filePath: filePath,
        fileName: finalFileName,
        isPrimary: isPrimary,
      );

      await cleanupTempFiles();

      return mediaAsset.url;
    } catch (e) {
      debugPrint('Error uploading to Supabase: $e');
      return null;
    }
  }

  Future<void> deleteMedia(String mediaId) async {
    try {
      await _supabaseService.deleteMedia(mediaId);
    } catch (e) {
      debugPrint('Error deleting media: $e');
    }
  }

  Future<void> setPrimaryMedia(String mediaId) async {
    try {
      await _supabaseService.setPrimaryMedia(mediaId);
    } catch (e) {
      debugPrint('Error setting primary media: $e');
    }
  }

  Future<MediaAsset?> getPrimaryMedia(
    EntityType entityType,
    String entityId,
  ) async {
    try {
      final assets = await _supabaseService.getUserMediaAssets('current_user');

      try {
        return assets.firstWhere((asset) =>
            asset.entityType == entityType &&
            asset.entityId == entityId &&
            asset.isPrimary);
      } catch (e) {
        return null;
      }
    } catch (e) {
      debugPrint('Error getting primary media: $e');
      return null;
    }
  }

  Future<List<MediaAsset>> getMediaAssets(
    EntityType entityType,
    String entityId, {
    MediaType? type,
  }) async {
    try {
      final assets = await _supabaseService.getUserMediaAssets('current_user');

      var filteredAssets = assets.where((asset) =>
          asset.entityType == entityType && asset.entityId == entityId);

      if (type != null) {
        filteredAssets = filteredAssets.where((asset) => asset.assetType == type);
      }

      return filteredAssets.toList();
    } catch (e) {
      debugPrint('Error getting media assets: $e');
      return [];
    }
  }

  Future<List<MediaAsset>> _processImages(List<XFile> images) async {
    final mediaAssets = <MediaAsset>[];

    for (final image in images) {
      final isValid = await validateFile(image.path);
      if (!isValid) continue;

      final optimizedPath = await _optimizeImageForUpload(image.path);

      final asset = MediaAsset(
        id: '',
        entityType: EntityType.bus,
        entityId: '',
        assetType: MediaType.image,
        fileName: path.basename(image.path),
        storagePath: '',
        url: image.path,
        thumbnailUrl: optimizedPath,
        fileSizeBytes: await File(image.path).length(),
        mimeType: _getMimeType(path.extension(image.path)),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      mediaAssets.add(asset);
    }

    return mediaAssets;
  }

  Future<MediaAsset?> _processVideo(XFile video) async {
    final isValid = await validateFile(video.path);
    if (!isValid) return null;

    final thumbnailPath = await generateThumbnail(video.path);

    return MediaAsset(
      id: '',
      entityType: EntityType.bus,
      entityId: '',
      assetType: MediaType.video,
      fileName: path.basename(video.path),
      storagePath: '',
      url: video.path,
      thumbnailUrl: thumbnailPath,
      fileSizeBytes: await File(video.path).length(),
      mimeType: _getMimeType(path.extension(video.path)),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  Future<String> _optimizeImageForUpload(String imagePath) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final optimizedPath = path.join(
        tempDir.path,
        'thumbnail_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      final file = File(imagePath);
      final fileSize = await file.length();

      if (fileSize > 1024 * 1024) {
        await _compressImage(imagePath, optimizedPath, quality: 70);
      } else {
        await file.copy(optimizedPath);
      }

      return optimizedPath;
    } catch (e) {
      debugPrint('Error optimizing image: $e');
      return imagePath;
    }
  }

  Future<void> _compressImage(String inputPath, String outputPath,
      {int quality = 80}) async {
    try {
      await File(inputPath).copy(outputPath);
    } catch (e) {
      debugPrint('Error compressing image: $e');
    }
  }

  String _getMimeType(String fileExtension) {
    final mimeTypes = {
      '.jpg': 'image/jpeg',
      '.jpeg': 'image/jpeg',
      '.png': 'image/png',
      '.webp': 'image/webp',
      '.mp4': 'video/mp4',
      '.mov': 'video/quicktime',
      '.avi': 'video/x-msvideo',
    };

    return mimeTypes[fileExtension.toLowerCase()] ?? 'application/octet-stream';
  }

  bool isVideoFile(String filePath) {
    final extension = path.extension(filePath).toLowerCase();
    return AppConstants.supportedVideoFormats.contains(extension.substring(1));
  }

  bool isImageFile(String filePath) {
    final extension = path.extension(filePath).toLowerCase();
    return AppConstants.supportedImageFormats.contains(extension.substring(1));
  }

  String getDisplayUrl(MediaAsset asset) {
    if (asset.hasThumbnail) {
      return asset.thumbnailUrl!;
    }
    return asset.url;
  }
}