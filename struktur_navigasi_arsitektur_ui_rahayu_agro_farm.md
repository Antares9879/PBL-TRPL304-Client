# Dokumentasi Struktur Navigasi & Arsitektur UI
## Aplikasi Mobile "Rahayu Agro Farm — Smart Breeding"
### Proyek Tim PBL — Semester 3 | Mitra: Rahayu Agro Farm (Batam)

---

## 1. Ringkasan Eksekutif & Pola Navigasi Utama

Aplikasi dibangun menggunakan pola navigasi mobile-native (Flutter, Material Design 3) dengan prinsip **Offline-First**, **Role-Based Access Control (Admin Pemuliaan & Peternak Lapangan)**, serta **Rule-Based Selective Mating**.

Navigasi tingkat atas menggunakan **4 Tab Navigasi Utama (Persistent Bottom Navigation Bar)** yang selalu dapat diakses oleh pengguna:

| Tab Navigasi | Ikon & Label | Peran & Tujuan Utama |
|---|---|---|
| **Tab 1** | ⊞ **Beranda** | Dashboard metrik operasional harian, status kawanan ternak, antrean verifikasi pending, dan akses cepat modul inti. |
| **Tab 2** | 🐾 **Domba** | Direktori katalog seluruh kawanan ternak (±2.000 total / ±1.000 breeding stock), pencarian, filter status, profil lengkap, silsilah (pedigree), dan grafik performa. |
| **Tab 3** | 🧬 **Breeding** | Hub pemuliaan ternak yang memisahkan dua alur utama: perhitungan rekomendasi pasangan selektif (Modul 07) dan pencatatan siklus perkawinan/kelahiran (Modul 04). |
| **Tab 4** | 👤 **Profil** | Pengaturan akun pengguna, pemantauan sinkronisasi database offline (`sqflite`), transparansi hak akses/wewenang peran, serta modul administrasi tim & verifikasi sistem. |

---

## 2. Inventaris & Rincian Seluruh Halaman (17 Layar UI)

### 2.1 Alur Autentikasi (Akses Awal)
* **Screen 1 — Login & Role Select**
  * *Tipe Layar:* `mobile_blank` (Full screen bersih tanpa bar navigasi).
  * *Fungsi:* Autentikasi email dan kata sandi pengguna via token Laravel Sanctum.
  * *Catatan Desain:* Tidak menggunakan selector peran manual di form login; peran pengguna (Admin atau Peternak) diresolusi otomatis oleh sistem backend pasca-autentikasi.

---

### 2.2 Tab 1: Beranda (Dashboard Operasional)
* **Screen 2 — Dashboard Admin**
  * *Tipe Layar:* `mobile_tab` (Header Top App Bar + Persistent Bottom Navigation).
  * *Fungsi:* Ringkasan eksekutif populasi domba (Total, Pejantan Aktif, Indukan Produktif, Cempe), status distribusi ras (Garut, Dorper, Texel, Cross), widget antrean verifikasi silsilah yang memerlukan tindakan admin, dan tautan modul cepat.

---

### 2.3 Tab 2: Direktori Domba & Profil Individu
* **Screen 3 — Data Domba (Flock Management)**
  * *Tipe Layar:* `mobile_tab` (Top App Bar + Search + Filter Chips + Bottom Navigation).
  * *Fungsi:* Master data populasi domba dengan penelusuran cepat berbasis nomor Ear Tag, nama, status breeding stock, atau kategori kelamin.
  * *Aksi Atas:* Tombol sejajar di bawah filter: **`+ Tambah Domba Baru`** dan **`Import CSV`**.
* **Screen 3A — Modal Tambah Domba**
  * *Tipe Layar:* `mobile_stack` / Bottom Sheet Modal.
  * *Fungsi:* Form penambahan domba baru tunggal (nama/tag sementara, jenis kelamin, tanggal lahir, ras, status, usulan Sire & Dam). Setiap entri dari peternak otomatis berstatus *pending verifikasi*.
* **Screen 3B — Modal Import CSV**
  * *Tipe Layar:* `mobile_stack` / Bottom Sheet Modal.
  * *Fungsi:* Pengunggahan data populasi massal via spreadsheet Excel/CSV, validasi baris instan di client, template download, dan pengiriman ke antrian background job (*Laravel Queue*).
