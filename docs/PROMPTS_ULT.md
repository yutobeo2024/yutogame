# Prompts ChatGPT — Cực Kỹ (Ultimate) & Hào Quang

> **Target tool:** ChatGPT (image generation tool / DALL-E built-in). Mỗi mục bên dưới là **1 block prompt copy-paste** vào ChatGPT, viết bằng natural language, KHÔNG dùng `--no`, `--cref`, `--cw` hay cú pháp Midjourney/SD.

---

## ⚠️ BƯỚC BẮT BUỘC TRƯỚC KHI PASTE PROMPT

**Trong ChatGPT, ở turn đầu của hội thoại generate:**

1. Bấm biểu tượng 📎 (kẹp giấy / attach) ở ô chat
2. Upload file **`assets/concept/player/player_design_sheet.png`**
3. Gửi kèm câu mở đầu này (1 lần duy nhất):

> *"This is the reference design for my character — call him 'the Hunter'. In all subsequent images I ask you to generate, you must keep his appearance EXACTLY consistent with this reference: the hood, the quilted dark armor, the tattered cape with crimson interior, the same face under the hood. Do NOT redesign him. Confirm you understand before I send the next prompt."*

4. Đợi ChatGPT confirm
5. Sau đó mới paste từng prompt sinh ảnh ở dưới (cùng hội thoại — KHÔNG mở chat mới, vì mất context reference)

> **Nếu mở chat mới giữa chừng → phải upload lại design_sheet và gửi lại câu mở đầu.**

---

## 🎯 CANONICAL CHARACTER — mô tả chính thức "Lữ Hành"

Đây là phần mô tả nhân vật được nhúng vào mọi prompt. **Không sửa, không tóm tắt** — để giữ AI generate đúng:

> *Tall slim male half-vampire hunter, with a dark grey hood pulled up over his head (face partially in hood shadow, but pale skin and sharp features visible underneath, short dark hair). He wears dark grey quilted and scaled padded body armor — NOT brown leather, NOT plate metal. His cloak is dark grey-black on the outside with a deep crimson red inner lining that shows when the cape moves, and the bottom edges of the cloak are ragged and jagged like torn cloth or crow feathers, NOT a clean hem. A leather belt with pouches at his waist. Dark grey trousers also tattered at the bottom. Heavy dark boots with metal toe-caps. He carries a single-edged curved silver sabre. Color palette restricted to black, dark charcoal grey, and deep crimson red — no browns, no bright colors except for glow effects. He must look identical to the attached reference image.*

---

## Ràng buộc dùng cho tất cả 4 ảnh
- **Pure white background**, RGB #FFFFFF, no gradient, no vignette, no ground shadow
- Character faces **LEFT** (camera looking at him from his left side)
- **No walls, no floor, no furniture, no scenery** — just the character and the effect
- Painterly gothic illustration, oil-painting feel, same art style as the reference design sheet
- The character design MUST stay identical to the reference attached at the start of the chat (hood, armor, cape, weapon, face)
- **Avoid**: Castlevania, Alucard, Belmont, Bloodborne, Soul of Cinder — ignore any modern vampire-game imagery; only Bram Stoker's 1897 Dracula gothic feel

---

## 1. `player_ult_dawn.png` — Bình Minh Phẫn Nộ (3 frame)

### 📋 PROMPT (paste nguyên block vào ChatGPT)

