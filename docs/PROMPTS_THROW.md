# Prompt ChatGPT — Throw Knife / Phi tiêu (ranged toss)

> **Cơ chế gameplay**: phím `throw` → Hunter rút phi tiêu bạc từ thắt lưng và ném ngang theo hướng đang facing. Đòn nhanh, không lock state (FR-1.2 — bắn-rồi-chạy). Player vẫn di chuyển/jump trong khi ném.
>
> **2 frame**: wind-up (cocked back) + release (arm extended). Frame ngắn — chỉ ~0.18s tổng.

---

## ⚠️ BƯỚC BẮT BUỘC TRƯỚC KHI PASTE

Trong ChatGPT chat mới:
1. 📎 Upload `assets/concept/player/player_design_sheet.png`
2. 📎 Upload `assets/concept/player/player_idle.png` (frame 1 — proportion baseline)
3. 📎 Upload `assets/concept/player/player_crossbow.png` (đối chiếu — ranged pose mẫu)
4. Gửi câu mở đầu:

> *"Attached: the character design sheet (image 1), one idle frame for proportions (image 2), and the existing crossbow ranged pose (image 3) so the new throw-knife pose feels consistent with the other ranged action. I want you to generate a TWO-FRAME throwing-knife pose — the Hunter pulls a silver throwing knife from his belt and snaps it forward. Confirm and I'll send the prompts."*

5. Đợi confirm.

---

## 🎯 CANONICAL CHARACTER (giống mọi prompt khác)
> *Tall slim male half-vampire hunter, dark grey hood pulled up, dark grey quilted scaled padded body armor, dark grey-black tattered cape with deep crimson red inner lining and ragged crow-feather jagged bottom edges, belt with pouches, dark grey tattered trousers, heavy dark boots with metal toe-caps. Curved silver sabre at his left hip (stays sheathed during the throw). Faces LEFT. Painterly gothic oil-painting style.*

---

## 📋 PROMPT (paste vào ChatGPT)

```
Please generate ONE image at a time. Each is a 1-frame standalone pose on PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no scenery, no text, no labels. Character is the Hunter from the references — match exactly.

This is a THROWING-KNIFE pose: the Hunter is throwing a SILVER throwing knife (small slim dagger ~15cm with cruciform pommel — anti-vampire silver, period 1890s) using his LEFT hand (the camera-facing/foreground arm — the sabre at left hip is on the FAR side of the body, hidden behind him). The sabre stays SHEATHED — he does NOT draw the sabre. He is standing/grounded (not airborne, not dashing). Hood UP. He faces LEFT. View is left-profile (left side of body toward camera).

Image 1 (THROW WIND-UP): the Hunter is standing in a balanced throwing stance — feet shoulder-width, body slightly turned with the LEFT shoulder pointing toward the target (LEFT side of frame). His LEFT arm (foreground, closest to camera) is COCKED BACK, elbow bent ~90°, hand raised next to his ear holding a single silver throwing knife between thumb and two fingers — blade angled up-back behind his head, tip pointing up-right. His RIGHT arm (background, behind body) is extended forward at shoulder height pointing LEFT (toward target) for aim/balance — visible as the far arm reaching past the body silhouette. Body weight on the BACK (right) foot. Cape billows slightly to the right behind him from the back-swing motion, showing crimson interior. Sabre at left hip remains in its scabbard (hidden behind body since LEFT profile). Eyes focused intently on the target.

Image 2 (THROW RELEASE): same stance but the LEFT arm has SNAPPED FORWARD — left arm (foreground) now fully extended forward toward the LEFT, hand open, fingers spread post-release. The silver throwing knife has just LEFT his hand: visible in mid-air ~30cm ahead of his fingertips, blade pointing LEFT (toward target), tip already past the edge of his outstretched hand. His RIGHT arm (background) has retracted back near his ribs. Body weight has shifted to the FRONT (left) foot, slight forward lean ~10°. Cape continues to flow backward behind him. Sabre stays sheathed. Optional subtle thin white-silver speed-line tracing the knife's path (very faint, single line, NO multiple blur lines).

Both images: SAME character at SAME scale and SAME camera distance. Same vertical alignment (head and feet at the same Y positions). Hood UP both frames. Sabre stays in its scabbard at his left hip — do NOT draw the sabre. Painterly gothic oil-painting style.

Do NOT: draw the sabre, add red blood trails, add scenery/ground/shadows, add motion blur lines, add text/labels, remove the hood, show multiple knives, show a crossbow.

Generate Image 1 first. After I confirm, generate Image 2.
```

---

## 📝 Checklist

