# Panduan Pedigree Viewer - Smart Breeding Domba

## Overview

Pedigree Viewer adalah fitur untuk menampilkan pohon silsilah domba dengan visualisasi yang intuitif dan mobile-friendly. Implementasi menggunakan layout **vertikal** yang optimal untuk perangkat mobile.

## Arsitektur

```
┌─────────────────────────────────────────────────────┐
│  DombaDetailScreen                                  │
│  ├─ State Management (pedigree data, loading, etc) │
│  └─ _buildPedigreeTab()                             │
│      └─ PedigreeTreeWidget ◄─────────┐             │
│                                       │             │
├─────────────────────────────────────┐ │             │
│  PedigreeTreeWidget                 │ │             │
│  ├─ _buildAncestorTree()            │ │             │
│  │   ├─ Grandparents Row            │ │             │
│  │   ├─ Parents Row                 │ │             │
│  │   └─ Subject (Root)              │ │             │
│  └─ _buildDescendantTree()          │ │             │
│      ├─ Subject (Root)              │ │             │
│      └─ Children Grid               │ │             │
└─────────────────────────────────────┘ │             │
                                        │             │
├─────────────────────────────────────┐ │             │
│  PedigreeConnectors                 │ │             │
│  ├─ GrandparentConnectorPainter ◄──┼─┘             │
│  ├─ ParentConnectorPainter          │               │
│  └─ ChildrenConnectorPainter        │               │
└─────────────────────────────────────┘               │
                                                      │
├─────────────────────────────────────┐               │
│  PedigreeModel                      │               │
│  ├─ PedigreeNode (recursive)  ◄─────┼───────────────┘
│  │   ├─ sire: PedigreeNode?         │
│  │   ├─ dam: PedigreeNode?          │
│  │   └─ anak: List<PedigreeNode>?   │
│  └─ PedigreeResponse                │
└─────────────────────────────────────┘
```

## Data Flow

```
User Action (pilih arah/kedalaman)
         │
         ▼
DombaDetailScreen._loadPedigreeData()
         │
         ▼
DombaService.getPedigree(id, arah, kedalaman)
         │
         ▼
API: GET /domba/{id}/pedigree?arah=...&kedalaman=...
         │
         ▼
PedigreeResponse (with nested PedigreeNode tree)
         │
         ▼
setState() → Update UI
         │
         ▼
PedigreeTreeWidget renders the tree
```

## Visualisasi Layout

### Arah: Leluhur (Ancestors) - 3 Generasi

```
┌───────────────────────────────────────────────────┐
│                 GENERASI 2                        │
│  ┌──────────┐  ┌──────────┐ ┌──────────┐ ┌─────┐│
│  │ Kakek    │  │ Nenek    │ │ Kakek    │ │Nenek││
│  │ Sire     │  │ Sire     │ │ Dam      │ │ Dam ││
│  └─────┬────┘  └────┬─────┘ └────┬─────┘ └──┬──┘│
│        └───────────┬┘            └┬──────────┘   │
│                    │               │              │
│ ═══════════════════╪═══════════════╪═══════════  │
│                    │               │              │
│                 GENERASI 1                        │
│        ┌───────────┴───┐      ┌───┴──────────┐   │
│        │  ♂ Pejantan   │      │  ♀ Indukan   │   │
│        │   (Sire)      │      │   (Dam)      │   │
│        └───────┬───────┘      └───────┬──────┘   │
│                └──────────┬───────────┘           │
│                           │                       │
│ ══════════════════════════╪════════════════════  │
│                           │                       │
│                 GENERASI 0                        │
│               ┌───────────┴──────────┐            │
│               │                      │            │
│               │    DOMBA INI         │            │
│               │    (Subject/Root)    │            │
│               │                      │            │
│               └──────────────────────┘            │
└───────────────────────────────────────────────────┘
```

### Arah: Keturunan (Descendants)

