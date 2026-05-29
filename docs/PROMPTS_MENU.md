# Prompt ChatGPT — Main Menu BG + Font Recommendations

> **Style target**: Dead Cells main menu — atmospheric landscape art + game title + left-aligned menu options.
> Crimson Veil version: gothic Carpathian sunset, castle silhouette under blood moon, deep red palette.

---

## 🎨 PROMPT 1 — Main Menu Background Art

### File output: `assets/concept/ui/menu_bg.png` (sẽ process thành `menu_bg.png` 1920×1080)

### 📋 PROMPT (paste vào ChatGPT)

```
Please generate ONE single image: a 16:9 widescreen game main menu background painting, 1920×1080 resolution. Cinematic atmospheric gothic horror landscape with strong negative space on the LEFT side for menu text overlay (about 35% of the left side should be relatively dark/uncluttered so menu text stays readable).

Subject and composition:
- A massive gothic vampire castle silhouette in the MID-RIGHT to RIGHT of the frame, rising on a rocky cliff
- Multiple tall spires, broken towers, ruined walls, jagged crenellations, draped with ivy or chains
- The castle is dark — silhouetted against the sky, internal lights barely visible in a few windows (warm red-orange specks)
- A massive blood-red FULL MOON in the upper-right, half-hidden behind drifting clouds
- The sky: gradient from deep crimson-red at top, through burning ember orange in the middle, to dark wine-purple near the horizon — like Dead Cells main menu's sunset palette but with gothic crimson tones
- Twisted bare trees in mid-foreground silhouetted against the sky
- A small foreground rocky outcrop or village ruin at the lower-left, with one tiny dim lantern glow (just a small warm spot for atmosphere)
- Wisps of red-tinged mist or fog drifting between the castle and trees
- A few crows or bats as small silhouettes flying across the moon

Mood: oppressive, beautiful, melancholic — like the player is approaching this castle at twilight, knowing they must enter. Stoker's Dracula 1897 atmosphere, NOT Castlevania modern, NOT Bloodborne.

Style: painterly digital matte painting, soft brush strokes, dramatic lighting, deep gothic palette (crimson red, burnt orange, wine purple, charcoal black). NOT pixel art, NOT photoreal, NOT cartoon. Subtle film grain texture acceptable.

Composition note: the LEFT THIRD of the image must remain visually quieter (darker sky, less detail, no bright elements there) so menu text overlays can be readable. The castle, moon, and brightest elements live in the right two-thirds.

Do NOT add: text, logos, watermarks, characters, UI elements, modern objects, frames, borders.
```

### 📝 Checklist
- ✅ Left third quieter/darker (menu text overlay)
- ✅ Castle silhouette mid-right to right
- ✅ Blood-red full moon upper-right
- ✅ Crimson → orange → purple gradient sky
- ✅ Atmospheric mist + small dim lantern accent
- ✅ Crows/bats silhouettes
- ✅ Painterly matte painting style (NOT pixel art / photoreal)
- ✅ 16:9 widescreen

---

## 🔤 PROMPT 2 — Game Title Logo (Optional)

Bạn có thể tạo logo "MÀN HUYẾT" / "CRIMSON VEIL" riêng làm PNG (hiện đang dùng text Label):

### File output: `assets/concept/ui/menu_title.png`

```
Please generate ONE single image: a game title logo "MÀN HUYẾT" (Vietnamese, meaning "Crimson Veil") on a TRANSPARENT background. Large stylized gothic blackletter typography, all uppercase Vietnamese characters with diacritics preserved.

Style: deep crimson red color with a darker black outer glow/outline, slight metallic glint highlights on each stroke, like dried blood carved into iron. Letters slightly ragged at the edges (worn medieval banner feel). Subtle dark-gold accent strokes on key letterforms.

Below the main title, add a smaller subtitle in plain gothic serif: "CRIMSON VEIL" — about 1/4 the size of the main title, dirty-bone off-white color.

Overall image: 800×300 pixels, with the title centered, NOT touching edges. Transparent PNG (alpha background).

Style: dark gothic horror game logo, hand-painted feel, like Bram Stoker's Dracula 1897 era book cover. NOT modern fonts, NOT pixel art, NOT cartoon. Tasteful gothic.

Do NOT add other text, decorative borders, character art, scenery.
```

