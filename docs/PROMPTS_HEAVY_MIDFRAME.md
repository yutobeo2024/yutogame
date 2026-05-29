# Prompt ChatGPT — Heavy Slam MID-FRAME (đòn nặng frame giữa)

> **Context**: Combo heavy attack 1 (overhead slam) hiện có 2 frame:
> - **Frame A — Windup** (`player_heavy 1.png`): đứng upright, sabre giơ cao trên đầu hai tay, ready stance
> - **Frame C — Aftermath** (mới): crouch thấp, sabre đâm xuống đất phía sau, cape billowing back, body recover sau slam
>
> Thiếu **Frame B — Strike Impact** giữa A và C: khoảnh khắc sabre đang chém xuống, body đổ tới, cape đang flow theo momentum. Đây là **đỉnh sát thương** của combo.

---

## ⚠️ BƯỚC BẮT BUỘC TRƯỚC KHI PASTE

Trong ChatGPT chat mới:
1. 📎 Upload `assets/concept/player/player_heavy 1.png` (Frame A — windup, sabre up)
2. 📎 Upload `assets/concept/player/player_heavy 2.png` HIỆN TẠI (Frame C — aftermath crouch — đây là file user mới thay)
3. 📎 Upload `assets/concept/player/player_idle.png` (proportions)
4. Gửi câu mở đầu:

> *"Attached: two heavy-attack frames — Image 1 is the WINDUP (sabre raised overhead, upright stance), Image 2 is the AFTERMATH (crouched low after the slam, sabre pointing down behind, cape billowing). I want you to generate the MISSING MIDDLE FRAME — the IMPACT moment where the sabre is slashing DOWN, body dropping forward, captured at the peak of the swing. Confirm and I'll send the prompt."*

5. Đợi confirm.

---

## 🎯 CANONICAL CHARACTER
> *Tall slim male half-vampire hunter, dark grey hood pulled up, dark grey quilted scaled padded body armor, dark grey-black tattered cape with deep crimson red inner lining and ragged crow-feather jagged bottom edges, belt with pouches, dark grey tattered trousers, heavy dark boots with metal toe-caps. Curved silver sabre. Faces LEFT. Painterly gothic oil-painting style.*

---

## 📋 PROMPT (paste vào ChatGPT)

```
Please generate ONE image: the MIDDLE FRAME of an overhead-slam heavy attack — between the windup (Image 1) and the aftermath (Image 2) I uploaded.

The pose: the Hunter is mid-downward-slam. He is captured at the peak of the strike, sabre slashing DOWN diagonally from above, body weight thrown forward into the cut. This is the maximum-power moment of impact.

Specific pose details:
- Body: leaning FORWARD ~30°, weight already shifting from back foot to front foot. NOT fully upright (like windup), NOT fully crouched (like aftermath) — somewhere in between.
- Sabre: held in BOTH HANDS (two-handed grip), positioned at HEAD/CHEST height in front of the body, blade angled DOWN-LEFT at ~45° (mid-arc of the downward slash). Blade points DOWN-LEFT (forward-left, toward the imagined enemy below). Crisp silver blade — no red trails, no motion blur lines.
- Arms: both extended forward and slightly down, elbows nearly straight, fingers gripping sabre hilt firmly. Shoulders rotated forward through the swing.
- Front (left) leg: striding forward in a wide stance, knee bent ~120°. Back (right) leg: extended back, pushing off the ground for the strike's force.
- Cape: streaming BACKWARD and UPWARD behind him from the violent forward motion, crimson lining flashing prominently. Cape is being yanked away from his body by the swing's momentum — wider spread than windup, NOT yet collapsed like aftermath.
- Hood: pulled tight against the wind from the swing.
- Eyes: focused intensely, head tilted slightly DOWN tracking the blade's path.

Composition: SAME character at SAME scale and SAME camera distance as Images 1 and 2 (this MUST tween smoothly between them in animation). The character's HEAD POSITION should be slightly LOWER than Image 1 (windup) but HIGHER than Image 2 (aftermath crouch) — the character is descending through the strike. Face LEFT. Pure white background #FFFFFF, no scenery, no labels, no text.

Style: painterly gothic oil-painting, matching the references exactly.

Do NOT: add red blood trails, add scenery/ground/shadows, add motion blur lines or speed lines, draw the sabre with glowing/magical effects, remove the hood, change character proportions, add particles.

Just ONE image — the strike impact mid-frame.
```

---

## 📝 Checklist mid-frame

| Hạng mục | Phải có |
|---|---|
| 🚨 Body nghiêng forward ~30° (giữa upright và crouch) | ✅ |
| 🚨 Sabre **2 tay**, blade DOWN-LEFT diagonal | ✅ |
| 🚨 Cape stream BACKWARD/UPWARD (impact momentum) | ✅ |
| Head position thấp hơn frame A nhưng cao hơn frame C | ✅ |
| Wide forward stance, front leg bent | ✅ |
| Hood ON | ✅ |
| Face LEFT | ✅ |
| Background trắng tinh #FFFFFF | ✅ |
| Cùng scale + camera distance với 2 frame ref | ✅ |

---

## Sau khi generate xong 1 ảnh

User options:
- **Option A** (đơn giản): Save thành `player_heavy 7.png` → tôi sẽ extend STRIPS để heavy có 7 files, split heavy1 thành 3 frame (1→7→2)
- **Option B**: Save thành tên khác (vd `player_heavy 1b.png`) → tôi sẽ thêm vào STRIPS giữa file 1 và 2

Tôi recommend **Option A** đơn giản hơn — chỉ cần đổi STRIPS thành:
```python
(["player_heavy 1.png", "player_heavy 7.png", "player_heavy 2.png",
  "player_heavy 3.png", "player_heavy 4.png", "player_heavy 5.png", "player_heavy 6.png"],
                          "heavy",  7, False, "white", 0.0,  True),
```

Hoặc rename mới file thành `player_heavy 1b.png` rồi insert vào đúng vị trí.

Báo "đã add" → tôi sẽ:
1. Update STRIPS thêm file mới vào đúng vị trí
2. Update assembly logic chia heavy thành 3 frame cho heavy1 (thay vì 2)
3. Re-process + reimport
4. Tune `_pose_frame_mul["heavy1"]` cho 3 frame