```
┌───────────────────────────────────────────────────┐
│                 GENERASI 0                        │
│               ┌──────────────────────┐            │
│               │                      │            │
│               │    DOMBA INI         │            │
│               │    (Subject/Root)    │            │
│               │                      │            │
│               └───────────┬──────────┘            │
│                           │                       │
│ ══════════════════════════╪════════════════════  │
│                           │                       │
│                 GENERASI 1 (Anak)                 │
│         ┌─────────────────┼─────────────────┐     │
│         │                 │                 │     │
│    ┌────┴────┐      ┌─────┴────┐    ┌──────┴──┐  │
│    │ Anak 1  │      │  Anak 2  │    │ Anak 3  │  │
│    └─────────┘      └──────────┘    └─────────┘  │
└───────────────────────────────────────────────────┘
```

## Komponen UI

### 1. Pedigree Node Card

Setiap node ditampilkan dengan informasi:

```
┌─────────────────────────┐
│  Label (♂ Pejantan)     │  ← Label dengan icon gender
├─────────────────────────┤
│  RA-1206                │  ← Tag ID atau Nama
│  Bima                   │
├─────────────────────────┤
│  ♂ Dorper               │  ← Gender icon + Ras
├─────────────────────────┤
│  [Lengkap]              │  ← Badge kelengkapan data
└─────────────────────────┘
```

**Styling:**
- **Root/Subject**: Warna primary dark, shadow, ukuran lebih besar
- **Parents**: Warna hijau muda, ukuran medium
- **Grandparents**: Warna hijau muda, ukuran compact
- **Terpotong**: Border orange untuk indicate ada data lebih lanjut

### 2. Empty Node

Untuk tetua yang tidak diketahui:

```
┌─────────────────────────┐
│                         │
│  Pejantan               │
│  tidak diketahui        │
│                         │
└─────────────────────────┘
```

**Styling:**
- Background abu-abu terang
- Border dashed
- Text italic

### 3. Connector Lines

Menggunakan `CustomPainter` untuk garis penghubung yang smooth:

- **GrandparentConnectorPainter**: Menghubungkan 4 grandparents ke 2 parents
- **ParentConnectorPainter**: Menghubungkan 2 parents ke subject
- **ChildrenConnectorPainter**: Menghubungkan subject ke multiple children

## Fitur Interaktif

### Dropdown Menu Settings

```
┌─────────────────────────┐
│ Arah Pedigree:          │
│  ☑ Leluhur (Ancestors)  │
│  ☐ Keturunan (Descen..) │
├─────────────────────────┤
│ Kedalaman:              │
│  ☐ 1 Generasi           │
│  ☐ 2 Generasi           │
│  ☑ 3 Generasi           │
│  ☐ 4 Generasi           │
│  ☐ 5 Generasi           │
│  ☐ 6 Generasi           │
└─────────────────────────┘
```

### Metadata Badge

```
┌───────────────────────────────────────┐
│ Leluhur • 3 gen • 7 simpul            │
└───────────────────────────────────────┘
```

atau dengan warning:

```
┌───────────────────────────────────────┐
│ Keturunan • 2 gen • 45 simpul (terpotong) │
└───────────────────────────────────────┘
```

## State Management

```dart
// Pedigree state variables
PedigreeResponse? _pedigreeData;      // Data pohon pedigree
bool _isLoadingPedigree = false;      // Loading state
String? _errorPedigree;               // Error message
String _pedigreeArah = 'leluhur';     // Arah: leluhur/keturunan
int _pedigreeKedalaman = 3;           // Kedalaman: 1-6
```

## API Integration

### Request

```http
GET /api/v1/domba/501/pedigree?arah=leluhur&kedalaman=3
Authorization: Bearer <token>
```

### Response Structure

```json
{
  "success": true,
  "data": {
    "id": 501,
    "tag_id": "RA-1206",
    "nama": "Bima",
    "jenis_kelamin": "jantan",
    "ras": "Dorper",
    "status": "aktif",
    "status_verifikasi": "terverifikasi",
    "kelengkapan_data": "lengkap",
    "terpotong": false,
    "sire": { /* recursive PedigreeNode */ },
    "dam": { /* recursive PedigreeNode */ }
  },
  "meta": {
    "arah": "leluhur",
    "kedalaman": 3,
    "jumlah_simpul": 7,
    "batas_simpul": 500,
    "terpotong": false
  }
}
```

## Kelengkapan Data