```
Please generate ONE single image: a horizontal sprite strip with exactly 3 frames placed side by side, separated by about 10% white gap between frames, all the same height with feet aligned on the same invisible ground baseline. Pure white background (#FFFFFF), no scenery, no walls, no floor, no ground shadow, no text, no labels, no UI.

The character in all 3 frames is the Hunter from the reference design sheet I attached at the start of this chat. Keep his appearance IDENTICAL to that reference: tall slim male half-vampire hunter with a dark grey hood pulled up (face partially in shadow but pale skin visible underneath), dark grey quilted and scaled padded body armor (not brown leather, not plate), dark grey-black tattered cape with deep crimson red inner lining and ragged crow-feather-like jagged edges at the bottom, leather belt with pouches, dark grey tattered trousers, heavy dark boots with metal toe-caps, holding a curved silver sabre in his right hand. He faces LEFT in every frame. Painterly gothic oil-painting style, same as the reference.

This sequence shows him casting an ultimate skill called "Dawn's Wrath" — a Van-Helsing-style holy fury that burns the corruption out of him. The mood is noble courage and quiet acceptance, NOT triumphant, NOT anguished, NOT screaming.

Frame 1 — Gather: He stands tall but tense, head slightly bowed so the hood shadow deepens, eyes closed, the curved sabre held vertically close to his chest with both hands cupped around the blade. A faint warm golden-amber light leaks from the gaps in his quilted chest armor and along the veins of his exposed forearm. The cape hangs still.

Frame 2 — Ignite: His head rises so the hood tilts back just enough to reveal eyes glowing pure white (not red, not neon), mouth slightly parted as if inhaling. A thin ring of golden-orange light has formed around his shoulders at hood-level. The sabre is raised diagonally upward in his right hand at about 45 degrees. The cape begins to billow open, revealing the deep crimson interior lining.

Frame 3 — Radiate: He stands defiant, sabre swept diagonally forward and down in a finishing arc, cape flowing backward behind him fully revealing the crimson red interior, hood still up but his face is now fully visible with normal-shaped eyes rimmed by a soft gold glow (no longer pure white). Golden-amber motes drift around his silhouette like rising embers from his feet.

The golden glow effect must stay warm sunset gold and amber-orange — NOT chrome yellow, NOT neon yellow, NOT rainbow. The base costume colors must remain dark grey/black with crimson interior — do NOT recolor the armor or cape to gold. Do NOT add a halo ring above his head, do NOT add a cross-shaped light, do NOT add angel wings, do NOT remove the hood, do NOT change him into a different character.

Output exactly 3 frames in 1 horizontal strip on white background.
```

### 📝 Checklist trước khi accept ảnh

| Hạng mục | Frame 1 | Frame 2 | Frame 3 |
|---|---|---|---|
| Hood trên đầu | ✅ phải có | ✅ phải có (có thể ngả nhẹ) | ✅ phải có |
| Cape viền tả tơi | ✅ | ✅ | ✅ |
| Giáp quilted xám-đen | ✅ | ✅ | ✅ |
| Lớp lót cape đỏ máu | – | ✅ (cape mở) | ✅ (cape bay) |
| Sabre cong | ✅ (sát ngực) | ✅ (giơ chéo) | ✅ (chém ra) |
| Ánh vàng-cam (không neon) | ✅ nhẹ | ✅ vòng vai | ✅ viền |

Sai 1 mục bất kỳ → bảo ChatGPT *"Please regenerate. In your last image [chỉ ra lỗi cụ thể, ví dụ: 'the character is missing the hood' / 'the cape has a clean hem instead of ragged edges' / 'the armor became brown leather']. Match the reference design sheet exactly."*

---

## 2. `player_ult_crimson.png` — Ngai Huyết Giáng Lâm (3 frame)

### 📋 PROMPT (paste nguyên block vào ChatGPT)

