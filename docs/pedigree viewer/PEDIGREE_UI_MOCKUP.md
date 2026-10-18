# Pedigree Viewer - UI Mockup & Visual Guide

## 📱 Mobile Mockup

### Screen 1: Leluhur (Ancestors) - 3 Generasi

```
╔═══════════════════════════════════════════════╗
║  Smart Breeding Domba           [←] [⟳] [⚙]  ║
╠═══════════════════════════════════════════════╣
║                                               ║
║  ┌─ Biodata ─┬─ Pedigree ─┬─ Tracking(3) ─┐ ║
║  └───────────┴─────────────┴────────────────┘ ║
║                                               ║
║  Silsilah (Pedigree)                    [⚙]  ║
║  ┌─────────────────────────────────────────┐ ║
║  │ Leluhur • 3 gen • 7 simpul              │ ║
║  └─────────────────────────────────────────┘ ║
║                                               ║
║  ┌─────────────────────────────────────────┐ ║
║  │       GENERASI 2 (Kakek/Nenek)          │ ║
║  │  ┌─────────┐ ┌─────────┐               │ ║
║  │  │ ♂ Kakek │ │ ♀ Nenek │               │ ║
║  │  │ Sire    │ │ Sire    │               │ ║
║  │  │ Dorper  │ │ Dorper  │               │ ║
║  │  │[Lengkap]│ │[Lengkap]│               │ ║
║  │  └─────────┘ └─────────┘               │ ║
║  │                                         │ ║
║  │  ┌─────────┐ ┌─────────┐               │ ║
║  │  │ ♂ Kakek │ │ ♀ Nenek │               │ ║
║  │  │ Dam     │ │ Dam     │               │ ║
║  │  │ Lokal   │ │ Lokal   │               │ ║
║  │  │[Foundtn]│ │[Foundtn]│               │ ║
║  │  └─────────┘ └─────────┘               │ ║
║  │          ╲       ╱   ╲       ╱          │ ║
║  │           ╲     ╱     ╲     ╱           │ ║
║  │            ═════════════════            │ ║
║  │                  │                      │ ║
║  │       GENERASI 1 (Parents)              │ ║
║  │  ┌─────────────────────────────┐       │ ║
║  │  │   ♂ RA-0471 (Bima)          │       │ ║
║  │  │   Pejantan • Dorper          │       │ ║
║  │  │   [Lengkap]                  │       │ ║
║  │  └─────────────────────────────┘       │ ║
║  │                                         │ ║
║  │  ┌─────────────────────────────┐       │ ║
║  │  │   ♀ RA-1024 (Laras)         │       │ ║
║  │  │   Indukan • Dorper           │       │ ║
║  │  │   [Lengkap]                  │       │ ║
║  │  └─────────────────────────────┘       │ ║
║  │          ╲           ╱                  │ ║
║  │           ╲         ╱                   │ ║
║  │            ═════════                    │ ║
║  │                │                        │ ║
║  │       GENERASI 0 (Subject)              │ ║
║  │  ╔══════════════════════════════╗      │ ║
║  │  ║   RA-1206 (DOMBA INI)        ║      │ ║
║  │  ║   Jantan • Dorper             ║      │ ║
║  │  ║   [Lengkap]                   ║      │ ║
║  │  ╚══════════════════════════════╝      │ ║
║  └─────────────────────────────────────────┘ ║
║                                               ║
║  [+ Input Data Tracking / Timbangan Baru]    ║
║                                               ║
╚═══════════════════════════════════════════════╝
```

### Screen 2: Keturunan (Descendants) - State: Collapsed

