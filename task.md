# TASK — CRIMSON VEIL (*Màn Huyết*)
### Danh sách công việc phát triển

> Lấy từ [PRD](prd.md) và [GDD](CRIMSON_VEIL_Game_Design_Document.md). Tick `[x]` khi xong. Thứ tự ưu tiên kỹ thuật: combat → save/respawn → 1 quái + 1 boss → Huyết Nhiễm → 1 ải khép kín.
>
> Mã: `FR-x` = yêu cầu chức năng trong PRD. ⛔ = chặn (blocker) phải làm trước. 🔴 = quyết định cần chốt.

---

## GĐ 0 — Tiền sản xuất & dựng dự án

### 0.1. Quyết định cần chốt 🔴
> Đã tạm chốt bằng phương án khuyến nghị GDD để dựng prototype; có thể đổi sau.
- [ ] Chốt tên game chính thức (PRD §9.1) — *tạm: Crimson Veil*
- [x] Tài nguyên-khi-chết: **Phương án A** (giữ Ichor) (PRD §9.2 / FR-4.3)
- [x] Phong cách art: **pixel HD** (đang dùng placeholder hình khối) (PRD §9.3)
- [x] Ngôn ngữ code: **GDScript** (PRD §9.4)
- [x] Độ phân giải nội bộ: **640×360** (PRD §9.6)

### 0.2. Dựng repo & môi trường ⛔
- [ ] Cài Godot 4.x + VS Code + extension godot-tools + Git + Git LFS *(thủ công — chưa cài trên máy)*
- [x] Tạo cấu trúc thư mục theo GDD §12.3
- [ ] `git init` *(repo chưa khởi tạo)*
- [x] Tạo `project.godot`, `.gitignore` (GDD §12.4), `.gitattributes` cho LFS (GDD §12.5)
- [x] Di chuyển GDD vào `docs/GDD.md`
- [ ] Trỏ Godot External Editor → VS Code *(làm trong Godot khi đã cài)*
- [x] Tạo `README.md`

### 0.3. Khung kiến trúc lõi ⛔ (NFR-3)
- [x] Autoload `GameManager` (trạng thái game + vòng chết/hồi sinh)
- [x] Autoload `SaveManager` (đọc/ghi file lưu JSON, 3 slot + autosave)
- [x] Autoload `AudioManager`
- [x] Autoload `CorruptionManager` (chỉ số Huyết Nhiễm + ngưỡng tier)
- [x] Định nghĩa custom Resource `WeaponData` (`.tres`) + file mẫu
- [x] Định nghĩa custom Resource `EnemyData` (`.tres`) + file mẫu
- [x] Thiết lập khung localization CSV (EN + VI) — *không hard-code text* (FR-7.4)

---

## GĐ 1 — Prototype combat (mục tiêu: "combat có sướng không")

### 1.1. Player cơ bản ⛔
- [x] Scene Player + state machine: Idle/Run/Jump/Fall/WallSlide/Attack/Dash/Roll/Hurt/Dead (NFR-3)
- [x] Di chuyển + nhảy 2 tầng (coyote time + jump buffer) (FR-2.1)
- [x] Bám tường (wall slide + wall jump) (FR-2.1)
- [x] Lăn né có i-frame (FR-1.4) + parry/đỡ đòn ✓ — parry hoàn hảo chặn sạch + choáng địch (phá cả siêu giáp boss) + đòn phản công x2 + giảm Huyết Nhiễm; đỡ trễ giảm còn 30% sát thương

### 1.2. Vũ khí & combat (FR-1)
- [x] 1 vũ khí cận chiến (kiếm/dao) + combo cơ bản (data-driven `.tres`)
- [ ] Hitstop + feedback hình/âm cho đòn trúng — *mới có flash + số sát thương, chưa có hitstop/SFX*
- [x] Đòn kết liễu khi quái HP thấp (FR-1.5)
- [x] Sân tập (test arena) + 1 quái dummy
- [ ] Mở rộng: nhóm roi + nhóm vũ khí nặng (FR-1.1)
- [~] Vũ khí tầm xa (FR-1.2): **dao ném** ✓ (hệ đạn bay tái dùng được — phím Q, hồi 0.4s, giảm Huyết Nhiễm); nỏ & chai nước thánh: chưa
- [~] Năng lực ma cà rồng: lướt máu ✓, hút sinh lực ✓, hóa dơi ✗ (FR-1.3)

> ✅ **Cổng go/no-go:** combat 60 FPS, thấy sướng khi đánh dummy. Nếu chưa, lặp lại trước khi đi tiếp.

