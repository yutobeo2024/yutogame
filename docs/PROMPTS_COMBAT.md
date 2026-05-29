# Prompts ChatGPT — Đòn đánh (Attack) sạch + Hit VFX

> **Vấn đề ảnh attack cũ**: vệt đỏ baked thẳng vào sprite → mọi đòn đánh đều "trông như đã trúng" dù có thật sự chạm quái hay không. Game thiếu feedback.
>
> **Giải pháp**: tách thành 2 ảnh
> - `player_attack.png` mới — vẽ lại pose vung kiếm **SẠCH**, không có vệt đỏ (chỉ thân + sabre)
> - `vfx_hit_splash.png` (mới) — vệt máu đỏ riêng, **chỉ spawn khi đòn THỰC SỰ trúng quái**

---

## ⚠️ Quy trình bắt buộc

Trong **cùng 1 hội thoại ChatGPT** với reference image `player_design_sheet.png` đã upload (xem `docs/PROMPTS_ULT.md` §0 nếu chưa rõ):

1. Generate ảnh 1 (`player_attack.png`) → drop vào `assets/concept/player/` (ghi đè file cũ)
2. Generate ảnh 2 (`vfx_hit_splash.png`) → drop vào `assets/concept/vfx/`
3. Báo tôi → tôi process + wire hit VFX vào `_process_attack_hits()`

---

## 🎯 CANONICAL CHARACTER (copy-paste vào prompt 1)

> *Tall slim male half-vampire hunter, with a dark grey hood pulled up over his head (face partially in hood shadow, but pale skin and sharp features visible underneath, short dark hair). He wears dark grey quilted and scaled padded body armor — NOT brown leather, NOT plate metal. His cloak is dark grey-black on the outside with a deep crimson red inner lining that shows when the cape moves, and the bottom edges of the cloak are ragged and jagged like torn cloth or crow feathers, NOT a clean hem. A leather belt with pouches at his waist. Dark grey trousers also tattered at the bottom. Heavy dark boots with metal toe-caps. He carries a single-edged curved silver sabre. Color palette restricted to black, dark charcoal grey, and deep crimson red — no browns, no bright colors except for glow effects. He must look identical to the attached reference image.*

---

## 1. `player_attack.png` — Combo 3-chiêu (6 frame)

> **Đây là combo 3 đòn nối tiếp**, mỗi đòn 2 frame (wind-up + strike). Code đã chia 6 frame → 3 cụm: attack1 [0,1], attack2 [2,3], attack3 [4,5].

### 📋 PROMPT (paste vào ChatGPT, cùng chat đã có design_sheet)

