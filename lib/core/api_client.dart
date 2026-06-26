import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  static ApiClient? _instance;
  final Dio dio;
  final bool useAuthInterceptor;
  final FlutterSecureStorage storage;

  ApiClient._internal(this.dio, {this.useAuthInterceptor = true, FlutterSecureStorage? storage})
      : storage = storage ?? const FlutterSecureStorage() {
    _setupInterceptors();
  }

  factory ApiClient({Dio? dio, bool useAuthInterceptor = true, FlutterSecureStorage? storage}) {
    if (_instance == null) {
      final effectiveDio = dio ?? _buildDefaultDio();
      _instance = ApiClient._internal(effectiveDio, useAuthInterceptor: useAuthInterceptor, storage: storage);
    }
    return _instance!;
  }

  static void reset() {
    _instance = null;
  }

  static Dio _buildDefaultDio() {
    return Dio(
      BaseOptions(
        baseUrl: defaultBaseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  static String get defaultBaseUrl {
    // Add API_URL via flutter run --dart-define can override this value
    const envUrl = String.fromEnvironment('API_URL');
    if (envUrl.isNotEmpty) return envUrl;

    if (kIsWeb) {
      return 'https://backend.bmgtelecom.com/api';
    }

    if (Platform.isAndroid) {
      // Android emulator hosts PC at 10.0.2.2, but production backend is remote.
      // Keep as remote URL if you want direct, though 10.0.2.2 is useful in local dev.
      return 'https://backend.bmgtelecom.com/api';
    }

    if (Platform.isIOS) {
      // iOS simulator can use localhost in local dev, but production backend is remote.
      return 'https://backend.bmgtelecom.com/api';
    }

    return 'https://backend.bmgtelecom.com/api';
  }

  void _setupInterceptors() {
    if (useAuthInterceptor) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            try {
              final token = await storage.read(key: 'token');
              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
            } catch (_) {
              // In test environments or platforms without secure storage, continue without token.
            }
            return handler.next(options);
          },
        ),
      );
    }

    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true, requestHeader: true));
    }
  }
}

