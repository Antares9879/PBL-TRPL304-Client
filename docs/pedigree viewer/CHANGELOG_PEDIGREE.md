# Changelog - Perbaikan Pedigree Viewer

## Update 2: Multi-Generasi Keturunan dengan Expandable UI
**Tanggal: 18 Oktober 2026 (Update 2)**

### 🆕 Fitur Baru: Expandable Descendants Tree

#### Masalah yang Dipecahkan:
- Keturunan multi-generasi (anak, cucu, cicit) akan ekspansi horizontal tak terbatas
- Layar mobile terbatas untuk menampilkan pohon besar secara horizontal
- Information overload jika semua generasi ditampilkan sekaligus

#### Solusi: Expandable UI Pattern

**Konsep:**
- ✅ **Expand on demand** - User hanya expand anak yang ingin dilihat cucunya
- ✅ **Vertical stacking** - Tidak ada horizontal scroll
- ✅ **Visual hierarchy** - Border dan indentasi untuk hierarki yang jelas
- ✅ **Scalable** - Bisa handle ratusan keturunan tanpa UX issue

#### Implementasi:

1. **Child Node dengan Badge**
   - Badge `[⊕ count]` menunjukkan jumlah cucu
   - Border hijau tebal untuk yang punya cucu
   - Clickable untuk expand/collapse

2. **Grandchildren Section**
   - Muncul saat anak di-expand
   - Indentasi dengan left border
   - Grid 2 kolom untuk efficient space usage
   - Compact styling untuk lebih banyak info

3. **State Management**
   - Stateful per-child (tidak rebuild entire tree)
   - Multiple expansion supported
   - Smooth animation

#### Visualisasi:

```
[ DOMBA INI ]
     │
┌────┼────┬────┐
│    │    │    │
[Anak 1⊕3] [Anak 2⊕2] [Anak 3○]
  │
  ├─ 👶 Cucu (3)
  │  [Cucu 1] [Cucu 2]
  │  [Cucu 3]
```

#### File yang Diubah:
- `lib/widgets/pedigree_tree_widget.dart`
  - Modified `_buildDescendantTree()` 
  - Added `_buildExpandableChildrenList()`
  - Added `_ExpandableChildNode` stateful widget
  - Added `_buildChildCard()` dengan badge dan expand icon
  - Added `_buildGrandchildrenGrid()` untuk cucu
  - Added `_buildGrandchildCard()` compact version

#### Dokumentasi Baru:
- `docs/PEDIGREE_DESCENDANTS_GUIDE.md` - Panduan lengkap dengan visualisasi

---

## Update 1: Implementasi Awal Pedigree Viewer
**Tanggal: 18 Oktober 2026**

### Perubahan yang Dilakukan

#### 1. Model Baru: `PedigreeModel`
- **File baru**: `lib/models/pedigree_model.dart`
- Menambahkan class `PedigreeNode` untuk merepresentasikan setiap simpul dalam pohon silsilah
- Menambahkan class `PedigreeResponse` untuk menampung response lengkap dari API
- Field penting:
  - `kelengkapanData`: lengkap, sebagian, foundation, tidak_diketahui
  - `terpotong`: menandakan apakah node memiliki tetua/anak yang tidak ditampilkan
  - `sire` dan `dam`: untuk arah leluhur (ancestors)
  - `anak`: list untuk arah keturunan (descendants)

#### 2. Service Update: `DombaService`
- **File**: `lib/services/domba_service.dart`
- Menambahkan method `getPedigree()` dengan parameter:
  - `id`: ID domba (required)
  - `arah`: 'leluhur' atau 'keturunan' (default: 'leluhur')
  - `kedalaman`: 1-6 generasi (default: 4)
- Method memanggil endpoint API: `GET /domba/{id}/pedigree`

#### 3. Widget Baru: `PedigreeTreeWidget` & `PedigreeConnectors`
- **File baru**: `lib/widgets/pedigree_tree_widget.dart`
  - Widget terpisah untuk render pohon pedigree
  - Support untuk arah leluhur dan keturunan
  - Layout vertikal yang mobile-friendly
  - Responsive grid untuk banyak keturunan
  
- **File baru**: `lib/widgets/pedigree_connectors.dart`
  - `GrandparentConnectorPainter`: Garis penghubung kakek/nenek ke parents
  - `ParentConnectorPainter`: Garis penghubung parents ke subject
  - `ChildrenConnectorPainter`: Garis penghubung subject ke children
  - Menggunakan CustomPainter untuk garis yang smooth dan professional

#### 4. UI Update: `DombaDetailScreen`
- **File**: `lib/screens/domba/domba_detail_screen.dart`
- Perubahan state management:
  - Menambahkan state untuk pedigree: `_pedigreeData`, `_isLoadingPedigree`, `_errorPedigree`
  - Menambahkan kontrol: `_pedigreeArah` dan `_pedigreeKedalaman`
