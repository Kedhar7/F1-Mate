import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f1_mate/core/network/dio_client.dart';
import 'package:f1_mate/core/cache/hive_cache_service.dart';
import 'package:f1_mate/core/constants/api_constants.dart';
import '../models/result_models.dart';

class ResultsRepository {
  final Dio _dio;
  final HiveCacheService _cache;

  ResultsRepository({required Dio dio, required HiveCacheService cache})
      : _dio = dio,
        _cache = cache;

  Future<List<RaceResult>> getRaceResults(String year, String round) async {
    final cacheKey = 'race_results_${year}_$round';

    // Check cache (permanent for results)
    try {
      final cached = _cache.get(cacheKey);
      if (cached != null) {
        final list = cached as List;
        return list
            .map((e) => RaceResult.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}

    // Fetch from API
    final response = await _dio.get(
      ApiConstants.raceResults(int.parse(year), int.parse(round)),
    );

    final data = response.data as Map<String, dynamic>;
    final races = data['MRData']['RaceTable']['Races'] as List;

    if (races.isEmpty) return [];

    final results = races[0]['Results'] as List;
    final parsed = results
        .map((r) => RaceResult.fromJolpicaJson(Map<String, dynamic>.from(r)))
        .toList();

    // Cache permanently (10 years TTL)
    await _cache.put(
      cacheKey,
      parsed.map((r) => r.toJson()).toList(),
      ttl: const Duration(days: 3650),
    );

    return parsed;
  }

  Future<List<QualifyingResult>> getQualifyingResults(
      String year, String round) async {
    final cacheKey = 'qualifying_results_${year}_$round';

    // Check cache
    try {
      final cached = _cache.get(cacheKey);
      if (cached != null) {
        final list = cached as List;
        return list
            .map((e) =>
                QualifyingResult.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}

    // Fetch from API
    final response = await _dio.get(
      ApiConstants.qualifyingResults(int.parse(year), int.parse(round)),
    );

    final data = response.data as Map<String, dynamic>;
    final races = data['MRData']['RaceTable']['Races'] as List;

    if (races.isEmpty) return [];

    final results = races[0]['QualifyingResults'] as List;
    final parsed = results
        .map((r) =>
            QualifyingResult.fromJolpicaJson(Map<String, dynamic>.from(r)))
        .toList();

    // Cache permanently
    await _cache.put(
      cacheKey,
      parsed.map((r) => r.toJson()).toList(),
      ttl: const Duration(days: 3650),
    );

    return parsed;
  }
}

// Riverpod providers

final resultsRepositoryProvider = Provider<ResultsRepository>((ref) {
  return ResultsRepository(
    dio: ref.watch(jolpicaDioProvider),
    cache: ref.watch(hiveCacheServiceProvider),
  );
});

final raceResultsProvider =
    FutureProvider.family<List<RaceResult>, ({String year, String round})>(
        (ref, params) {
  final repo = ref.watch(resultsRepositoryProvider);
  return repo.getRaceResults(params.year, params.round);
});

final qualifyingResultsProvider = FutureProvider.family<
    List<QualifyingResult>, ({String year, String round})>((ref, params) {
  final repo = ref.watch(resultsRepositoryProvider);
  return repo.getQualifyingResults(params.year, params.round);
});
