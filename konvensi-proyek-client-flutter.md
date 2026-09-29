# Konvensi & Struktur Proyek — Client (Flutter)
## Smart Breeding Domba

> Kontrak API ada di repo `server-laravel` (`kontrak-api-smart-breeding.md`). Pemetaan layar↔endpoint ada di `referensi-api-client-flutter.md`. Dokumen ini fokus ke konvensi kode & struktur proyek Flutter itu sendiri.

---

## 1. Ringkasan Stack

| Komponen | Pilihan |
|---|---|
| Framework | Flutter (Android & iOS) |
| State management | **Riverpod** (`flutter_riverpod`, tanpa code generation — lihat catatan 3.1) |
| HTTP client | **Dio** (bukan `http` bawaan — butuh interceptor untuk token & parsing envelope) |
| Local storage offline | `sqflite` (antrean sinkronisasi Modul 3) |
| Autentikasi | Token Sanctum, disimpan via `flutter_secure_storage` |

---

## 2. Struktur Folder (Feature-First)

```
lib/
├── main.dart
├── app.dart                      // MaterialApp, route table, tema
├── core/
│   ├── config/
│   │   └── env.dart               // baca API_BASE_URL dari .env
│   ├── network/
│   │   ├── dio_client.dart        // instance Dio + interceptor auth & logging
│   │   ├── api_response.dart      // parsing envelope {success, data, meta}
│   │   └── api_exception.dart     // exception dari error envelope
│   ├── storage/
│   │   └── secure_storage.dart    // wrapper flutter_secure_storage (token)
│   ├── widgets/
│   │   └── paginated_list_view.dart  // widget generik cursor pagination (dipakai ulang di 5+ layar)
│   ├── providers/
│   │   └── paginated_notifier.dart   // base class AsyncNotifier untuk daftar cursor-paginated
│   └── theme/
│       └── app_theme.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── auth_api.dart
│   │   │   └── auth_repository.dart
│   │   ├── domain/
│   │   │   └── user_model.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── login_screen.dart
│   │       └── providers/
│   │           └── auth_provider.dart
│   ├── domba/
│   │   ├── data/
│   │   │   ├── domba_api.dart
│   │   │   └── domba_repository.dart
│   │   ├── domain/
│   │   │   └── domba_model.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── domba_list_screen.dart
│   │       │   ├── domba_detail_screen.dart
│   │       │   ├── domba_form_screen.dart      // Screen 3A
│   │       │   └── domba_import_screen.dart    // Screen 3B
│   │       ├── providers/
│   │       │   └── domba_list_provider.dart
│   │       └── widgets/
│   │           └── domba_card_widget.dart
│   ├── pedigree/
│   │   └── ...                    // Screen 5, konsumsi GET /domba/{id}/pedigree
│   ├── performa/
│   │   ├── data/
│   │   │   ├── performa_api.dart
│   │   │   ├── performa_repository.dart
│   │   │   ├── performa_local_datasource.dart   // tabel sqflite pending_sync
│   │   │   └── sync_service.dart                // logic background sync
│   │   ├── domain/
│   │   │   └── performa_model.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── performa_screen.dart          // Screen 6 (grafik + input)
│   │       └── providers/
│   │           └── performa_provider.dart
│   ├── breeding/                   // Modul 4 + Modul 7 (satu fitur, sesuai hub navigasi)
│   │   ├── data/
│   │   │   ├── kekerabatan_api.dart
│   │   │   └── perkawinan_api.dart
│   │   ├── domain/
│   │   │   ├── kekerabatan_model.dart
│   │   │   └── perkawinan_model.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── breeding_hub_screen.dart      // Screen 7A
│   │       │   ├── mode_selector_screen.dart     // Screen 16
│   │       │   ├── cek_pasangan_screen.dart       // Screen 7B (Mode 1)
│   │       │   ├── ranking_screen.dart            // Screen 7C (Mode 2)
│   │       │   ├── rekomendasi_gabungan_screen.dart // Screen 7D (Mode 3)
│   │       │   ├── riwayat_perkawinan_screen.dart // Screen 12B
│   │       │   ├── catat_perkawinan_screen.dart   // Screen 12C
│   │       │   └── lapor_kelahiran_screen.dart    // Screen 22
│   │       └── providers/
│   ├── dashboard/
│   │   └── ...                    // Screen 2
│   ├── verifikasi/
│   │   └── ...                    // Screen 10 (admin) — GET /domba?status_verifikasi=pending, bulk-verify
│   └── users/
│       └── ...                    // Screen 11 (admin) — manajemen pengguna
└── shared/
    └── models/
        └── paginated_result.dart  // generic {data: List<T>, nextCursor, hasMore}
```