```
Please generate ONE single image: a horizontal sprite strip containing exactly 6 frames of a character performing a 3-hit melee combo, placed side by side from left to right on a PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no ground shadow, no text, no labels, no UI.

═══════════════════════════════════════════════════════════════
CRITICAL #1 — CLEAN SABRE, NO BLOOD TRAILS BAKED INTO POSES
═══════════════════════════════════════════════════════════════
A previous attempt produced poses with wide crimson red brushstrokes following the sabre — making every swing look like it already hit an enemy. THIS IS WRONG. In this game, the hit-blood effect is a separate VFX that only plays when the strike actually connects with an enemy. The poses themselves must show ONLY the swing.

- The sabre blade is CLEAN polished silver/steel in every frame
- No red brushstroke, no crimson smear, no blood ribbon, no blood drops following the blade
- The ONLY motion effect allowed is a subtle thin white-silver speed-line tracing where the sabre TIP just travelled — like a faint after-image, less than 1/10th the thickness of the blade — this is optional
- The cape's crimson INNER lining is COSTUME, not blood — it's fine when the cape flares and shows red, but red must stay attached to the cape fabric, not flying off the sabre

If you find yourself painting a red curve following the sabre, STOP — replace it with clean blade and a thin white speed-line at most.

═══════════════════════════════════════════════════════════════
CRITICAL #2 — FRAME SEPARATION FOR AUTOMATED CROPPING
═══════════════════════════════════════════════════════════════
Each frame MUST be visually separated by a CLEAR WIDE WHITE GAP from its neighbors. Treat the strip as if it were 6 trading cards laid out in a row with empty space between them:
- The white gap between any two adjacent frames must be at LEAST 25% of one frame's width (roughly 150-200 pixels of pure white between characters)
- The character's body, cape, sabre (especially the EXTENDED sabre during strike frames), and any extended limb must NEVER touch, overlap, or extend into the gap of the next frame
- The fully-extended sabre in strike frames (especially Frame 6's thrust) is the BIGGEST risk — make sure the blade tip stays within its own frame's column
- The cape flowing back behind the character must FULLY contain itself within that frame's column
- Each frame is essentially an isolated character standing alone on white, with comfortable breathing room

═══════════════════════════════════════════════════════════════
CRITICAL #3 — POSES MUST BE DISTINCTLY DIFFERENT
═══════════════════════════════════════════════════════════════
Each of the 3 combo steps has a DIFFERENT slash direction. Do NOT draw 6 nearly-identical swings:
- Combo 1 = DIAGONAL DOWNWARD slash (upper-right → lower-left)
- Combo 2 = HORIZONTAL sweep (chest height, right → left)
- Combo 3 = FORWARD THRUST/LUNGE (sabre extended straight forward, body committed)

The wind-up frame (1, 3, 5) of each combo step shows the character COILED before the swing — sabre held in a different starting position for each step. The strike frame (2, 4, 6) shows the swing fully extended in its slash arc.

═══════════════════════════════════════════════════════════════
CHARACTER (identical in all 6 frames — match the attached reference)
═══════════════════════════════════════════════════════════════
Tall slim male with a dark grey hood pulled up (face partially in hood shadow, pale skin visible), dark grey quilted scaled padded body armor (NOT brown leather, NOT plate), dark grey-black tattered cape with deep crimson red inner lining and ragged crow-feather jagged bottom edges, belt with pouches, dark grey tattered trousers, heavy dark boots with metal toe-caps. He carries a curved silver sabre in his RIGHT hand. He faces LEFT in every frame. Painterly gothic oil-painting style, identical to the reference.

═══════════════════════════════════════════════════════════════
COMBO BREAKDOWN (3 hits × 2 frames each)
═══════════════════════════════════════════════════════════════

═══ COMBO 1 — Diagonal downward slash ═══

Frame 1 (Combo 1 WIND-UP): He stands in a low forward stance, weight loaded on the back (right) foot, body slightly leaning back. The sabre is RAISED HIGH behind his right shoulder, blade pointing UP-AND-BACK toward the upper-right of the frame. Free hand (left) extended forward for balance. Cape settling behind. Coiled tension before the strike.

Frame 2 (Combo 1 STRIKE): He has just unleashed a DIAGONAL DOWNWARD slash — sabre arc traced from upper-right down to lower-left. Blade now finishes in front of him at hip/thigh level pointing down-left. Weight transferred to front (left) foot. Cape billows backward to the right. Clean silver blade. A thin faint white speed-line tracing the arc is acceptable, NO RED.

═══ COMBO 2 — Horizontal sweep ═══

Frame 3 (Combo 2 WIND-UP): He has stepped forward into a wider stance, sabre pulled across his body to his RIGHT side, blade tip pointing back-and-slightly-up to the upper-right. Body coiled like a spring, shoulders rotated right ready to uncoil. Free hand near chest.

Frame 4 (Combo 2 STRIKE): He has just unleashed a HORIZONTAL SWEEP at chest height. Sabre fully extended FORWARD-LEFT, blade horizontal, tip far to the left of the frame. Shoulders rotated through. Cape flares wide behind showing the crimson interior lining. Clean silver blade, no blood. Thin white speed-line optional.

═══ COMBO 3 — Forward thrust / lunge ═══

Frame 5 (Combo 3 WIND-UP): He has dropped slightly into a DEEP LUNGING stance, back (right) leg planted firmly, front (left) foot stepping forward, knee starting to bend. Sabre drawn back to his RIGHT HIP, blade pointing back-and-down behind him. Body coiled deeply, head focused forward. Free hand low.

Frame 6 (Combo 3 STRIKE): He has fully committed into a FORWARD THRUST — sabre extended STRAIGHT FORWARD to the left, arm fully extended, blade horizontal pointing left. Body deeply leaning into the lunge, back leg straight extended, front leg deeply bent. Cape streaming straight back behind him to the right. Clean silver blade fully extended.

═══════════════════════════════════════════════════════════════
RULES TO VERIFY YOUR OUTPUT
═══════════════════════════════════════════════════════════════
- Sabre is CLEAN silver in every frame, NO red trails baked into the swing
- 3 combo steps have visibly DIFFERENT slash directions (diagonal-down, horizontal, thrust)
- Wind-up frames (1, 3, 5) show the sabre LOADED behind the body, body coiled
- Strike frames (2, 4, 6) show the sabre EXTENDED in the arc/thrust, body committed
- Wide white gaps (≥25%) between all 6 frames — no overlap, no bleed
- Hood UP in every frame, cape with crimson lining, identical character to reference

DO NOT:
- Add red blood trails, crimson brushstrokes, or any color following the sabre arc (this is the fatal mistake)
- Make all 6 swings look the same direction (each combo step is different)
- Draw enemies, scenery, ground shadow, motion blur lines, or impact lines
- Make the character grow or shrink between frames
- Remove the hood
- Let any frame's sabre extend into the gap toward the next frame

Output exactly 6 frames in 1 horizontal strip on pure white background, with clearly visible wide white gaps between every pair of adjacent frames, clean silver sabre throughout, and 3 distinctly different combo strikes.
```

