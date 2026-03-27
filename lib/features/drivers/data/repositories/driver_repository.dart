import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f1_mate/core/network/dio_client.dart';
import 'package:f1_mate/core/cache/hive_cache_service.dart';
import 'package:f1_mate/core/constants/api_constants.dart';
import '../models/driver_model.dart';

class DriverRepository {
  final Dio _jolpicaDio;
  final Dio _openF1Dio;
  final HiveCacheService _cache;

  DriverRepository({
    required Dio jolpicaDio,
    required Dio openF1Dio,
    required HiveCacheService cache,
  })  : _jolpicaDio = jolpicaDio,
        _openF1Dio = openF1Dio,
        _cache = cache;

  Future<List<DriverInfo>> getDrivers(String year) async {
    final cacheKey = 'drivers_$year';

    // Check cache (7 days)
    try {
      final cached = _cache.get(cacheKey);
      if (cached != null) {
        final list = cached as List;
        return list
            .map((e) => DriverInfo.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}

    // Fetch from Jolpica
    final response = await _jolpicaDio.get(
      ApiConstants.drivers(int.parse(year)),
    );

    final data = response.data as Map<String, dynamic>;
    final driversList =
        data['MRData']['DriverTable']['Drivers'] as List;

    List<DriverInfo> drivers = driversList
        .map((d) => DriverInfo.fromJolpicaJson(Map<String, dynamic>.from(d)))
        .toList();

    // Enrich with OpenF1 data
    drivers = await _enrichWithOpenF1(drivers);

    // Cache for 7 days
    await _cache.put(
      cacheKey,
      drivers.map((d) => d.toJson()).toList(),
      ttl: const Duration(days: 7),
    );

    return drivers;
  }

  Future<List<DriverInfo>> _enrichWithOpenF1(List<DriverInfo> drivers) async {
    try {
      final response = await _openF1Dio.get(
        '${ApiConstants.openF1Drivers}?session_key=latest',
      );

      final openF1Drivers = response.data as List;

      // Build a lookup by driver number or name code
      final Map<String, Map<String, dynamic>> lookupByNumber = {};
      final Map<String, Map<String, dynamic>> lookupByCode = {};

      for (final d in openF1Drivers) {
        final map = Map<String, dynamic>.from(d);
        final number = map['driver_number']?.toString();
        final code = map['name_acronym']?.toString().toUpperCase();
        if (number != null) lookupByNumber[number] = map;
        if (code != null) lookupByCode[code] = map;
      }

      return drivers.map((driver) {
        final openF1Data = lookupByNumber[driver.permanentNumber] ??
            lookupByCode[driver.code.toUpperCase()];
        if (openF1Data != null) {
          return driver.enrichWithOpenF1(openF1Data);
        }
        return driver;
      }).toList();
    } catch (e) {
      // If OpenF1 fails, return drivers without enrichment
      debugPrint('OpenF1 enrichment failed: $e');
      return drivers;
    }
  }
}

// Riverpod providers

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  return DriverRepository(
    jolpicaDio: ref.watch(jolpicaDioProvider),
    openF1Dio: ref.watch(openF1DioProvider),
    cache: ref.watch(hiveCacheServiceProvider),
  );
});

final driversProvider =
    FutureProvider.family<List<DriverInfo>, String>((ref, year) {
  final repo = ref.watch(driverRepositoryProvider);
  return repo.getDrivers(year);
});
