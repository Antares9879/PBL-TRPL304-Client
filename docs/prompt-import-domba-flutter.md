# Prompt Implementasi — Import Data Domba (XLSX/CSV) · Sisi Flutter

> Repo: client Flutter (Riverpod 3, Dio, go_router, file_picker ^13.1.0). Berkas ini self-contained.
> Backend Laravel dikerjakan terpisah mengikuti kontrak di bagian 3. Semua keputusan bagian 2 sudah DISETUJUI pemilik proyek.

---

## 0. Cara kerja (wajib)

1. Baca dulu berkas yang disebut di bagian 1 sebelum menulis kode. Jangan berasumsi isinya.
2. Ketidaksesuaian antara berkas ini dan kode nyata → **berhenti dan laporkan**, jangan memutuskan sendiri.
3. Jangan mengarang API package. Sebelum memakai `FilePicker.saveFile` (atau API lain yang belum dipakai di repo), baca sumber versi terpasang di pub cache dan pastikan nama method, parameter, dan dukungan platformnya.
4. Jangan menyentuh layar/modul lain. Perubahan di luar daftar bagian 4 dilaporkan dulu.
5. Teks UI, komentar, dan dokumen memakai Bahasa Indonesia, mengikuti gaya repo.
6. Gaya kode mengikuti yang sudah ada: hasil service berupa `Map<String, dynamic>` dengan kunci `success`, `message`, `errors`, `data`; `flutter analyze` harus bersih.

---

## 1. Kondisi kode saat ini (sudah diverifikasi)

- `lib/screens/domba/domba_import_sheet.dart` (`DombaImportSheet`): picker hanya `allowedExtensions: ['csv']`; setelah unggah memantau `getImportStatus` tiap 1,5 detik; menganggap selesai bila status `completed|failed|done`; teks UI masih menyebut CSV saja.
- **Bug nyata:** setelah selesai dan `gagal > 0`, sheet memanggil `getImportErrors` lalu `_rowErrors = raw is List ? raw : []`. Namun API mengembalikan `data` berupa **Map** `{job_id, gagal, errors:[...]}`, jadi daftar baris gagal tidak pernah tampil.
- `lib/services/domba_service.dart`: `importDombaCsv(...)`, `getImportStatus(jobId)`, `getImportErrors(jobId)`. Error 422 dari server hanya diambil `message`-nya; peta `errors` dibuang di sheet (hanya `res['message']` ditampilkan).
- `lib/services/api_service.dart`: `Dio` dengan interceptor token; `receiveTimeout` 15 detik.
- `lib/core/access_control.dart`: `canImportDomba(role)` = admin saja (sudah dipakai sheet).
- Entry point: `DombaListScreen` (tombol "Import CSV") dan `ProfileScreen` (menu "Bulk Import Data", subtitle masih "Unggah CSV populasi...") membuka `DombaImportSheet.show(context)`.
- `pubspec.yaml`: `file_picker ^13.1.0`, `dio ^5.11.1`, `flutter_riverpod ^3.4.3`; belum ada `path_provider`, `share_plus`, `open_file`.
- Kode memakai `kIsWeb` di beberapa tempat, jadi web adalah target nyata di samping Android.

---

## 2. Keputusan final (jangan diubah)

| # | Keputusan |
|---|---|
| 1 | Format yang diterima: **XLSX dan CSV**. `.xls` tidak didukung. |
| 2 | Batas: **10 MB** dan **5.000 baris data** (baris dicek server; ukuran juga dicek client sebelum unggah). |
| 3 | Template diunduh dari server (`GET /domba/import/template`), tidak dibundel sebagai asset, supaya selalu sinkron dengan validasi server. |
| 4 | Template berisi dua sheet: `Data` (header saja) dan `Panduan` (cara pengisian + contoh). Pengguna **wajib mengikuti** template; penegakannya oleh server (header dicocokkan, kolom asing ditolak). Client tidak mem-parsing isi file. |
| 5 | Impor bersifat **partial**: baris valid masuk, baris gagal dilaporkan per baris. |
| 6 | Penyimpanan unduhan: pakai **`FilePicker.saveFile` dengan bytes** (jalan di Android/iOS/web/desktop tanpa izin storage khusus) **bila API-nya terverifikasi ada di v13**. Bila tidak ada atau tidak mendukung bytes di platform tertentu, fallback ke `path_provider` + `share_plus` dan **laporkan** paket yang ditambahkan. Jangan menambah dependensi tanpa perlu. |
| 7 | Hanya admin yang melihat/dapat memakai fitur ini (sudah ada; pertahankan). |