---

## GĐ 2 — Hệ lưu / hồi sinh (tính năng đặc trưng — làm đúng sớm)

### 2.1. Sanctuary & respawn (FR-4)
- [~] Scene Sanctuary đầy đủ (FR-4.1): menu tạm dừng — Nghỉ (hồi máu + lưu + hồi sinh quái thường), Thanh tẩy (tốn Ichor giảm Huyết Nhiễm), Nâng cấp Sinh Lực (tốn Ichor +máu tối đa, lưu save). *Còn: trò chuyện NPC, đổi trang bị*
- [x] Chết → respawn tại checkpoint/Sanctuary gần nhất (FR-4.2)
- [x] Quái thường hồi lại ✓; boss-không-hồi ✓ (cờ `boss_first_tainted_defeated`); đường-tắt mở vĩnh viễn sau boss ✓ (FR-4.2)
- [x] Tài nguyên khi chết theo Phương án A — giữ Ichor (FR-4.3)

### 2.2. File lưu (FR-4.4–4.6)
- [x] `SaveManager` ghi/đọc JSON: vị trí, máu/tài nguyên, Huyết Nhiễm, cờ cốt truyện, nhật ký, đường tắt/Sanctuary, cây kỹ năng (lược đồ đã có)
- [x] Auto-save (gọi tại checkpoint) — *checkpoint-trước-boss: khi có boss*
- [x] 3 slot lưu thủ công (API `save_game`/`load_game`)
- [ ] Tích hợp Steam Cloud (GodotSteam) (FR-4.5)

---

## GĐ 3 — Hệ Huyết Nhiễm (FR-3)

- [x] Thanh đo 0–100 trên HUD (FR-3.1)
- [x] Nguồn tăng/giảm: dash & hút sinh lực tăng; `corruption_per_hit` của vũ khí; giết NPC (FR-3.2)
- [ ] Tác động kép: buff năng lực hắc ám ↔ NPC sợ/từ chối, kẻ thù phản ứng khác (FR-3.3) — *chưa*
- [x] Tint theo mức: HUD đổi màu thanh ✓ + màn đỏ toàn màn hình bằng shader (vignette + mạch đập + gân máu), mượt theo Huyết Nhiễm (NFR-5 / FR-3.3)
- [x] Nghi thức thanh tẩy tại Sanctuary — tốn Ichor giảm Huyết Nhiễm, màn đỏ lùi ngay
- [x] `CorruptionManager.get_ending_tier()` — đầu vào chọn ending (FR-3.4)

---

## GĐ 4 — Vertical Slice: Ải 1 "Làng Biên Ải" (cột mốc go/no-go)