### 📝 Checklist (KIỂM TRA TUẦN TỰ)

| # | Hạng mục | Phải có | Phải KHÔNG |
|---|---|---|---|
| 🚨 1 | **Sabre silver SẠCH** | lưỡi bạc/thép trong tất cả 6 frame | vệt đỏ baked theo lưỡi (= bug đã gặp) |
| 🚨 2 | **3 combo HƯỚNG KHÁC nhau** | F1-2 chéo xuống, F3-4 ngang, F5-6 đâm thẳng | 6 đòn chém cùng 1 hướng |
| 🔑 3 | Khe trắng giữa frame | rõ ràng, ~25% bề ngang | dính nhau / sabre extended lấn sang |
| 4 | Cape lớp lót đỏ máu (costume) | khi cape flare ở strike frames | (cape là costume, KHÔNG phải máu) |
| 5 | Hood trên đầu | tất cả 6 frame | hood xuống / mất hood |
| 6 | Wind-up vs Strike | F1/3/5 coiled, F2/4/6 extended | không phân biệt được wind-up vs strike |
| 7 | Speed-line bạc-trắng | nhạt, mỏng (optional) | vệt đỏ to chiếm khung |
| 8 | Nhân vật cùng size giữa các frame | (yes) | phình to-nhỏ |
| 9 | Background | pure white #FFFFFF | gradient / shadow ground |

### 🚨 Bug #0: Sabre BIẾN MẤT trong frame strike (vẽ blade tối/mỏng quá)
AI có thể vẽ sabre với độ tương phản kém — lưỡi đen/xám mờ trên áo giáp xám/đen → blade gần như không thấy. Frame có rủi ro cao: **Combo 1 strike** (sabre kết thúc ở hông, dễ bị che) và **Combo 3 wind-up** (sabre kéo về hông, dễ ẩn sau body).

**Cách phát hiện**: nhìn từng strike frame (2, 4, 6) và wind-up frame (1, 3, 5) — có thấy **lưỡi bạc sáng** rõ ràng không, đặc biệt phần extending khỏi tay?

**Câu fix khi sai**:
> *"In several frames the sabre blade is barely visible — either drawn too dark or hidden behind the body. Please regenerate with the sabre blade clearly visible in ALL 6 frames. The blade must be polished SILVER/STEEL with bright reflective highlights along its edge — it must stand out clearly against the dark armor and cape. In Combo 1 strike (frame 2), the blade points down-left at hip level — draw it fully extended in front of the body, NOT hidden behind. In Combo 3 wind-up (frame 5), the blade is drawn back to the right hip — keep the blade VISIBLE next to the hip, not hidden behind the body silhouette. Bright silver edge highlights are required."*

### 🚨 Bug #1: Vệt đỏ baked theo lưỡi
Lỗi này khiến mọi đòn đánh "trông như đã trúng" dù chưa chạm quái.

**Cách phát hiện**: nhìn vào lưỡi sabre ở Frame 2, 4, 6 (strike frames) — phải là bạc/thép thuần. Nếu có **vệt đỏ dày** kéo theo arc swing → bug.

**Câu fix khi bị**:
> *"The previous image has red blood trails / crimson brushstrokes baked into the sabre swing arcs. This is wrong — the sabre must stay clean polished silver. Please regenerate with a completely clean steel blade in all 6 frames. The only motion effect allowed is a thin faint white-silver speed-line (less than 1/10th blade thickness), not red, not crimson, not a brushstroke. The cape's crimson inner lining is OK when the cape flares — that's costume, not blood. Hit feedback is a separate VFX, not part of the swing pose."*

### 🚨 Bug #2: 3 combo nhìn giống nhau
AI có thể vẽ 6 lần "diagonal slash" với góc khác chút thay vì 3 hướng khác nhau.

**Cách phát hiện**: so sánh **Frame 2 vs Frame 4 vs Frame 6** — sabre tip có đi 3 hướng KHÁC NHAU không?
- Frame 2: tip ở **dưới-trái** (sau chéo xuống)
- Frame 4: tip ở **xa-trái-ngang** (sau quét ngang)
- Frame 6: tip ở **thẳng trái xa nhất** (sau đâm thẳng)

