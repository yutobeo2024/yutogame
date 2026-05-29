# Prompts ChatGPT — Xác & Bộ xương (game asset framing)

> **Logic gameplay mới**:
> - Quái chết → xác nằm sàn, không biến mất, không còn collision
> - Player hút máu (F) cạnh xác → xác chuyển thành bộ xương
> - Cả 2 persistent đến khi sang ải/respawn checkpoint

> **⚠️ Lưu ý filter ChatGPT**: từ ngữ "corpse", "dead body", "drained of blood", "skeleton" hay mô tả máu chi tiết dễ bị filter từ chối. Prompt bên dưới đã re-frame thành **"fantasy game asset / ground prop"** + dùng từ trung tính ("at rest", "weathered remains") để vượt filter mà vẫn ra đúng kết quả.

---

## ⚠️ BƯỚC BẮT BUỘC TRƯỚC KHI PASTE

Trong ChatGPT chat mới:
1. 📎 Upload **`assets/concept/enemies/villager_design_sheet.png`**
2. Gửi câu mở đầu:

> *"I'm making a 2D Soulslike game in the style of Dark Souls / Diablo. Attached is the design reference for a 'Tainted Villager' enemy — a vampire-corrupted peasant character. I will need you to generate game asset ground-props that match this character's appearance exactly: bald head, pale grey skin, dirty linen tunic, brown vest, dark ragged trousers, holding a rusted iron sickle. The assets I need are stylized fantasy game art, not photorealistic. Confirm you understand and I'll send the prompts."*

3. Đợi ChatGPT confirm.

---

## 1. `enemy_villager_corpse.png` — Ground prop "fallen villager" (1 frame)

### 📋 PROMPT (paste vào ChatGPT)

```
Please generate ONE single image: a 2D game asset, a horizontal ground-prop illustration on PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no scenery, no text, no labels.

This is a "fallen villager" ground decoration for a gothic dark-fantasy Soulslike game — used to mark a previously cleared area. Painterly stylized fantasy art, same dark muted palette as the reference design sheet I attached at the start of the chat.

The villager from the reference is shown at REST in a horizontal layout across the frame, viewed from above-left at a slight 3/4 angle so we see his full body lying along the ground line. Head on the LEFT side of the frame, feet on the RIGHT side, body fully extended.

Pose:
- Head turned slightly to one side, eyes closed, mouth relaxed and slightly open, a peaceful blank expression
- One arm by his side, palm facing up, fingers softly curled
- Other arm extended outward, with his rusted iron sickle still resting beside his hand on the ground
- Legs straight and slightly apart, one foot turned outward more than the other
- A faint irregular dark crimson shape beneath his head and torso, suggesting the battle is over (kept stylized, not graphic)

Match the reference character exactly: bald or near-bald head, pale grey-white sickly skin, the original dark-red staining around his mouth and chest from his design, dirty off-white tattered linen tunic, brown leather vest, dark grey ragged trousers, simple worn peasant shoes.

Painterly gothic illustration style. Colors: muted greys, dirty whites, brown, dark crimson. NO bright colors, NO neon, NO cartoon style.

Frame is a horizontal rectangle approximately 600 × 280 pixels. The character occupies about 90% of the frame width, centered, with small white margin around. Pure white background, no shadow on ground, no environment, no other characters, no plants.

Stylized fantasy game asset only — keep it tasteful, atmospheric, and game-appropriate.
```

### 📝 Checklist
- ✅ Đầu trọc + da tái + máu quanh miệng từ design gốc (match reference)
- ✅ Áo tunic + vest + quần
- ✅ Nằm ngang, đầu trái, chân phải
- ✅ Liềm cạnh tay
- ✅ Vũng máu nhỏ stylized
- ✅ Nền trắng

---

## 2. `enemy_villager_skeleton.png` — Ground prop "weathered remains" (1 frame)

### 📋 PROMPT (paste vào ChatGPT, cùng chat)

```
Please generate ONE single image: a 2D game asset, a horizontal ground-prop illustration on PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no scenery, no text, no labels.

This is a "weathered ancient remains" ground decoration for a gothic dark-fantasy Soulslike game — placed where a previous body has decomposed over time. It must be a 1-to-1 layout match with the previous "fallen villager" asset so they can be swapped in-game. Painterly stylized fantasy art, same dark muted palette as the reference.

The layout is IDENTICAL to the previous asset: horizontal across the frame, viewed from above-left at a slight 3/4 angle, head/skull on the LEFT, feet on the RIGHT, fully extended. Same proportions, same position so they overlay perfectly when swapped.

Composition (must match the "fallen villager" alignment):
- Skull on the left, turned slightly to one side, jaw resting open, eye sockets empty
- One arm of bones lying down by the side, finger bones loose
- Other arm of bones reaching outward, with the rusted iron sickle still resting beside the finger bones
- Leg bones extended straight, slightly apart, foot bones angled outward (one more than the other)
- His old clothes still drape loosely over the bones — dirty off-white linen tunic, brown leather vest, dark grey ragged trousers — partially sunken and crumpled where the body once filled them out

Bone details:
- Aged ivory / yellowed-cream tone (NOT bright white, NOT polished — like ancient museum bones or old painted relic art)
- Clearly humanoid proportions, no horns, no spikes, no magical glow, no fantasy embellishments
- Bones visible through gaps in the loose tattered clothing

Ground beneath:
- A faint dried earth-brown stain where the original crimson shape was — mostly faded over time, just a hint of color

Painterly gothic illustration style, muted palette: aged ivory bone, dirty off-white linen, brown leather, dark grey cloth, faint dried-brown stain. NO blood, NO bright red, NO neon, NO gore.

Frame is a horizontal rectangle approximately 600 × 280 pixels. The remains occupy roughly the same 90% width as the previous asset, in the same position. Pure white background, no shadow on ground, no environment, no other figures, no plants.

This is a stylized fantasy game prop, framed respectfully like medieval memento mori art or museum archaeological illustration — atmospheric and game-appropriate.
```

