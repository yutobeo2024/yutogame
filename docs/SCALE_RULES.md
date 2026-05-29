# 📐 SCALE RULES — Tỉ lệ nhân vật trong Crimson Veil

> **⚠️ ĐỌC NÀY TRƯỚC KHI THAY ĐỔI bất kỳ `GLOBAL_SCALE` hay `ZONE_PLAYER_SCALE` nào.**
> Hệ thống đã thiết kế theo nguyên tắc rõ ràng — sửa sai sẽ phá tỉ lệ toàn game.

---

## 🎯 Nguyên tắc cốt lõi

Game có 2 LOẠI CẢNH (camera framing):

### Cảnh 1 — "Góc nhỏ" (close shot)
Ví dụ: **trong nhà** (cottage interior).
- Camera kéo gần → nhân vật + đồ vật phóng to
- Player `zone_scale_mul = 3.5` (lớn)
- Quái cũng phải **3.5×** scale tương ứng để cao **NGANG** player

### Cảnh 2 — "Cảnh rộng" (wide shot)
Ví dụ: **đường làng, nghĩa địa, quảng trường** (outdoor).
- Camera kéo xa → nhân vật bình thường
- Player `zone_scale_mul = 1.35` hoặc `1.5` (boss arena)
- Quái cũng phải **1.35× / 1.5×** để cao **NGANG** player

---

## ✅ Quy tắc CỨNG

**HEIGHT(quái) ≈ HEIGHT(player) trong cùng 1 zone** (boss ngoại lệ — to gấp đôi)

| Entity | Tỉ lệ theo player |
|---|---|
| Player | 1.0× (baseline) |
| Villager | **1.0×** player (cao bằng) |
| Bat | **0.88×** player (hơi nhỏ — dơi bay nhỏ hơn người) |
| Boss | **2.0×** player (uy thế — ngoại lệ) |
| Sanctuary | scaling theo prop, không thuộc rule này |

→ Quái **PHẢI scale theo `zone_scale_mul`** y như player. Không được hard-code chỉ 1 size cho mọi zone.

---

## 🧮 Công thức

Mọi entity render trên màn hình:
```
display_height_px = native_frame_height × GLOBAL_SCALE × zone_scale_mul
```

- `native_frame_height` = 600px (đã normalize trong processor)
- `GLOBAL_SCALE` = const trong file `scripts/...gd` (per entity)
- `zone_scale_mul` = var, set bởi level theo zone hiện tại

**Player**: `GLOBAL_SCALE = 0.072`, `zone_scale_mul` set by level (3.5 / 1.35 / 1.5).

**Quái phải dùng cùng `GLOBAL_SCALE` như player** (0.072) **để cao bằng player** — VÀ phải có `zone_scale_mul` được set theo zone (broadcast từ level).

| Entity | `GLOBAL_SCALE` chuẩn | Lý do |
|---|---|---|
| Player | 0.072 | Baseline |
| Villager | **0.072** | Cao bằng player |
| Bat | **0.063** | 0.88× player (~88%) |
| Boss | **0.144** | 2× player (uy thế) |

---

## 🔄 Cơ chế broadcast zone_scale

[lang_bien_ai.gd `_update_zone()`](../scripts/levels/lang_bien_ai.gd) khi player chuyển zone:
```gdscript
var s := ZONE_PLAYER_SCALE[idx]
_player.set("zone_scale_mul", s)
# MỚI: broadcast tới tất cả quái trong scene
for e in get_tree().get_nodes_in_group("enemy"):
    if "zone_scale_mul" in e:
        e.set("zone_scale_mul", s)
```

Tất cả enemy script (villager/bat/boss) phải có:
```gdscript
var zone_scale_mul := 1.0
```

Và trong `_update_visual()`:
```gdscript
sprite.scale = Vector2(GLOBAL_SCALE * zone_scale_mul * ART_FACES * _facing,
                      GLOBAL_SCALE * zone_scale_mul)
```

---

## 📊 Bảng tỉ lệ thực tế (tính toán)

| Zone | `zone_scale_mul` | Player px | Villager px | Bat px | Boss px |
|---|---|---|---|---|---|
| 0 Nhà (close) | 3.5 | **151** | 151 | 132 | — |
| 1 Đường (wide) | 1.35 | **58** | 58 | 51 | — |
| 2 Nghĩa địa (wide) | 1.35 | **58** | 58 | 51 | — |
| 3 Quảng trường (wide) | 1.5 | **65** | 65 | 57 | **130** |

→ Player + villager **cùng chiều cao** trong mọi zone. Boss chỉ ở zone 3 và to gấp đôi.

---

## 🚨 Sai lầm CỰ tuyệt — không lặp lại

