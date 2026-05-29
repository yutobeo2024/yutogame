# Prompt ChatGPT — Slash → Throw → THROW #2 (combo extend)

> **Cơ chế gameplay mới**: Tiếp nối combo "Slash & Toss" (LMB → Q). Nếu user bấm **Q thêm 1 lần nữa** trong combo window (~0.45s) sau cú toss đầu → trigger **"Double Toss"** — rút phi tiêu thứ hai từ belt + xoay người + ném thêm. Damage cao hơn (1.6×), nhanh hơn nữa. Cảm giác như Dishonored / Dead Cells dual-knife flurry.
>
> **3 frame**: A. recovery + draw 2nd (vừa xong cú đầu, rút dao thứ 2), B. spin/load (xoay người, dao 2 cocked), C. release 2nd (dao 2 bay).

---

## ⚠️ BƯỚC BẮT BUỘC TRƯỚC KHI PASTE

Trong ChatGPT chat mới:
1. 📎 Upload `assets/concept/player/player_throw_combo 3.png` (release của combo đầu — Slash & Toss)
2. 📎 Upload `assets/concept/player/player_throw 2.png` (release của throw thường)
3. 📎 Upload `assets/concept/player/player_idle.png` (proportions)
4. Gửi câu mở đầu:

> *"Attached: the release frame of a 'Slash & Toss' combo (Image 1) — the Hunter just threw a knife after a sabre slash. I want you to generate a 3-FRAME FOLLOW-UP throw — he immediately pulls a SECOND knife from his belt and throws it in a quick spinning motion. This is the 'Double Toss' — extending the combo with a second projectile. Confirm and I'll send the prompts."*

5. Đợi confirm.

---

## 🎯 CANONICAL CHARACTER
> *Tall slim male half-vampire hunter, dark grey hood pulled up, dark grey quilted scaled padded body armor, dark grey-black tattered cape with deep crimson red inner lining and ragged crow-feather jagged bottom edges, belt with pouches, dark grey tattered trousers, heavy dark boots with metal toe-caps. Curved silver sabre. Faces LEFT. Painterly gothic oil-painting style.*

---

## 📋 PROMPT (paste vào ChatGPT)

```
Please generate ONE image at a time. Each is a 1-frame standalone pose on PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no scenery, no text, no labels, no motion lines. Character is the Hunter from references. Faces LEFT in all frames.

This is a 3-frame "DOUBLE TOSS" — follow-up throw immediately after the first Slash & Toss combo (Image 1 reference). The Hunter has just released the first knife (Image 1 pose) and now SMOOTHLY transitions into pulling a SECOND silver throwing knife from his belt and launching it. The whole 3-frame sequence is ONE continuous flowing motion. SAME character scale and SAME camera distance across all 3 images.

Throughout: sabre stays DRAWN in his right hand (foreground), used for balance — NOT actively swinging. Left hand (background) does the throwing. Hood UP. Eyes locked LEFT toward target.

Image 1 (RECOVERY + DRAW): the Hunter is just past the first throw's release — his LEFT arm is RETRACTING back toward his belt (elbow bent ~90°, hand near his hip pouch fishing for the 2nd knife). His RIGHT arm (sabre) extends out to the RIGHT for counterbalance, blade angled DOWN-back, body slightly twisted RIGHT from the previous throw's follow-through. Body upright but coiled. Cape just settling from the previous motion — partially flowing back. The fingertips of the LEFT hand visibly GRIPPING a second knife at his belt pouch. The hand is starting to lift it up. This frame reads as "recover, reaching for second knife."

Image 2 (SPIN + LOAD): the Hunter has SPUN/PIVOTED 30° clockwise — body now angled forward-LEFT again, momentum gathered for the second throw. The LEFT hand has DRAWN the 2nd silver knife and raised it up near his ear (elbow cocked back, knife held horizontally between thumb and fingers, blade tip pointing UP-RIGHT behind his head). His RIGHT arm (sabre) has swung BACK across the body to the back-right (counterweight to the throw motion, blade angled DOWN-right at hip level). Body in a powerful throwing stance, weight shifting to the front (left) foot. Cape billowing dramatically backward and outward from the rapid spin.

Image 3 (DOUBLE RELEASE): explosive 2nd throw moment. Left arm SNAPPED forward-LEFT, fully extended, hand open palm-down post-release. The 2nd silver throwing knife is in mid-air ~30cm ahead of his fingertips, blade pointing LEFT toward target, knife horizontal — optional VERY faint single white speed-line. Right arm (sabre) is now down behind body for balance, blade pointing DOWN-back at hip level. Body fully leaning forward LEFT — deep fencer's lunge with front leg extended, back leg pushing off. Cape sweeping forward-left with body momentum. Eyes intense, head tracking the 2nd knife. THIS FRAME shows MORE forward commitment than the first combo's release — character is more fully invested in the chain.

All 3 images: SAME character at SAME scale, SAME camera distance. Pose flows: recovery+draw → spin+load → release. Painterly gothic oil-painting style.

Do NOT: add scenery/ground/shadows, add multiple knives flying at once (only the just-thrown 2nd one is visible in image 3), add motion blur (single faint speed-line in image 3 only), draw blood, glow effects on knife/sabre, sheath the sabre (keep drawn throughout), remove hood, change proportions.

Generate Image 1 first. After I confirm, generate Image 2, then Image 3.
```

