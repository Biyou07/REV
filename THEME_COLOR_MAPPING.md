# Theme Color Mapping Documentation

This document shows the color mappings between Dark Theme and Light Theme for the REV car rental app. Use this to test UI readability in both themes.

## Primary Colors (Unchanged)
- **Primary Purple**: `#7A3BE6` (both themes)
- **Primary Light Purple**: `#9F7EDB` (both themes)
- **Error Red**: `#E74C3C` (both themes)

## Background Colors

| Dark Theme | Light Theme | Usage |
|------------|-------------|-------|
| `#0B0B0D` (near black) | `#FFFFFF` (white) | Scaffold/App Background |
| `#121216` (dark gray) | `#F5F5F5` (light gray) | Cards, Containers |
| `#1E1E1E` (medium dark gray) | `#E8E8E8` (very light gray) | Navbar, Input fields, Surface variants |

## Text Colors

| Dark Theme | Light Theme | Usage |
|------------|-------------|-------|
| `#FFFFFF` (white) | `#1A1A1A` (near black) | Primary text, Headings |
| `#B0B0B0` (light gray) | `#666666` (medium gray) | Secondary text, Labels |
| `#FFFFFF` with 70% opacity | `#666666` (medium gray) | Tertiary text, Hints |

## Status Colors (Unchanged)
- **Active/Success Green**: `#2ECC71` (both themes)
- **Completed Gray**: `#95A5A6` (both themes)
- **Cancelled/Error Red**: `#E74C3C` (both themes)
- **Warning Orange**: `#FFA500` (both themes)

## Navigation Bar

| Dark Theme | Light Theme | Usage |
|------------|-------------|-------|
| `#1E1E1E` (medium dark gray) | `#F5F5F5` (light gray) | Background |
| `#7A3BE6` (purple) | `#7A3BE6` (purple) | Selected item |
| `#666666` (gray) | `#999999` (medium gray) | Unselected item |

## Input Fields

| Dark Theme | Light Theme | Usage |
|------------|-------------|-------|
| `#1E1E1E` with 50% opacity | `#F5F5F5` (light gray) | Background fill |
| White with 20% opacity | `#CCCCCC` (light gray border) | Border (enabled) |
| `#7A3BE6` (purple) | `#7A3BE6` (purple) | Border (focused) |

## Card/Container Shadows

| Dark Theme | Light Theme | Usage |
|------------|-------------|-------|
| Black with 30% opacity | Black with 10% opacity | Card elevation shadows |

## App Bar

| Dark Theme | Light Theme | Usage |
|------------|-------------|-------|
| `#0B0B0D` (near black) | `#FFFFFF` (white) | Background |
| `#FFFFFF` (white) | `#1A1A1A` (near black) | Title, Icons |

## Dialog/Modal

| Dark Theme | Light Theme | Usage |
|------------|-------------|-------|
| `#121216` (dark gray) | `#FFFFFF` (white) | Background |
| `#FFFFFF` (white) | `#1A1A1A` (near black) | Text content |

## Testing Checklist

When testing Light Theme, verify:

- [ ] Text is readable on all backgrounds
- [ ] Contrast ratios meet accessibility standards (minimum 4.5:1 for normal text, 3:1 for large text)
- [ ] Cards and containers are clearly visible with proper elevation
- [ ] Input fields are clearly distinguishable
- [ ] Navigation elements are clearly visible
- [ ] Status indicators (Active, Cancelled, etc.) maintain good contrast
- [ ] Buttons and interactive elements are clearly visible
- [ ] Icons are clearly visible in both themes
- [ ] Profile screen sections are readable
- [ ] Rental cards are readable
- [ ] Home screen is readable

## Accessibility Notes

- Light theme uses dark text on light backgrounds (traditional high contrast)
- Dark theme uses light text on dark backgrounds (reduces eye strain)
- Primary purple accent color remains consistent for brand recognition
- Status colors (green, red, orange) work well in both themes due to their saturation

## Color Constants Reference

### Dark Theme
```dart
scaffoldBackground: 0xFF0B0B0D
surface: 0xFF121216
surfaceVariant: 0xFF1E1E1E
onSurface: 0xFFFFFFFF
onSurfaceVariant: 0xFFB0B0B0
```

### Light Theme
```dart
scaffoldBackground: 0xFFFFFFFF
surface: 0xFFF5F5F5
surfaceVariant: 0xFFE8E8E8
onSurface: 0xFF1A1A1A
onSurfaceVariant: 0xFF666666
```