- Method baru:
  - `_loadPedigreeData()`: memuat data pedigree dari API
- UI Features:
  - **Layout Vertikal** - Optimal untuk mobile (natural scrolling)
  - **Dropdown Menu** untuk memilih:
    - Arah: Leluhur (ancestors) atau Keturunan (descendants)  
    - Kedalaman: 1-6 generasi
  - **Visual Hierarchy**:
    - Subject/root dengan styling highlight (shadow, warna primary)
    - Parents dengan warna hijau muda
    - Grandparents dengan ukuran lebih compact
  - **Garis Penghubung Visual** menggunakan CustomPainter
  - **Indikator kelengkapan data** (badge)
  - **Border khusus** untuk node yang terpotong (orange)
  - **Loading state dan error handling**
  - **Info metadata**: arah, kedalaman, jumlah simpul, status terpotong
  - **Responsive layout**: Grid wrap untuk banyak keturunan

### Alasan Memilih Layout Vertikal untuk Mobile

1. **Natural Scrolling** - User mobile terbiasa scroll vertikal
2. **Lebar Terbatas** - Layout horizontal membutuhkan scroll 2 arah
3. **Readability** - Orientasi portrait mobile cocok untuk layout vertikal  
4. **Familiar UX** - Mirip flow/timeline yang sering user lihat
5. **Touch Friendly** - Tidak perlu horizontal scroll yang kurang nyaman

### Struktur Visualisasi

**Untuk Leluhur (Ancestors) - 3 Generasi:**
```
┌─────────────────────────────────────────┐
│  Kakek Sire    Nenek Sire │ Kakek Dam    Nenek Dam  │
│       └─────────┘          │      └─────────┘        │
│           │                │          │              │
│      ┌────┴────────────────┴──────────┘              │
│      │                                                │
│  ♂ Pejantan              ♀ Indukan                   │
│      └──────────┬─────────┘                          │
│                 │                                     │
│          [ DOMBA INI ]                                │
└─────────────────────────────────────────┘
```

**Untuk Keturunan (Descendants):**
```
┌─────────────────────────────────────────┐
│          [ DOMBA INI ]                                │
│               │                                       │
│       ┌───────┼────────┐                             │
│       │       │        │                             │
│   [Anak 1] [Anak 2] [Anak 3]                         │
└─────────────────────────────────────────┘
```

### Sesuai Kontrak API (Modul 4 - Pedigree Viewer)

Implementasi ini mengikuti spesifikasi lengkap dari kontrak API terbaru:

1. ✅ Endpoint: `GET /domba/{id}/pedigree`
2. ✅ Query params: `arah` (leluhur|keturunan), `kedalaman` (1-6)
3. ✅ Response fields: semua field node sesuai kontrak
4. ✅ Metadata: arah, kedalaman, jumlah_simpul, batas_simpul, terpotong
5. ✅ Kelengkapan data: lengkap, sebagian, foundation, tidak_diketahui
6. ✅ Support untuk kedua arah: leluhur dan keturunan
7. ✅ Struktur rekursif untuk pohon multi-generasi
8. ✅ Layout vertikal yang mobile-friendly

### Testing yang Disarankan

1. ✅ Test dengan domba yang memiliki silsilah lengkap
2. ✅ Test dengan domba foundation stock
3. ✅ Test dengan domba yang memiliki data silsilah tidak lengkap
4. ✅ Test pergantian arah (leluhur ↔ keturunan)
5. ✅ Test pergantian kedalaman (1-6 generasi)
6. ✅ Test dengan domba yang memiliki banyak keturunan
7. ✅ Test error handling saat API gagal
8. ✅ Test pada berbagai ukuran layar mobile
9. ✅ Test scrolling behavior

### Keunggulan Implementasi Ini

✨ **Code Quality:**
- Separation of concerns (widget terpisah)
- Reusable components
- Clean code structure
- No code duplication

✨ **UX/UI:**
- Mobile-first design
- Smooth visual connectors
- Clear visual hierarchy
- Professional appearance
- Intuitive navigation

✨ **Performance:**
- Efficient rendering
- Proper state management
- Lazy loading support ready

### Catatan Pengembangan

- Implementasi sudah mendukung pedigree collapse (individu sama muncul di beberapa cabang)
- UI responsive dengan indikator visual yang jelas
- Error handling dan loading state sudah diimplementasikan
- Refresh button di header akan reload semua data termasuk pedigree
- Garis penghubung menggunakan CustomPainter untuk performa optimal
- Widget modular memudahkan maintenance dan testing