* **Screen 4 — Detail Profil Domba (Contoh: Sari RA-0988)**
  * *Tipe Layar:* `mobile_stack` (Top App Bar dengan tombol Back).
  * *Fungsi:* Kartu biodata lengkap satu ekor ternak (Ear Tag resmi, ras, umur, status produksi, lokasi kandang), ringkasan metrik bobot terakhir & BCS, serta tombol aksi cepat menuju **Pedigree** dan **Performa**.
* **Screen 5 — Pedigree Viewer (Contoh: Laras RA-1024)**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Visualisasi pohon silsilah keluarga (Sire/Dam, Grand-Sire/Grand-Dam) hingga kedalaman multi-generasi berbasis recursive traversal, dilengkapi indikator kelengkapan rekaman silsilah di setiap simpul.
* **Screen 6 — Performa Domba (Contoh: Laras RA-1024)**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Visualisasi grafik perkembangan bobot badan ternak, histori penilaian Body Condition Score (BCS), dan riwayat kesehatan harian berformat *append-only*.

---

### 2.4 Tab 3: Hub Pemuliaan (Breeding) & Siklus Reproduksi
* **Screen 7A — Hub Pemuliaan (Breeding Menu)**
  * *Tipe Layar:* `mobile_tab` (Tab Breeding aktif).
  * *Fungsi:* Gerbang pemuliaan sederhana dengan 2 kartu navigasi utama yang jelas:
    1. **Cek Kekerabatan & Rekomendasi Pasangan** $\rightarrow$ Menuju kalkulasi ilmiah Wright (Screen 16).
    2. **Riwayat Perkawinan & Kelahiran** $\rightarrow$ Menuju log lapangan Modul 04 (Screen 12B).
* **Screen 16 — Pilih Jenis Analisis (Mode Selector)**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Layar pemilih mode analisis Modul 07 dengan 3 kartu independen:
    * *Mode 1:* Cek Kekerabatan Pasangan Spesifik (1-on-1).
    * *Mode 2:* Rekomendasi Pasangan Ranking (Pencarian Pejantan Terbaik).
    * *Mode 3:* Rekomendasi Gabungan (Kekerabatan + Indeks Mutu Genetik).
* **Screen 7B — Cek Kekerabatan Pasangan (Mode 1)**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Evaluasi pasangan spesifik 1 pejantan × 1 indukan, menampilkan nilai koefisien inbreeding calon anak ($F$), badge status risiko (*Aman / Waspada / Berisiko*), diagram silsilah mini kedua tetua, dan indikator kepercayaan data silsilah.
* **Screen 7C — Rekomendasi Pasangan (Mode 2 — Ranking Pejantan)**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Evaluasi satu indukan basis terhadap seluruh populasi pejantan breeding stock aktif. Menampilkan daftar ranking pejantan diurutkan dari nilai koefisien inbreeding terendah ($F$ terkecil) beserta status risiko per individu.
* **Screen 7D — Rekomendasi Gabungan (Mode 3 — Mutu & Kekerabatan)**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Pemilihan pasangan multikriteria. Dilengkapi kendali bobot segmented control (*Konservatif 70:30*, *Seimbang 50:50*, *Fokus Mutu 30:70*). Menampilkan 3 metrik terpisah per kandidat: Indeks Gabungan, Nilai $F$, dan Skor Performa.
* **Screen 12B — Riwayat Perkawinan (Modul 04)**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Log pencatatan perkawinan lapangan aktif dan arsip riwayat kelahiran. Menampilkan filter status (*Semua, Perkawinan Aktif, Kelahiran Tercatat*), tombol aksi `+ Catat Kawin Baru` dan `Laporkan Kelahiran`. *(Catatan: Scope murni pencatatan riwayat reproduksi, tanpa estimasi hari kebuntingan/HPL/USG)*.
* **Screen 12C — Catat Perkawinan Baru**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Formulir input perkawinan baru (pilihan Sire pejantan, pilihan Dam induk, tanggal perkawinan, dan alokasi blok kandang).
* **Screen 22 — Laporkan Kelahiran (Modul 04)**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Formulir lapangan saat partus terjadi. Menerima tanggal kelahiran, kondisi induk, dan input multi-anak (kembar/triplet) dengan parameter jenis kelamin, bobot lahir, dan status hidup. Sistem otomatis men-generate record domba baru berstatus *pending verifikasi*.

---

