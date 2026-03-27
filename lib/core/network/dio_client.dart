import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/api_constants.dart';

class DioClient {
  DioClient._();

  static final DioClient _instance = DioClient._();
  static DioClient get instance => _instance;

  late final Dio _jolpicaDio;
  late final Dio _openF1Dio;
  bool _initialized = false;

  Dio get jolpica => _jolpicaDio;
  Dio get openF1 => _openF1Dio;

  void init() {
    if (_initialized) return;

    _jolpicaDio = _createDio(ApiConstants.jolpicaBaseUrl);
    _openF1Dio = _createDio(ApiConstants.openF1BaseUrl);
    _initialized = true;
  }

  Dio _createDio(String baseUrl) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: true,
          error: true,
          logPrint: (obj) => debugPrint(obj.toString()),
        ),
      );
    }

    return dio;
  }
}

// Riverpod providers

final dioClientProvider = Provider<DioClient>((ref) {
  final client = DioClient.instance;
  client.init();
  return client;
});

final jolpicaDioProvider = Provider<Dio>((ref) {
  return ref.watch(dioClientProvider).jolpica;
});

final openF1DioProvider = Provider<Dio>((ref) {
  return ref.watch(dioClientProvider).openF1;
});
