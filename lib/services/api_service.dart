import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String productionBaseUrl =
      'https://pbl-trpl304-server-production.up.railway.app/api/v1';
  // Preset server lokal untuk pengembangan (port 8000 artisan serve / Laragon)
  static const String emulatorBaseUrl = 'http://10.0.2.2:8000/api/v1';
  static const String laragonBaseUrl = 'http://domba23.test/api/v1';
  static const String localhostBaseUrl = 'http://127.0.0.1:8000/api/v1';
  static const String lanBaseUrl = 'http://192.168.100.2:8000/api/v1';

  static const String _customUrlKey = 'custom_api_base_url';
  static const String _migratedRailwayKey =
      'api_default_migrated_to_railway_v1';

  static const Set<String> _legacyLocalUrls = {
    emulatorBaseUrl,
    laragonBaseUrl,
    localhostBaseUrl,
    lanBaseUrl,
  };

  static String getDefaultBaseUrl() => productionBaseUrl;

  static bool _isLocalHost(String hostPart) {
    final lower = hostPart.toLowerCase();
    return lower.startsWith('localhost') ||
        lower.startsWith('127.') ||
        lower.startsWith('10.') ||
        lower.startsWith('192.168.') ||
        RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(lower) ||
        lower.contains('.test') ||
        lower.contains('.local');
  }

  /// Menormalkan input URL backend (menambah skema bila kosong, memaksa HTTPS
  /// untuk host publik, menghapus trailing slash, dan menambahkan `/api/v1`
  /// jika hanya host root yang diisi).
  static String normalizeBaseUrl(String url) {
    var normalized = url.trim();
    while (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    if (normalized.isEmpty) return '';

    final lowerFull = normalized.toLowerCase();
    if (lowerFull.startsWith('http://')) {
      // Host publik (mis. Railway) wajib HTTPS: server me-redirect HTTP -> HTTPS
      // dengan 301, dan Dio tidak mengikuti redirect untuk request POST.
      final hostPart = normalized.substring('http://'.length);
      if (!_isLocalHost(hostPart)) {
        normalized = 'https://$hostPart';
      }
    } else if (!lowerFull.startsWith('https://')) {
      normalized =
          '${_isLocalHost(normalized) ? 'http' : 'https'}://$normalized';
    }

    final parsed = Uri.tryParse(normalized);
    if (parsed != null &&
        parsed.hasAuthority &&
        (parsed.path.isEmpty || parsed.path == '/')) {
      normalized = '$normalized/api/v1';
    }
    return normalized;
  }

  static Future<String> _resolveActiveBaseUrl(SharedPreferences prefs) async {
    final hasMigrated = prefs.getBool(_migratedRailwayKey) == true;
    final rawCustom = prefs.getString(_customUrlKey);

    if (!hasMigrated) {
      await prefs.setBool(_migratedRailwayKey, true);
      if (rawCustom != null && _legacyLocalUrls.contains(rawCustom.trim())) {
        await prefs.remove(_customUrlKey);
        return getDefaultBaseUrl();
      }
    }

    if (rawCustom != null && rawCustom.isNotEmpty) {
      final normalized = normalizeBaseUrl(rawCustom);
      if (normalized.isEmpty || normalized == getDefaultBaseUrl()) {
        await prefs.remove(_customUrlKey);
        return getDefaultBaseUrl();
      }
      if (normalized != rawCustom) {
        await prefs.setString(_customUrlKey, normalized);
      }
      return normalized;
    }

    return getDefaultBaseUrl();
  }

  static Future<String> getActiveBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return _resolveActiveBaseUrl(prefs);
  }

  static Future<void> setCustomBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_migratedRailwayKey, true);
    final normalized = normalizeBaseUrl(url);
    if (normalized.isEmpty || normalized == getDefaultBaseUrl()) {
      await prefs.remove(_customUrlKey);
    } else {
      await prefs.setString(_customUrlKey, normalized);
    }
  }

  /// Callback global ketika token tidak valid, kedaluwarsa, atau akun dinonaktifkan (401).
  static void Function(String? message)? onUnauthorized;

  late Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: getDefaultBaseUrl(),
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 25),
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
        
        options.baseUrl = await _resolveActiveBaseUrl(prefs);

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
