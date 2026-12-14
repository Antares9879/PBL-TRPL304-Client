/// Utilitas murni untuk validasi dan pemformatan rentang tanggal Audit Log (WIB / UTC+7).
const int batasRentangHariAuditLog = 90;

const List<String> _namaBulanPendek = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Mengembalikan tanggal hari ini menurut zona waktu WIB (`Asia/Jakarta` / `UTC+7`).
DateTime tanggalWibHariIni([DateTime? referensi]) {
  final wib = (referensi ?? DateTime.now()).toUtc().add(const Duration(hours: 7));
  return DateTime(wib.year, wib.month, wib.day);
}

/// Memformat [DateTime] menjadi string `YYYY-MM-DD`.
String formatTanggalYmd(DateTime tanggal) {
  final y = tanggal.year.toString().padLeft(4, '0');
  final m = tanggal.month.toString().padLeft(2, '0');
  final d = tanggal.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Memformat string `YYYY-MM-DD` menjadi tampilan ringkas berbahasa Indonesia (`07 Des 2026`).
String formatTanggalRingkasId(String? ymd) {
  if (ymd == null || ymd.trim().isEmpty) return '-';
  final parsed = DateTime.tryParse(ymd.trim());
  if (parsed == null) return ymd;
  final hari = parsed.day.toString().padLeft(2, '0');
  final bulan = _namaBulanPendek[parsed.month - 1];
  return '$hari $bulan ${parsed.year}';
}

/// Memvalidasi pasangan `tanggal_dari` dan `tanggal_sampai` sesuai kontrak API (`<= 90` hari).
/// Mengembalikan `null` jika valid, atau pesan error berbahasa Indonesia jika tidak valid.
String? validasiRentangTanggalAuditLog(DateTime? dari, DateTime? sampai) {
  if (dari != null && sampai != null) {
    final start = DateTime(dari.year, dari.month, dari.day);
    final end = DateTime(sampai.year, sampai.month, sampai.day);

    if (start.isAfter(end)) {
      return 'Tanggal mulai tidak boleh melebihi tanggal akhir.';
    }
    if (end.difference(start).inDays > batasRentangHariAuditLog) {
      return 'Rentang tanggal maksimal 90 hari.';
    }
  }
  return null;
}

/// Menghitung rentang preset kalender dalam WIB.
({DateTime dari, DateTime sampai}) rentangPresetAuditLog(
  String preset, [
  DateTime? referensiWib,
]) {
  final today = referensiWib != null
      ? DateTime(referensiWib.year, referensiWib.month, referensiWib.day)
      : tanggalWibHariIni();

  switch (preset) {
    case 'hari_ini':
      return (dari: today, sampai: today);
    case '30_hari':
      return (dari: today.subtract(const Duration(days: 29)), sampai: today);
    case '90_hari':
      return (dari: today.subtract(const Duration(days: 89)), sampai: today);
    case '7_hari':
    default:
      return (dari: today.subtract(const Duration(days: 6)), sampai: today);
  }
}
