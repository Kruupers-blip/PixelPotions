# Plan: Eggs in Bird Nests (Theme Rework)

Replace the potion-bottle visual theme with bird nests that hold eggs.
The core game logic (`EggColor`, `Bottle`, `GameLogic`) stays identical — only the
visuals and names that face the player change.

---

## 1. Rename the project / app display name

| Current | New |
|---------|-----|
| "PixelPotions" (app display name in Info.plist) | "EggNest" (or your chosen name) |

**Files to touch:**
- `PixelPotions/Info.plist` — change `CFBundleDisplayName` / `CFBundleName`
- `PixelPotions/Scenes/LevelSelectScene.swift` — any hardcoded title strings
- `PixelPotions/Scenes/GameScene.swift` — `titleLabel` text in `buildHUD()`

---

## 2. Rename internal types / files (optional but tidy)

These names already make sense for eggs, so renaming is low-priority — do it only
if you want the code to match the new theme end-to-end.

| Current file / type | Suggested rename |
|---------------------|------------------|
| `Bottle.swift` / `struct Bottle` | `Nest.swift` / `struct Nest` |
| `BottleNode.swift` / `class BottleNode` | `NestNode.swift` / `class NestNode` |
| `GameLogic.swift` — `pour(from:to:in:)` | `move(from:to:in:)` or keep as-is |
| `GameState` properties referencing "bottles" | rename to "nests" |

---

## 3. Pixel-art assets to create

All assets should be drawn at **32×32 px** (or 48×48 for retina) in Aseprite, then
exported as PNG and added to `Assets.xcassets`.

### 3a. Bird Nest (container — replaces the bottle shape)

One asset used for every nest slot. Should look like a woven twig nest viewed
slightly from above, with a shallow bowl in the center.

| Asset name | Notes |
|------------|-------|
| `Nest.png` | Base nest, neutral/empty state |
| `NestSelected.png` | Highlighted rim (bright outline or glow) when tapped |
| `NestSolved.png` | Golden/sparkly rim when all eggs match |

**Pixel-art tips:**
- Use warm browns: `#8B5E3C`, `#6B3F1F`, `#C49A6C` for twig layers.
- Add small gaps/shadows between twig lines for depth.
- The bowl interior should be slightly darker to show depth.
- Keep the overall silhouette roughly circular (fits a square canvas with padding).

### 3b. Egg sprites (already exist — review & extend)

The `Eggs/` folder already has `.aseprite` sources and PNGs for:
Red, Blue, Green, Yellow, Purple, Orange, White.

**Missing:** `PinkEgg` — `EggColor.pink` references `"PinkEgg"` but no asset exists yet.

Tasks:
- [ ] Draw `PinkEgg.aseprite` + export `PinkEgg.png`
- [ ] Add `PinkEgg.imageset` to `Assets.xcassets` (copy any existing imageset folder as a template)
- [ ] Review all existing egg sprites for consistent size and style

### 3c. (Optional) Nest size variants

If the game supports capacity > 4, a taller nest or a "double nest" asset may be needed.
Defer until level design is finalized.

---

## 4. Rework `NestNode` (formerly `BottleNode`)

`BottleNode.buildBase()` draws a glass bottle with neck, cap, and shine strip using
`SKShapeNode`. Replace this with a nest drawn from the sprite asset.

### 4a. Layout

```
        ┌──────────────┐
        │  egg slot 4  │  ← topmost egg (layers[3])
        │  egg slot 3  │
        │  egg slot 2  │
        │  egg slot 1  │  ← bottommost egg (layers[0])
        └──────────────┘
           [Nest sprite]    ← background image behind the slots
```

Suggested node structure inside `NestNode`:
- `nestSprite: SKSpriteNode` — the Nest/NestSelected/NestSolved background
- `layerNodes: [SKNode]` — egg sprites stacked inside the bowl
- Remove: `bodyNode`, `neckNode`, `capNode`, `shineRect` (all bottle-specific)

### 4b. Size constants to update

```swift
// Old (bottle)
static let bodyWidth:  CGFloat = 40
static let bodyHeight: CGFloat = 96
static let neckWidth:  CGFloat = 16
static let neckHeight: CGFloat = 18
static let capHeight:  CGFloat = 8

// New (nest) — tune to match your sprite canvas
static let nestSize:   CGFloat = 80   // width & height of the nest sprite
static let eggSize:    CGFloat = 18   // each egg slot square
static let eggSpacing: CGFloat = 2    // gap between stacked eggs
```

### 4c. Selection & solved states

- **Selected:** swap `nestSprite.texture` to `NestSelected` (or apply a color overlay).
  Remove the "lift" animation or replace it with a gentle scale-up bounce.
- **Solved:** swap texture to `NestSolved` + keep the star pulse animation.
- Remove `capNode.fillColor` logic (the cap color tracked the top egg color — no longer needed).

### 4d. `update(layers:)` changes

- No cap color update needed.
- Arrange egg sprites in a vertical stack centred inside the nest bowl.
- Eggs should be drawn bottom-up (index 0 at the bottom of the bowl).

---

## 5. Update `GameScene`

- Replace all `BottleNode` references with `NestNode`.
- Update `layoutBottles()` spacing constants to match the new nest dimensions.
- Background color: consider switching from deep-space purple to a soft sky blue or
  a forest/meadow green to match the nest theme.

---

## 6. Update `LevelSelectScene`

- Rename any "Potion" / "Bottle" UI strings to "Nest" / "Egg".
- If there are potion-bottle thumbnail previews, replace with nest icons.

---

## 7. Asset catalog cleanup

- Add `Nest.imageset`, `NestSelected.imageset`, `NestSolved.imageset`.
- Add `PinkEgg.imageset`.
- Optionally remove unused potion-specific assets (check nothing else references them first).

---

## Suggested order of work

1. **Draw Nest sprites** in Aseprite (Nest, NestSelected, NestSolved) — unblocks everything visual.
2. **Draw PinkEgg** — completes the egg set.
3. **Rename `BottleNode` → `NestNode`** and rewrite `buildBase()` to use the nest sprite.
4. **Update `GameScene`** layout constants and background color.
5. **Rename `Bottle` → `Nest`** (and related types) if desired.
6. **Update display name** and any UI strings.
7. **Test** all levels: tap to select, pour animation, solved state, undo.
