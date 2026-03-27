import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f1_mate/core/cache/hive_cache_service.dart';
import 'package:f1_mate/core/constants/api_constants.dart';
import 'package:f1_mate/core/network/dio_client.dart';
import 'package:f1_mate/features/schedule/data/models/race_schedule.dart';

class ScheduleRepository {
  final Dio _dio;
  final HiveCacheService _cache;

  ScheduleRepository({required Dio dio, required HiveCacheService cache})
      : _dio = dio,
        _cache = cache;

  static const _cacheTtl = Duration(hours: 24);

  Future<List<RaceSchedule>> getSchedule(String year) async {
    final cacheKey = 'schedule_$year';

    // Try cache first
    final cached = _cache.get(cacheKey);
    if (cached != null) {
      return RaceSchedule.fromJolpicaResponse(
        cached as Map<String, dynamic>,
      );
    }

    // Fetch from API
    final response = await _dio.get(
      ApiConstants.currentSeasonSchedule(int.parse(year)),
    );

    final data = response.data as Map<String, dynamic>;

    // Cache the response
    await _cache.put(cacheKey, data, ttl: _cacheTtl);

    return RaceSchedule.fromJolpicaResponse(data);
  }

  Future<RaceSchedule?> getNextRace() async {
    final now = DateTime.now();
    final year = now.year.toString();
    final races = await getSchedule(year);

    for (final race in races) {
      final raceDate = race.raceDateTime;
      if (raceDate != null && raceDate.isAfter(now)) {
        return race;
      }
    }

    return null;
  }
}

// Providers

final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  return ScheduleRepository(
    dio: ref.watch(jolpicaDioProvider),
    cache: ref.watch(hiveCacheServiceProvider),
  );
});

final scheduleProvider =
    FutureProvider.family<List<RaceSchedule>, String>((ref, year) {
  return ref.watch(scheduleRepositoryProvider).getSchedule(year);
});

final nextRaceProvider = FutureProvider<RaceSchedule?>((ref) {
  return ref.watch(scheduleRepositoryProvider).getNextRace();
});