| Sai | Tại sao sai | Đúng |
|---|---|---|
| Set `GLOBAL_SCALE = 0.24` cho villager | Quái to gấp 2.5× player ở outdoor | Set 0.072, để zone_scale_mul scale theo |
| Cho enemy GLOBAL_SCALE cố định | Không scale theo zone, lệch chiều cao | Cho enemy zone_scale_mul, level broadcast |
| Quên broadcast zone_scale tới enemy | Enemy giữ size cũ khi player chuyển zone | Iterate group "enemy" trong _update_zone |
| Boss = 2× player ở mọi zone | Đúng cho boss arena | OK — boss chỉ spawn ở zone 3 |

---

## 🔍 Checklist trước commit

Mỗi khi thay đổi scale:
1. ✅ Đã đọc nguyên tắc "HEIGHT(quái) = HEIGHT(player) per zone"?
2. ✅ Đổi `GLOBAL_SCALE` của quái → vẫn giữ tỉ lệ với 0.072 base?
3. ✅ Enemy có `zone_scale_mul` var không?
4. ✅ Level `_update_zone()` có broadcast zone_scale tới enemy không?
5. ✅ Test ở zone outdoor (1.35) + zone arena (1.5) → 2 nơi cao bằng player?

---

## 🔄 Rule: Tự động rebalance khi thay ảnh

> **Quy tắc cho Claude**: mỗi khi user **REPLACE** (ghi đè) một file ảnh cũ — bất kỳ pose nào (attack, run, heavy, ...) — phải **tự động re-balance scale** dựa trên các pose còn lại, KHÔNG chỉ chạy lại processor rồi xong.

### Cụ thể phải làm:
1. **Re-process** file ảnh mới qua `tools/process_player_sprites.py` (multi-file đã handle).
2. **Verify per-frame normalize** đang hoạt động — mọi frame trong cùng strip có **cùng height (= TARGET_SRC 600)**:
   ```bash
   python -c "from PIL import Image; ..."
   ```
3. **Compare character body proportions** với các frame cũ trong strip:
   - Nếu frame mới có character body **shorter/taller** so với native size → per-frame normalize sẽ fix
   - Nếu width khác nhau (vd lunge wider than standing) → OK, đúng anatomy
4. **Visual test** in game — character pose chuyển giữa frame có **cùng chiều cao display** không?
5. Nếu KHÔNG đồng đều → revisit:
   - Có file nào không có character mà chỉ có decor không? (chỉ AI vẽ shadow/dust)
   - Bbox có bắt cả background artifact không? (white-key threshold)

### Tooling đã hỗ trợ (đừng phá!)
- [tools/process_player_sprites.py `process_multifile`](../tools/process_player_sprites.py) — **per-frame normalize bbox height = TARGET_SRC**
- Mỗi crop tight bbox riêng → resize sao cho body height = 600
- Width tự co theo aspect ratio
- → Bất kể frame mới có dimensions thế nào, character body sẽ display cùng chiều cao

### 🚨 Sai lầm cự tuyệt (đã gặp)
| Sai | Hậu quả | Đúng |
|---|---|---|
| Chỉ chạy processor, không check dimensions | Frame mới character bị to/nhỏ lệch | Per-frame normalize đã wire — luôn 600 tall |
| Padding top thay vì resize | Character body nhỏ trong frame to | Resize bbox height = 600 |
| Normalize by max_h chung dải | Frame có sabre extending → body bị scale nhỏ | Per-frame independent normalize |

---

## Cross-ref
- Player scale: [scripts/player/player.gd](../scripts/player/player.gd) `const GLOBAL_SCALE`, `var zone_scale_mul`
- Level zone scale: [scripts/levels/lang_bien_ai.gd](../scripts/levels/lang_bien_ai.gd) `ZONE_PLAYER_SCALE`, `_update_zone()`
- Villager: [scripts/enemies/villager.gd](../scripts/enemies/villager.gd) — needs zone_scale_mul
- Bat: [scripts/enemies/bat.gd](../scripts/enemies/bat.gd) — needs zone_scale_mul
- Boss: [scripts/bosses/first_tainted.gd](../scripts/bosses/first_tainted.gd) — needs zone_scale_mul

---

## 🔒 User-tuned `_pose_scale_mul` — LOCK (đừng đụng nếu không có lý do)

Sau nhiều iteration, các giá trị scale cho mỗi pose đã được calibrate. Bảng dưới là baseline LOCK, **chỉ đổi khi user explicit báo lệch**:

