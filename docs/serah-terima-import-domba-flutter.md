# Dokumen Serah Terima — Import Data Domba (XLSX/CSV) Sisi Flutter

Dokumen ini merangkum implementasi fitur impor massal data domba format **XLSX dan CSV** pada client Flutter berdasarkan spesifikasi `docs/prompt-import-domba-flutter.md` (dikerjakan di branch `main` sesuai konfirmasi pemilik proyek).

---

## 1. Ringkasan Perubahan

1. **Utilitas murni impor (`import_utils.dart`):**
   - Menambahkan konstanta `batasUkuranBytes` (`10 MB`) dan `batasBaris` (`5000`), pemformat ukuran (`formatBytes` dengan koma desimal Bahasa Indonesia), validasi ekstensi `.xlsx`/`.csv` (`ekstensiDiizinkan`, menolak `.xls` dll.), perataan galat validasi 422 (`ratakanGalat`), dan pemformatan pesan baris gagal (`teksBarisGagal`, mendukung `baris: null` tanpa awalan `"Baris"`).
2. **Layanan API (`DombaService`):**
   - Menambah `downloadImportTemplate()` untuk `GET /domba/import/template` dengan `ResponseType.bytes` serta decoding JSON error dari respons bytes secara aman.
   - Mengganti `importDombaCsv(...)` menjadi `importDombaFile(...)` yang mengirim `MultipartFile.fromBytes`/`fromFile` dengan nama file asli (`.xlsx`/`.csv`) tanpa menimpa `contentType` yang keliru, serta mengembalikan peta `errors` dan `status_code` pada respons gagal (termasuk 422).
   - Memperbaiki bug `getImportErrors(jobId)` agar mengekstrak `response.data['data']['errors']` ke `List<Map<String, dynamic>>` pada kunci `data` (serta menyertakan `gagal` jika ada), dan memastikan `getImportStatus` mengembalikan `status_code`/`errors` saat gagal.
3. **Antarmuka Impor 3 Langkah (`DombaImportSheet`):**
   - **Langkah 1 (Unduh Template):** tombol *Unduh Template (XLSX)* dengan status loading, teks panduan *"Isi sheet Data mengikuti sheet Panduan. Jangan mengubah nama kolom."*, penyimpanan lewat `FilePicker.saveFile`, dan snackbar *"Template disimpan"* (pembatalan dialog simpan pada platform native tidak dianggap galat).
   - **Langkah 2 (Pilih File):** `FilePicker.pickFile` dengan `allowedExtensions: ['xlsx', 'csv']`, menampilkan nama file + ukuran (`formatBytes`), pengecekan ukuran melalui `PlatformFile.lengthSync() ?? await length()`, serta validasi lokal ekstensi dan ukuran ≤ 10 MB sebelum tombol unggah diaktifkan.
   - **Langkah 3 (Unggah & Pantau):** menampilkan seluruh galat validasi 422 (`errors.file`) sebagai daftar bullet tanpa menutup sheet; polling progres tiap 1,5 detik dengan `LinearProgressIndicator` determinan (`baris_diproses / total_baris`) saat `processing` dan indeterminan dengan keterangan *"Menunggu antrean server"* saat `queued` (+ petunjuk aktivasi worker setelah 30 detik tanpa perubahan); berhenti otomatis pada status terminal (`completed` / `failed` saja; penanganan `done` dihapus), setelah 3 galat jaringan berturut-turut, atau batas waktu 10 menit (*"Pemantauan dihentikan. Cek kembali nanti."*).
   - Saat `completed`: memanggil `ref.read(dombaListProvider.notifier).fetchInitial()` jika `berhasil > 0`, dan menampilkan daftar baris gagal ter-scroll (maks. tinggi 200 px) dengan `teksBarisGagal` jika `gagal > 0`. Saat `failed`: menampilkan *"Import gagal diproses di server"* serta detail kegagalan dari `/errors` bila tersedia. Tombol aksi utama berubah menjadi *"Impor File Lain"* untuk mereset state.
4. **Entri Poin UI & Referensi API:**
   - Memperbarui tombol `Import\nCSV` → `Import\nData` di `DombaListScreen`.
   - Memperbarui teks deskripsi Admin, badge `CSV` → `XLSX/CSV`, dan subtitle *"Unggah XLSX/CSV populasi & pantau status impor"* di `ProfileScreen`.
   - Memperbarui entri `Screen 3B` pada `docs/referensi-api-client-flutter.md`.

---

## 2. Daftar Berkas

### Berkas Baru
- `lib/core/utils/import_utils.dart`
- `test/core/utils/import_utils_test.dart`
- `docs/serah-terima-import-domba-flutter.md`

### Berkas Diubah
- `lib/services/domba_service.dart`
- `lib/screens/domba/domba_import_sheet.dart`
- `lib/screens/domba/domba_list_screen.dart`
- `lib/screens/profile/profile_screen.dart`
- `docs/referensi-api-client-flutter.md`

---

## 3. Jalur Unduhan yang Dipilih & Alasannya

