import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

enum MediaType { image, video }

enum EntityType { bus, route, branch }

@JsonSerializable()
@HiveType(typeId: 8)
class MediaAsset extends Equatable {
  @JsonKey(name: 'id')
  @HiveField(0)
  final String id;

  @JsonKey(name: 'entity_type')
  @HiveField(1)
  final EntityType entityType;

  @JsonKey(name: 'entity_id')
  @HiveField(2)
  final String entityId;

  @JsonKey(name: 'asset_type')
  @HiveField(3)
  final MediaType assetType;

  @JsonKey(name: 'file_name')
  @HiveField(4)
  final String fileName;

  @JsonKey(name: 'storage_path')
  @HiveField(5)
  final String storagePath;

  @JsonKey(name: 'url')
  @HiveField(6)
  final String url;

  @JsonKey(name: 'thumbnail_url')
  @HiveField(7)
  final String? thumbnailUrl;

  @JsonKey(name: 'file_size_bytes')
  @HiveField(8)
  final int fileSizeBytes;

  @JsonKey(name: 'mime_type')
  @HiveField(9)
  final String mimeType;

  @JsonKey(name: 'metadata')
  @HiveField(10)
  final Map<String, dynamic>? metadata;

  @JsonKey(name: 'is_primary')
  @HiveField(11)
  final bool isPrimary;

  @JsonKey(name: 'created_at')
  @HiveField(12)
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  @HiveField(13)
  final DateTime updatedAt;

  const MediaAsset({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.assetType,
    required this.fileName,
    required this.storagePath,
    required this.url,
    this.thumbnailUrl,
    required this.fileSizeBytes,
    required this.mimeType,
    this.metadata,
    this.isPrimary = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MediaAsset.fromJson(Map<String, dynamic> json) => _$MediaAssetFromJson(json);

  Map<String, dynamic> toJson() => _$MediaAssetToJson(this);

  MediaAsset copyWith({
    String? id,
    EntityType? entityType,
    String? entityId,
    MediaType? assetType,
    String? fileName,
    String? storagePath,
    String? url,
    String? thumbnailUrl,
    int? fileSizeBytes,
    String? mimeType,
    Map<String, dynamic>? metadata,
    bool? isPrimary,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MediaAsset(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      assetType: assetType ?? this.assetType,
      fileName: fileName ?? this.fileName,
      storagePath: storagePath ?? this.storagePath,
      url: url ?? this.url,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      mimeType: mimeType ?? this.mimeType,
      metadata: metadata ?? this.metadata,
      isPrimary: isPrimary ?? this.isPrimary,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isImage => assetType == MediaType.image;

  bool get isVideo => assetType == MediaType.video;

  bool get hasThumbnail => thumbnailUrl != null && thumbnailUrl!.isNotEmpty;

  bool get isLargeFile => fileSizeBytes > 5 * 1024 * 1024;

  String get fileSizeFormatted {
    if (fileSizeBytes < 1024) {
      return '${fileSizeBytes}B';
    } else if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)}KB';
    } else if (fileSizeBytes < 1024 * 1024 * 1024) {
      return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    } else {
      return '${(fileSizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
    }
  }

  String get entityTypeDisplay {
    switch (entityType) {
      case EntityType.bus:
        return 'Bus';
      case EntityType.route:
        return 'Route';
      case EntityType.branch:
        return 'Branch';
    }
  }

  String get assetTypeDisplay {
    switch (assetType) {
      case MediaType.image:
        return 'Image';
      case MediaType.video:
        return 'Video';
    }
  }

  String get displayUrl {
    if (hasThumbnail) return thumbnailUrl!;
    return url;
  }

  String? get previewUrl {
    if (isVideo) return thumbnailUrl;
    return url;
  }

  bool get isValidUrl {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> get displayMetadata {
    final meta = <String, dynamic>{};
    meta['file_size'] = fileSizeFormatted;
    meta['mime_type'] = mimeType;
    meta['entity_type'] = entityTypeDisplay;
    meta['asset_type'] = assetTypeDisplay;
    meta['is_primary'] = isPrimary;
    if (metadata != null) {
      meta.addAll(metadata!);
    }
    return meta;
  }

  @override
  List<Object?> get props => [
        id,
        entityType,
        entityId,
        assetType,
        fileName,
        storagePath,
        url,
        thumbnailUrl,
        fileSizeBytes,
        mimeType,
        metadata,
        isPrimary,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'MediaAsset(id: $id, type: $assetTypeDisplay, entity: $entityTypeDisplay, size: $fileSizeFormatted)';
  }
}