```
╔═══════════════════════════════════════════════╗
║  Smart Breeding Domba           [←] [⟳] [⚙]  ║
╠═══════════════════════════════════════════════╣
║                                               ║
║  Silsilah (Pedigree)                    [⚙]  ║
║  ┌─────────────────────────────────────────┐ ║
║  │ Keturunan • 2 gen • 8 simpul            │ ║
║  └─────────────────────────────────────────┘ ║
║                                               ║
║  ┌─────────────────────────────────────────┐ ║
║  │  ╔══════════════════════════════╗       │ ║
║  │  ║   RA-1206 (DOMBA INI)        ║       │ ║
║  │  ║   Jantan • Dorper             ║       │ ║
║  │  ║   [Lengkap]                   ║       │ ║
║  │  ╚═══════════════╦══════════════╝       │ ║
║  │                  │                       │ ║
║  │       ┌──────────┼──────────┬──────────┐│ ║
║  │       │          │          │          ││ ║
║  │  ┌────▼─────────────────────────────┐  ││ ║
║  │  │ ● [RA-2001] Andi            [⊕3]│  ││ ║
║  │  │ ♂  Dorper • Lengkap              │  ││ ║
║  │  └──────────────────────────────────┘  ││ ║
║  │                                         ││ ║
║  │  ┌─────▼────────────────────────────┐  ││ ║
║  │  │ ● [RA-2002] Bella            [⊕2]│  ││ ║
║  │  │ ♀  Dorper • Lengkap              │  ││ ║
║  │  └──────────────────────────────────┘  ││ ║
║  │                                         ││ ║
║  │  ┌─────▼────────────────────────────┐  ││ ║
║  │  │ ○ [RA-2003] Charlie              │  ││ ║
║  │  │ ♂  Lokal • Sebagian               │  ││ ║
║  │  └──────────────────────────────────┘  ││ ║
║  └─────────────────────────────────────────┘ ║
║                                               ║
╚═══════════════════════════════════════════════╝
```

**Legend:**
- `●` = Green circle (has children, clickable)
- `○` = Gray circle (no children)
- `[⊕3]` = Badge showing 3 grandchildren
- Green border = Has children
- Gray border = No children

### Screen 3: Keturunan - State: Expanded (Andi)

```
╔═══════════════════════════════════════════════╗
║  Smart Breeding Domba           [←] [⟳] [⚙]  ║
╠═══════════════════════════════════════════════╣
║                                               ║
║  Silsilah (Pedigree)                    [⚙]  ║
║  ┌─────────────────────────────────────────┐ ║
║  │ Keturunan • 2 gen • 8 simpul            │ ║
║  └─────────────────────────────────────────┘ ║
║                                               ║
║  ┌─────────────────────────────────────────┐ ║
║  │  ╔══════════════════════════════╗       │ ║
║  │  ║   RA-1206 (DOMBA INI)        ║       │ ║
║  │  ║   Jantan • Dorper             ║       │ ║
║  │  ╚═════════════════╦═════════════╝       │ ║
║  │                    │                     │ ║
║  │  ┌─────────────────▼──────────────────┐ │ ║
║  │  │ ● [RA-2001] Andi            [⊖3] ▲ │ │ ║ ← Expanded
║  │  │ ♂  Dorper • Lengkap                 │ │ ║
║  │  └─────────────────────────────────────┘ │ ║
║  │  │                                       │ ║
║  │  ├─ ➥ 👶 Cucu (3)                       │ ║
║  │  │  ┌──────────────┐ ┌──────────────┐  │ ║
║  │  │  │ ♂ RA-3001    │ │ ♀ RA-3002    │  │ ║
║  │  │  │ Cucu-1       │ │ Cucu-2       │  │ ║
║  │  │  │ Dorper       │ │ Dorper       │  │ ║
║  │  │  └──────────────┘ └──────────────┘  │ ║
║  │  │  ┌──────────────┐                   │ ║
║  │  │  │ ♂ RA-3003    │                   │ ║
║  │  │  │ Cucu-3       │                   │ ║
║  │  │  │ Lokal        │                   │ ║
║  │  │  └──────────────┘                   │ ║
║  │                                         │ ║
║  │  ┌─────────────────────────────────┐   │ ║
║  │  │ ● [RA-2002] Bella          [⊕2] │   │ ║ ← Collapsed
║  │  │ ♀  Dorper • Lengkap             │   │ ║
║  │  └─────────────────────────────────┘   │ ║
║  │                                         │ ║
║  │  ┌─────────────────────────────────┐   │ ║
║  │  │ ○ [RA-2003] Charlie             │   │ ║
║  │  │ ♂  Lokal • Sebagian              │   │ ║
║  │  └─────────────────────────────────┘   │ ║
║  └─────────────────────────────────────────┘ ║
║                                               ║
╚═══════════════════════════════════════════════╝
```