| Hạng mục | Phải có |
|---|---|
| 🚨 Sabre **vẫn trong vỏ** (không rút) | ✅ cả 2 frame |
| 🚨 Silver throwing knife (1 cây, slim cruciform) | ✅ |
| 🚨 Hood ON | ✅ |
| Frame 1: tay cocked back gần tai, knife giơ ngược lên | ✅ |
| Frame 2: tay extend forward, knife vừa rời tay bay LEFT | ✅ |
| Body weight shift back→front giữa 2 frame | ✅ |
| Face LEFT cả 2 frame | ✅ |
| Cape flow nhẹ về sau | ✅ |
| Background trắng tinh #FFFFFF | ✅ |
| Cùng scale + cùng camera distance | ✅ |

---

## Sau khi generate xong 2 ảnh

1. Drop vào `assets/concept/player/`:
   - `player_throw 1.png`
   - `player_throw 2.png`
2. Báo tôi "đã add" — tôi sẽ:
   - Thêm STRIPS entry multi-file cho `throw`
   - Wire `_cast_anim_key = "throw"` trong `_do_throw()` để play pose khi ném
   - Re-run processor + verify

---

## 🗡️ ASSET PHỤ — Phi tiêu (projectile sprite)

> Hiện tại projectile dùng `Polygon2D` lập trình (tam giác xám + cán nâu + trail đỏ trong [scenes/systems/projectile.tscn](../scenes/systems/projectile.tscn)). Cần asset PNG để thay thế cho phi tiêu trông gothic, painterly, đồng bộ với art style của Hunter.

### 📋 PROMPT (paste vào ChatGPT — chat MỚI, KHÔNG cùng chat character)

```
Generate a SINGLE PNG sprite of a throwing knife (silver dagger) on PURE WHITE BACKGROUND (#FFFFFF). The image will be used as a projectile sprite in a 2D gothic action game set in 1890s Eastern Europe.

Style: painterly gothic oil-painting, slightly weathered, NO clean digital vector look. Match the aesthetic of an old Stoker-era anti-vampire weapon.

Knife specs:
- Slim straight double-edged silver blade ~10cm long, mirror-polished but with subtle scratches/patina suggesting use
- Tip pointed RIGHT (this is the "forward" direction — character throws facing LEFT, but projectile sprite uses canonical RIGHT-facing convention that gets flipped in code)
- Cruciform (cross-shaped) iron crossguard at the base of the blade — small, simple, dark iron with tiny rivets
- Short leather-wrapped grip (~6cm) with dark cord wrapping
- Pommel: small iron sphere or tiny silver cross — period 1890s
- The whole knife is ~16cm total length

Composition:
- Knife centered in frame, oriented HORIZONTALLY with blade pointing RIGHT
- Side-view of the knife (not 3/4, not angled — pure profile)
- Frame size approximately square (1:1 ratio), with knife taking ~80% of horizontal width
- Plenty of padding around knife (~10% margin each side)
- NO motion lines, NO trail, NO glow, NO scenery, NO labels, NO multiple knives, NO sheath
- Pure white background #FFFFFF, no shadow underneath

Lighting: soft top-down light, slight highlight along the blade edge, subtle silver gleam. Background must be completely flat white — no gradient, no vignette.

Do NOT: add a hand holding it, add red blood, add motion blur, add a sheath, add text, add an icon border, render at an angle.
```

### 📝 Checklist phi tiêu

| Hạng mục | Phải có |
|---|---|
| Blade slim double-edge, tip pointing RIGHT | ✅ |
| Cruciform crossguard (anti-vampire silver lore) | ✅ |
| Leather-wrap grip + iron pommel | ✅ |
| Horizontal orientation (pure profile) | ✅ |
| Background trắng tinh #FFFFFF | ✅ |
| Không có hand/blood/motion blur/sheath | ✅ |
| Painterly gothic style (không cartoon/vector) | ✅ |

### Sau khi generate

1. Save thành `throwing_knife.png` → drop vào `assets/concept/vfx/` (hoặc `assets/sprites/vfx/` nếu không cần processor cắt nền)
2. Báo "đã add" — tôi sẽ:
   - Nếu cần xử lý: thêm vào processor strip riêng cho VFX
   - Cập nhật [scenes/systems/projectile.tscn](../scenes/systems/projectile.tscn): thay 3 `Polygon2D` (Blade/Handle/Trail) bằng 1 `Sprite2D` dùng texture mới
   - Scale phù hợp với hitbox 16×6 hiện tại

---

## 🎮 Test gameplay sau khi add ảnh

| Action | Kỳ vọng |
|---|---|
| Bấm `throw` đứng yên | Pose 2-frame phát, knife bay LEFT, di chuyển vẫn được |
| Bấm `throw` khi đang chạy | Pose phát, player vẫn chạy (no lock) |
| Bấm `throw` khi đang jump | Pose phát mid-air, projectile bay theo facing |
| Spam `throw` | Cooldown chặn — pose chỉ phát khi off-CD |
