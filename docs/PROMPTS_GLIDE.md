# Prompt ChatGPT — Glide / Lượn trên không

> **Cơ chế gameplay**: khi player đang rơi (sau khi nhảy hoặc rơi từ vách), **giữ SPACE** → cape mở rộng như cánh dơi, rơi chậm + drift forward. Đây là khả năng nửa-vampire, KHÔNG biến hình hoàn toàn (khác với `bat_form`).
>
> **3 frame loop**: deploy (cape mở) → mid (lượn ổn định) → flap (vỗ nhẹ). Tạo cảm giác bay lượn nhẹ nhàng.

---

## ⚠️ BƯỚC BẮT BUỘC TRƯỚC KHI PASTE

Trong ChatGPT chat mới:
1. 📎 Upload `assets/concept/player/player_design_sheet.png`
2. 📎 Upload `assets/concept/player/player_jump 3.png` (frame fall — proportion + cape style)
3. 📎 Upload `assets/concept/player/player_bat_form 2.png` nếu có (để hiểu vampire/wing style, KHÔNG copy)
4. Gửi câu mở đầu:

> *"Attached: character design sheet (image 1) and a falling/airborne frame (image 2) for reference. I want you to generate a 3-FRAME GLIDING/SOARING pose — the Hunter uses his tattered cape like bat wings to slow his fall and drift forward. This is a SEMI-VAMPIRE ability — he is STILL HUMAN form, NOT transformed into a bat. The cape spreads wide showing crimson interior. Confirm and I'll send the prompts."*

5. Đợi confirm.

---

## 🎯 CANONICAL CHARACTER (giống mọi prompt khác)
> *Tall slim male half-vampire hunter, dark grey hood pulled up, dark grey quilted scaled padded body armor, dark grey-black tattered cape with deep crimson red inner lining and ragged crow-feather jagged bottom edges, belt with pouches, dark grey tattered trousers, heavy dark boots with metal toe-caps. Curved silver sabre sheathed at left hip. Faces LEFT. Painterly gothic oil-painting style.*

---

## 📋 PROMPT (paste vào ChatGPT)

```
Please generate ONE image at a time. Each is a 1-frame standalone pose on PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no scenery, no text, no labels, no motion lines, no clouds. Character is the Hunter from the references — match exactly.

This is a GLIDING / SOARING pose: the Hunter is airborne (mid-air, no ground in frame), using his tattered cape spread wide like bat wings to slow his fall and drift forward. He remains in human form (NOT a bat) — just a vampire-hunter using his cape's enchantment. Body is angled forward-LEFT in flight direction, head looking forward LEFT. Faces LEFT in all frames. Sabre sheathed at left hip.

Key visual: the cape is OPENED WIDE BEHIND/AROUND HIM into bat-wing-like shapes — the cape's tattered crow-feather edges spread out like wing fingers, deep crimson red lining is fully visible because cape is opened from the inside. Cape extends both upward (above shoulders, like upper wing) AND outward to either side (acting as wings/airfoil). It's painterly cape catching wind, NOT geometric/anatomical wings.

Body posture: leaning forward at ~30° angle in flight direction (LEFT). Arms are slightly outstretched to either side for balance, palms open, fingers spread. Legs trailing slightly behind, knees slightly bent (like a skydiver), feet trailing horizontally. Hood pulled tight from the wind. Calm focused expression.

Image 1 (GLIDE DEPLOY — wings just opened): the cape is just being thrown wide open, captured at the moment of full extension. Cape spreads up-and-out, crimson lining vivid. Body still ~20° tilted forward, arms beginning to extend outward.

Image 2 (GLIDE MID — stable soar): peak of stable glide — cape fully extended into the widest wing shape. Body at ~30° forward tilt, arms fully out to sides at shoulder height palms-down for lift, legs streamlined behind. The pose feels weightless and stable. This is the "main" pose seen most of the time.

Image 3 (GLIDE FLAP — subtle pulse): cape compressing slightly (a half-second flap), with cape edges curving inward then out as if pushing air down. Body posture same as Image 2 (no major change), just the cape geometry breathing. Arms remain extended. Used as the "tail" of a subtle 3-frame loop.

All 3 images: SAME character at SAME scale and SAME camera distance. Same body position in frame (vertical alignment of head/torso). The DIFFERENCE between frames is mainly in the CAPE shape (deploy → full → flap). Painterly gothic oil-painting style.

Do NOT: transform him into a bat, draw actual anatomical bat wings on his back, add scenery/clouds/ground, add motion lines or speed blur, draw a sabre out (sabre stays sheathed at hip), remove the hood, add red blood, add multiple characters.

Generate Image 1 first. After I confirm, generate Image 2, then Image 3.
```

---

## 📝 Checklist

| Hạng mục | Phải có |
|---|---|
| 🚨 **Human form**, KHÔNG biến bat | ✅ cả 3 frame |
| 🚨 Cape mở rộng như cánh dơi (crimson lining hiện rõ) | ✅ |
| 🚨 Sabre vẫn trong vỏ | ✅ |
| Hood ON | ✅ |
| Body nghiêng ~20-30° forward LEFT | ✅ |
| Tay duỗi sang 2 bên (balance/lift) | ✅ |
| Frame 1: cape deploy (vừa mở) | ✅ |
| Frame 2: cape full extension (peak glide) | ✅ |
| Frame 3: cape flap nhẹ (breathing) | ✅ |
| Face LEFT cả 3 frame | ✅ |
| Background trắng tinh #FFFFFF | ✅ |
| Cùng scale + cùng camera distance | ✅ |

---

## Sau khi generate xong 3 ảnh

1. Drop vào `assets/concept/player/`:
   - `player_glide 1.png`
   - `player_glide 2.png`
   - `player_glide 3.png`
2. Báo tôi "đã add" — tôi sẽ:
   - STRIPS đã wire sẵn `glide` multifile (3 file)
   - Pose key `glide` đã trong `_pose_key_for_state`
   - Re-run processor → tự generate poses.json entry
   - Add `_pose_scale_mul["glide"]` nếu cần tune

---

## 🎮 Test gameplay sau khi add ảnh

| Sequence | Kỳ vọng |
|---|---|
| Nhảy lên cao, đến apex, **GIỮ SPACE** | Vào GLIDE state — rơi chậm + cape mở visual |
| GLIDE + bấm A/D | Drift trái/phải (boost 10% vs walk) |
| GLIDE + **thả SPACE** | Trở lại FALL bình thường |
| GLIDE + **tap SPACE** (nếu còn air jump) | Exit GLIDE + air jump |
| GLIDE chạm đất | IDLE + crouch land |
| GLIDE chạm tường | WALL_SLIDE |

**Tuning params trong [scripts/player/player.gd](../scripts/player/player.gd)** (`@export_group("Glide")`):
- `glide_gravity = 220` (vs gravity thường 1100 → 1/5 trọng lực)
- `glide_max_fall = 90` (vs max_fall 600 → fall tốc rất thấp)
- `glide_horizontal_mul = 1.10` (10% boost di chuyển ngang khi lượn)
- `glide_min_fall_y = 80` (chỉ active khi đã rơi tốc đủ — tránh kẹt với jump rise)
