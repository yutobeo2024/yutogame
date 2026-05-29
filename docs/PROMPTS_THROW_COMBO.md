# Prompt ChatGPT — Light Attack → Throw COMBO (chém + ném dao kết hợp)

> **Cơ chế gameplay mới**: Sau khi player làm 1 light attack (sabre slash), nếu bấm **Q** trong combo window (0.45s) → cancel combo thành cú **"Slash & Toss"** — chém xong xoay người, rút phi tiêu ném ngay. Damage cao hơn throw thường (1.4×), speed faster, ép vào 1 frame chain mượt.
>
> **3 frame**: A. slash end (sabre vừa xong cú chém), B. pivot (rút dao, body xoay), C. throw release (dao bay ra).

---

## ⚠️ BƯỚC BẮT BUỘC TRƯỚC KHI PASTE

Trong ChatGPT chat mới:
1. 📎 Upload `assets/concept/player/player_attack 2.png` (frame strike của light attack 1)
2. 📎 Upload `assets/concept/player/player_throw 2.png` (frame release của throw thường)
3. 📎 Upload `assets/concept/player/player_idle.png` (proportions)
4. Gửi câu mở đầu:

> *"Attached: a light-attack strike frame (Image 1) and a throwing-knife release frame (Image 2). I want you to generate a 3-FRAME COMBO ANIMATION where the Hunter finishes a sabre slash and immediately transitions into throwing a silver knife from his off-hand — one fluid motion. Confirm and I'll send the prompts."*

5. Đợi confirm.

---

## 🎯 CANONICAL CHARACTER
> *Tall slim male half-vampire hunter, dark grey hood pulled up, dark grey quilted scaled padded body armor, dark grey-black tattered cape with deep crimson red inner lining and ragged crow-feather jagged bottom edges, belt with pouches, dark grey tattered trousers, heavy dark boots with metal toe-caps. Curved silver sabre. Faces LEFT. Painterly gothic oil-painting style.*

---

## 📋 PROMPT (paste vào ChatGPT)

```
Please generate ONE image at a time. Each is a 1-frame standalone pose on PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no scenery, no text, no labels, no motion lines. Character is the Hunter from references. Faces LEFT in all frames.

This is a 3-frame "SLASH & TOSS" combo: the Hunter has just finished a sabre slash and SMOOTHLY transitions into throwing a silver knife from his off-hand. The whole 3-frame sequence is ONE continuous motion. SAME character scale and SAME camera distance across all 3 images. Body position/height should flow naturally between frames.

The Hunter uses his RIGHT hand for the sabre (foreground arm — visible in left-profile view) and his LEFT hand (background, far side of body) for drawing & throwing the silver knife. Sabre stays drawn throughout. Hood UP throughout.

Image 1 (SLASH FINISH): the Hunter has just completed a horizontal sabre slash to the LEFT. His RIGHT arm is extended forward-LEFT at chest height, sabre blade pointing far LEFT (horizontal), body angled forward-LEFT at ~15°. Cape trailing back from the slash momentum. Crucially: his LEFT hand (background arm) is JUST reaching back to his belt — fingertips touching the knife handle at his hip pouch, ready to draw. Body posture is still in slash follow-through but the off-hand is already initiating the next motion. This frame must clearly read as "slash done, drawing knife now."

Image 2 (PIVOT & DRAW): the sabre arm (right) is RETURNING — sabre blade now angled DOWN-LEFT at hip level, arm bent at elbow ~110°, returning toward his side after the slash. Body has PIVOTED slightly more forward, weight shifting to the front foot. His LEFT hand has DRAWN the silver throwing knife from his belt — holding it raised back near his ear, elbow cocked back (windup position), blade tip pointing up-RIGHT (behind his head). Free arm is poised to throw. Body is in a strong throwing stance with front foot planted, back foot pushing off. Cape billowing dramatically backward from the rapid pivot.

Image 3 (KNIFE RELEASE): explosive release moment. Left arm fully SNAPPED FORWARD toward the LEFT, hand open palm-down, fingers spread post-release. The silver throwing knife has just LEFT his hand: visible in mid-air ~30cm ahead of his fingertips, blade pointing LEFT toward target, knife horizontal, optional VERY faint single white speed-line tracing its path. The sabre arm (right) has retracted close to body, blade angled DOWN-back near his hip (sheathing position but still drawn — ready for next slash). Body fully leaning forward LEFT, front leg deeply extended, back leg pushing off — fencer's lunge stance. Cape sweeping forward-left with body momentum. Eyes locked on target.

All 3 images: SAME character at SAME scale, SAME camera distance. The pose must flow smoothly: hand-to-belt → drawn knife → released knife. Painterly gothic oil-painting style.

Do NOT: add scenery/ground/shadows, add motion blur lines (single faint speed-line on knife in image 3 OK), draw blood, glow effects on sabre, sheath the sabre (keep drawn throughout), remove hood, change proportions, draw a crossbow.

Generate Image 1 first. After I confirm, generate Image 2, then Image 3.
```

---

## 📝 Checklist 3-frame combo

| Hạng mục | Phải có |
|---|---|
| 🚨 **Sabre RIGHT hand** (foreground), **Knife LEFT hand** (background) | ✅ cả 3 frame |
| 🚨 Sabre KEEPS DRAWN (không cất vào vỏ) | ✅ |
| Frame 1: sabre extended LEFT (slash end), LEFT hand reaching to belt | ✅ |
| Frame 2: sabre returning to side, knife drawn cocked at ear | ✅ |
| Frame 3: knife released bay LEFT, sabre back at body | ✅ |
| Body flow forward LEFT progressively | ✅ |
| Cape billowing với từng frame | ✅ |
| Hood ON | ✅ |
| Face LEFT cả 3 frame | ✅ |
| Background trắng #FFFFFF | ✅ |
| Cùng scale + camera distance | ✅ |

---

## Sau khi generate xong 3 ảnh

1. Drop vào `assets/concept/player/`:
   - `player_throw_combo 1.png`
   - `player_throw_combo 2.png`
   - `player_throw_combo 3.png`
2. Báo tôi "đã add" → tôi sẽ:
   - Thêm STRIPS entry `throw_combo` (3 file multifile)
   - Wire combo logic: trong attack state, nếu user bấm Q trong combo window → trigger `_do_combo_throw()`
   - Damage 1.4×, speed 1.2× so với throw thường
   - Pose key `throw_combo` chơi trong 0.35s
   - Tune `_pose_scale_mul["throw_combo"]` để khớp idle baseline

---

## 🎮 Gameplay sau khi wire xong

| Sequence | Kỳ vọng |
|---|---|
| LMB → LMB → LMB | Light combo bình thường (3 slashes) |
| LMB → Q (trong 0.45s combo window) | **SLASH & TOSS** — pose 3-frame chain + enhanced knife |
| LMB → LMB → Q | Slash combo 2 → toss (cùng combo throw, có thể trigger sau LMB nào cũng được) |
| Q (đứng yên) | Throw bình thường (đã có) |
| Dash → LMB | Dash slash (đã có) |
| Dash → Q | KHÔNG có (dash + throw không xài) |

**Damage scaling tentative**:
- Throw thường: damage = 9
- Slash & Toss: damage = 12.6 (×1.4)
- Speed: 900 px/s (vs 750 throw thường)
- Lifetime: 1.0s