**Kenapa `breeding` satu folder untuk Modul 4 & 7:** mengikuti struktur navigasi yang sudah ditetapkan (satu hub dengan sub-halaman) — memisahkannya jadi dua folder feature hanya menambah indirection tanpa manfaat, karena keduanya selalu diakses dari satu pintu masuk yang sama.

---

## 3. Aturan Penamaan

### 3.1 File & Kelas

| Suffix file | Isi | Contoh kelas |
|---|---|---|
| `_screen.dart` | Widget halaman penuh (routed) | `DombaListScreen` |
| `_widget.dart` | Widget reusable dalam satu fitur | `DombaCardWidget` |
| `_provider.dart` | Provider/Notifier Riverpod | `DombaListNotifier`, `dombaListProvider` |
| `_repository.dart` | Abstraksi gabungan API + local storage | `DombaRepository` |
| `_api.dart` | Panggilan Dio mentah untuk satu fitur | `DombaApi` |
| `_model.dart` | Model data (`fromJson`/`toJson`) | `Domba` (nama entitas polos, tanpa akhiran "Model" — hindari stutter) |

**Riverpod tanpa code generation:** dipakai `NotifierProvider`/`AsyncNotifierProvider` bawaan `flutter_riverpod` 2.x, **bukan** `riverpod_generator` (`@riverpod` + `build_runner`). Alasan: `build_runner` menambah langkah build (watch mode, potensi konflik file `.g.dart` di git) yang tidak sepadan manfaatnya untuk tim dengan tekanan waktu semester — cukup pakai Riverpod versi manual yang sudah cukup ringkas sejak versi 2.

### 3.2 Konvensi Umum
- File: `snake_case.dart` (standar Dart, ditegakkan linter)
- Class/enum: `PascalCase`
- Variabel/fungsi: `camelCase`
- Provider instance (bukan class Notifier-nya): `camelCase` diakhiri `Provider` (mis. `dombaListProvider`)

---

## 4. Lapisan Networking

**`core/network/dio_client.dart`** — satu instance `Dio` global:
- Interceptor 1: menyisipkan header `Authorization: Bearer <token>` dari `secure_storage.dart` ke setiap request (kecuali `/auth/login`)
- Interceptor 2 (hanya mode debug): logging request/response untuk debugging
- Base URL diambil dari `core/config/env.dart`, bukan hardcoded

**`core/network/api_response.dart`** — parsing generik:
```dart
class ApiResponse<T> {
  final bool success;
  final T? data;
  final Map<String, dynamic>? meta;
  // fromJson(json, T Function(dynamic) fromJsonT)
}
```
Dipakai di semua `*_api.dart` supaya tidak menulis ulang parsing `{success, data, meta}` di tiap endpoint.

**`core/network/api_exception.dart`** — exception dari response error (`success: false`), membawa `message` dan `errors` (map validasi per field) sesuai format di kontrak API Bagian 1.3.

---

## 5. Pola Cursor Pagination (Reusable)

Dipakai di 5 layar: Domba, Perkawinan, Users, Audit Log (jika admin butuh), rekomendasi Mode 2/3.