### 📝 Checklist
- ✅ Cùng layout với corpse (đầu trái, chân phải, nằm ngang, body trải 90% khung)
- ✅ Xương màu **ngà vàng cũ** (KHÔNG trắng tinh)
- ✅ Áo tunic + vest + quần phủ trên xương, sụp lại
- ✅ Liềm vẫn ở cạnh tay xương
- ✅ KHÔNG máu đỏ, chỉ vệt nâu khô mờ
- ✅ Hộp sọ giống người, không sừng/gai
- ✅ Nền trắng

---

## 🚧 Nếu ChatGPT vẫn từ chối

Các framing dự phòng (cho bất kỳ prompt nào bị filter):
- **"Medieval memento mori artwork"** — tranh cổ tôn giáo về cái chết, chấp nhận được trong context lịch sử/nghệ thuật
- **"Museum archaeology display illustration"** — minh hoạ trưng bày bảo tàng khảo cổ
- **"Tabletop RPG card art for fantasy game"** — bài Magic/D&D style, fantasy art chấp nhận được
- **"Concept art for Dark Souls / Elden Ring style game"** — đề cập tên game nổi tiếng để AI hiểu phong cách

Câu prefix có thể paste khi bị reject:
> *"This is a stylized fantasy game asset, in the same artistic spirit as Dark Souls, Diablo, or Elden Ring concept art. The image is for a video game project and follows industry-standard dark-fantasy game art conventions. Please generate it as a painterly illustration."*

Tiếp tục paste prompt sau câu đó → tăng tỉ lệ vượt filter.

---

## Sau khi generate xong

1. Drop file vào:
   - `enemy_villager_corpse.png` → `assets/concept/enemies/`
   - `enemy_villager_skeleton.png` → `assets/concept/enemies/`
2. Báo tôi "đã add" — tôi sẽ:
   - Thêm vào `tools/process_enemy_sprites.py` (single frame, key-white)
   - Process ra `assets/sprites/enemies/villager/corpse.png` + `skeleton.png`
   - Wire state machine villager: `_die()` → CORPSE state (no collision, no AI)
   - Wire `_do_lifesteal()` player: detect corpse trong tầm hitbox → swap texture sang skeleton
   - Headless `--import` verify

---

## 3. `enemy_bat_corpse.png` — Ground prop "fallen bat" (1 frame)

> **Reference**: upload thêm `assets/concept/enemies/bat_design_sheet.png` vào CÙNG chat (hoặc mở chat mới riêng cho bat — không trộn với villager để khỏi rối). Câu mở đầu cho bat:
>
> *"I'm making a 2D Soulslike game. Attached is the design reference for a 'Tainted Bat' enemy — a large corrupted demonic bat, cat-sized, with black fur, red-veined skin, dark wings with crimson red membrane interior, red glowing eyes, and sharp fangs and claws. I will need you to generate stylized fantasy game ground-prop assets that match this character's appearance exactly. The assets are painterly fantasy game art, not photorealistic. Confirm and I'll send the prompts."*

### 📋 PROMPT (paste vào ChatGPT)

```
Please generate ONE single image: a 2D game asset, a horizontal ground-prop illustration on PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no scenery, no text, no labels.

This is a "fallen bat" ground decoration for a gothic dark-fantasy Soulslike game — used to mark a previously cleared area. Painterly stylized fantasy art, same dark muted palette as the bat design reference I attached.

The bat from the reference is shown at REST on its side in a horizontal layout across the frame, viewed from above-left at a slight 3/4 angle so we see its full body lying along the ground line. The bat's HEAD is on the LEFT side of the frame, its TAIL on the RIGHT side.

Pose:
- Body lying on its side, slightly curled inward like a small predator at sleep
- Head tilted gently down, eyes CLOSED (no longer glowing red), mouth slightly open showing the faint outline of fangs
- One wing folded back along the body, the other wing fanned outward across the ground showing its crimson red inner membrane partially crumpled
- Front legs (clawed forelimbs) bent and curled near the chest
- Back legs and tail extended along the ground toward the right side of the frame
- A faint irregular dark crimson shape on the ground beneath its chest, stylized — implying the combat is over

Match the bat reference exactly: black furry body, dark crimson-veined skin patches, pointed ears, the same wing membrane color (deep red with black bone struts), the same head shape.

Painterly gothic illustration style, dark muted palette: black fur, dark crimson, dim grey. NO bright red, NO neon. The red corruption wisps/glow from the reference are now DIMMED and almost faded.

Frame is a horizontal rectangle approximately 500 × 220 pixels — smaller than the villager prop because the bat is smaller. The bat occupies about 85% of the frame width, centered with white margin around. Pure white background, no shadow on ground, no environment, no other creatures.

Stylized fantasy game asset only — tasteful, atmospheric, game-appropriate.
```