---

## 3. Kontrak API yang dikonsumsi

Semua di bawah `/api/v1` (base URL ditangani `ApiService`), admin saja, header `Authorization: Bearer` sudah ditangani interceptor.

### `GET /domba/import/template`
- 200, body biner XLSX (`template-import-domba.xlsx`). **Wajib** `responseType: ResponseType.bytes`.
- Peringatan Dio: saat `responseType` bytes, body respons error (401/403/5xx) juga datang sebagai bytes, bukan Map. Untuk membaca `message` error, decode: `jsonDecode(utf8.decode(bytes))` dibungkus try/catch dengan fallback pesan umum.

### `POST /domba/import` (multipart, field `file`)
- 202: `{"success":true,"data":{"job_id":"<uuid>","status":"queued","total_baris":123}}`
- 422: `{"success":false,"message":"File import tidak valid","errors":{"file":["pesan 1","pesan 2"]}}`. Semua pesan di `errors.file` harus ditampilkan ke pengguna (bukan hanya `message`).
- Penyebab 422: ukuran > 10 MB, ekstensi bukan xlsx/csv, isi tidak cocok ekstensi, sheet `Data` tidak ada, header salah (kolom wajib hilang / kolom tak dikenal / kolom ganda), tidak ada baris data, baris data > 5.000, arsip terlalu besar.
- Kasus khusus: bila PHP server menolak body karena `post_max_size`, pengguna bisa mendapat 422 "file wajib diisi" (menyesatkan). Cek ukuran di client lebih dulu supaya kasus ini jarang tampil.

### `GET /domba/import/{job}/status`
```json
{"success":true,"data":{"job_id":"...","status":"processing","total_baris":500,"berhasil":200,"gagal":3,"baris_diproses":203,"detail_gagal_url":"/domba/import/<job>/errors"}}
```
`status` ∈ `queued | processing | completed | failed`. Status akhir (terminal) hanya `completed` dan `failed`. Hapus penanganan status `done` yang tidak ada di kontrak.

### `GET /domba/import/{job}/errors`
```json
{"success":true,"data":{"job_id":"...","gagal":15,"errors":[
  {"baris":5,"tag_id":"RA-1","kolom":"jenis_kelamin","alasan":"jenis_kelamin harus jantan atau betina"},
  {"baris":null,"tag_id":null,"kolom":null,"alasan":"Hanya 1.000 error pertama yang ditampilkan (total 1500)."}
]}}
```
- `baris`, `tag_id`, `kolom` bisa `null`. Item `baris:null` adalah catatan (pemotongan 1.000 error atau kegagalan fatal job) dan harus ditampilkan sebagai teks biasa tanpa awalan "Baris".
- Nomor `baris` = nomor baris pada spreadsheet (header = baris 1, data mulai baris 2), jadi dapat langsung dicocokkan dengan Excel pengguna.

---

## 4. Berkas yang dibuat / diubah

Diubah:
- `lib/services/domba_service.dart`
  - Tambah `downloadImportTemplate()` → `{success, bytes (Uint8List), fileName}` atau `{success:false, message, status_code}`.
  - Ganti nama `importDombaCsv` → `importDombaFile` (parameter sama: `filePath`, `bytes`, `fileName`). Perbarui semua pemanggil. Pastikan `MultipartFile.fromBytes/fromFile` memakai `filename: fileName` apa adanya (ekstensi `.xlsx`/`.csv` terbawa) dan **jangan** menetapkan `contentType` yang salah.
  - Hasil gagal wajib menyertakan `errors` (Map) dan `status_code` agar UI bisa menampilkan daftar pesan.
  - **Perbaiki bug `getImportErrors`:** kembalikan `data` sebagai `List<Map<String,dynamic>>` yang diambil dari `response.data['data']['errors']` (tangani bila `data` bukan Map atau `errors` bukan List → list kosong), plus `gagal` (int) bila tersedia. Dengan begitu pemanggil yang sudah mengharapkan `List` berfungsi.
- `lib/screens/domba/domba_import_sheet.dart` — rancangan UI di bagian 5.
- `lib/screens/profile/profile_screen.dart`: ubah subtitle menu "Bulk Import Data" menjadi mencerminkan XLSX/CSV (mis. "Unggah XLSX/CSV populasi & pantau status impor"); badge `CSV` → `XLSX/CSV`. Tidak ada perubahan perilaku lain.
- `lib/screens/domba/domba_list_screen.dart`: label tombol `Import\nCSV` → `Import\nData`. Tidak ada perubahan lain.
- `pubspec.yaml`: hanya bila fallback keputusan 6 terpicu.

