/// Utilitas murni untuk validasi dan pemformatan fitur impor data domba (XLSX/CSV).
const int batasUkuranBytes = 10 * 1024 * 1024;
const int batasBaris = 5000;

/// Memformat ukuran byte ke format ringkas berbahasa Indonesia dengan koma desimal.
String formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  if (bytes < 1024) return '$bytes B';

  String formatAngka(double nilai) {
    final bulat = nilai.toStringAsFixed(1);
    if (bulat.endsWith('.0')) {
      return bulat.substring(0, bulat.length - 2);
    }
    return bulat.replaceAll('.', ',');
  }

  final kb = bytes / 1024;
  if (kb < 1024) {
    return '${formatAngka(kb)} KB';
  }

  final mb = kb / 1024;
  if (mb < 1024) {
    return '${formatAngka(mb)} MB';
  }

  final gb = mb / 1024;
  return '${formatAngka(gb)} GB';
}

/// Memeriksa apakah ekstensi file termasuk format yang diizinkan (`xlsx` atau `csv`).
bool ekstensiDiizinkan(String fileName) {
  final trimmed = fileName.trim();
  if (trimmed.isEmpty) return false;

  final baseName = trimmed.split(RegExp(r'[/\\]')).last;
  final dotIndex = baseName.lastIndexOf('.');
  if (dotIndex <= 0 || dotIndex == baseName.length - 1) return false;

  final ext = baseName.substring(dotIndex + 1).toLowerCase();
  return ext == 'xlsx' || ext == 'csv';
}

/// Meratakan peta `errors` dari respons validasi server (nilai `List` atau `String`)
/// menjadi daftar pesan datar dengan urutan stabil.
List<String> ratakanGalat(Map<String, dynamic>? errors) {
  if (errors == null || errors.isEmpty) return const [];

  final hasil = <String>[];
  for (final nilai in errors.values) {
    if (nilai is List) {
      for (final item in nilai) {
        final teks = item?.toString().trim() ?? '';
        if (teks.isNotEmpty) {
          hasil.add(teks);
        }
      }
    } else if (nilai is String) {
      final teks = nilai.trim();
      if (teks.isNotEmpty) {
        hasil.add(teks);
      }
    } else if (nilai != null) {
      final teks = nilai.toString().trim();
      if (teks.isNotEmpty) {
        hasil.add(teks);
      }
    }
  }
  return hasil;
}

/// Membentuk teks ringkas baris gagal dari item galat impor.
///
/// Contoh: `Baris 5 (RA-1) · jenis_kelamin: alasan`.
/// Bagian bernilai `null`/kosong dilewati; bila `baris` bernilai `null`, hanya `alasan`.
String teksBarisGagal(Map<dynamic, dynamic> item) {
  final alasanRaw = item['alasan']?.toString().trim();
  final alasan =
      (alasanRaw != null && alasanRaw.isNotEmpty) ? alasanRaw : 'Data tidak valid';

  final baris = item['baris'];
  if (baris == null) {
    return alasan;
  }

  final buffer = StringBuffer('Baris $baris');

  final tagId = item['tag_id']?.toString().trim();
  if (tagId != null && tagId.isNotEmpty) {
    buffer.write(' ($tagId)');
  }

  final kolom = item['kolom']?.toString().trim();
  if (kolom != null && kolom.isNotEmpty) {
    buffer.write(' · $kolom');
  }

  buffer.write(': $alasan');
  return buffer.toString();
}

