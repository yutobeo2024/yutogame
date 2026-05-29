# Prompt ChatGPT — Run cycle mượt (12 frame)

> **Mục tiêu**: thay file `player_run.png` cũ (8 frame) bằng cycle **12 frame** để chạy mượt như game AAA. Đây là số frame "vàng" — đủ mượt mà ChatGPT vẫn generate được trong 1 ảnh.

---

## ⚠️ BƯỚC BẮT BUỘC TRƯỚC KHI PASTE

Trong ChatGPT chat mới:

1. 📎 **Upload `assets/concept/player/player_design_sheet.png`** (canonical character)
2. 📎 **Upload `assets/concept/player/player_run.png`** (run cycle hiện tại, để giữ tính nhất quán với style)
3. Gửi câu mở đầu:

> *"Attached are two references for my 2D game character 'the Hunter': his canonical design sheet (image 1) and his current 8-frame run cycle (image 2). I want you to generate a smoother 12-frame run cycle of the same character, keeping his appearance EXACTLY identical to the references — same hood, cape, armor, sabre, proportions. Same painterly oil-painting style as image 2. Confirm and I'll send the prompt."*

4. Đợi confirm rồi paste prompt dưới.

---

## 📋 PROMPT (paste vào ChatGPT)

```
Please generate ONE single image: a horizontal sprite strip containing exactly 12 frames of a character running, placed side by side from left to right on a PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no ground shadow, no text, no labels, no UI.

═══════════════════════════════════════════════════════════════
CRITICAL #1 — TRUE ALTERNATING RUN, NOT HOPPING ON ONE LEG
═══════════════════════════════════════════════════════════════
A common mistake is to draw 12 nearly-identical poses where the SAME LEG is always in front — that produces a "hopping on one leg" look. THIS IS WRONG.

A real run cycle has the legs ALTERNATING — like Prince of Persia, Hollow Knight, Hades, or Dead Cells. Each leg takes one step, then the OTHER leg takes the next step. In a 12-frame cycle:
- Frames 1 → 6 = ONE FULL STEP with the RIGHT leg as the forward/landing leg
- Frame 7 = THE SWAP POINT — the LEFT leg is now the one in front
- Frames 7 → 12 = ONE FULL STEP with the LEFT leg as the forward/landing leg
- Then loops back to Frame 1 (right leg in front again)

In every frame, BOTH legs must be clearly visible as separate shapes:
- ONE leg is in FRONT (more to the left in the image since the character faces left)
- The OTHER leg is BEHIND (more to the right in the image, partially behind the body or extended back)
- The legs should be obviously in DIFFERENT positions, not overlapping into a single leg shape

In the HIGH-STRIDE frames (Frame 4 and Frame 10), one leg should be reaching FAR forward (almost horizontal, knee high) while the OTHER leg extends FAR backward (nearly straight, foot pointing back-down) — like a wide scissor split mid-air. The body is at its highest point.

In the CONTACT frames (Frame 1 and Frame 7), the landed leg is bent absorbing the impact (front foot planted on ground), the trailing leg is lifting off behind, knee starting to rise. The body is at its lowest point.

If you find yourself drawing the same leg in front in two consecutive frames more than 5 frames apart, STOP — that is the hopping mistake. The forward leg MUST swap at Frame 7.

═══════════════════════════════════════════════════════════════
CRITICAL #2 — FRAME SEPARATION FOR AUTOMATED CROPPING
═══════════════════════════════════════════════════════════════
Each frame MUST be visually separated by a CLEAR WIDE WHITE GAP from its neighbors. Treat the strip as if it were 12 trading cards laid out in a row with empty space between them:
- The white gap between any two adjacent frames must be at LEAST 25% of one frame's width (roughly 120-150 pixels of pure white between characters)
- The character's body, cape, sabre, and any extended limb in one frame must NEVER touch, overlap, or extend into the gap of the next frame
- The cape flowing back behind the character must FULLY contain itself within that frame's column
- Each frame is essentially an isolated character standing alone on white, with comfortable breathing room

═══════════════════════════════════════════════════════════════
CHARACTER (identical in all 12 frames — match attached references)
═══════════════════════════════════════════════════════════════
Tall slim male with a dark grey hood pulled up (face partially in hood shadow, pale skin visible), dark grey quilted scaled padded body armor (NOT brown leather, NOT plate), dark grey-black tattered cape with deep crimson red inner lining and ragged crow-feather jagged bottom edges, belt with pouches, dark grey tattered trousers, heavy dark boots with metal toe-caps. Curved silver sabre held in his right hand, blade pointing back-down behind him during the run. He faces LEFT in every frame. Painterly gothic oil-painting style, identical to the references.

═══════════════════════════════════════════════════════════════
ANIMATION (smoother 12-frame interpolation of his current 8-frame run)
═══════════════════════════════════════════════════════════════
Cape billows backward to the right throughout. The character's body bobs visibly up and down — at LOWEST height in contact frames, at HIGHEST height in mid-stride frames. Head stays level, shoulders twist slightly with each step.

═══ FIRST HALF — RIGHT leg is the forward/landing leg ═══

Frame 1 — RIGHT foot has just LANDED in front, body at LOWEST point, right knee bent deep absorbing impact, left foot is BEHIND and lifting off the ground, left knee starting to bend upward

Frame 2 — RIGHT leg straightening as it bears weight, body starting to RISE, left knee swinging FORWARD past the body (knee high, foot still behind)

Frame 3 — RIGHT leg pushing off the ground from behind, left knee now nearly at the front, body at MID height — this is the moment the legs are crossing/closest together as the back leg passes the front leg

Frame 4 — HIGHEST body position, mid-air feeling: LEFT leg is reaching FAR forward (knee high, calf almost horizontal, foot pointing forward), RIGHT leg extended FAR BEHIND (nearly straight, foot pointing back-down behind the body) — wide scissor split silhouette

Frame 5 — LEFT foot now reaching DOWN toward the ground in front, body starting to DESCEND, right leg trailing behind still extended

Frame 6 — LEFT foot just about to TOUCH the ground in front, right leg swinging forward to catch up behind, body lowering

═══ SECOND HALF — LEFT leg is now the forward/landing leg ═══
═══ THIS IS THE SWAP POINT — the lead leg changes from right to left ═══

Frame 7 — LEFT foot has just LANDED in front (this was the right leg's role in Frame 1), body at LOWEST point, left knee bent deep absorbing impact, right foot is BEHIND and lifting off the ground

Frame 8 — LEFT leg straightening, body starting to RISE, right knee swinging FORWARD past the body

Frame 9 — LEFT leg pushing off, right knee now at the front, body at MID height — legs crossing

Frame 10 — HIGHEST body position: RIGHT leg reaching FAR forward (knee high, calf almost horizontal), LEFT leg extended FAR BEHIND nearly straight — wide scissor split mirroring Frame 4

Frame 11 — RIGHT foot reaching DOWN toward ground in front, body descending, left leg trailing behind

Frame 12 — RIGHT foot just about to TOUCH the ground in front (will land in Frame 1 of next loop)

═══════════════════════════════════════════════════════════════
RULES TO VERIFY YOUR OUTPUT
═══════════════════════════════════════════════════════════════
- In Frames 1-6, the RIGHT leg (closer to viewer in side view) is in front; in Frames 7-12, the LEFT leg is in front. The swap happens between Frame 6 and Frame 7.
- Both legs must be drawn as distinct shapes in every frame — NEVER merge them into one leg silhouette.
- Frames 4 and 10 must be VISUALLY THE MOST DRAMATIC — widest leg split, highest body.
- Frames 1 and 7 must show the body at the LOWEST point with a bent landing knee.
- The cape's crimson interior shows on high-stride frames (4 and 10).
- The sabre stays in the right hand throughout, blade trailing behind, NOT swinging.

DO NOT:
- Draw the same leg in front for all 12 frames (this is the "hopping" mistake — fatal failure)
- Draw both legs in identical positions in any frame (legs always work in opposition)
- Add red blood trails, motion blur lines, enemies, scenery, or text
- Make the character grow or shrink between frames
- Remove the hood
- Show him stopping or starting — every frame is part of a continuous run that loops
- Let any frame touch or overlap its neighbors — wide white gaps are required

Output exactly 12 frames in 1 horizontal strip on pure white background, with clearly visible white gaps between every pair of adjacent frames, and TRUE ALTERNATING legs (right leg leads Frames 1-6, left leg leads Frames 7-12).
```

