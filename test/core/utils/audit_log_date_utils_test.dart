import 'package:flutter_test/flutter_test.dart';
import 'package:hello_flutter_4342511002/core/utils/audit_log_date_utils.dart';

void main() {
  group('audit_log_date_utils', () {
    test('formatTanggalYmd dan formatTanggalRingkasId memformat tanggal dengan benar', () {
      expect(formatTanggalYmd(DateTime(2026, 12, 7)), '2026-12-07');
      expect(formatTanggalYmd(DateTime(2026, 1, 5)), '2026-01-05');
      expect(formatTanggalRingkasId('2026-12-07'), '07 Des 2026');
      expect(formatTanggalRingkasId('2026-05-01'), '01 Mei 2026');
      expect(formatTanggalRingkasId(null), '-');
    });

    test('validasiRentangTanggalAuditLog menolak tanggal terbalik atau > 90 hari', () {
      expect(
        validasiRentangTanggalAuditLog(
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 7),
        ),
        isNull,
      );
      expect(
        validasiRentangTanggalAuditLog(
          DateTime(2026, 9, 8),
          DateTime(2026, 12, 7), // tepat 90 hari selisih
        ),
        isNull,
      );
      expect(
        validasiRentangTanggalAuditLog(
          DateTime(2026, 9, 7),
          DateTime(2026, 12, 7), // 91 hari
        ),
        'Rentang tanggal maksimal 90 hari.',
      );
      expect(
        validasiRentangTanggalAuditLog(
          DateTime(2026, 12, 8),
          DateTime(2026, 12, 7),
        ),
        'Tanggal mulai tidak boleh melebihi tanggal akhir.',
      );
      expect(validasiRentangTanggalAuditLog(DateTime(2026, 12, 1), null), isNull);
      expect(validasiRentangTanggalAuditLog(null, DateTime(2026, 12, 7)), isNull);
    });

    test('rentangPresetAuditLog menghasilkan rentang WIB dalam batas 90 hari', () {
      final ref = DateTime(2026, 12, 7);

      final hariIni = rentangPresetAuditLog('hari_ini', ref);
      expect(formatTanggalYmd(hariIni.dari), '2026-12-07');
      expect(formatTanggalYmd(hariIni.sampai), '2026-12-07');

      final tujuhHari = rentangPresetAuditLog('7_hari', ref);
      expect(formatTanggalYmd(tujuhHari.dari), '2026-12-01');
      expect(formatTanggalYmd(tujuhHari.sampai), '2026-12-07');

      final tigaPuluh = rentangPresetAuditLog('30_hari', ref);
      expect(formatTanggalYmd(tigaPuluh.dari), '2026-11-08');
      expect(formatTanggalYmd(tigaPuluh.sampai), '2026-12-07');

      final sembilanPuluh = rentangPresetAuditLog('90_hari', ref);
      expect(formatTanggalYmd(sembilanPuluh.dari), '2026-09-09');
      expect(formatTanggalYmd(sembilanPuluh.sampai), '2026-12-07');
      expect(
        validasiRentangTanggalAuditLog(sembilanPuluh.dari, sembilanPuluh.sampai),
        isNull,
      );
    });
  });
}