Dibuat:
- `lib/core/utils/import_utils.dart`: fungsi murni tanpa dependensi Flutter, dapat diuji unit:
  - `String formatBytes(int bytes)` (mis. `1,2 MB`, `340 KB`; gunakan format Indonesia dengan koma desimal).
  - `bool ekstensiDiizinkan(String fileName)` (hanya `xlsx`/`csv`, tak peka huruf besar/kecil).
  - `List<String> ratakanGalat(Map<String, dynamic>? errors)` → daftar pesan datar dari peta `errors` (nilai bisa `List` atau `String`), urutan stabil.
  - `String teksBarisGagal(Map item)` → `Baris 5 (RA-1) · jenis_kelamin: alasan`; bagian yang `null` dilewati; bila `baris` null → hanya `alasan`.
  - konstanta `batasUkuranBytes = 10 * 1024 * 1024`, `batasBaris = 5000`.
- `test/core/utils/import_utils_test.dart`.
- `docs/serah-terima-import-domba-flutter.md`.

Jika `docs/referensi-api-client-flutter.md` ada di repo ini, perbarui entri endpoint impor di dalamnya; jika tidak ada, jangan membuatnya (cukup sebut di serah terima).

---

## 5. Rancangan `DombaImportSheet`

Tetap bottom sheet yang sama (cek akses admin tetap). Tiga langkah berurutan dalam satu sheet:

**Langkah 1 — Unduh template**
- Tombol "Unduh Template (XLSX)" dengan state loading. Tekan → `downloadImportTemplate()` → simpan lewat `FilePicker.saveFile` (nama default `template-import-domba.xlsx`, bytes dari respons).
- Pengguna membatalkan dialog simpan → tidak dianggap galat (tanpa snackbar error).
- Sukses → snackbar "Template disimpan". Gagal → pesan dari server/jaringan di kotak error.
- Teks bantu satu kalimat: "Isi sheet Data mengikuti sheet Panduan. Jangan mengubah nama kolom."

**Langkah 2 — Pilih file**
- Picker `allowedExtensions: ['xlsx', 'csv']` (pertahankan pola `FilePicker.pickFile` yang sudah dipakai repo; verifikasi sesuai versi terpasang).
- Tampilkan nama file dan ukuran (`formatBytes`).
- Validasi client **sebelum unggah**: ekstensi (`ekstensiDiizinkan`) dan ukuran ≤ 10 MB. Gagal → kotak error lokal, tombol unggah tetap nonaktif. (Server tetap validasi ulang; ini hanya penghemat waktu.)
- Teks batas yang terlihat jelas: "Maks. 10 MB · maks. 5.000 baris · format XLSX atau CSV".

**Langkah 3 — Unggah dan pantau**
- Tombol "Mulai Import". Saat 422, tampilkan **semua** pesan dari `errors.file` lewat `ratakanGalat` (daftar bullet di kotak error), diawali `message`. Pengguna harus bisa memperbaiki file dan memilih ulang tanpa menutup sheet.
- Sukses 202 → simpan `job_id`, tampilkan lencana status, mulai polling 1,5 detik.
- Progres **determinan**: `LinearProgressIndicator(value: baris_diproses / total_baris)` bila `total_baris > 0`; selain itu indeterminan. Teks: `Diproses 203 dari 500 · Berhasil 200 · Gagal 3`.
- Status `queued` → teks "Menunggu antrean server". Bila `queued` bertahan lama, tambahkan petunjuk kecil bahwa worker server harus aktif (hanya setelah 30 detik tanpa perubahan).
- Terminal `completed`: ringkasan `Total · Berhasil · Gagal`. Bila `berhasil > 0` → `ref.read(dombaListProvider.notifier).fetchInitial()` (perilaku lama). Bila `gagal > 0` → ambil `getImportErrors` dan tampilkan daftar (maks tinggi 180–220 px, scroll) memakai `teksBarisGagal`.
- Terminal `failed`: pesan jelas "Import gagal diproses di server" plus item galat fatal dari endpoint errors bila ada. Jangan tampilkan teks teknis lain.
- Polling: hentikan di status terminal; toleransi 3 galat jaringan berturut-turut sebelum berhenti dengan pesan; batas total pemantauan 10 menit, lalu hentikan dengan pesan "Pemantauan dihentikan. Cek kembali nanti." (job tetap berjalan di server). `Timer` selalu dibatalkan di `dispose`.
- Bila sheet ditutup saat polling, jangan memanggil `setState` setelah `dispose` (cek `mounted`; sudah menjadi pola repo).
- Setelah selesai, tombol utama berubah menjadi "Impor File Lain" yang mereset state (file, job, error) tanpa menutup sheet.