- `core/providers/paginated_notifier.dart` — base `AsyncNotifier` generik: menyimpan `List<T>`, `nextCursor`, `hasMore`; method `loadMore()` dipanggil widget saat scroll mendekati akhir list
- `core/widgets/paginated_list_view.dart` — widget generik menerima `notifier` + `itemBuilder`, menangani `ScrollController` + indikator loading di akhir list
- Setiap fitur (`domba_list_provider.dart`, dst) tinggal extends base ini dengan fetcher spesifik feature-nya, tidak menulis ulang logic scroll/cursor dari nol

---

## 6. Local Storage & Sinkronisasi Offline (Modul 3)

**`features/performa/data/performa_local_datasource.dart`** — tabel sqflite `performa_pending_sync`:
```sql
CREATE TABLE performa_pending_sync (
  client_uuid TEXT PRIMARY KEY,
  domba_id INTEGER,
  tanggal_catat TEXT,
  berat REAL,
  bcs_score REAL,
  catatan_kesehatan TEXT,
  status TEXT DEFAULT 'pending_sync', -- pending_sync / syncing / synced
  created_at TEXT
);
```

**`features/performa/data/sync_service.dart`:**
- Dengar perubahan status koneksi (`connectivity_plus`)
- Saat online: ambil semua baris `status = pending_sync`, kirim satu-per-satu ke `POST /performa` (memakai `client_uuid` yang sama untuk idempotency)
- Sukses → hapus dari tabel lokal; gagal → biarkan `pending_sync`, coba lagi di siklus berikutnya (retry dengan backoff sederhana, bukan retry agresif tanpa jeda)

---

## 7. Konfigurasi Environment

- Paket `flutter_dotenv`, file `.env` (di-gitignore) + `.env.example` (dikomit, tanpa nilai asli) — pola yang sama dengan konvensi `.env` Laravel yang sudah familiar dari proyek sebelumnya, mengurangi kurva belajar konfigurasi baru
- Variabel minimal: `API_BASE_URL`

```
# .env.example
API_BASE_URL=https://api-dev.smartbreeding.example.com/api/v1
```

---

## 8. Daftar Library Inti

| Package | Versi | Kegunaan |
|---|---|---|
| flutter_riverpod | ^2.5 | State management |
| dio | ^5.4 | HTTP client |
| flutter_secure_storage | ^9.0 | Simpan token Sanctum |
| sqflite | ^2.3 | Local DB antrean offline-sync |
| connectivity_plus | ^6.0 | Deteksi status koneksi untuk trigger sync |
| flutter_dotenv | ^5.1 | Konfigurasi environment |
| uuid | ^4.4 | Generate `client_uuid` untuk idempotency |
| intl | ^0.19 | Format tanggal/angka |

*(Versi di atas acuan minimum saat dokumen ditulis — sesuaikan ke versi stabil terbaru saat instalasi.)*

---

## 9. Setup Awal Proyek

1. `git clone <url-repo>`
2. `flutter pub get`
3. `cp .env.example .env` → isi `API_BASE_URL` sesuai environment (dev/staging)
4. `flutter run`

---

## 10. Strategi Mock Data Sementara (Selama Server Belum Siap)

Tim melaporkan progress sisi client lebih dulu sementara `server-laravel` masih berjalan paralel. Mock data dipakai sebagai jembatan sementara — **bukan sekadar tempelan cepat**, karena kalau tidak disiplin, migrasi ke API asli nanti butuh rombak ulang kode.

### 10.1 Aturan Inti

