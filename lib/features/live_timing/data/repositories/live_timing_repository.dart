import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f1_mate/core/network/dio_client.dart';
import 'package:f1_mate/features/live_timing/data/models/live_models.dart';

class LiveTimingRepository {
  LiveTimingRepository(this._dio);

  final Dio _dio;

  Future<LiveSession?> getLatestSession() async {
    final response = await _dio.get(
      '/sessions',
      queryParameters: {'session_key': 'latest'},
    );
    final data = response.data as List<dynamic>;
    if (data.isEmpty) return null;
    return LiveSession.fromJson(data.first as Map<String, dynamic>);
  }

  Future<List<LivePosition>> getPositions(
    int sessionKey, {
    String? lastDate,
  }) async {
    final params = <String, dynamic>{'session_key': sessionKey};
    if (lastDate != null) {
      params['date>'] = lastDate;
    } else {
      // On first fetch, only get recent positions to avoid huge payload
      final oneHourAgo = DateTime.now().toUtc().subtract(const Duration(hours: 1));
      params['date>'] = oneHourAgo.toIso8601String();
    }
    final response = await _dio.get('/position', queryParameters: params);
    final data = response.data as List<dynamic>;
    return data
        .map((e) => LivePosition.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LiveInterval>> getIntervals(int sessionKey) async {
    final oneHourAgo = DateTime.now().toUtc().subtract(const Duration(hours: 1));
    final response = await _dio.get(
      '/intervals',
      queryParameters: {
        'session_key': sessionKey,
        'date>': oneHourAgo.toIso8601String(),
      },
    );
    final data = response.data as List<dynamic>;
    return data
        .map((e) => LiveInterval.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LiveLap>> getLaps(int sessionKey, {int? driverNumber}) async {
    final params = <String, dynamic>{'session_key': sessionKey};
    if (driverNumber != null) {
      params['driver_number'] = driverNumber;
    }
    // Only get recent laps
    final oneHourAgo = DateTime.now().toUtc().subtract(const Duration(hours: 1));
    params['date_start>'] = oneHourAgo.toIso8601String();
    final response = await _dio.get('/laps', queryParameters: params);
    final data = response.data as List<dynamic>;
    return data
        .map((e) => LiveLap.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LiveStint>> getStints(int sessionKey) async {
    final response = await _dio.get(
      '/stints',
      queryParameters: {'session_key': sessionKey},
    );
    final data = response.data as List<dynamic>;
    return data
        .map((e) => LiveStint.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<RaceControlMessage>> getRaceControl(int sessionKey) async {
    final response = await _dio.get(
      '/race_control',
      queryParameters: {'session_key': sessionKey},
    );
    final data = response.data as List<dynamic>;
    return data
        .map((e) => RaceControlMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<WeatherData>> getWeather(
    int sessionKey, {
    String? lastDate,
  }) async {
    final params = <String, dynamic>{'session_key': sessionKey};
    if (lastDate != null) {
      params['date>'] = lastDate;
    }
    final response = await _dio.get('/weather', queryParameters: params);
    final data = response.data as List<dynamic>;
    return data
        .map((e) => WeatherData.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<OpenF1Driver>> getDrivers(int sessionKey) async {
    final response = await _dio.get(
      '/drivers',
      queryParameters: {'session_key': sessionKey},
    );
    final data = response.data as List<dynamic>;
    return data
        .map((e) => OpenF1Driver.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final liveTimingRepositoryProvider = Provider<LiveTimingRepository>((ref) {
  final dio = ref.watch(openF1DioProvider);
  return LiveTimingRepository(dio);
});
