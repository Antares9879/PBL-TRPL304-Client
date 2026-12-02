import 'package:flutter_test/flutter_test.dart';
import 'package:hello_flutter_4342511002/core/utils/import_utils.dart';

void main() {
  group('Konstanta batas impor', () {
    test('batasUkuranBytes bernilai 10 MB dan batasBaris bernilai 5000', () {
      expect(batasUkuranBytes, 10 * 1024 * 1024);
      expect(batasBaris, 5000);
    });
  });

  group('formatBytes', () {
    test('memformat byte, KB, dan MB dengan koma desimal Indonesia', () {
      expect(formatBytes(0), '0 B');
      expect(formatBytes(512), '512 B');
      expect(formatBytes(340 * 1024), '340 KB');
      expect(formatBytes(1536), '1,5 KB');
      expect(formatBytes((1.2 * 1024 * 1024).round()), '1,2 MB');
      expect(formatBytes(10 * 1024 * 1024), '10 MB');
    });
  });

  group('ekstensiDiizinkan', () {
    test('menerima xlsx dan csv tanpa peka huruf besar/kecil', () {
      expect(ekstensiDiizinkan('domba.xlsx'), isTrue);
      expect(ekstensiDiizinkan('domba.csv'), isTrue);
      expect(ekstensiDiizinkan('DATA.XLSX'), isTrue);
      expect(ekstensiDiizinkan('DATA.Csv'), isTrue);
      expect(ekstensiDiizinkan(r'C:\Users\Downloads\template-domba.xlsx'), isTrue);
      expect(ekstensiDiizinkan('/tmp/populasi.csv '), isTrue);
    });

    test('menolak xls, pdf, tanpa ekstensi, dan nama kosong', () {
      expect(ekstensiDiizinkan('domba.xls'), isFalse);
      expect(ekstensiDiizinkan('domba.pdf'), isFalse);
      expect(ekstensiDiizinkan('domba.xlsx.txt'), isFalse);
      expect(ekstensiDiizinkan('xlsx'), isFalse);
      expect(ekstensiDiizinkan('.csv'), isFalse);
      expect(ekstensiDiizinkan(''), isFalse);
    });
  });

  group('ratakanGalat', () {
    test('meratakan nilai List dan String secara berurutan', () {
      expect(ratakanGalat(null), isEmpty);
      expect(ratakanGalat({}), isEmpty);
      expect(
        ratakanGalat({
          'file': ['Ukuran melebihi 10 MB', 'Header tidak cocok'],
          'baris': 'Maksimal 5.000 baris',
          'kosong': ['', null],
        }),
        [
          'Ukuran melebihi 10 MB',
          'Header tidak cocok',
          'Maksimal 5.000 baris',
        ],
      );
    });
  });

  group('teksBarisGagal', () {
    test('memformat baris lengkap dan melewati field null', () {
      expect(
        teksBarisGagal({
          'baris': 5,
          'tag_id': 'RA-1',
          'kolom': 'jenis_kelamin',
          'alasan': 'jenis_kelamin harus jantan atau betina',
        }),
        'Baris 5 (RA-1) · jenis_kelamin: jenis_kelamin harus jantan atau betina',
      );

      expect(
        teksBarisGagal({
          'baris': 8,
          'tag_id': null,
          'kolom': 'ras',
          'alasan': 'ras wajib diisi',
        }),
        'Baris 8 · ras: ras wajib diisi',
      );

      expect(
        teksBarisGagal({
          'baris': 12,
          'tag_id': 'RA-9',
          'kolom': null,
          'alasan': 'duplikat tag_id',
        }),
        'Baris 12 (RA-9): duplikat tag_id',
      );

      expect(
        teksBarisGagal({
          'baris': 15,
          'tag_id': null,
          'kolom': null,
          'alasan': 'Format baris rusak',
        }),
        'Baris 15: Format baris rusak',
      );
    });

    test('menampilkan hanya alasan ketika baris null', () {
      expect(
        teksBarisGagal({
          'baris': null,
          'tag_id': null,
          'kolom': null,
          'alasan': 'Hanya 1.000 error pertama yang ditampilkan (total 1500).',
        }),
        'Hanya 1.000 error pertama yang ditampilkan (total 1500).',
      );
    });
  });
}