### 2.5 Tab 4: Profil, Hak Akses, Sinkronisasi & Admin Hub
* **Screen 13 — Profil & Hak Akses (Role Admin)**
  * *Tipe Layar:* `mobile_tab` (Tab Profil aktif).
  * *Fungsi:* Profil Ayu Rahma (Admin Pemuliaan). Matriks wewenang otoritas penuh sistem, toggle status auto-sync, serta Menu Pengelolaan Cepat:
    * *Verifikasi Entri Pending* (Screen 10)
    * *Manajemen Pengguna* (Screen 11)
    * *Bulk Import Data* (Screen 3B)
    * *Riwayat Perkawinan* (Screen 12B)
* **Screen 13B — Profil & Hak Akses (Role Peternak Lapangan)**
  * *Tipe Layar:* `mobile_tab` (Tab Profil aktif).
  * *Fungsi:* Profil Budi Santoso (Peternak Lapangan). Informasi penugasan kandang (Kandang A & B), modul **Offline-First Sync** (pengecekan antrean lokal `sqflite` dan tombol *Sinkron Sekarang*), transparansi wewenang lapangan vs menu terkunci (lock icon), dan pintasan dokumen SOP penimbangan/BCS.
* **Screen 11 — Manajemen Pengguna (Role Admin)**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Pengelolaan tim kandang dan admin. Counter ringkasan pengguna, search bar nama/email, filter chips peran (*Semua, Admin, Peternak, Aktif*), kartu pengguna lengkap dengan rincian beban kandang & riwayat entri, serta tombol `+ Tambah Pengguna Baru`.
* **Screen 10 — Verifikasi Entri Domba Baru (Role Admin)**
  * *Tipe Layar:* `mobile_stack`.
  * *Fungsi:* Pusat otoritas validasi silsilah resmi. Meninjau usulan domba dari peternak dan pelaporan kelahiran partus baru. Fitur alokasi nomor resmi Ear Tag (contoh: `RA-1206`), verifikasi status perkawinan tetua, penanganan khusus ternak luar pasar hewan (*Foundation Stock / F=0.00%*), deteksi anomali data, dan tombol massal `Verifikasi Semua`.

---

## 3. Diagram Alur & Arsitektur Navigasi

```
                                ┌─────────────────────────┐
                                │   Screen 1: Login       │
                                └────────────┬────────────┘
                                             │
             ┌───────────────────────────────┴───────────────────────────────┐
             ▼                                                               ▼
    [ Peternak Lapangan ]                                           [ Admin Pemuliaan ]
             │                                                               │
    ═════════╪═══════════════════════════════════════════════════════════════╪═════════
             ▼             BOTTOM TAB NAVIGATION (4 TAB UTAMA)               ▼
┌────────────────────────┬────────────────────────┬────────────────────────┬────────────────────────┐
│ Tab 1: Beranda         │ Tab 2: Domba           │ Tab 3: Breeding        │ Tab 4: Profil          │
│ (Screen 2: Dashboard)  │ (Screen 3: Data Domba) │ (Screen 7A: Hub Menu)  │ (Screen 13 / 13B)      │
└────────────┬───────────┴───────────┬────────────┴───────────┬────────────┴───────────┬────────────┘
             │                       │                        │                        │
             │                       ├─► [Screen 3A]          │                        ├─► [Screen 10]
             │                       │   Modal Tambah Domba   │                        │   Verifikasi Entri
             │                       │                        │                        │
             │                       ├─► [Screen 3B]          │                        ├─► [Screen 11]
             │                       │   Modal Import CSV     │                        │   Manajemen User
             │                       │                        │                        │
             │                       └─► [Screen 4]           │                        ├─► [Screen 3B]
             │                           Detail Domba         │                        │   Shortcut Import
             │                              ├─► [Screen 5]    │                        │
             │                              │   Pedigree      │                        └─► [Offline Sync]
             │                              └─► [Screen 6]    │                            Monitoring
             │                                  Performa      │
             └────────────────────────────────────────────────┼────────────────────────┐
                                                              ▼                        │
                                                   ┌─────────────────────┐             │
                                        ┌──────────┤ Screen 7A: Hub Menu ├─────────────┘
                                        │          └─────────────────────┘
                                        ▼                                        ▼
                           [ Jalur 1: Analisis Pasangan ]           [ Jalur 2: Riwayat Perkawinan ]
                                        │                                        │
                                        ▼                                        ▼
                            Screen 16: Mode Selector                 Screen 12B: Riwayat Perkawinan
                           (Pilih 1 dari 3 Alat Analisis)                        │
                                        │                                        │
                     ┌──────────────────┼──────────────────┐          ┌──────────┴──────────┐
                     ▼                  ▼                  ▼          ▼                     ▼
                 Mode 1              Mode 2              Mode 3    Screen 12C:           Screen 22:
               (Screen 7B)         (Screen 7C)        (Screen 7D)  Catat Kawin           Lapor Lahir
                Pasangan            Ranking             Gabungan      Baru                  Partus
                Spesifik            Pejantan          Mutu & Wright                         │
                     │                  │                  │                                ▼
                     └──────────────────┴──────────────────┘                       Draft Domba Baru
                                        │                                          (Status Pending)
                                        ▼                                                   │
                               Tombol Kembali (Back)                                        ▼
                               ke Screen 16 Selector                              Screen 10: Antrean
                                                                                  Verifikasi Admin
```