---

## 📝 Checklist quan trọng (KIỂM TRA TUẦN TỰ)

| # | Hạng mục | Phải có | Phải KHÔNG |
|---|---|---|---|
| 🚨 1 | **Chân ĐỔI ở Frame 7** | Frame 1-6 chân phải trước, Frame 7-12 chân trái trước | cùng 1 chân luôn ở trước (= NHẢY LÒ CÒ) |
| 🚨 2 | **2 chân tách rõ ràng** | thấy chân trước + chân sau là 2 hình riêng biệt | 2 chân chập lại thành 1 đường |
| 🔑 3 | Khe trắng giữa frame | rõ ràng, ~25% bề ngang | dính nhau / cape lấn sang |
| 4 | Cả 12 frame | Hood ON, cape lining đỏ, sabre silver | đổi size, hood xuống |
| 5 | Frame 1, 7 (contact) | đầu gối trước cong, body THẤP NHẤT | đứng thẳng |
| 6 | Frame 4, 10 (mid-stride) | 2 chân CHẺ rộng, body CAO NHẤT | chân chạm đất / đứng thẳng |
| 7 | Cape | bay sang phải-sau, lộ lớp đỏ ở frame 4 & 10 | xếp gọn / không động |
| 8 | Sabre | tay phải, mũi sau-xuống | giơ lên / vung |
| 9 | Background | pure white #FFFFFF | gradient / đen / shadow |

