# Prompt ChatGPT — Dash Attacks (Dash + Light / Dash + Heavy)

> **Cơ chế gameplay**: khi đang DASH (lướt máu), bấm thêm light/heavy → CANCEL dash thành một đòn **đặc biệt** mạnh hơn cú chém thường, có lunge sâu hơn:
>
> - **Dash + Light** = "Dash Slash" — sliding slash trượt tới, sabre quét ngang (1.5× damage, 220px lunge)
> - **Dash + Heavy** = "Dash Pierce" — lunge đâm sâu, 2 tay đâm thẳng (2.0× damage, 320px lunge)
>
> Mỗi đòn 2 frame riêng: **wind-up** (đang trượt với sabre poised) + **strike** (đòn extend hoàn toàn).

---

## ⚠️ BƯỚC BẮT BUỘC TRƯỚC KHI PASTE

Trong ChatGPT chat mới:
1. 📎 Upload `assets/concept/player/player_design_sheet.png`
2. 📎 Upload `assets/concept/player/player_dash 2.png` (frame dash mẫu — để giữ cảm giác sliding/momentum)
3. 📎 Upload `assets/concept/player/player_attack 1.png` (frame light mẫu — proportion)
4. Gửi câu mở đầu:

> *"Attached: character design sheet (image 1), one dash frame showing the sliding momentum pose (image 2), and one light attack frame for proportions (image 3). I want you to generate DASH-ATTACK poses — special attacks performed while sliding mid-dash. The character must keep the dash's forward-leaning sliding momentum visible (cape streaming back, body tilted forward) WHILE executing a sabre strike. Confirm and I'll send the prompts."*

5. Đợi confirm.

---

## 🎯 CANONICAL CHARACTER (giống mọi prompt khác)
> *Tall slim male half-vampire hunter, dark grey hood pulled up, dark grey quilted scaled padded body armor, dark grey-black tattered cape with deep crimson red inner lining and ragged crow-feather jagged bottom edges, belt with pouches, dark grey tattered trousers, heavy dark boots with metal toe-caps. Curved silver sabre. Faces LEFT. Painterly gothic oil-painting style.*

---

## 1. `player_dash_light 1.png` + `player_dash_light 2.png` — DASH SLASH

### 📋 PROMPT (paste vào ChatGPT)

```
Please generate ONE image at a time. Each is a 1-frame standalone pose on PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no scenery, no text, no labels. Character is the Hunter from the references — match exactly.

This is a DASH-ATTACK pose: he is mid-dash (sliding forward across the ground) and simultaneously executing a fast sabre slash. The dash's forward-leaning sliding momentum MUST be visible:
- Body tilted forward at ~25° angle in the direction of travel (LEFT)
- Cape streaming BACKWARD horizontally behind him from the dash speed, showing crimson interior
- Front leg planted/sliding forward, back leg trailing slightly bent
- Hood pulled tight from the wind

Image 1 (Dash Slash WIND-UP): sliding forward with deep forward-lean stance, sabre held one-handed in his right hand, drawn back and slightly raised at shoulder level on his RIGHT side, ready to slash. The blade points back-up-right behind him. Free left hand extended forward for balance. Front foot sliding into the ground (small dust hint optional). Cape streams horizontally backward. Pure white background.

Image 2 (Dash Slash STRIKE): same sliding momentum but the sabre has now WHIPPED ACROSS his body in a fast horizontal slash — blade fully extended FORWARD-LEFT at chest height, arm fully extended forward, shoulders rotated through. Free hand back near his ribs. Front foot still planted/sliding. Cape still streams backward. Blade is clean silver — NO red trail. Optional thin white-silver speed-line tracing the sabre arc.

Both images: SAME character at SAME scale and SAME camera distance. The character's HEIGHT and POSITION should match between the two so the swap reads as natural sequential motion. Painterly gothic oil-painting style.

Do NOT add red blood trails, scenery, ground shadow, motion lines, or text. Do NOT change the character. Do NOT remove the hood. Keep the sliding/dashing feel — both poses must look like he's in motion, NOT stationary.

Generate Image 1 first. After I confirm, generate Image 2.
```