1. **Mock WAJIB mengikuti bentuk exact dari `kontrak-api-smart-breeding.md`** — nama field, tipe data, struktur envelope `{success, data, meta}`, format cursor pagination. Tidak boleh disederhanakan atau ditebak-tebak.
2. **Mock tidak boleh ditaruh langsung di widget/screen** — selalu lewat interface `*_api.dart` yang sama, dengan dua implementasi (`...ApiReal` dan `...ApiFake`) dipilih lewat satu provider, supaya migrasi nanti cukup ganti satu baris, bukan mencari-ganti di banyak file.
3. **Mock wajib mensimulasikan kondisi buruk**, bukan cuma happy path — state kosong, state error, dan delay (`Future.delayed`) supaya loading state benar-benar teruji, bukan baru ketahuan rusak saat API asli lebih lambat dari mock instan.
4. **Status migrasi dilacak eksplisit per fitur** (lihat 10.3), diupdate tiap kali satu fitur pindah dari mock ke API asli.
5. **Pelaporan progress harus jujur soal apa yang benar-benar tervalidasi.** "UI selesai, terintegrasi mock" ≠ "fitur selesai, teruji dengan backend asli". Untuk Modul 7 khususnya, mock hanya menampilkan angka contoh yang masuk akal — **tidak memvalidasi logika kalkulasi kekerabatan/skor performa sungguhan**, karena logika itu hidup di server.

### 10.2 Struktur Folder Tambahan

```
lib/
├── core/
│   └── config/
│       └── env.dart              // tambahkan flag: static bool useMockApi
├── features/
│   └── domba/
│       └── data/
│           ├── domba_api.dart          // abstract interface
│           ├── domba_api_real.dart     // implementasi Dio
│           └── domba_api_fake.dart     // implementasi mock
assets/
└── mock/
    ├── domba_list.json
    ├── domba_detail.json
    ├── pedigree.json
    ├── performa.json
    ├── kekerabatan_check.json
    ├── kekerabatan_recommend.json
    ├── perkawinan.json
    ├── dashboard_summary.json
    └── users.json
```

- File JSON di `assets/mock/` **disalin persis dari contoh response di `kontrak-api-smart-breeding.md`** — bukan dikarang ulang, supaya bentuknya benar-benar identik dengan kontrak.
- `env.dart`: `static const bool useMockApi = bool.fromEnvironment('USE_MOCK', defaultValue: true);` — dikontrol lewat `--dart-define=USE_MOCK=false` saat endpoint asli sudah siap, tanpa perlu ubah kode.

**Contoh pola provider (berlaku sama untuk semua fitur):**
```dart
final dombaApiProvider = Provider<DombaApi>((ref) =>
  Env.useMockApi ? DombaApiFake() : DombaApiReal(ref.watch(dioClientProvider)));
```

### 10.3 Checklist Migrasi Mock → API Asli

*(Update kolom Status tiap kali satu endpoint pindah ke backend asli — jangan biarkan tabel ini basi sampai submission akhir.)*

| Fitur/Endpoint | Status | Catatan |
|---|---|---|
| Auth (login) | Mock | |
| Domba (list, detail, tambah, verify) | Mock | |
| Pedigree Viewer | Mock | |
| Performa | Mock | |
| Perkawinan & Lapor Kelahiran | Mock | |
| Kekerabatan Mode 1/2/3 | Mock | **Prioritas tinggi divalidasi dengan API asli** — ini inti fungsional "smart breeding", angka dari mock tidak boleh dianggap representatif |
| Dashboard | Mock | |
| Manajemen Pengguna | Mock | |
| Audit Log | Mock | |

---

## Hal yang Masih Terbuka

- Konvensi Git branching/commit message belum dibahas di dokumen ini — buat dokumen terpisah kalau tim butuh standarisasi itu juga
- Testing (unit/widget test) belum diwajibkan secara eksplisit di sini mengingat tekanan waktu semester yang berulang kali jadi pertimbangan di proyek ini — **satu pengecualian yang disarankan**: logic `sync_service.dart` (offline sync) sebaiknya tetap diuji unit test, karena kegagalan di situ berisiko kehilangan data performa secara diam-diam tanpa error yang terlihat pengguna