### 🚨 Bug #1: "Hopping" / Nhảy lò cò (lần trước bị)
Đây là lỗi PHẢI check ĐẦU TIÊN. Cách phát hiện trong 5 giây:

1. **Nhìn frame 1 và frame 7** — chân nào trước? Phải KHÁC nhau.
2. **Quét lướt 12 frame** — bàn chân trước có chuyển từ trái sang phải (hoặc ngược) ở GIỮA cycle không?
3. **Frame 4 và 10** — 2 chân có CHẺ RỘNG (scissor split) như đang bay không?
4. Nếu cả 12 frame nhìn như **CÙNG MỘT TƯ THẾ với chút biến đổi nhẹ ở cánh tay/cape** → đây là hopping, regen ngay.

**Câu fix khi bị hopping**:
> *"The previous image shows the same leg in front for all 12 frames — this is a hopping motion, not a run. A real run cycle has the legs ALTERNATING. Please regenerate so that: in Frames 1-6 the RIGHT leg is the leading/landing leg with the LEFT leg trailing behind, and in Frames 7-12 the LEFT leg becomes the leading/landing leg with the RIGHT leg trailing behind. The swap MUST happen at Frame 7. In Frames 4 and 10, draw a wide scissor-split stride with one leg reaching far forward and the other extended far behind — like Prince of Persia or Hades. Both legs must be visible as separate shapes in every frame."*

### 🔍 Bug #2: Frame dính nhau
1. Phải thấy rõ **11 khe trắng dọc** giữa 12 nhân vật
2. Đuôi cape không được lấn qua khe sang frame kế

**Câu fix khi bị dính**:
> *"The frames are too close together — the cape of one frame is bleeding into the next. Please regenerate with much wider white gaps between each frame, at least 25% of each frame's width. Each character must be fully isolated."*

**Sai hạng mục khác** → regen kèm lỗi cụ thể.

---

## Sau khi generate xong

1. Drop file → **ghi đè `assets/concept/player/player_run.png`**
2. Báo tôi "đã add" — tôi sẽ:
   - Update `tools/process_player_sprites.py` STRIPS: đổi `("player_run.png", "run", 8, ...)` → `("player_run.png", "run", 12, ...)`
   - Re-run processor → ra `run_0..11.png`
   - Update `scripts/player/player.gd` `_update_anim`: bump fps clamp `9..26` → `14..40` để giữ stride frequency cũ
   - Headless `--import` verify

---

## 🎯 Nếu muốn mượt hơn nữa (16 frame)

Bạn có thể chỉnh prompt từ 12 → 16 frame để cực mượt. Nhưng:
- ChatGPT có thể compress quá → mỗi frame nhỏ và mờ
- 16 frame trong 1 ảnh dài 5000px → đôi khi bị crop ngang
- Sweet spot là 12 — đủ mượt cho 2D action, dễ generate

Nếu thử 12 mà cảm thấy chưa mượt nữa → ping tôi viết prompt 16-frame chia làm 2 strip (8 + 8).

---

## So sánh

| Frame count | FPS clamp | Stride cycles/sec | Cảm giác |
|---|---|---|---|
| 8 (hiện tại) | 9..26 | ~2.75/s | Đủ tốt nhưng có nhịp giật |
| **12 (đề xuất)** | **14..40** | **~2.75/s** (giữ nguyên) | Mượt như Hollow Knight / Hades |
| 16 (cực mượt) | 18..52 | ~2.75/s | Cinematic, hơi quá cho action game |

> Stride frequency giữ nguyên — nhân vật không chạy nhanh/chậm hơn, chỉ **chuyển động giữa các pose mượt hơn**.