### 📝 Checklist
| Hạng mục | Phải có |
|---|---|
| 🚨 Body nghiêng forward 25° (sliding momentum) | ✅ cả 2 frame |
| 🚨 Cape stream BACKWARD ngang | ✅ |
| Front foot planted/sliding | ✅ |
| 1 tay cầm sabre (light = 1 tay) | ✅ |
| Frame 1: sabre raised back-right | ✅ |
| Frame 2: sabre extended forward-left | ✅ |
| Sabre silver sạch | ✅ |
| Hood ON | ✅ |
| Background trắng | ✅ |

---

## 2. `player_dash_heavy 1.png` + `player_dash_heavy 2.png` — DASH PIERCE

### 📋 PROMPT (paste vào ChatGPT, cùng chat)

```
Please generate ONE image at a time. Each is a 1-frame standalone pose on PURE WHITE BACKGROUND (#FFFFFF). Character is the Hunter, matching references.

This is a HEAVY DASH-ATTACK: he is mid-dash but committing to a powerful TWO-HANDED PIERCE/THRUST forward — fully invested in forward momentum, like a knight's spear charge.

Image 1 (Dash Pierce WIND-UP): deep sliding forward stance with body LOW and tilted forward at 35° toward LEFT. Both hands grip the sabre hilt firmly, blade held HORIZONTAL pointing forward-left at hip level (pre-thrust position). Shoulders rolled forward, head focused intensely on the target. Cape streams horizontally backward from the dash. Front foot planted, back foot pushing off behind. The whole body is coiled into a forward arrow shape.

Image 2 (Dash Pierce STRIKE): full commitment — body is now nearly horizontal, leaning extremely forward, with the sabre EXTENDED STRAIGHT FORWARD at full arm length, both hands still gripping the hilt. The blade is parallel to the ground pointing left, tip far to the left of the frame. Front leg is straight extended forward, back leg extended back like a fencer's lunge. Cape streams backward dramatically showing crimson interior. The pose feels like a thrown spear — all body weight committed into the thrust.

Both images: SAME character/scale, SAME camera distance. Hood UP, both hands gripping sabre, clean silver blade, NO red trails. Painterly gothic oil-painting style.

Do NOT add scenery, blood trails, motion blur lines, or text. Do NOT remove the hood. Do NOT use one-handed grip (this is HEAVY — two hands required).

Generate Image 1 first. After I confirm, generate Image 2.
```

### 📝 Checklist
| Hạng mục | Phải có |
|---|---|
| 🚨 **2 tay** cầm sabre | ✅ cả 2 frame |
| 🚨 Body NGHIÊNG forward sâu (35°) | ✅ |
| 🚨 Cape stream BACKWARD ngang | ✅ |
| Frame 1: sabre horizontal pre-thrust | ✅ |
| Frame 2: sabre fully extended thrust, body horizontal | ✅ |
| Sliding momentum visible | ✅ |
| Hood ON | ✅ |
| Background trắng | ✅ |

---

## Sau khi generate xong 4 ảnh (2 cho mỗi attack)

1. Drop vào `assets/concept/player/`:
   - `player_dash_light 1.png`, `player_dash_light 2.png`
   - `player_dash_heavy 1.png`, `player_dash_heavy 2.png`
2. Báo tôi "đã add" — tôi sẽ process + verify.

**Code đã wire sẵn sàng**:
- STRIPS đã thêm 2 entry multi-file cho `dash_light` + `dash_heavy`
- Pose key `dash_light` / `dash_heavy` được trả về từ `_pose_key_for_state` khi `_combo_type = COMBO_DASH_LIGHT/HEAVY`
- `_state_dash` đã detect input attack/heavy_attack để cancel dash → trigger dash attack
- Damage 1.5× / 2.0× + hitbox to hơn + lunge 220/320 px
- Sau dash attack, có thể chain combo bình thường (Dash → L1 → L2 → L3, hoặc Dash → H1 → ...)

---

## 🎮 Test gameplay sau khi add ảnh

| Sequence | Kỳ vọng |
|---|---|
| Shift (dash) → LMB | Dash Slash — slide ~220px + 1.5× damage |
| Shift → RMB | Dash Pierce — slide ~320px + 2.0× damage |
| Shift → LMB → LMB → LMB | Dash Slash → L1 → L2 → L3 (combo nối tiếp) |
| Shift → RMB → LMB → ... | Dash Pierce → mix combo |
| Bấm LMB sau khi dash kết thúc | Light combo bình thường (không có dash attack) |