- **Pilihan:** `FilePicker.saveFile` menggunakan parameter `bytes` (`Uint8List`), `fileName`, dan `mimeType` dari paket `file_picker ^13.1.0` (sudah terpasang di proyek).
- **Verifikasi sumber paket di pub cache:**
  - `file_picker-13.1.0/lib/src/file_picker.dart`: menyediakan `static Future<Uri?> saveFile({required String fileName, required Uint8List bytes, String mimeType = 'application/octet-stream', ...})` dan `static Future<PlatformFile?> pickFile(...)`.
  - `file_picker_platform_interface-4.0.0/lib/src/platform_file.dart`: `PlatformFile` tidak menyediakan getter `.size`, melainkan `int? lengthSync()` dan `Future<int?> length()`.
  - Implementasi platform terpasang yang mendukung `saveFile` dengan `bytes`:
    - Android (`android_file_picker-2.0.1`): memakai Storage Access Framework (`methodChannel.invokeMethod("save", {"bytes": bytes, ...})`) tanpa izin storage tambahan.
    - Web (`file_picker_web-4.1.0`): memicu unduhan browser melalui elemen anchor `<a>` dan selalu mengembalikan `null` meskipun berhasil; kode UI menangani kondisi `kIsWeb` ini agar tetap menampilkan snackbar sukses `"Template disimpan"`.
    - Windows (`windows_file_picker-2.0.1`) & Apple (`file_picker_darwin-2.1.3`): menampilkan dialog simpan native dan menulis `bytes` ke lokasi pilihan pengguna (`null` menandakan batal).
- **Alasan:** Tidak memerlukan paket tambahan (`path_provider`/`share_plus`/`open_file`) dan tidak memerlukan izin storage khusus pada Android/Web/Desktop.

---

## 4. Dependensi & Permission Baru

- **Dependensi baru:** Tidak ada (`pubspec.yaml` tidak diubah).
- **Permission platform baru (`AndroidManifest.xml` / `Info.plist`):** Tidak ada.

---

## 5. Asumsi

- Implementasi dilakukan pada branch **`main`** (atas konfirmasi pemilik proyek karena modul import awal berada di `main`, berbeda dari branch `develop` yang sempat aktif saat awal pembacaan).
- Backend Laravel menyediakan keempat endpoint sesuai Bagian 3 `docs/prompt-import-domba-flutter.md`: `GET /domba/import/template`, `POST /domba/import`, `GET /domba/import/{job}/status` (status terminal `completed` dan `failed`, tanpa `done`), dan `GET /domba/import/{job}/errors` (envelope `{data: {job_id, gagal, errors: [...]}}`).
- Hak akses role Admin tetap dijaga menggunakan `AccessControl.canImportDomba(role)`.

---

## 6. Hasil Verifikasi & Uji

> **Catatan uji manual:** Hanya analisis statis dan tes unit/widget yang dijalankan pada sesi ini; uji integrasi end-to-end dengan backend Laravel aktif (skenario Bagian 8) **belum dijalankan**.

1. **Analisis statis (`flutter analyze --no-pub`):**
   - **0 error** pada seluruh proyek; **0** temuan pada seluruh berkas yang dibuat/diubah di bagian `import_utils.dart`, `import_utils_test.dart`, `domba_service.dart`, `domba_import_sheet.dart`, dan `profile_screen.dart`.
   - Total masih terdapat 17 temuan `info`/`warning` pra-eksisting pada proyek (termasuk 3 pemakaian `withOpacity` pra-eksisting di `domba_list_screen.dart`, 1 `unused_import` di `verifikasi_entri_screen.dart`, 1 `dangling_library_doc_comments` di `access_control.dart`, dan 12 `withOpacity` di berkas lain).
2. **Tes unit & widget (`flutter test --no-pub test/core/utils/import_utils_test.dart test/splash_screen_test.dart test/app_logo_test.dart`):**
   - **10/10 lulus (`All tests passed!`)**: 7 kasus uji di `import_utils_test.dart`, 1 kasus uji di `splash_screen_test.dart`, dan 2 kasus uji di `app_logo_test.dart`.
3. **Pemeriksaan referensi sisa:**
   - Pencarian di `lib/` memastikan tidak ada sisa pemanggilan `importDombaCsv`, status terminal `done`, maupun teks UI yang hanya menyebut CSV pada alur impor.

---

## 7. Keterbatasan

- **Validasi isi file di client terbatas:** Client hanya memvalidasi ekstensi (`.xlsx` / `.csv`) dan ukuran file (maksimal 10 MB) sebelum unggah; validasi struktur sheet `Data`, kecocokan nama kolom header, batas maksimal 5.000 baris data, dan isi sel sepenuhnya ditangani server melalui respons 422 maupun endpoint `/errors`.
- **Batas waktu pemantauan polling 10 menit:** Jika job di server belum mencapai `completed` atau `failed` setelah 10 menit pemantauan, polling dihentikan pada client dengan pesan *"Pemantauan dihentikan. Cek kembali nanti."* sementara proses job di server dapat terus berjalan.
- **Keberhasilan simpan template di Web:** Karena `FilePickerWeb.saveFile` selalu mengembalikan `null` saat memicu unduhan `<a download>`, client tidak dapat mendeteksi pembatalan dialog *Save As* bawaan browser apabila pengguna mengaktifkan prompt lokasi simpan di pengaturan browser.
