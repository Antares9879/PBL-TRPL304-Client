# Panduan Pedigree Keturunan dengan Cucu - Smart Breeding Domba

## 🎯 Overview

Fitur Pedigree Keturunan telah ditingkatkan dengan kemampuan menampilkan **multi-generasi** (anak dan cucu) menggunakan **expandable UI pattern** yang optimal untuk mobile.

## 📱 Konsep UX: Expandable Tree

### Problem yang Dipecahkan:
- ❌ Ekspansi horizontal tak terbatas (1 → 3 → 9 → 27 keturunan)
- ❌ Overflow pada layar mobile yang sempit
- ❌ Information overload

### Solution:
- ✅ **Expand on demand** - User hanya expand yang ingin dilihat
- ✅ **Vertical stacking** - Tidak ada horizontal scroll
- ✅ **Visual hierarchy** - Jelas mana anak vs cucu
- ✅ **Scalable** - Bisa handle banyak generasi

## 🎨 Visualisasi Layout

### Level 1: Collapsed (Default State)

```
┌─────────────────────────────────────────────┐
│            [ DOMBA INI ]                    │
│ (Subject/Root - dengan highlight & shadow)  │
└──────────────┬──────────────────────────────┘
               │
       ┌───────┼────────┐
       │       │        │
┌──────▼──────────────────────────────────┐
│ ♂ [RA-2001] Andi                    [⊕3]│ ← Expandable
│    Dorper • Lengkap                     │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│ ♀ [RA-2002] Bella                   [⊕2]│ ← Expandable
│    Dorper • Lengkap                     │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│ ♂ [RA-2003] Charlie                 [○]│ ← No children
│    Lokal • Lengkap                      │
└─────────────────────────────────────────┘
```

**Legend:**
- `[⊕3]` = Badge showing 3 children (clickable to expand)
- `[○]` = No children (not clickable)
- Green border = Has children
- Gray border = No children

### Level 2: Expanded - Menampilkan Cucu

```
┌─────────────────────────────────────────────┐
│            [ DOMBA INI ]                    │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│ ♂ [RA-2001] Andi                    [⊖3] ▲ │ ← Expanded
│    Dorper • Lengkap                         │
└─────────────────────────────────────────────┘
  │
  ├─ 👶 Cucu (3)
  │  ┌────────────────┐  ┌────────────────┐
  │  │ ♂ RA-3001      │  │ ♀ RA-3002      │
  │  │ Cucu-1         │  │ Cucu-2         │
  │  │ Dorper         │  │ Dorper         │
  │  └────────────────┘  └────────────────┘
  │  ┌────────────────┐
  │  │ ♂ RA-3003      │
  │  │ Cucu-3         │
  │  │ Dorper         │
  │  └────────────────┘

┌─────────────────────────────────────────┐
│ ♀ [RA-2002] Bella                   [⊕2]│ ← Collapsed
│    Dorper • Lengkap                     │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│ ♂ [RA-2003] Charlie                 [○]│
│    Lokal • Lengkap                      │
└─────────────────────────────────────────┘
```

**Features:**
- `[⊖3]` = Collapse button (click to hide cucu)
- Left border untuk menunjukkan hierarchy
- Grid 2 kolom untuk cucu (responsive)
- Cucu dengan styling lebih compact

## 🎭 Komponen UI

### 1. Child Node Card (Expandable)

```dart
Container(
  // Border berbeda jika punya anak
  border: hasChildren 
    ? AppTheme.primaryDark.withOpacity(0.3) // Green border
    : Color(0xFFE5EBE5),                   // Gray border
  
  child: Row([
    // Left: Avatar + Info
    CircleAvatar(gender icon),
    Column([
      Text(name),
      Text(ras),
      Badge(kelengkapan),
    ]),
    
    // Right: Children count badge
    Badge("[⊕ count]"),
    
    // Top-right: Expand/Collapse icon
    IconButton(expand_more / expand_less),
  ]),
)
```

**States:**
- **Has children + Collapsed**: Green border, `[⊕]` icon, expand_more
- **Has children + Expanded**: Green border, `[⊖]` icon, expand_less
- **No children**: Gray border, no icon

### 2. Grandchildren Section (Expanded)

```dart
Container(
  padding: EdgeInsets.only(left: 16), // Indent
  decoration: BoxDecoration(
    border: Border(
      left: BorderSide(
        color: AppTheme.primaryDark.withOpacity(0.3),
        width: 2,
      ),
    ),
  ),
  child: Column([
    // Header
    Row([
      Icon(subdirectory_arrow_right),
      Text('👶 Cucu (count)'),
    ]),
    
    // Grid of grandchildren
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: grandchildren.map(card),
    ),
  ]),
)
```