```
Please generate ONE single image: a horizontal sprite strip with exactly 3 frames placed side by side, separated by about 10% white gap, all the same height with feet aligned on the same baseline. Pure white background (#FFFFFF), no scenery, no walls, no floor, no ground shadow, no text, no labels.

The character in all 3 frames is the same Hunter from the reference design sheet I attached at the start of this chat. Keep his appearance IDENTICAL: tall slim male, dark grey hood up over his head, dark grey quilted scaled body armor (not brown leather), dark grey-black tattered cape with deep crimson red interior lining and ragged crow-feather jagged bottom, belt with pouches, tattered dark trousers, heavy dark boots with metal toe-caps, curved silver sabre in his right hand. He faces LEFT in every frame. Painterly gothic oil-painting style, same as the reference.

This sequence shows him casting an ultimate skill called "Crimson Throne Descent" — he willingly surrenders to his vampire bloodline and briefly becomes a blood-lord. The mood is seductive menace, aristocratic calm — like Count Dracula in Bram Stoker's 1897 novel, NOT a Hollywood vampire snarl, NOT a screaming rage.

Frame 1 — Submit: He kneels on one knee or hunches forward, the hood pulled even deeper over his face so the eyes are in deeper shadow, head bowed. Deep red light bleeds from gaps in the quilted armor at his shoulder seams and chest center. His exposed fingers visibly elongate into longer pointed claws. The sabre hangs loose in his right hand, tip pointing toward the ground. He is calm — NOT in pain.

Frame 2 — Unfurl: Still hunched, but thin bat wings begin unfolding from his back. The wings are translucent dark crimson membrane stretched on dark bone struts, semi-transparent like smoke, wingspan about 1.5 times his body width. Hood still up. Head still bowed but the corner of his mouth curls in a faint, knowing smile visible inside the hood shadow. The sabre is slipping from his loose fingers toward the ground. A few suspended dark blood droplets float around him.

Frame 3 — Rise: He stands fully upright. The hood is still up, tilted back just enough to reveal his eyes glowing deep blood red (NOT bright neon, NOT pink, NOT magenta — deep dark red). Fangs slightly visible at the corner of his mouth, but the mouth is CLOSED and calm, expression serene and dangerous — like he is receiving a guest, not roaring. The bat wings are spread wide and natural at his sides — dark crimson translucent membrane on dark bone struts. His hands hang relaxed and empty (the sabre lies on the ground at his feet, or is absent from the frame). A thin mist of dark red coils around his boots.

The transformation effect must use only deep blood red, dark crimson, smoky black, and a hint of dark purple. Do NOT use pink, magenta, neon red, or chrome. Do NOT recolor the base costume — armor and clothing stay dark grey/black with crimson interior. Do NOT give him dragon wings, feathered wings, or insect wings — only bat wings (thin membrane + bone struts). Do NOT remove the hood, do NOT change him into a different character, do NOT add a Hollywood vampire snarl or open-mouth roar.

Output exactly 3 frames in 1 horizontal strip on white background.
```

### 📝 Checklist trước khi accept ảnh

| Hạng mục | Frame 1 | Frame 2 | Frame 3 |
|---|---|---|---|
| Hood trên đầu | ✅ sâu hơn | ✅ | ✅ |
| Cape & giáp giống design sheet | ✅ | ✅ | ✅ |
| Móng vuốt dài | ✅ | ✅ | – |
| Cánh dơi (mỏng-có-xương) | – | ✅ đang nở | ✅ rộng tự nhiên |
| Mắt đỏ deep (không neon/pink) | – | – | ✅ |
| Miệng KHÉP (không nhe nanh kiểu phim) | ✅ | ✅ (cười khẽ) | ✅ (bình thản) |

Sai mục nào → regenerate với câu chỉ rõ lỗi.

---

## 3. `vfx_ult_dawn_aura.png` — Hào quang vàng (4 frame loop, KHÔNG nhân vật)

### 📋 PROMPT (paste nguyên block vào ChatGPT)

```
Please generate ONE single image: a horizontal sprite strip with exactly 4 frames placed side by side, separated by about 10% white gap, each frame is a perfect square approximately 256×256 pixels. Pure white background (#FFFFFF). No character, no figure, no human, no walls, no floor, no scenery, no text, no labels — just an expanding golden-orange light burst, centered in every frame.

This is a VFX animation strip for a video game ultimate skill called "Dawn's Wrath" — it shows the holy fury aura expanding outward. The 4 frames are meant to be cycled in a loop, so all 4 frames must share the exact same center point — the burst expands "in place", not drifting.

Frame 1: A small dense ring of warm gold light, ring diameter about 50% of the frame's width, brightest at the center and softly fading to amber at the edges. A few tiny pointed light rays shoot outward from the ring.

Frame 2: The ring has expanded to about 70% of the frame width. It begins to fracture into petal-shaped arcs. Longer thinner rays radiate outward.

Frame 3: The ring is at about 90% of the frame width. It has broken into discrete shards of light with small glowing amber particles drifting outward between them.

Frame 4: The ring is fading at about 95% of frame width, mostly dissolved into floating amber motes scattered across the frame, nearly transparent, with only a few faint light particles remaining.

The color must stay warm sunset gold blending into soft orange — NOT chrome yellow, NOT neon yellow, NOT lemon yellow, NOT rainbow, NOT white-hot blue-white. Slight white-hot core only in Frame 1.

Do NOT include any human figure, character, silhouette, hand, or face. Do NOT add a cross shape, a halo ring around a head, lens-flare anamorphic streaks, or text.

Output exactly 4 frames in 1 horizontal strip on white background.
```