Hal yang **tidak** dilakukan: mem-parsing isi XLSX/CSV di client, menyimpan template sebagai asset, mengubah pola Riverpod/`StatefulWidget` yang sudah dipakai sheet ini.

---

## 6. Aturan keras

- Jangan menaruh token, `job_id`, atau isi file di log (`debugPrint`) selain yang sudah ada.
- Jangan menampilkan `e.toString()`/stack trace mentah ke pengguna; pakai pesan server atau pesan umum Bahasa Indonesia.
- Unggah dan polling tidak boleh berjalan bila peran bukan admin.
- Semua `setState` setelah `await` dijaga `if (!mounted) return;`.
- Tidak ada konfigurasi platform baru (permission manifest) kecuali fallback keputusan 6 benar-benar membutuhkannya; bila ya, laporkan perubahan `AndroidManifest.xml`/`Info.plist` di serah terima.

---

## 7. Urutan kerja dan checkpoint

1. Baca berkas bagian 1. Baca API `file_picker` terpasang (`pickFile` dan `saveFile`: parameter, platform, perilaku saat dibatalkan). **Putuskan jalur unduhan** (keputusan 6) dan catat hasilnya.
2. `import_utils.dart` + tes unit. **Checkpoint:** `flutter test test/core/utils/import_utils_test.dart` hijau.
3. `DombaService`: `downloadImportTemplate`, `importDombaFile`, perbaikan `getImportErrors`, penyertaan `errors`/`status_code`.
4. `DombaImportSheet` (bagian 5). **Checkpoint:** `flutter analyze` bersih.
5. Ubah teks di `profile_screen.dart` dan `domba_list_screen.dart`.
6. Uji manual (lihat bagian 8) bila ada backend yang berjalan; bila tidak, nyatakan jelas bahwa hanya analisis statis dan tes unit yang dijalankan.
7. Tulis `docs/serah-terima-import-domba-flutter.md`.

---

## 8. Skenario uji manual (dengan backend aktif)

1. Admin: Unduh template → berkas `.xlsx` tersimpan, terbuka di Excel dengan sheet `Data` dan `Panduan`.
2. Pilih file `.pdf`/`.xls` → ditolak di client. Pilih file > 10 MB → ditolak di client.
3. Unggah file dengan header salah (kolom hilang, kolom asing) → kotak error menampilkan semua pesan dari server.
4. Unggah file valid kecil → progres bergerak, ringkasan benar, daftar domba ter-refresh.
5. Unggah file dengan sebagian baris salah (tanggal `13/13/2025`, jenis kelamin salah, tag duplikat, tetua tidak ada) → ringkasan `gagal > 0` dan daftar baris gagal tampil dengan nomor baris yang cocok dengan Excel.
6. File CSV dengan delimiter `;` (hasil "Save as CSV" dari Excel Indonesia) → berhasil.
7. Matikan worker server → status tetap `queued` → petunjuk muncul setelah 30 detik.
8. Login sebagai peternak → fitur tidak tersedia/terkunci seperti sebelumnya.
9. Web (bila diuji): unduh template memicu unduhan browser; unggah memakai bytes.

---

## 9. Definition of Done

- Pengguna admin dapat: mengunduh template, memilih XLSX/CSV, mengunggah, memantau progres, dan membaca daftar baris gagal yang benar.
- Bug daftar error (`raw is List`) hilang; pesan 422 server tampil lengkap.
- Tidak ada referensi tersisa ke `importDombaCsv`, status `done`, atau teks "CSV" saja pada UI terkait.
- `flutter analyze` bersih; tes unit baru hijau; tidak ada regresi pada layar domba dan profil.
- `docs/serah-terima-import-domba-flutter.md` memuat: ringkasan perubahan, daftar berkas, jalur unduhan yang dipilih beserta alasannya (versi `file_picker` terverifikasi), dependensi/permission yang ditambah (atau "tidak ada"), asumsi, hasil uji manual yang benar-benar dijalankan, dan keterbatasan (client tidak memvalidasi isi file; pemantauan berhenti setelah 10 menit padahal job server bisa lanjut).
