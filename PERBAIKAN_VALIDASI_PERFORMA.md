# Perbaikan Masalah Validasi Pencatatan Performa Domba

## Masalah yang Ditemukan

Saat admin maupun peternak melakukan pencatatan performa individu domba, inputan selalu ditolak dengan message "gagal validasi".

## Akar Masalah

Berdasarkan analisis kontrak API (dokumen `kontrak-api-smart-breeding.md` Bagian 5 - Modul 3), ditemukan bahwa:

**Field `client_uuid` tidak dikirim** - API memerlukan field `client_uuid` (UUID) yang **WAJIB** untuk keperluan idempotency, tetapi implementasi Flutter tidak mengirimkannya sama sekali.

## Perbaikan yang Dilakukan

### 1. Penambahan Package UUID
**File:** `pubspec.yaml`
- Menambahkan dependency `uuid: ^4.5.1` untuk generate UUID

### 2. Update Form Pencatatan Performa
**File:** `lib/screens/domba/domba_detail_screen.dart`

#### Perubahan:
- **Import package uuid**
  ```dart
  import 'package:uuid/uuid.dart';
  ```

- **Generate client_uuid otomatis**
  ```dart
  const uuid = Uuid();
  final clientUuid = uuid.v4();
  ```

- **Mengirim client_uuid dalam request**
  ```dart
  final Map<String, dynamic> requestData = {
    'client_uuid': clientUuid,
    'domba_id': widget.domba!.id,
    'tanggal_catat': nowStr,
    'berat': berat,
  };
  ```

- **Validasi tetap ketat** - Berat wajib diisi:
  - Berat: **WAJIB**, 0.5 - 200 kg
  - BCS Score: Opsional, 1.0 - 5.0
  - Catatan Kesehatan: Opsional, max 2000 karakter

- **Hanya mengirim field yang diisi** untuk field opsional:
  ```dart
  if (bcs != null) requestData['bcs_score'] = bcs;
  if (catatanText.isNotEmpty) requestData['catatan_kesehatan'] = catatanText;
  ```

## Aturan Validasi yang Diterapkan

| Field | Status | Aturan |
|---|---|---|
| `client_uuid` | ✅ **WAJIB** | UUID v4, di-generate otomatis |
| `domba_id` | ✅ **WAJIB** | ID domba yang sedang dilihat |
| `tanggal_catat` | ✅ **WAJIB** | Tanggal hari ini (YYYY-MM-DD) |
| `berat` | ✅ **WAJIB** | 0.5 - 200 kg, maks. 2 desimal |
| `bcs_score` | ⭕ Opsional | 1.0 - 5.0, maks. 1 desimal |
| `catatan_kesehatan` | ⭕ Opsional | Teks bebas, maks. 2000 karakter |

## Cara Testing

1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Jalankan aplikasi dan buka detail domba

3. Klik tombol "Input Data Tracking / Timbangan Baru"

4. Test berbagai skenario:
   - ✅ Isi hanya Berat (wajib berhasil)
   - ✅ Isi Berat + BCS Score
   - ✅ Isi Berat + Catatan Kesehatan
   - ✅ Isi semua field
   - ❌ Tidak isi Berat (harus error: "Berat badan wajib diisi")
   - ❌ Isi berat di luar range seperti 300 (harus error)
   - ❌ Isi BCS di luar range seperti 6.5 (harus error)

## Status

✅ **SELESAI** - Perbaikan telah diimplementasikan dan siap untuk testing.

---

**Catatan:** 
- Masalah utama adalah **hilangnya field `client_uuid`** yang wajib dikirim ke API
- Field `berat` tetap **WAJIB** sesuai kebutuhan bisnis untuk tracking pertumbuhan domba
- UUID di-generate otomatis di client untuk keperluan idempotency (mencegah duplikasi saat retry)

