# Referensi API — Client (Flutter)

> **Kontrak API lengkap TIDAK diduplikasi di sini.** Sumber kebenaran ada di repo `server-laravel`, file `kontrak-api-smart-breeding.md`. Dokumen ini hanya berisi hal-hal yang spesifik ke implementasi sisi client — kalau ada perbedaan antara dokumen ini dan kontrak server, **kontrak server yang benar**, laporkan sebagai bug dokumentasi.

## Link
- Kontrak API otoritatif: `<link ke file/README repo server-laravel>` *(isi setelah repo server di-push)*

## Hal spesifik client yang perlu diingat saat implementasi

| Poin | Catatan |
|---|---|
| Base URL | Disimpan di `.env`/config Flutter (`API_BASE_URL`), berbeda untuk dev/staging/prod — **tidak** di-hardcode |
| Token Sanctum | Disimpan di secure storage (`flutter_secure_storage`), bukan `SharedPreferences` biasa (token adalah kredensial) |
| `client_uuid` (idempotency) | Dibuat di client (`uuid` package) **saat data pertama kali disimpan ke local DB (sqflite/Hive)**, bukan saat request dikirim — supaya retry setelah gagal koneksi tetap pakai UUID yang sama |
| Pagination | Infinite scroll — simpan `next_cursor` dari response terakhir, kirim di request berikutnya; reset cursor (kosongkan) setiap kali filter/pencarian berubah |
| Response envelope | Selalu cek `success` sebelum membaca `data` — jangan asumsikan `data` selalu ada di response error |
| Role-based UI | Field `role` dari `GET /auth/me` menentukan tab/menu yang ditampilkan (lihat struktur navigasi di bawah) |

## Struktur Navigasi (pemetaan lengkap layar → endpoint)

4 tab utama (Bottom Navigation): **Beranda, Domba, Breeding, Profil**. Role (admin/peternak) menentukan varian tampilan Tab Profil dan menu yang terkunci — didapat dari `GET /auth/me`.

### Alur Autentikasi
- **Screen 1 — Login** → `POST /auth/login`

### Tab 1 — Beranda
- **Screen 2 — Dashboard** → `GET /dashboard/summary`

### Tab 2 — Domba
- **Screen 3 — Data Domba** → `GET /domba` (filter: `status`, `jenis_kelamin`, `ras`, `search`; cursor pagination/infinite scroll)
  - **Screen 3A — Modal Tambah Domba** → `POST /domba`
  - **Screen 3B — Modal Import Data (XLSX/CSV)** → `GET /domba/import/template`, `POST /domba/import`, polling `GET /domba/import/{job_id}/status`, detail galat `GET /domba/import/{job_id}/errors`
- **Screen 4 — Detail Profil Domba** → `GET /domba/{id}`
  - **Screen 5 — Pedigree Viewer** → `GET /domba/{id}/pedigree`
  - **Screen 6 — Performa Domba** → `GET /performa?domba_id=` (tampil grafik), input baru → `POST /performa`

### Tab 3 — Breeding
- **Screen 7A — Hub Pemuliaan** (murni navigasi, tidak ada panggilan API sendiri)
  - **Screen 16 — Mode Selector** (murni navigasi)
    - **Screen 7B — Mode 1 (Cek Pasangan)** → `GET /kekerabatan/check?domba_a=&domba_b=`
    - **Screen 7C — Mode 2 (Ranking Pejantan)** → `GET /kekerabatan/recommend/{domba_id}?mode=kekerabatan`
    - **Screen 7D — Mode 3 (Gabungan)** → `GET /kekerabatan/recommend/{domba_id}?mode=gabungan&profil=konservatif|seimbang|fokus_mutu`
  - **Screen 12B — Riwayat Perkawinan** → `GET /perkawinan` (filter status: aktif/kelahiran tercatat)
    - **Screen 12C — Catat Perkawinan Baru** → `POST /perkawinan`
    - **Screen 22 — Laporkan Kelahiran** → `POST /perkawinan/{id}/laporkan-kelahiran`

### Tab 4 — Profil
- **Screen 13 — Profil Admin** → `GET /auth/me` + link ke:
  - **Screen 10 — Verifikasi Entri** → daftar dari `GET /domba?status_verifikasi=pending`, aksi `POST /domba/{id}/verify` (satu) atau `POST /domba/bulk-verify` (tombol "Verifikasi Semua")
  - **Screen 11 — Manajemen Pengguna** → `GET /users`, `POST /users`, `PUT /users/{id}`
  - Shortcut ke Screen 3B (Import) dan monitoring sinkronisasi offline (lihat di bawah)
- **Screen 13B — Profil Peternak** → `GET /auth/me` + modul **Offline-First Sync**:
  - Antrean lokal `sqflite` dibaca langsung dari local DB (tidak lewat API)
  - Tombol "Sinkron Sekarang" memicu proses pengiriman antrean `pending_sync` ke `POST /performa` (lihat Bagian 3.4 dokumen desain utama)
  - Menu terkunci (lock icon) ditentukan dari `role` di `GET /auth/me` — bukan hardcode di UI, supaya kalau matriks hak akses berubah, cukup update logic satu tempat

---

**Catatan konsistensi:** Screen 10 (Verifikasi) menyebut penanganan khusus "Foundation Stock" (ternak tanpa tetua tercatat secara sengaja, F=0.00%) — di request `POST /domba/{id}/verify`, ini dikirim lewat field `is_foundation_stock: true` saat admin menandai individu tersebut, **bukan** sekadar mengosongkan `sire_id`/`dam_id` (dua kondisi itu dibedakan sistem, lihat dokumen desain utama Bagian 5, Modul 7).