---

## 4. Alur Kerja Utama Sistem (Key User Workflows)

### 4.1 Siklus Reproduksi & Verifikasi Silsilah (Closed Loop)
1. **Pencatatan Perkawinan:** Peternak atau admin mencatat interaksi pacak di **Screen 12C (Catat Perkawinan Baru)**. Data tersimpan di log **Screen 12B**.
2. **Pelaporan Kelahiran (Partus):** Saat cempe lahir, peternak membuka **Screen 22 (Laporkan Kelahiran)** untuk mendata induk, tanggal lahir, dan multi-anak (kembar/tunggal).
3. **Draft Otomatis:** Sistem secara otomatis membuat baris data domba baru di tabel `Domba` dengan status `pending` dan mengunci relasi silsilah tetua sesuai log perkawinan.
4. **Verifikasi Admin:** Admin membuka **Screen 10 (Verifikasi Entri Domba Baru)** melalui notifikasi di Beranda atau Tab Profil. Admin memeriksa kecocokan siklus partus, mengalokasikan nomor seri resmi Ear Tag permanen (misal `RA-1206`), dan menekan tombol verifikasi.
5. **Aktivasi Data:** Domba yang telah terverifikasi resmi terdaftar di katalog master **Screen 3**, pohon silsilah **Screen 5**, dan siap masuk ke matriks kalkulasi perkawinan **Screen 7B/7C/7D**.

### 4.2 Alur Rekomendasi Pemuliaan Cerdas (Non-Linear Smart Breeding)
1. **Navigasi Hub:** Pengguna membuka Tab 3 (**Screen 7A**), memilih kartu *Cek Kekerabatan & Rekomendasi Pasangan*.
2. **Pemilihan Mode:** Pengguna tiba di **Screen 16 (Pilih Jenis Analisis)** yang secara tegas memisahkan 3 instrumen analisis agar peternak memahami perbedaan fungsi masing-masing alat.
3. **Eksplorasi Analisis:**
   * Jika ingin menguji 1 pasangan tertentu $\rightarrow$ Pilih **Mode 1 (Screen 7B)**.
   * Jika ingin mencari pejantan terbaik untuk 1 indukan $\rightarrow$ Pilih **Mode 2 (Screen 7C)**.
   * Jika ingin memadukan antara pencegahan inbreeding dan keunggulan bobot/fekunditas $\rightarrow$ Pilih **Mode 3 (Screen 7D)** dengan profil bobot (Konservatif/Seimbang/Fokus Mutu).
4. **Perbandingan Fleksibel:** Tombol navigasi kembali (*Back*) pada Screen 7B, 7C, dan 7D mengarahkan pengguna kembali ke **Screen 16**, memungkinkan pengujian skenario alternatif dengan mudah.

### 4.3 Diferensiasi Peran & Mekanisme Lapangan (Offline-First)
* **Peternak di Kandang (Screen 13B):** Menggunakan fitur pencatatan data bobot harian (Screen 6) dan pelaporan kelahiran (Screen 22) secara lokal tanpa terputus jika jaringan seluler minim sinyal. Sinkronisasi berjalan otomatis melalui SQLite engine saat perangkat mendeteksi jaringan stabil.
* **Admin di Kantor/Farm Core (Screen 13, 10, 11):** Menjaga integritas data genetika melalui validasi ketat, pengelolaan akses staf, alokasi Ear Tag resmi, serta import data skala besar via spreadsheet CSV.
