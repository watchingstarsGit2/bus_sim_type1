import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:crypto/crypto.dart';

import '../constants/app_constants.dart';

class StorageService {
  StorageService._();

  static final StorageService _instance = StorageService._();
  static StorageService get instance => _instance;

  late final Box _userCacheBox;
  late final Box _mediaCacheBox;
  late final Box _settingsBox;
  late final Box _offlineDataBox;

  Future<void> initialize() async {
    try {
      _userCacheBox = await Hive.openBox('user_cache');
      _mediaCacheBox = await Hive.openBox('media_cache');
      _settingsBox = await Hive.openBox('settings');
      _offlineDataBox = await Hive.openBox('offline_data');
    } catch (e) {
      debugPrint('Error initializing storage service: $e');
    }
  }

  Future<void> cacheUserData(String key, dynamic data) async {
    try {
      final dataJson = jsonEncode(data);
      final hashedKey = _hashKey(key);
      final cacheEntry = {
        'data': dataJson,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      await _userCacheBox.put(hashedKey, cacheEntry);
    } catch (e) {
      debugPrint('Error caching user data: $e');
    }
  }

  Future<T?> getCachedUserData<T>(String key) async {
    try {
      final hashedKey = _hashKey(key);
      final cacheEntry = _userCacheBox.get(hashedKey);

      if (cacheEntry == null) return null;

      final timestamp = cacheEntry['timestamp'] as int;
      final cacheAge = DateTime.now().millisecondsSinceEpoch - timestamp;

      if (cacheAge > AppConstants.cacheExpiry.inMilliseconds) {
        await _userCacheBox.delete(hashedKey);
        return null;
      }

      final dataJson = cacheEntry['data'] as String;
      final data = jsonDecode(dataJson);

      return data as T?;
    } catch (e) {
      debugPrint('Error getting cached user data: $e');
      return null;
    }
  }

  Future<void> cacheMediaData(String url, Uint8List data) async {
    try {
      final hashedKey = _hashKey(url);
      final cacheEntry = {
        'data': data,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      await _mediaCacheBox.put(hashedKey, cacheEntry);
    } catch (e) {
      debugPrint('Error caching media data: $e');
    }
  }

  Future<Uint8List?> getCachedMediaData(String url) async {
    try {
      final hashedKey = _hashKey(url);
      final cacheEntry = _mediaCacheBox.get(hashedKey);

      if (cacheEntry == null) return null;

      final timestamp = cacheEntry['timestamp'] as int;
      final cacheAge = DateTime.now().millisecondsSinceEpoch - timestamp;

      if (cacheAge > AppConstants.cacheExpiry.inMilliseconds) {
        await _mediaCacheBox.delete(hashedKey);
        return null;
      }

      return cacheEntry['data'] as Uint8List?;
    } catch (e) {
      debugPrint('Error getting cached media data: $e');
      return null;
    }
  }

  Future<void> storeSetting(String key, dynamic value) async {
    try {
      await _settingsBox.put(key, value);
    } catch (e) {
      debugPrint('Error storing setting: $e');
    }
  }

  T? getSetting<T>(String key, [T? defaultValue]) {
    try {
      final value = _settingsBox.get(key, defaultValue: defaultValue);
      return value as T?;
    } catch (e) {
      debugPrint('Error getting setting: $e');
      return defaultValue;
    }
  }

  Future<void> removeSetting(String key) async {
    try {
      await _settingsBox.delete(key);
    } catch (e) {
      debugPrint('Error removing setting: $e');
    }
  }

  Future<void> storeOfflineData(String key, dynamic data) async {
    try {
      final dataJson = jsonEncode(data);
      final hashedKey = _hashKey(key);
      final cacheEntry = {
        'data': dataJson,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'needsSync': false,
      };

      await _offlineDataBox.put(hashedKey, cacheEntry);
    } catch (e) {
      debugPrint('Error storing offline data: $e');
    }
  }

  Future<T?> getOfflineData<T>(String key) async {
    try {
      final hashedKey = _hashKey(key);
      final cacheEntry = _offlineDataBox.get(hashedKey);

      if (cacheEntry == null) return null;

      final dataJson = cacheEntry['data'] as String;
      final data = jsonDecode(dataJson);

      return data as T?;
    } catch (e) {
      debugPrint('Error getting offline data: $e');
      return null;
    }
  }

  Future<void> markForSync(String key) async {
    try {
      final hashedKey = _hashKey(key);
      final cacheEntry = _offlineDataBox.get(hashedKey);

      if (cacheEntry != null) {
        cacheEntry['needsSync'] = true;
        await _offlineDataBox.put(hashedKey, cacheEntry);
      }
    } catch (e) {
      debugPrint('Error marking for sync: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getPendingSyncData() async {
    try {
      final pendingData = <Map<String, dynamic>>[];

      for (final key in _offlineDataBox.keys) {
        final cacheEntry = _offlineDataBox.get(key);
        if (cacheEntry['needsSync'] == true) {
          pendingData.add({
            'key': key,
            'data': jsonDecode(cacheEntry['data']),
          });
        }
      }

      return pendingData;
    } catch (e) {
      debugPrint('Error getting pending sync data: $e');
      return [];
    }
  }

  Future<void> clearSyncedData(List<String> keys) async {
    try {
      for (final key in keys) {
        await _offlineDataBox.delete(key);
      }
    } catch (e) {
      debugPrint('Error clearing synced data: $e');
    }
  }

  Future<void> clearUserCache() async {
    try {
      await _userCacheBox.clear();
    } catch (e) {
      debugPrint('Error clearing user cache: $e');
    }
  }

  Future<void> clearMediaCache() async {
    try {
      await _mediaCacheBox.clear();
    } catch (e) {
      debugPrint('Error clearing media cache: $e');
    }
  }

  Future<void> clearOfflineData() async {
    try {
      await _offlineDataBox.clear();
    } catch (e) {
      debugPrint('Error clearing offline data: $e');
    }
  }

  Future<void> clearAllCache() async {
    await clearUserCache();
    await clearMediaCache();
    await clearOfflineData();
  }

  Future<int> getCacheSize() async {
    try {
      final userCacheSize = await _getUserCacheSize();
      final mediaCacheSize = await _getMediaCacheSize();
      final offlineDataSize = await _getOfflineDataSize();

      return userCacheSize + mediaCacheSize + offlineDataSize;
    } catch (e) {
      debugPrint('Error getting cache size: $e');
      return 0;
    }
  }

  Future<int> _getUserCacheSize() async {
    int size = 0;
    for (final key in _userCacheBox.keys) {
      final value = _userCacheBox.get(key);
      if (value is String) {
        size += value.length;
      }
    }
    return size;
  }

  Future<int> _getMediaCacheSize() async {
    int size = 0;
    for (final key in _mediaCacheBox.keys) {
      final value = _mediaCacheBox.get(key);
      if (value is Uint8List) {
        size += value.length;
      }
    }
    return size;
  }

  Future<int> _getOfflineDataSize() async {
    int size = 0;
    for (final key in _offlineDataBox.keys) {
      final value = _offlineDataBox.get(key);
      if (value is String) {
        size += value.length;
      }
    }
    return size;
  }

  Future<void> cleanupExpiredCache() async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final expiryTime = AppConstants.cacheExpiry.inMilliseconds;

      final userCacheKeys = <String>[];
      final mediaCacheKeys = <String>[];
      final offlineDataKeys = <String>[];

      for (final key in _userCacheBox.keys) {
        final cacheEntry = _userCacheBox.get(key);
        if (cacheEntry != null) {
          final timestamp = cacheEntry['timestamp'] as int;
          if (now - timestamp > expiryTime) {
            userCacheKeys.add(key);
          }
        }
      }

      for (final key in _mediaCacheBox.keys) {
        final cacheEntry = _mediaCacheBox.get(key);
        if (cacheEntry != null) {
          final timestamp = cacheEntry['timestamp'] as int;
          if (now - timestamp > expiryTime) {
            mediaCacheKeys.add(key);
          }
        }
      }

      for (final key in _offlineDataBox.keys) {
        final cacheEntry = _offlineDataBox.get(key);
        if (cacheEntry != null) {
          final timestamp = cacheEntry['timestamp'] as int;
          if (now - timestamp > expiryTime * 2) {
            offlineDataKeys.add(key);
          }
        }
      }

      for (final key in userCacheKeys) {
        await _userCacheBox.delete(key);
      }

      for (final key in mediaCacheKeys) {
        await _mediaCacheBox.delete(key);
      }

      for (final key in offlineDataKeys) {
        await _offlineDataBox.delete(key);
      }

      debugPrint('Cleaned up expired cache entries');
    } catch (e) {
      debugPrint('Error cleaning up expired cache: $e');
    }
  }

  String _hashKey(String key) {
    final bytes = utf8.encode(key);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<Map<String, dynamic>> getStorageStats() async {
    try {
      final cacheSize = await getCacheSize();
      final userCacheCount = _userCacheBox.keys.length;
      final mediaCacheCount = _mediaCacheBox.keys.length;
      final offlineDataCount = _offlineDataBox.keys.length;

      return {
        'totalCacheSize': cacheSize,
        'totalCacheSizeMB': (cacheSize / (1024 * 1024)).toStringAsFixed(2),
        'userCacheCount': userCacheCount,
        'mediaCacheCount': mediaCacheCount,
        'offlineDataCount': offlineDataCount,
        'userCacheSize': await _getUserCacheSize(),
        'mediaCacheSize': await _getMediaCacheSize(),
        'offlineDataSize': await _getOfflineDataSize(),
      };
    } catch (e) {
      debugPrint('Error getting storage stats: $e');
      return {};
    }
  }
}