import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f1_mate/core/cache/hive_cache_service.dart';
import 'package:f1_mate/core/constants/api_constants.dart';
import 'package:f1_mate/core/network/dio_client.dart';
import 'package:f1_mate/features/standings/data/models/standing_models.dart';

class StandingsRepository {
  final Dio _dio;
  final HiveCacheService _cache;

  StandingsRepository({required Dio dio, required HiveCacheService cache})
      : _dio = dio,
        _cache = cache;

  static const _cacheTtl = Duration(hours: 1);

  Future<List<DriverStanding>> getDriverStandings(String year) async {
    final cacheKey = 'driver_standings_$year';

    final cached = _cache.get(cacheKey);
    if (cached != null) {
      return DriverStanding.fromJolpicaResponse(
        cached as Map<String, dynamic>,
      );
    }

    final response = await _dio.get(
      ApiConstants.driverStandings(int.parse(year)),
    );

    final data = response.data as Map<String, dynamic>;
    await _cache.put(cacheKey, data, ttl: _cacheTtl);

    return DriverStanding.fromJolpicaResponse(data);
  }

  Future<List<ConstructorStanding>> getConstructorStandings(String year) async {
    final cacheKey = 'constructor_standings_$year';

    final cached = _cache.get(cacheKey);
    if (cached != null) {
      return ConstructorStanding.fromJolpicaResponse(
        cached as Map<String, dynamic>,
      );
    }

    final response = await _dio.get(
      ApiConstants.constructorStandings(int.parse(year)),
    );

    final data = response.data as Map<String, dynamic>;
    await _cache.put(cacheKey, data, ttl: _cacheTtl);

    return ConstructorStanding.fromJolpicaResponse(data);
  }
}

// Providers

final standingsRepositoryProvider = Provider<StandingsRepository>((ref) {
  return StandingsRepository(
    dio: ref.watch(jolpicaDioProvider),
    cache: ref.watch(hiveCacheServiceProvider),
  );
});

final driverStandingsProvider =
    FutureProvider.family<List<DriverStanding>, String>((ref, year) {
  return ref.watch(standingsRepositoryProvider).getDriverStandings(year);
});

final constructorStandingsProvider =
    FutureProvider.family<List<ConstructorStanding>, String>((ref, year) {
  return ref.watch(standingsRepositoryProvider).getConstructorStandings(year);
});