| Nilai | Label | Warna Badge | Arti |
|-------|-------|-------------|------|
| `lengkap` | Lengkap | Hijau | Sire dan dam keduanya tercatat |
| `sebagian` | Sebagian | Kuning | Hanya salah satu tercatat |
| `foundation` | Foundation Stock | Biru | Keduanya NULL secara disengaja (ternak dari luar) |
| `tidak_diketahui` | Tidak Diketahui | Abu-abu | Keduanya NULL tanpa flag foundation |

## Responsive Behavior

### Mobile Portrait (< 600px)
- Layout vertikal penuh
- Children dalam grid 2 kolom jika > 2 anak
- Font size lebih kecil untuk grandparents

### Mobile Landscape (600-900px)
- Tetap layout vertikal
- Spacing sedikit lebih besar

### Tablet (> 900px)
- Layout vertikal dengan spacing lebih lega
- Children bisa 3-4 kolom

## Error Handling

### Loading State
```
┌───────────────────────┐
│                       │
│    ⟳ Loading...       │
│                       │
└───────────────────────┘
```

### Error State
```
┌───────────────────────┐
│         ⚠️            │
│  Gagal memuat data    │
│  pedigree: [error]    │
│                       │
│  [Coba Lagi]          │
└───────────────────────┘
```

### Empty State
```
┌───────────────────────┐
│         🌳            │
│  Data pedigree tidak  │
│  tersedia             │
└───────────────────────┘
```

## Best Practices

### Performance
1. Gunakan `const` untuk widget static
2. Minimize rebuild dengan proper `key`
3. Lazy loading untuk kedalaman tinggi (future enhancement)

### UX
1. Loading indicator saat fetch data
2. Error message yang informatif
3. Metadata badge untuk context awareness
4. Visual feedback pada interactive elements

### Accessibility
1. Semantic labels untuk screen readers
2. Sufficient color contrast
3. Touch targets minimal 44x44 logical pixels

## Testing Checklist

- [ ] Load pedigree dengan silsilah lengkap
- [ ] Load pedigree foundation stock
- [ ] Load pedigree dengan data tidak lengkap
- [ ] Switch arah: leluhur → keturunan
- [ ] Switch kedalaman: 1 sampai 6
- [ ] Error handling: API gagal
- [ ] Error handling: Network timeout
- [ ] Refresh data
- [ ] Scroll behavior
- [ ] Responsive pada berbagai screen size

## Future Enhancements

1. **Zoom & Pan**: Untuk pohon yang sangat besar
2. **Export**: Export pedigree sebagai image/PDF
3. **Search**: Highlight specific individual dalam pohon
4. **Inbreeding Visualization**: Tampilkan inbreeding loops
5. **Timeline**: Tampilkan generasi berdasarkan tanggal lahir
6. **Filter**: Filter berdasarkan ras, status, dll

## Troubleshooting

### Issue: Garis connector tidak muncul
**Solution**: Pastikan CustomPainter sudah dipanggil dengan size yang benar

### Issue: Layout overflow pada screen kecil
**Solution**: Gunakan Wrap atau ListView.builder untuk children

### Issue: Performance lambat untuk pohon besar
**Solution**: Implementasi pagination atau lazy loading

### Issue: Node text terpotong
**Solution**: Gunakan `overflow: TextOverflow.ellipsis` dan `maxLines`

## Related Files

- `lib/models/pedigree_model.dart` - Data models
- `lib/services/domba_service.dart` - API service
- `lib/screens/domba/domba_detail_screen.dart` - Main screen
- `lib/widgets/pedigree_tree_widget.dart` - Tree widget
- `lib/widgets/pedigree_connectors.dart` - Connector painters
- `docs/kontrak-api-smart-breeding.md` - API contract (Modul 4)

##  Future Enhancements (Opsional)
1. Recursive Expansion - Cucu bisa di-expand untuk lihat cicit
2. Bulk Actions - Expand all / Collapse all buttons
3. Filters - Filter by gender, ras, status
4. Deep Link - Tap cucu → Navigate to detail cucu
5. 3-column Grid - Untuk tablet/large screens

## References

- [Flutter CustomPainter](https://api.flutter.dev/flutter/rendering/CustomPainter-class.html)
- [Responsive Design in Flutter](https://docs.flutter.dev/development/ui/layout/responsive)
- [Smart Breeding API Contract](./kontrak-api-smart-breeding.md)