**Features:**
- `[⊖3]` = Collapse icon (click to hide)
- `▲` = Indicator expanded state
- `➥` = Subdirectory arrow
- `│` = Left border untuk hierarchy
- Grid 2 kolom untuk cucu

### Screen 4: Settings Menu

```
╔═══════════════════════════════════════════════╗
║  Silsilah (Pedigree)                    [⚙]  ║
║                                          ↓    ║
║                           ┌──────────────┐    ║
║                           │ Arah Pedigree│    ║
║                           ├──────────────┤    ║
║                           │ ☑ Leluhur    │    ║
║                           │ ☐ Keturunan  │    ║
║                           ├──────────────┤    ║
║                           │ Kedalaman:   │    ║
║                           ├──────────────┤    ║
║                           │ ☐ 1 Generasi │    ║
║                           │ ☐ 2 Generasi │    ║
║                           │ ☑ 3 Generasi │    ║
║                           │ ☐ 4 Generasi │    ║
║                           │ ☐ 5 Generasi │    ║
║                           │ ☐ 6 Generasi │    ║
║                           └──────────────┘    ║
║                                               ║
╚═══════════════════════════════════════════════╝
```

## 🎨 Color Palette

### Primary Colors
```
Primary Dark:    #1B4332  ███  (Root highlight, icons)
Primary Green:   #52B788  ███  (Has children borders)
Light Green BG:  #E8F1E8  ███  (Card backgrounds)
```

### Status Colors
```
Verified Green:  #95D5B2  ███  (Terverifikasi badge)
Pending Red:     #FFB3BA  ███  (Pending badge)
Foundation Blue: #B8D8E8  ███  (Foundation stock badge)
```

### Neutral Colors
```
Text Dark:       #2D3748  ███  (Main text)
Text Grey:       #718096  ███  (Secondary text)
Border Light:    #E5EBE5  ███  (Card borders)
Background:      #F7FAFC  ███  (Screen background)
White:           #FFFFFF  ███  (Cards, highlights)
```

## 📐 Spacing & Sizing

### Padding/Margin
```
Root Card:           12px all around
Child Card:          12px all around
Grandchild Card:     8px all around
Between sections:    12px vertical
Between cards:       8px vertical
Indent grandchild:   16px left
```

### Font Sizes
```
Root name:           14px bold
Child name:          13px bold
Grandchild name:     11px bold
Metadata:            11px regular
Badge text:          8-9px bold
```

### Icon Sizes
```
Gender icon (root):  24px
Gender icon (child): 20px
Gender icon (cucu):  14px
Expand icon:         16px
Badge icon:          14px
```

## 🎭 Component States

### Child Card States

#### 1. No Children (Default)
```
┌─────────────────────────────────────┐
│ ○ [RA-2003] Charlie                 │ ← Gray circle
│ ♂  Lokal • Sebagian                  │
└─────────────────────────────────────┘
     ↑ Gray border (1px)
```

#### 2. Has Children - Collapsed
```
┌══════════════════════════════════════┐ ← Green border (2px)
│ ● [RA-2001] Andi                [⊕3] │ ← Green circle + badge
│ ♂  Dorper • Lengkap                  │
└══════════════════════════════════════┘
```

