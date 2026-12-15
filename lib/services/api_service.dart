import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Support port 8000 (artisan serve) maupun port 80 (Laragon virtual host domba23.test)
  static const String emulatorBaseUrl = 'http://10.0.2.2:8000/api/v1';
  static const String laragonBaseUrl = 'http://domba23.test/api/v1';
  static const String localhostBaseUrl = 'http://127.0.0.1:8000/api/v1';
  static const String lanBaseUrl = 'http://192.168.100.2:8000/api/v1';

  static String getDefaultBaseUrl() {
    if (kIsWeb) {
      return laragonBaseUrl;
    }
    try {
      if (Platform.isAndroid) {
        return emulatorBaseUrl;
      }
      if (Platform.isWindows) {
        return laragonBaseUrl;
      }
    } catch (_) {}
    return laragonBaseUrl;
  }

  static Future<String> getActiveBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final customUrl = prefs.getString('custom_api_base_url');
    if (customUrl != null && customUrl.isNotEmpty) {
      return customUrl;
    }
    return getDefaultBaseUrl();
  }

  static Future<void> setCustomBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    if (url.trim().isEmpty) {
      await prefs.remove('custom_api_base_url');
    } else {
      await prefs.setString('custom_api_base_url', url.trim());
    }
  }

  /// Callback global ketika token tidak valid, kedaluwarsa, atau akun dinonaktifkan (401).
  static void Function(String? message)? onUnauthorized;

  late Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: getDefaultBaseUrl(),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
      },
    ));

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestHeader: false,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        logPrint: (obj) => debugPrint('[API] $obj'),
      ));
    }

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        
        // Cek jika ada custom base URL yang disimpan user (misal IP LAN untuk HP fisik)
        final customUrl = prefs.getString('custom_api_base_url');
        if (customUrl != null && customUrl.isNotEmpty) {
          options.baseUrl = customUrl;
        } else {
          options.baseUrl = getDefaultBaseUrl();
        }

        final token = prefs.getString('auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        final statusCode = error.response?.statusCode;
        final path = error.requestOptions.path;
        if (statusCode == 401 && !path.contains('/auth/login')) {
          final prefs = await SharedPreferences.getInstance();
          final hadToken = prefs.containsKey('auth_token') ||
              prefs.containsKey('auth_expires_at');
          if (hadToken) {
            await prefs.remove('auth_token');
            await prefs.remove('auth_expires_at');
            final rawData = error.response?.data;
            final msg = (rawData is Map && rawData['message'] != null)
                ? rawData['message'].toString()
                : null;
            onUnauthorized?.call(msg);
          }
        }
        return handler.next(error);
      },
    ));
  }

  Dio get dio => _dio;
}
