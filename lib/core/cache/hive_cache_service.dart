import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../network/api_exceptions.dart';

class CacheEntry {
  final String data;
  final DateTime expiry;

  CacheEntry({required this.data, required this.expiry});

  bool get isExpired => DateTime.now().isAfter(expiry);

  Map<String, dynamic> toJson() => {
        'data': data,
        'expiry': expiry.toIso8601String(),
      };

  factory CacheEntry.fromJson(Map<String, dynamic> json) {
    return CacheEntry(
      data: json['data'] as String,
      expiry: DateTime.parse(json['expiry'] as String),
    );
  }
}

class HiveCacheService {
  static const String _boxName = 'f1_mate_cache';
  Box<String>? _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  Box<String> get _safeBox {
    // Try to grab the already-opened box if our local reference is null
    if (_box == null || !_box!.isOpen) {
      if (Hive.isBoxOpen(_boxName)) {
        _box = Hive.box<String>(_boxName);
      } else {
        throw const CacheException(message: 'Cache box is not initialized.');
      }
    }
    return _box!;
  }

  /// Stores a JSON-encodable [value] under [key] with a time-to-live [ttl].
  Future<void> put(String key, dynamic value, {Duration ttl = const Duration(minutes: 30)}) async {
    try {
      final entry = CacheEntry(
        data: jsonEncode(value),
        expiry: DateTime.now().add(ttl),
      );
      await _safeBox.put(key, jsonEncode(entry.toJson()));
    } catch (_) {
      // Silently fail — cache is optional, API data still works
    }
  }

  /// Retrieves the cached value for [key], or returns `null` if missing or expired.
  dynamic get(String key) {
    try {
      final raw = _safeBox.get(key);
      if (raw == null) return null;

      final entry = CacheEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (entry.isExpired) {
        _safeBox.delete(key);
        return null;
      }

      return jsonDecode(entry.data);
    } catch (_) {
      // Gracefully return null if cache read fails
      return null;
    }
  }

  /// Deletes a single cached entry by [key].
  Future<void> delete(String key) async {
    try {
      await _safeBox.delete(key);
    } catch (e) {
      throw CacheException(message: 'Failed to delete cache entry: $e');
    }
  }

  /// Clears all cached entries.
  Future<void> clear() async {
    try {
      await _safeBox.clear();
    } catch (e) {
      throw CacheException(message: 'Failed to clear cache: $e');
    }
  }
}

// Riverpod provider

final hiveCacheServiceProvider = Provider<HiveCacheService>((ref) {
  return HiveCacheService();
});