---

## 📝 Checklist 3-frame double toss

| Hạng mục | Phải có |
|---|---|
| 🚨 Sabre **RIGHT hand** (foreground), KHÔNG dùng để swing | ✅ cả 3 frame |
| 🚨 Knife do **LEFT hand** rút từ belt → ném | ✅ |
| 🚨 Sabre KEEPS DRAWN xuyên suốt | ✅ |
| Frame 1: tay đang rút knife thứ 2 từ belt, body recover | ✅ |
| Frame 2: knife thứ 2 cocked tại ear, body pivoted forward-LEFT | ✅ |
| Frame 3: knife bay LEFT, body fully lunge forward | ✅ |
| Body progression: upright recover → pivot → deep lunge | ✅ |
| Cape billowing với từng frame | ✅ |
| Hood ON | ✅ |
| Face LEFT cả 3 frame | ✅ |
| Background trắng #FFFFFF | ✅ |
| Cùng scale + camera distance | ✅ |

---

## Sau khi generate xong 3 ảnh

1. Drop vào `assets/concept/player/`:
   - `player_throw_combo2 1.png`
   - `player_throw_combo2 2.png`
   - `player_throw_combo2 3.png`
2. Báo tôi "đã add" → tôi sẽ:
   - Thêm STRIPS entry `throw_combo2` (3 file multifile)
   - Wire code:
     - Track `_combo_throw_window` (~0.45s) sau khi `_do_throw` combo
     - Detect Q press trong window → trigger `throw_combo2` thay vì throw thường
     - Damage 1.6×, speed 1.3× so với throw thường
     - Delayed spawn (~0.20s) match frame 3
   - Pose key `throw_combo2`
   - Tune `_pose_scale_mul["throw_combo2"]` ≈ 0.95 (match throw_combo)

---

## 🎮 Gameplay sau khi wire xong

| Sequence | Kỳ vọng |
|---|---|
| Q (đứng) | Throw thường (damage 9, speed 750) |
| LMB → Q | **Slash & Toss** combo (damage ×1.4, speed ×1.2) |
| LMB → Q → Q | **Double Toss** combo (damage ×1.6, speed ×1.3) — extra chain |
| LMB → Q → Q → Q | Reset, Q thứ 3 thành throw thường (vì hết window/ammo) |
| LMB → LMB → Q | Slash combo 2 → Toss (vẫn dùng được) |
| LMB → LMB → Q → Q | Slash 2 → Toss → Double Toss |

**Combat feel**: chain LMB-Q-Q tạo cảm giác Dishonored / Dead Cells multi-knife flurry — burst damage cao, gắn liền với combo light attack.

**Damage scaling tentative** (knife base = 9):
- Throw: 9
- Slash & Toss (combo 1): 12.6 (×1.4)
- Double Toss (combo 2): 14.4 (×1.6)
- Total burst combo Light → Q → Q: 27 damage trong ~0.7s

**Tradeoff**: ranged_cd vẫn áp dụng cho Q thường, nhưng combo throws bypass cd vì chain nhanh.
