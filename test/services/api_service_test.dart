import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_flutter_4342511002/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ApiService base URL', () {
    test('default mengarah ke server Railway production /api/v1', () async {
      SharedPreferences.setMockInitialValues({});

      expect(
        ApiService.getDefaultBaseUrl(),
        'https://pbl-trpl304-server-production.up.railway.app/api/v1',
      );
      expect(
        await ApiService.getActiveBaseUrl(),
        'https://pbl-trpl304-server-production.up.railway.app/api/v1',
      );
      expect(ApiService().dio.options.baseUrl, ApiService.productionBaseUrl);
    });

    test('menormalisasi custom URL dan mereset saat diset ke default/kosong', () async {
      SharedPreferences.setMockInitialValues({});

      await ApiService.setCustomBaseUrl('http://127.0.0.1:8000/api/v1/');
      expect(await ApiService.getActiveBaseUrl(), 'http://127.0.0.1:8000/api/v1');

      await ApiService.setCustomBaseUrl(
        'https://pbl-trpl304-server-production.up.railway.app',
      );
      expect(await ApiService.getActiveBaseUrl(), ApiService.productionBaseUrl);

      await ApiService.setCustomBaseUrl('192.168.100.2:8000');
      expect(
        await ApiService.getActiveBaseUrl(),
        'http://192.168.100.2:8000/api/v1',
      );

      await ApiService.setCustomBaseUrl('');
      expect(await ApiService.getActiveBaseUrl(), ApiService.productionBaseUrl);
    });

    test('memigrasi URL lokal lama sekali jalan ke Railway namun menghormati pilihan baru', () async {
      SharedPreferences.setMockInitialValues({
        'custom_api_base_url': ApiService.emulatorBaseUrl,
      });

      expect(await ApiService.getActiveBaseUrl(), ApiService.productionBaseUrl);

      await ApiService.setCustomBaseUrl(ApiService.emulatorBaseUrl);
      expect(await ApiService.getActiveBaseUrl(), ApiService.emulatorBaseUrl);
    });

    test('normalizeBaseUrl mempertahankan custom path API', () {
      expect(
        RequestOptions(
          baseUrl: ApiService.productionBaseUrl,
          path: '/auth/login',
        ).uri.toString(),
        'https://pbl-trpl304-server-production.up.railway.app/api/v1/auth/login',
      );
      expect(
        ApiService.normalizeBaseUrl('pbl-trpl304-server-production.up.railway.app/'),
        'https://pbl-trpl304-server-production.up.railway.app/api/v1',
      );
      expect(
        ApiService.normalizeBaseUrl('https://contoh.app/api/v2/'),
        'https://contoh.app/api/v2',
      );
    });

    test('URL http:// host publik dinaikkan ke https, host lokal tetap http', () async {
      expect(
        ApiService.normalizeBaseUrl(
            'http://pbl-trpl304-server-production.up.railway.app/api/v1'),
        ApiService.productionBaseUrl,
      );
      expect(
        ApiService.normalizeBaseUrl('http://10.0.2.2:8000/api/v1'),
        'http://10.0.2.2:8000/api/v1',
      );
      expect(
        ApiService.normalizeBaseUrl('http://domba23.test/api/v1'),
        'http://domba23.test/api/v1',
      );

      SharedPreferences.setMockInitialValues({
        'api_default_migrated_to_railway_v1': true,
        'custom_api_base_url':
            'http://pbl-trpl304-server-production.up.railway.app/api/v1',
      });
      expect(await ApiService.getActiveBaseUrl(), ApiService.productionBaseUrl);
    });
  });
}