**Layout:**
- **Left border** = Visual connection ke parent
- **Subdirectory arrow** = Hierarchy indicator
- **2-column grid** = Optimal untuk mobile
- **Compact cards** = Lebih banyak info dalam space terbatas

### 3. Grandchild Card (Compact)

```dart
Container(
  width: (screenWidth - 96) / 2, // 2 columns
  padding: EdgeInsets.all(8),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(8),
  ),
  child: Column([
    Row([
      Icon(gender),
      Text(name), // Bold, 11px
    ]),
    Text(ras),    // Gray, 9px
  ]),
)
```

**Styling:**
- White background untuk contrast dengan parent
- Lebih compact (padding 8px vs 12px)
- Font size lebih kecil (11px vs 13px)
- Hanya info essential (name, gender, ras)

## 🔄 Interaction Flow

### 1. Expand Anak

```
User Action: Tap pada anak yang punya cucu
              ↓
State Change: _isExpanded = true
              ↓
Animation:    Smooth expansion (AnimatedContainer)
              ↓
UI Update:    - Icon berubah ⊕ → ⊖
              - Cucu section muncul dengan slide-in
              - Left border muncul
```

### 2. Collapse Anak

```
User Action: Tap lagi pada anak yang sudah expanded
              ↓
State Change: _isExpanded = false
              ↓
Animation:    Smooth collapse
              ↓
UI Update:    - Icon berubah ⊖ → ⊕
              - Cucu section hilang dengan slide-out
```

### 3. Multiple Expansion

```
User can:
  ✅ Expand multiple anak sekaligus
  ✅ Mix expanded and collapsed states
  ✅ Scroll through all keturunan
```

## 📊 Data Structure

### API Response (Recursive)

```json
{
  "success": true,
  "data": {
    "id": 501,
    "tag_id": "RA-1206",
    "nama": "Bima",
    "anak": [
      {
        "id": 601,
        "tag_id": "RA-2001",
        "nama": "Andi",
        "anak": [
          {
            "id": 701,
            "tag_id": "RA-3001",
            "nama": "Cucu-1",
            "anak": []
          },
          {
            "id": 702,
            "tag_id": "RA-3002",
            "nama": "Cucu-2",
            "anak": []
          }
        ]
      },
      {
        "id": 602,
        "tag_id": "RA-2002",
        "nama": "Bella",
        "anak": []
      }
    ]
  },
  "meta": {
    "arah": "keturunan",
    "kedalaman": 2,
    "jumlah_simpul": 5
  }
}
```

### Widget State

```dart
class _ExpandableChildNodeState extends State<_ExpandableChildNode> {
  bool _isExpanded = false; // Per-child state
  
  @override
  Widget build(BuildContext context) {
    final hasGrandchildren = widget.child.anak != null && 
                             widget.child.anak!.isNotEmpty;
    
    return Column([
      // Child card with tap handler
      GestureDetector(
        onTap: hasGrandchildren ? toggleExpand : null,
        child: ChildCard(),
      ),
      
      // Grandchildren (conditional rendering)
      if (_isExpanded && hasGrandchildren)
        GrandchildrenSection(),
    ]);
  }
}
```

## 🎨 Visual Hierarchy

### Color Coding

| Element | Background | Border | Purpose |
|---------|-----------|--------|---------|
| **Root (Subject)** | Primary Dark | Shadow | Emphasize main domba |
| **Anak (no children)** | Light Green | Gray | Regular child |
| **Anak (has children)** | Light Green | Dark Green (thick) | Expandable child |
| **Cucu** | White | Light Gray | Nested grandchild |

### Size Hierarchy

| Element | Padding | Font Size | Icon Size |
|---------|---------|-----------|-----------|
| **Root** | 12px | 14px | 24px |
| **Anak** | 12px | 13px | 20px |
| **Cucu** | 8px | 11px | 14px |

### Spacing

```
Root
  └─ 12px gap
     └─ Children list
        ├─ Child 1
        │  └─ 8px gap
        │     └─ Grandchildren (indented 16px)
        │        └─ 8px gap between cucu
        │
        ├─ 12px gap
        │
        ├─ Child 2
        ├─ 12px gap
        └─ Child 3
```

## 💡 UX Best Practices

### ✅ DO:

1. **Show count badge** - User tahu berapa cucu sebelum expand
2. **Use different borders** - Visual cue mana yang expandable
3. **Indent grandchildren** - Hierarchy jelas dengan left border
4. **Compact grandchild cards** - Lebih banyak info dalam satu screen
5. **Allow multiple expansions** - User bebas explore

### ❌ DON'T:

1. **Auto-expand all** - Akan overwhelm user dengan info
2. **Hide expand icon** - User tidak tahu ada cucu
3. **Same styling** - Hierarchy tidak jelas
4. **Single column for cucu** - Waste space di mobile
5. **Force collapse others** - Limit exploration

## 🧪 Testing Scenarios

### Scenario 1: Domba dengan 1 anak punya 2 cucu
```
Expected:
✅ Anak menampilkan badge [⊕2]
✅ Border hijau pada anak
✅ Tap expand menampilkan 2 cucu dalam grid 2 kolom
✅ Icon berubah ke collapse [⊖]
```

### Scenario 2: Domba dengan 3 anak, 2 punya cucu
```
Expected:
✅ Anak 1: badge [⊕3], expandable
✅ Anak 2: badge [⊕1], expandable
✅ Anak 3: no badge, border gray, not clickable
✅ Bisa expand kedua anak sekaligus
```

### Scenario 3: Domba dengan banyak keturunan (10+ cucu)
```
Expected:
✅ Wrap grid responsive (2 kolom)
✅ Smooth scroll
✅ Performance tetap baik
```

### Scenario 4: Kedalaman 3+ generasi dari API
```
Current Implementation:
⚠️ Hanya render 2 generasi (anak + cucu)
🔮 Future: Bisa ditambah recursive expand untuk cicit
```

## 🚀 Performance Considerations

### Optimization:

1. **Lazy rendering** - Cucu hanya render saat expanded
2. **Stateful per-child** - Tidak rebuild entire tree
3. **Const constructors** - Static widgets
4. **ListView.builder** - Jika > 20 anak (future)

### Memory:

```
Domba dengan 5 anak × 3 cucu = 15 cucu
- Collapsed: 5 widgets (anak only)
- All expanded: 5 + 15 = 20 widgets
- Memory efficient dengan conditional rendering
```

## 📱 Responsive Design

### Small Mobile (< 360px)
- Grid 2 kolom untuk cucu
- Compact padding
- Font 11px untuk cucu

### Regular Mobile (360-480px)
- Grid 2 kolom untuk cucu
- Standard padding
- Font 11px untuk cucu

### Large Mobile / Tablet (> 480px)
- Grid 3 kolom untuk cucu (future enhancement)
- More spacing
- Larger fonts

## 🔮 Future Enhancements

### Phase 2: Recursive Expansion
```
Anak → Cucu → Cicit → ...
[⊕] → [⊕] → [⊕]
```

### Phase 3: Bulk Actions
```
- Expand All
- Collapse All
- Deep Expand (all generations)
```

### Phase 4: Filters
```
- Show only jantan/betina
- Show only terverifikasi
- Show only ras tertentu
```

### Phase 5: Navigation
```
- Tap cucu → Navigate to detail cucu
- Breadcrumb untuk back navigation
```

## 🎓 Code Example

### Usage dalam Screen:

```dart
// Di domba_detail_screen.dart
Widget _buildPedigreeTab() {
  // ... existing code ...
  
  return PedigreeTreeWidget(
    pedigreeData: _pedigreeData!,
    arah: _pedigreeArah, // 'keturunan'
  );
  
  // Widget akan otomatis detect kalau ada cucu
  // dan render dengan expandable UI
}
```

### Kedalaman API:

```dart
// Request ke API dengan kedalaman 2+ untuk dapatkan cucu
final res = await _dombaService.getPedigree(
  widget.domba!.id,
  arah: 'keturunan',
  kedalaman: 2, // atau 3, 4, dst
);
```

## 📚 Related Files

- `lib/widgets/pedigree_tree_widget.dart` - Main implementation
- `lib/models/pedigree_model.dart` - Data structure
- `lib/widgets/pedigree_connectors.dart` - Visual connectors
- `docs/PEDIGREE_VIEWER_GUIDE.md` - General guide

## ✨ Summary

Implementasi expandable tree untuk keturunan memberikan:

✅ **Better UX** - User control, tidak overwhelm  
✅ **Scalable** - Handle banyak generasi  
✅ **Mobile-friendly** - Vertical, no horizontal scroll  
✅ **Clear hierarchy** - Visual cues yang jelas  
✅ **Performance** - Lazy rendering, efficient  

Cocok untuk **mobile-first** application! 🎉