**Câu fix khi sai**:
> *"The 3 combo strikes look like the same slash repeated. Please regenerate so they are clearly DIFFERENT motions: Combo 1 (frames 1-2) is a DIAGONAL DOWNWARD slash (sabre traces upper-right to lower-left, finishes pointing down-left). Combo 2 (frames 3-4) is a HORIZONTAL SWEEP (sabre traces right to left at chest height, finishes pointing far horizontal-left). Combo 3 (frames 5-6) is a FORWARD THRUST/LUNGE (sabre extends straight forward to the left, body lunging into it). The slash directions must be visually distinct."*

### 🔍 Bug #3: Frame dính nhau (đặc biệt sabre extended ở Frame 6)
Frame thrust cuối có sabre dài nhất → dễ lấn sang frame kế (nếu có) hoặc sang lề.

**Câu fix**:
> *"The sabre extended in the strike frames bleeds into the next frame's space. Please regenerate with wider white gaps (≥25% of frame width) so even the fully-extended sabre in Frame 6's thrust stays inside its own frame's column."*

---

## 2. `vfx_hit_splash.png` — Tia máu trúng đòn (4 frame, KHÔNG nhân vật)

> Khi sabre chạm quái → spawn 1 instance VFX này tại điểm va chạm, chạy hết 4 frame ~0.25s rồi biến mất. Đây là feedback đòn TRÚNG.

### 📋 PROMPT (paste vào ChatGPT, cùng chat)

```
Please generate ONE single image: a horizontal sprite strip with exactly 4 frames placed side by side, separated by about 10% white gap. Each frame is a perfect square approximately 128×128 pixels. Pure white background (#FFFFFF). No character, no figure, no human, no walls, no floor, no scenery, no text, no labels — just a sharp red blood impact splash, centered in every frame.

This is a VFX animation strip for a video game — it plays for a brief moment when a sword strike connects with an enemy. All 4 frames share the same center point so the splash expands "in place" when frames cycle.

Frame 1: Sharp small impact — a tight cluster of dark crimson droplets bursting outward from the center, with two or three thin angular slash-arc shapes pointing radially outward. Total effect size about 35% of frame width. Center is the brightest red.

Frame 2: Expanded burst — droplets and slash arcs are now spread out to about 65% of frame width. A few longer thin red streaks extend outward like sword-cut trajectories. Some smaller satellite droplets float outward.

Frame 3: Wider but thinner — about 90% of frame width. The main mass has broken into scattered droplets and a few faint angular red streaks. Less density, more spread.

Frame 4: Dissipating — about 95% of frame width but mostly transparent, only a sparse few small droplets floating, the streaks barely visible, fading out.

Colors restricted to dark crimson red, deep blood red, and near-black at the densest points. NOT pink, NOT magenta, NOT neon red, NOT bright orange-red. The shape language is sharp angular slashes plus rounded droplets — NOT a soft cloud, NOT a fireball.

Mood: visceral but stylized, like a Soulslike action game hit effect — readable and brief.

Do NOT include any character, figure, hand, weapon, sword, enemy, or scenery. Do NOT use a circular ring shape like a magic blast — this is a slash impact, not an explosion.

Output exactly 4 frames in 1 horizontal strip on white background.
```

### 📝 Checklist
| Hạng mục | Phải có | Phải KHÔNG |
|---|---|---|
| 4 frame nở-tan tại chỗ | ✅ | – |
| Hình dạng = giọt + vệt sắc nhọn | ✅ | ❌ vòng tròn magic blast |
| Màu đỏ máu sâu | ✅ | ❌ hồng / cam / neon |
| KHÔNG nhân vật / kiếm trong khung | ✅ | – |

---

## Sau khi generate xong

1. Đặt file đúng folder:
   - `player_attack.png` → **ghi đè** file cũ ở `assets/concept/player/`
   - `vfx_hit_splash.png` → `assets/concept/vfx/`
2. Báo tôi "đã add" → tôi sẽ:
   - Re-run `tools/process_player_sprites.py` để xử lý attack mới (sẽ overwrite `attack_0..5.png`)
   - Thêm xử lý `vfx_hit_splash` vào `tools/process_env_sprites.py` → ra `hit_splash_0..3.png`
   - Sửa [scripts/player/player.gd `_process_attack_hits()`](../scripts/player/player.gd) — spawn `_spawn_hit_vfx(body.global_position)` sau khi `body.take_hit(...)` thành công
   - Headless `--import` verify

---

## Quy tắc nhất quán (giống PROMPTS_ULT.md)
1. **Luôn upload `player_design_sheet.png`** + gửi câu mở đầu (xem `PROMPTS_ULT.md` §⚠️) trước khi paste prompt 1
2. **Generate cả 2 ảnh trong CÙNG 1 chat** để giữ context character
3. **Lặp lại CANONICAL CHARACTER trong prompt 1** — đừng tóm tắt