#### 3. Has Children - Expanded
```
┌══════════════════════════════════════┐ ← Green border (2px)
│ ● [RA-2001] Andi            [⊖3] ▲  │ ← Collapse icon
│ ♂  Dorper • Lengkap                  │
└══════════════════════════════════════┘
│
├─ ➥ 👶 Cucu (3)
│  [grandchildren cards...]
```

#### 4. Hover/Press State (Optional)
```
┌══════════════════════════════════════┐
│ ● [RA-2001] Andi                [⊕3] │
│ ♂  Dorper • Lengkap                  │ ← Slight opacity change
└══════════════════════════════════════┘
```

## 📊 Layout Breakpoints

### Small Mobile (< 360px)
- Grandchild width: `(width - 96) / 2`
- Font: 11px for grandchildren
- Padding: 8px

### Regular Mobile (360px - 480px)
- Grandchild width: `(width - 96) / 2`
- Font: 11px for grandchildren
- Padding: 8px

### Large Mobile / Small Tablet (> 480px)
- Grandchild width: `(width - 112) / 3` (3 columns)
- Font: 12px for grandchildren
- Padding: 10px

## 🔄 Animation Specs

### Expand/Collapse
```
Duration:   300ms
Curve:      easeInOut
Property:   height (AnimatedContainer)
```

### Icon Rotation
```
Duration:   200ms
Curve:      easeOut
From:       0° (⊕) 
To:         180° (⊖)
```

### Fade In Grandchildren
```
Duration:   250ms
Curve:      easeIn
Property:   opacity 0 → 1
```

## 🎯 Touch Targets

### Minimum Touch Areas
```
Expand button:   44 × 44 px
Card tap area:   Full card (min 48px height)
Settings icon:   44 × 44 px
```

### Active Areas
```
┌──────────────────────────────────────┐
│ [Entire card is tappable if expandable]│
│                                      │
└──────────────────────────────────────┘
```

## 🧩 Component Hierarchy

```
PedigreeTreeWidget
├─ _buildDescendantTree()
│  ├─ Root Card (Subject)
│  ├─ Connector Line (CustomPaint)
│  └─ _buildExpandableChildrenList()
│     └─ _ExpandableChildNode (Stateful) ×N
│        ├─ _buildChildCard()
│        │  ├─ Avatar
│        │  ├─ Info Column
│        │  ├─ Children Badge
│        │  └─ Expand Icon
│        └─ _buildGrandchildrenGrid() (if expanded)
│           ├─ Header (👶 Cucu)
│           └─ Wrap
│              └─ _buildGrandchildCard() ×N
```

## 📝 Accessibility Notes

### Screen Reader Labels
```
Child card:       "Andi, jantan, Dorper, memiliki 3 keturunan, ketuk untuk melihat"
Expand button:    "Tampilkan keturunan" / "Sembunyikan keturunan"
Badge:            "3 keturunan"
```

### Color Contrast
```
All text:         WCAG AA compliant (4.5:1 minimum)
Borders:          Visible in high contrast mode
Icons:            Clear against background
```

### Keyboard Navigation (Web/Desktop)
```
Tab:              Focus next child
Enter/Space:      Expand/collapse
Arrow keys:       Navigate between children
```

## 🎨 Design Tokens (Future CSS/Flutter Theme)

```dart
// Colors
const primaryDark = Color(0xFF1B4332);
const primaryGreen = Color(0xFF52B788);
const lightGreenBg = Color(0xFFE8F1E8);

// Spacing
const spacingXs = 4.0;
const spacingSm = 8.0;
const spacingMd = 12.0;
const spacingLg = 16.0;

// Typography
const fontSizeRoot = 14.0;
const fontSizeChild = 13.0;
const fontSizeGrandchild = 11.0;

// Border
const borderRadiusCard = 10.0;
const borderWidthNormal = 1.0;
const borderWidthThick = 2.0;
```

---

Dokumentasi visual ini membantu developer dan designer memahami implementasi dengan jelas! 🎨
