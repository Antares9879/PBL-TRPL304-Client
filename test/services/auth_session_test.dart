import 'package:flutter_test/flutter_test.dart';
import 'package:hello_flutter_4342511002/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthService token & expires_at', () {
    test('menghitung token belum kedaluwarsa saat expires_at di masa depan', () async {
      final futureIso = DateTime.now()
          .toUtc()
          .add(const Duration(days: 7))
          .toIso8601String();
      SharedPreferences.setMockInitialValues({
        'auth_token': '1|token-valid',
        'auth_expires_at': futureIso,
      });

      final service = AuthService();
      expect(await service.hasStoredToken(), isTrue);
      expect(await service.isTokenExpiredLocally(), isFalse);
      expect(await service.getSavedExpiresAt(), isNotNull);
    });

    test('mendeteksi token kedaluwarsa secara lokal saat melewati expires_at', () async {
      final pastIso = DateTime.now()
          .toUtc()
          .subtract(const Duration(minutes: 5))
          .toIso8601String();
      SharedPreferences.setMockInitialValues({
        'auth_token': '1|token-expired',
        'auth_expires_at': pastIso,
      });

      final service = AuthService();
      expect(await service.hasStoredToken(), isTrue);
      expect(await service.isTokenExpiredLocally(), isTrue);

      await service.clearLocalSession();
      expect(await service.hasStoredToken(), isFalse);
      expect(await service.getSavedExpiresAt(), isNull);
    });
  });
}