| Pose | Mul | Lý do |
|---|---|---|
| `attack1` | 0.92 | Combo 1 (light) wind-up + strike |
| `attack2` | 0.92 | Combo 2 (light) wind-up + strike |
| `attack3` | 0.85 | Combo 3 thrust: sabre + body horizontal dài |
| `heavy1` | 1.00 | Overhead slam — baseline (không scale) |
| `heavy2` | 0.90 | Horizontal cleave wide |
| `heavy3` | 0.72 | Ground stab thrust: extending xa nhất |
| `run` | 0.93 | 12-frame cycle hơi to |
| `jump` | 1.18 | Rise (chỉ chứa `player_jump 1, 2` — windup + launch) |
| `fall` | 1.85 | `player_jump 3` — air/wall-dash; cape extending → boost mạnh |
| `land` | 0.55 | `player_jump 4` — body fill frame → giảm vừa |
| `dash` | 0.90 | Dash hơi to |
| `dash_light` | 0.90 | Dash slash — body horizontal, tương tự dash |
| `dash_heavy` | 0.82 | Dash pierce thrust: extending xa hơn → nhỏ thêm |
| `grapple_t` | 1.27 | Grapple 2-frame; frame 1 hook extends up nhiều → boost match idle |
| `throw` | 0.95 | Phi tiêu — sprite total ~41px (≈idle 43); body ~21px (tradeoff: arm raised cao) |
| `glide` | 0.80 | Lượn cape mở rộng — sprite ~35px (nhỏ hơn idle 43); cape mở chiếm visual chính. **Cần `_pose_flip["glide"] = -1`** vì pose vẽ ngược canonical (face direction ngược _facing). |
| `throw_combo` | 0.95 | Slash & Toss 3-frame combo — body ~24px, sprite ~41px (sát idle 43). |
| `throw_combo2` | 0.95 | Double Toss 3-frame combo chain — body ~25px, sprite ~41px (match throw_combo). |

### Per-frame override — `_pose_frame_mul`

Khi 1 pose có vài frame body fill khác xa nhau (vd jump 1,2 đứng compact vs jump 3 cape up):

| Pose | Frame mul array | Lý do |
|---|---|---|
| `jump` | `[0.75, 0.88]` | Calibrate body 23.5px (match fall pose). Frame 0 extent_norm=0.726, frame 1 extent_norm=0.621 → frame_mul khác nhau. Pose `jump` chỉ chứa 2 frame; `player_jump 3,4` đi qua pose `fall`/`land` riêng. |
| `heavy1` | `[1.22, 1.05, 1.05]` | **3 frame**: 0=windup (file 1, body 22px), 1=strike NEW (file 7, body 26px), 2=aftermath (file 2, body 26px). |
| `grapple_t` | `[1.0, 1.58]` | Frame 0 body fill frame; frame 1 hook extending UP làm frame_h gấp 1.58 lần frame 0. Calibrate body display ~36.5px (= idle baseline) cho cả 2 frame. |
| `throw` | `[1.0, 1.0]` | Pose mul=1.15 đã reduce overall size; per-frame giữ đều. |

> ⚠️ **Quan trọng**: Processor split jump strip thành 3 pose. `player_jump 1,2 → jump`, `player_jump 3 → fall`, `player_jump 4 → land`. KHÔNG tune frame 3,4 trong `_pose_frame_mul["jump"]` — vô tác dụng vì jump pose chỉ có 2 frame. Xem [tools/process_player_sprites.py](../tools/process_player_sprites.py) `process_multifile_to_poses` line ~370-374.

Code: [scripts/player/player.gd `_pose_scale_mul`](../scripts/player/player.gd) — có comment marker `USER-TUNED VALUES — KHÔNG đổi không có lý do`.

### 🔄 Quy tắc khi user REPLACE ảnh

User có thể thay ảnh PNG bất kỳ lúc nào. Khi đó:

1. **GIỮ NGUYÊN `_pose_scale_mul`** — đây là giá trị calibrate theo pose **TYPE** (overhead slam, horizontal cleave...), không theo file cụ thể. Pose mới generate cùng concept → scale mul vẫn đúng.

2. **Re-run processor** — `tools/process_player_sprites.py` sẽ tự normalize body_h về idle reference (507).

3. **KHÔNG động vào `_pose_scale_mul`** trừ khi user **explicit báo** pose đó vẫn lệch sau khi đổi ảnh.

4. Trước khi đổi, **EVALUATE**:
   - Đọc bảng trên hiểu giá trị hiện tại
   - User báo "to" hay "nhỏ"? Tăng/giảm 0.05-0.10 trước
   - Test trong game → so với idle baseline
   - Cập nhật bảng trong doc này nếu thay đổi

### 🚨 Sai lầm cự tuyệt

| Sai | Đúng |
|---|---|
| Reset `_pose_scale_mul = {}` khi user thay ảnh | Giữ nguyên — tune relative tới idle |
| Thay đổi mul mà không tăng/giảm 0.05 từ baseline | Tune nhỏ rồi test, lặp lại |
| Quên update doc này khi đổi | Mỗi lần thay → update bảng trên |
| Thay đổi mul mà không có user feedback cụ thể | Chỉ thay khi user báo "to/nhỏ" cho pose cụ thể |