---

## 4. `vfx_ult_crimson_wings.png` — Cột máu-cánh dơi (4 frame, KHÔNG nhân vật)

### 📋 PROMPT (paste nguyên block vào ChatGPT)

```
Please generate ONE single image: a horizontal sprite strip with exactly 4 frames placed side by side, separated by about 10% white gap, each frame is a perfect square approximately 256×256 pixels. Pure white background (#FFFFFF). No character, no figure, no human, no walls, no floor, no scenery, no text, no labels — just a blood-and-wing effect.

This is a VFX animation strip for a video game ultimate skill called "Crimson Throne Descent" — it shows a column of blood rising from the ground and morphing into bat wings. All 4 frames share the exact same bottom baseline so the effect "grows upward in place" when cycled.

Frame 1: A small pool of dark red blood at the bottom-center of the frame, with a few droplets splashing upward. Total effect height about 25% of the frame.

Frame 2: The blood has risen into a tall liquid column shaped like an inverted teardrop, total height about 70% of the frame, with smaller tendrils branching off the sides.

Frame 3: The top of the column begins to split sideways, forming the early shape of two bat wings emerging — dark crimson translucent membrane on thin dark bone struts.

Frame 4: Full bat wings spread wide at the top of the frame — blood-red translucent membranes on dark skeletal bone struts. A thin trail of dark red blood droplets still falls from the wings downward toward the ground.

Colors restricted to deep blood red, dark crimson, near-black for the bone struts, with a possible hint of dark purple. Do NOT use pink, magenta, neon red, bright red, rainbow, or any bright color. The effect should feel visceral but elegant — like Dracula's transformation in the 1897 novel, NOT a horror-movie gore explosion.

Do NOT include any human figure, character, silhouette, hand, face, skull, or severed limb. Do NOT use dragon wings, feathered wings, insect wings, or angel wings — only bat wings (thin membrane stretched on bone struts).

Output exactly 4 frames in 1 horizontal strip on white background.
```

---

## Sau khi generate xong 4 ảnh

1. Đặt file vào folder tương ứng:
   - `player_ult_dawn.png` → `assets/concept/player/`
   - `player_ult_crimson.png` → `assets/concept/player/`
   - `vfx_ult_dawn_aura.png` → `assets/concept/vfx/`
   - `vfx_ult_crimson_wings.png` → `assets/concept/vfx/`
2. Báo tôi "đã add" — tôi sẽ:
   - Thêm vào STRIPS trong `tools/process_player_sprites.py` & `tools/process_env_sprites.py`
   - Process ra sprite frame thành phẩm (`ult_dawn_0..2.png`, `ult_crimson_0..2.png`, `dawn_aura_0..3.png`, `crimson_wings_0..3.png`)
   - Thay placeholder Polygon2D trong `_spawn_ult_aura()` bằng Sprite2D VFX thật
   - Đổi cast pose từ `"burst"` tạm sang `"ult_dawn"` / `"ult_crimson"` chuyên dụng
   - Verify `--import` exit 0

---

## 🔑 Quy tắc bất di bất dịch
1. **Mỗi hội thoại ChatGPT generate ảnh phải attach `player_design_sheet.png` ở turn đầu** + gửi câu mở đầu yêu cầu giữ nhân vật.
2. **Generate cả 4 ảnh trong CÙNG 1 hội thoại** — nếu phải mở chat mới, attach lại design sheet và lặp lại câu mở đầu.
3. **Mọi prompt người chơi đều phải nhắc lại CANONICAL CHARACTER** — không rút gọn, không tóm tắt.

Tham chiếu: bộ pose hiện có (idle/run/attack/lifesteal…) ở [assets/concept/player/](../assets/concept/player/) — đều dùng cùng character này.
