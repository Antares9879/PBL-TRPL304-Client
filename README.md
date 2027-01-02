# Smart Breeding Domba

Aplikasi mobile untuk mencatat data, silsilah, performa, dan perkawinan domba di Rahayu Agro Farm (Batam). Koefisien inbreeding (F) calon pasangan dihitung dengan aturan silsilah (metode tabular Wright, bukan AI/ML) supaya perkawinan sekerabat bisa dihindari.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.13.2-0175C2?logo=dart&logoColor=white)
![Status](https://img.shields.io/badge/status-prototipe%20akademik-yellow)

> Proyek PBL mahasiswa. Data yang ditampilkan bersifat simulasi.

## Tampilan Aplikasi (Screenshots)

| Visualisasi Kekerabatan | Cek Kekerabatan Pasangan Domba | Catat Perkawinan |
| :---: | :---: | :---: |
| <img src="assets/screenshots/Halaman Visualisasi Kekerabatan.png" width="220"/> | <img src="assets/screenshots/Mode 1 Cek Kekerabatan.png" width="220"/> | <img src="assets/screenshots/Form Catat Perkawinan.png" width="220"/> |

## Fitur Utama

Semua pengguna:

- Login dengan peran Admin atau Peternak. Tidak ada registrasi mandiri; akun dibuat oleh Admin.
- Daftar, pencarian, dan penambahan data domba. Entri baru menunggu verifikasi Admin.
- Pohon silsilah (leluhur dan keturunan).
- Pencatatan performa: berat, BCS, dan catatan kesehatan.
- Pencatatan perkawinan dan laporan kelahiran, termasuk kembar.
- Cek kekerabatan satu pasangan, ranking kandidat, dan rekomendasi gabungan (kekerabatan dan performa).

Khusus Admin:

- Edit, verifikasi, dan penonaktifan data domba.
- Impor massal XLSX/CSV (maksimal 10 MB dan 5.000 baris).
- Manajemen pengguna dan audit log.

### Dukungan offline

Saat koneksi terputus, penambahan domba, data performa, perkawinan, dan laporan kelahiran masuk antrean lokal lalu dikirim ketika online. Daftar domba dan riwayat perkawinan memiliki cache baca. Fitur lain membutuhkan koneksi. Antrean dan cache tidak tersedia di web.

## Tech Stack & Package Utama

| Kebutuhan | Package |
| --- | --- |
| Framework | Flutter, Dart `^3.13.2` |
| State management | `flutter_riverpod` |
| Navigasi | `go_router` |
| Networking | `dio` |
| Penyimpanan lokal | `sqflite` (antrean dan cache), `shared_preferences` (token dan URL server) |
| Lainnya | `connectivity_plus`, `file_picker`, `uuid`, `intl` |

Backend: REST API Laravel dengan Sanctum dan MySQL, berada di repositori terpisah. Kontrak API ada di `docs/kontrak-api-smart-breeding.md` pada repositori server.

## Prasyarat

- [Flutter SDK](https://docs.flutter.dev/get-started/install) dengan Dart 3.13.2 atau lebih baru (masih seri 3.x)
- Android Studio atau VS Code dengan ekstensi Flutter dan Dart
- Emulator atau perangkat Android
- Akun aplikasi dari Admin

## Instalasi & Menjalankan Lokal

1. Clone repositori:
   ```bash
   git clone <URL-REPOSITORI>
   cd <NAMA-FOLDER>
   ```

2. Pasang dependensi:
   ```bash
   flutter pub get
   ```

3. Jalankan aplikasi:
   ```bash
   flutter run
   ```

### Mengatur alamat server

Aplikasi tidak memakai file `.env`. Secara bawaan aplikasi terhubung ke **server production**:

```
https://pbl-trpl304-server-production.up.railway.app/api/v1
```

Untuk pengembangan, ganti alamatnya **sebelum login** lewat ikon pengaturan di halaman login, supaya data uji tidak masuk ke production.

| Lingkungan | Base URL |
| --- | --- |
| Emulator Android | `http://10.0.2.2:8000/api/v1` |
| Localhost | `http://127.0.0.1:8000/api/v1` |
| Laragon | `http://domba23.test/api/v1` |
| Perangkat fisik (LAN) | `http://<IP-KOMPUTER>:8000/api/v1` |

## Struktur Folder

```text
lib/
├── core/        # Akses per peran, database lokal, utilitas
├── models/      # Model data
├── providers/   # State Riverpod
├── screens/     # Halaman
├── services/    # Pemanggilan API dan sinkronisasi offline
├── theme/       # Tema aplikasi (mode terang)
├── widgets/     # Widget bersama
└── main.dart    # Entry point dan routing
```

## Pengujian (Testing)

```bash
flutter test
```

Catatan: `test/widget_test.dart` masih berisi tes counter bawaan template Flutter, sehingga diperkirakan gagal sampai diganti atau dihapus. Belum ada integration test.

## Build Aplikasi (Release)

```bash
flutter build apk --release
```

APK ini hanya untuk pengujian internal. Build release masih ditandatangani dengan debug key dan memakai application ID `com.example.*`, jadi belum bisa diterbitkan ke Play Store. Build iOS belum diverifikasi.

## Kontribusi

1. Buat branch fitur (`git checkout -b feat/nama-fitur`). Kontributor luar tim melakukan fork terlebih dahulu.
2. Commit perubahan (`git commit -m "feat: menambah fitur baru"`).
3. Push branch (`git push origin feat/nama-fitur`).
4. Buka Pull Request.

## Lisensi

PBL-TRPL304 Politeknik Negeri Batam Semester Genap 25/26