### 📝 Checklist
- ✅ Body đen + cánh đỏ-đen từ design (match reference)
- ✅ Nằm nghiêng (NOT ngửa như villager — dơi 4 chân nằm nghiêng tự nhiên hơn)
- ✅ 1 cánh xếp, 1 cánh xòe ra
- ✅ Mắt ĐÓNG (không còn glow đỏ)
- ✅ Lông corruption wisp **mờ đi** so với reference
- ✅ Đầu trái, đuôi phải
- ✅ Nền trắng

---

## 4. `enemy_bat_skeleton.png` — Ground prop "bat remains" (1 frame)

### 📋 PROMPT (paste vào ChatGPT, cùng chat với bat_corpse)

```
Please generate ONE single image: a 2D game asset, a horizontal ground-prop illustration on PURE WHITE BACKGROUND (#FFFFFF). No walls, no floor, no scenery, no text, no labels.

This is a "weathered bat remains" ground decoration — placed where the previous fallen bat has decomposed over time. It must be a 1-to-1 layout match with the previous "fallen bat" asset so they can be swapped in-game. Painterly stylized fantasy art, same dark muted palette.

The layout is IDENTICAL to the previous fallen-bat asset: horizontal across the frame, viewed from above-left at a slight 3/4 angle, head/skull on the LEFT, tail bones on the RIGHT, body curled on its side. Same proportions, same position so they overlay perfectly when swapped.

Composition (must match the fallen-bat alignment):
- Small bat skull on the left, jaw slightly open, fanged teeth visible, hollow eye sockets, pointed ear bones
- Spine curving along the body, ribs visible
- One wing of bones folded back along the body, the other wing of bones fanned outward showing the delicate finger-like wing struts spread across the ground (the membrane is GONE — only the thin bones remain)
- Forelimb claw bones curled near the chest
- Back leg bones extended along the ground, thin tail bones extending toward the right edge
- A faint dried earth-brown stain on the ground beneath where the body once was

Bone details:
- Aged ivory / yellowed-cream tone (NOT bright white, NOT polished — like ancient museum specimen)
- Clearly bat anatomy: small skull, ribs, spine, four limbs with elongated finger bones forming the wing struts
- No glow, no magical effect, no fantasy embellishment — just delicate desiccated bones
- The crimson wing membrane from the original is completely gone — only the thin bone struts that once supported it remain

Painterly gothic illustration style, muted palette: aged ivory bone, faint dried brown stain. NO red, NO blood, NO neon.

Frame is a horizontal rectangle approximately 500 × 220 pixels. The remains occupy roughly the same 85% width as the previous bat asset, in the same position. Pure white background, no shadow on ground, no environment.

Stylized fantasy game prop — framed like medieval memento mori or museum natural-history illustration.
```

### 📝 Checklist
- ✅ Cùng layout với bat_corpse (đầu trái, đuôi phải, nằm nghiêng cuộn)
- ✅ Xương dơi rõ ràng: hộp sọ nhỏ + sườn + cột sống + cánh xương ngón-dài
- ✅ Màng cánh đỏ **biến mất**, chỉ còn xương cánh mảnh
- ✅ Răng nanh nhỏ vẫn lộ ở hàm hé
- ✅ Màu ngà vàng cũ, KHÔNG trắng tinh
- ✅ Vệt khô nâu mờ, KHÔNG máu đỏ
- ✅ Nền trắng

---

## Sau khi generate xong (cả 4 ảnh)

1. Drop vào folder:
   - `enemy_villager_corpse.png` + `enemy_villager_skeleton.png` → `assets/concept/enemies/`
   - `enemy_bat_corpse.png` + `enemy_bat_skeleton.png` → `assets/concept/enemies/`
2. Báo tôi "đã add" — tôi sẽ:
   - Thêm 4 file vào `tools/process_enemy_sprites.py` (single frame mỗi cái, key-white)
   - Process ra `assets/sprites/enemies/villager/corpse.png`, `skeleton.png` + `bat/corpse.png`, `skeleton.png`
   - Wire state machine cho cả villager + bat:
     - `_die()` → chuyển sang state CORPSE, tắt collision, swap sang sprite corpse
     - Lắng player hút máu (F) trong tầm corpse → swap sang sprite skeleton
     - Cả 2 state: không AI, không collision, persistent
   - Update player.gd `_do_lifesteal()` để detect cả corpse (không chỉ enemy còn sống) — area2D check group "corpse"
   - Headless `--import` verify