> **Lưu ý**: ChatGPT có thể không render được dấu Việt (Ơ, Â, Ế, Ỳ...). Nếu tạo bằng AI khó, có thể chỉ dùng font Cinzel/UnifrakturMaguntia trong Label như hiện tại — text "MÀN HUYẾT" + outline đỏ + drop shadow đã đủ atmospheric.

---

## 🔤 FONT — Recommended Free Fonts (Google Fonts)

Tải về để bỏ vào `assets/fonts/` — 2 font cần thiết:

### Title Font (tựa game + tiêu đề panel) — `assets/fonts/title.ttf`
- **UnifrakturMaguntia** — blackletter gothic medieval, hợp 100% với theme Stoker era
  https://fonts.google.com/specimen/UnifrakturMaguntia
- Alt: **Pirata One** — gothic decorative
  https://fonts.google.com/specimen/Pirata+One
- Alt: **Cinzel Decorative** — Roman capitals trang trí (nếu blackletter quá hard-to-read)

### Body Font (nút bấm + body text + nhãn HUD) — `assets/fonts/body.ttf`
- **IM Fell English** — Victorian typewriter, hợp atmosphere 19th century
  https://fonts.google.com/specimen/IM+Fell+English
- Alt: **Cinzel** — elegant Roman serif
- Alt: **Cormorant Garamond** — gothic serif đẹp

### Cách tải
1. Mở link Google Fonts → bấm "Download family"
2. Giải nén ZIP, lấy file `.ttf` (vd `UnifrakturMaguntia-Regular.ttf`)
3. Đổi tên thành `title.ttf` (hoặc `body.ttf`) và bỏ vào `c:\2D GAMES\assets\fonts\`
4. Restart game → font tự load

> Code [main_menu.gd `_apply_fonts()`](../scripts/ui/main_menu.gd) đã wire sẵn để load 2 path trên. Nếu thiếu file → fallback default Godot font (không crash).

---

## 📁 Sau khi generate xong BG art

1. Drop `menu_bg.png` (ảnh AI vừa generate) vào `assets/concept/ui/`
2. Báo tôi "đã add" — tôi sẽ process:
   - White-key (nếu có) hoặc giữ nguyên alpha
   - Resize về 1920×1080 hoặc giữ original
   - Save thành `assets/sprites/ui/menu_bg.png`
3. Menu tự load qua [main_menu.gd line BG_PATH](../scripts/ui/main_menu.gd) — không cần code thêm

---

## 📁 Sau khi tải 2 file font

1. Drop vào `c:\2D GAMES\assets\fonts\`:
   - `title.ttf` (UnifrakturMaguntia)
   - `body.ttf` (IM Fell English)
2. Restart game → menu hiện font gothic đúng theme

Không cần làm gì thêm — code đã wire sẵn `_apply_fonts()`.

---

## 🎮 Test menu

Sau khi add BG + font:
- ✅ Full-screen castle silhouette dưới trăng máu ở phải, vùng trái tối cho text
- ✅ Title "MÀN HUYẾT" đỏ máu gothic blackletter top-left
- ✅ Subtitle "CRIMSON VEIL" nhỏ dưới
- ✅ Banner "Ải 1: Làng Biên Ải · v0.1" với border
- ✅ 5 menu options Continue/New/Load/Settings/Quit căn trái, hover/focus → "▸ " indicator + đổi màu sang cam-đỏ
- ✅ Bottom-right hint "[Enter] Chọn  [Esc] Thoát"
- ✅ Bottom-left version label
- ✅ Đặt mouse hoặc dùng arrow keys điều hướng