- [ ] Thiết kế & dựng màn Ải 1 (cố định, thiết kế tay)
- [x] Môi trường Gothic (NFR-5): **3 lớp parallax HD** (trăng đỏ/núi/rừng/làng) + **Sanctuary** + **6 prop** + **tileset đất/bệ** (đất cỏ-đá + bệ đá) art Gemini ✓; CanvasModulate làm sáng lớp gameplay
- [x] Quái Ải 1: dân làng nhiễm độc ✓ + dơi bay ✓ — **art sprite riêng (Gemini)**, cắt frame + poses.json, hướng/kích thước chuẩn hoá
- [x] Boss Ải 1: **Kẻ Nhiễm Đầu Tiên** (boss dạy chơi) — 2 pha, siêu giáp, telegraph rõ; thanh máu boss; cổng sương đỏ; hạ rồi không hồi (cờ cốt truyện); mở đường tắt
- [~] Đường tắt sau boss ✓; ít nhất 1 nhánh phụ: chưa (nhật ký #2 đặt trên bệ cao thưởng khám phá)
- [x] Nhật ký thu thập trong Ải 1 (FR-6.2) — 3 trang, nhặt → lưu save + toast hiện tiêu đề/trích đoạn (EN+VI), đầu vào ending bí mật
- [ ] HUD đầy đủ: máu, tài nguyên, Huyết Nhiễm, vũ khí (FR-7.1)
- [x] Cắt cảnh ngắn đầu/cuối ải (FR-6.1) — intro lúc vào màn + outro sau boss (chữ mờ vào/ra, song ngữ, bỏ qua được, chạy 1 lần qua cờ cốt truyện)
- [ ] Nhạc nền + SFX Ải 1

> ✅ **Cột mốc go/no-go chính:** Ải 1 đạt chất lượng "phát hành". Nếu vui → tiếp tục sản xuất.

---

## GĐ 5 — Demo công khai (Steam Next Fest)

- [ ] Đánh bóng Ải 1 thành demo
- [ ] Dựng trang Steam: capsule art, ảnh, trailer, GIF, mô tả, tag
- [ ] Build + test trên Steam Deck
- [ ] Đăng ký Steam Direct (~100 USD — kiểm tra lại con số)
- [ ] Đăng ký Steam Next Fest

---

## GĐ 6 — Sản xuất chính

### 6.1. Màn chơi & boss (FR-6, §6 PRD)
- [~] Ải 2 — "Đèo Huyết Tuyết" (Đèo Borgo & Rừng Carpathian) + boss Sói Trắng Khổng Lồ — **thiết kế chốt** (STORY.md §5) + **PROTOTYPE dựng** (`scenes/levels/deo_huyet_tuyet.tscn`): 4 cảnh (zone), 2 gate di chuyển, Sanctuary, NPC sống sót, cổng boss + cinematic, cutscene/nhật ký song ngữ. *Art + sprite sói/boss riêng + shader bão tuyết + pack AI: chưa (đang placeholder villager/bat/first_tainted).*
- [ ] Ải 3 — Tường Thành Lâu Đài + boss Renfield
- [ ] Ải 4 — Hầm Mộ & Nội Điện + boss Cô Dâu Thứ Nhất
- [ ] Ải 5 — Thánh Đường Ba Cô Dâu + song đấu Hai Cô Dâu
- [ ] Ải 6 — Vực Huyết / Ngai Phòng + Dracula (nhiều giai đoạn)
- [ ] 2–3 khu phụ tùy chọn (vd Carfax): nhật ký hiếm, vũ khí ẩn, đầu mối ending bí mật

### 6.2. Tiến triển (FR-5)
- [ ] Tiền tệ Ichor + nâng cấp tại Sanctuary
- [ ] Cây kỹ năng 3 nhánh: Thợ Săn / Huyết Tộc / Sinh Tồn
- [ ] Nâng cấp vũ khí từng cấp + hệ rune
- [~] Mở khóa di chuyển: lướt-xuyên, móc đu (FR-2.2 — gating Metroidvania) — **Ải 2 gate cả Hóa Dơi (khe ngang) + Móc Đu (alcove cao)**; prototype gate qua relic+cờ `ability_bat_form`/`ability_grapple` (player đã có sẵn skill V/G)

### 6.3. Cốt truyện & 3 ending (FR-6)
- [ ] Toàn bộ nhật ký thu thập + bộ sưu tập trong menu
- [ ] Phân nhánh chương cuối (khóa nhánh ở đây)
- [ ] Ending Bình Minh (Dawn)
- [ ] Ending Ngai Huyết (Crimson Throne)
- [ ] Ending Huyết Mạch Đứt Đoạn (bí mật: 100% nhật ký + tha NPC + Huyết Nhiễm cân bằng)

### 6.4. Menu & hệ thống (FR-7)
- [~] Màn hình tựa game + chọn slot ✓ (New/Continue/Load 3 slot/Quit), menu tạm dừng (Esc), khôi phục vị trí khi Continue, **Cài đặt (âm lượng tổng + đổi ngôn ngữ EN/VI, lưu user://settings.cfg)** ✓. *Còn: bản đồ, kho đồ, đổi phím*

---

## GĐ 7 — Đánh bóng & QA

- [ ] Trợ năng: độ khó hỗ trợ, đổi phím tùy ý, cỡ chữ, giảm nhấp nháy, hỗ trợ tay cầm đầy đủ (FR-7.3)
- [~] Bản địa hóa EN + VI (FR-7.4) — khung CSV + đổi ngôn ngữ trong Cài đặt ✓; *hoàn thiện toàn bộ chuỗi: dần*
- [ ] Cân bằng combat, độ khó, kinh tế Ichor
- [ ] Tối ưu hiệu năng 60 FPS PC tầm trung + Steam Deck (NFR-1)
- [ ] Playtest + sửa lỗi
- [ ] Kiểm tra bản quyền: mọi asset gốc, không IP hiện đại (NFR-6)

---

## GĐ 8 — Ra mắt

- [ ] Chốt mô hình: Early Access hay 1.0 (PRD §9.5)
- [ ] Chốt giá (tham khảo 15–25 USD)
- [ ] Devlog đều đặn (YouTube/TikTok/X), gửi key streamer/báo, Discord cộng đồng
- [ ] Bật Steam Cloud production
- [ ] Ra mắt
