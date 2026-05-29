# PRD — CRIMSON VEIL (*Màn Huyết*)
### Product Requirements Document v1.0

> Tài liệu yêu cầu sản phẩm, rút ra từ [GDD](CRIMSON_VEIL_Game_Design_Document.md). PRD tập trung vào **cái gì phải làm và tiêu chí nghiệm thu**, không lặp lại phần lý do/bối cảnh đã có trong GDD. Khi GDD và PRD mâu thuẫn, cập nhật cả hai.

---

## 1. Tầm nhìn sản phẩm

Game hành động chặt chém 2D kinh dị Gothic, combat mượt kiểu **Dead Cells** nhưng **giữ tiến trình khi chết** (cấu trúc checkpoint kiểu Blasphemous). Người chơi vào vai Wren Harker, vượt 6 ải để vào lâu đài Dracula, mở 1 trong **3 kết thúc** tùy chỉ số Huyết Nhiễm.

**Tuyên bố thành công của bản đầu tiên:** một Vertical Slice (Ải 1 + 1 boss + đầy đủ combat & save) đạt chất lượng "phát hành" và *chơi thấy sướng* — đây là cột mốc go/no-go.

---

## 2. Người dùng mục tiêu & nền tảng

- **Đối tượng:** người chơi 18+ thích indie hành động khó vừa, kinh dị không khí (fan Dead Cells / Blasphemous / Hollow Knight / Castlevania).
- **Nền tảng ra mắt:** PC (Steam), ưu tiên hỗ trợ Steam Deck đầy đủ. Console cân nhắc sau 1.0.
- **Chế độ:** chơi đơn, một mạch cốt truyện.
- **Thời lượng:** 8–14 giờ/lần chơi; ~25–30 giờ để mở cả 3 ending.

---

## 3. Phạm vi (Scope)

### 3.1. Trong phạm vi v1.0
- 6 ải tuyến chính + 2–3 khu phụ tùy chọn (xem §6).
- 6 boss canh cửa + trận cuối Dracula nhiều giai đoạn phân nhánh ending.
- 3 nhóm vũ khí cận chiến, vũ khí tầm xa, 3 năng lực ma cà rồng.
- Hệ Huyết Nhiễm đầy đủ (gameplay + môi trường + phân nhánh ending).
- Hệ save/respawn tại Sanctuary, Steam Cloud, 3 slot lưu thủ công.
- Cây kỹ năng 3 nhánh, nâng cấp vũ khí + rune.
- 3 kết thúc.
- Bản địa hóa EN + VI.
- Trợ năng (độ khó hỗ trợ, đổi phím, cỡ chữ, giảm nhấp nháy, hỗ trợ tay cầm đầy đủ).

### 3.2. Ngoài phạm vi (v1.0)
- Multiplayer / co-op.
- Map random / roguelite.
- Lồng tiếng đầy đủ (chỉ vài câu lẩm bẩm).
- Port console (sau 1.0).
- Ngôn ngữ thứ 3 trở lên.

---

## 4. Yêu cầu chức năng (Functional Requirements)

### FR-1 — Combat
- **FR-1.1** Cận chiến 3 nhóm vũ khí: kiếm/dao (nhanh, cân bằng), roi (tầm xa), vũ khí nặng (búa/rìu — chậm, sát thương cao). Mỗi vũ khí có combo riêng.
- **FR-1.2** Tầm xa: nỏ, dao ném, chai nước thánh (sát thương vùng + **giảm Huyết Nhiễm**).
- **FR-1.3** Năng lực ma cà rồng: lướt máu (dash xuyên đòn), hút sinh lực (đổi sát thương lấy hồi máu), hóa dơi ngắn. Mỗi lần dùng → **tăng Huyết Nhiễm**.
- **FR-1.4** Phòng thủ: lăn né có i-frame + parry/đỡ đòn. **Không có thanh thể lực.**
- **FR-1.5** Đòn kết liễu khi quái HP thấp → hồi một phần tài nguyên.
- *Tiêu chí nghiệm thu:* combat 60 FPS ổn định, input lag tối thiểu, có hitstop/feedback hình + âm cho mỗi đòn trúng.

### FR-2 — Platforming
- **FR-2.1** Nhảy 2 tầng, bám tường, lao xuống.
- **FR-2.2** Mở khóa dần: lướt-xuyên, móc đu (gating kiểu Metroidvania để vòng lại khu cũ).

### FR-3 — Hệ Huyết Nhiễm (Tainted Blood)
- **FR-3.1** Thanh đo 0–100 hiển thị trên HUD.
- **FR-3.2** Tăng: dùng năng lực ma cà rồng, giết NPC, chọn lựa "tối". Giảm: vũ khí/đạo cụ con người, nghi thức thanh tẩy tại Sanctuary.
- **FR-3.3** Tác động kép: cao → năng lực hắc ám mạnh hơn NHƯNG NPC sợ/từ chối giao dịch, môi trường ngả đỏ, một số kẻ thù phản ứng khác.
- **FR-3.4** Mức Huyết Nhiễm cuối game là đầu vào chính chọn ending.
- *Tiêu chí nghiệm thu:* mỗi nguồn tăng/giảm có giá trị cấu hình trong resource; tint màn hình thay đổi mượt theo mức.

### FR-4 — Save / Respawn
- **FR-4.1** Sanctuary: lưu game, hồi đầy máu, nâng cấp, thanh tẩy, trò chuyện NPC, đổi trang bị.
- **FR-4.2** Chết → hồi sinh tại Sanctuary kích hoạt gần nhất. Quái thường hồi lại; **boss đã hạ không hồi**; đường tắt đã mở vẫn mở.
- **FR-4.3** Tài nguyên khi chết: **Phương án A (khuyến nghị)** — giữ nguyên tiền tệ Ichor, chết chỉ tốn thời gian đi lại. (Phương án B kiểu Souls để ngỏ — *cần chốt, xem §9 Open Questions*.)
- **FR-4.4** Auto-save tại mỗi Sanctuary + checkpoint trước boss; **3 slot lưu thủ công**.
- **FR-4.5** Steam Cloud bật từ đầu (đồng bộ PC ↔ Steam Deck).
- **FR-4.6** Một save ghi: vị trí, máu/tài nguyên, Huyết Nhiễm, cờ cốt truyện, nhật ký đã nhặt, đường tắt/Sanctuary đã mở, cây kỹ năng.

### FR-5 — Tiến triển
- **FR-5.1** Tiền tệ Ichor rơi từ quái, dùng nâng cấp tại Sanctuary.
- **FR-5.2** Cây kỹ năng 3 nhánh: Thợ Săn / Huyết Tộc / Sinh Tồn (nhánh chọn nghiêng nhẹ hướng ending).
- **FR-5.3** Nâng cấp vũ khí từng cấp + gắn rune (dấu khắc) thêm hiệu ứng.
- **FR-5.4** **Mọi tiến trình bền vững** — không reset khi chết.

### FR-6 — Cốt truyện & ending
- **FR-6.1** Cắt cảnh ngắn đầu/cuối mỗi ải + đối thoại NPC tại Sanctuary.
- **FR-6.2** Nhật ký thu thập (văn phong epistolary); thu đủ 100% là điều kiện ending bí mật.
- **FR-6.3** 3 ending — *Bình Minh* (Huyết Nhiễm thấp), *Ngai Huyết* (cao), *Huyết Mạch Đứt Đoạn* (100% nhật ký + tha 1 NPC then chốt + Huyết Nhiễm cân bằng).
- **FR-6.4** Phân nhánh chỉ khóa thật ở chương cuối; nhánh sớm chỉ đổi chi tiết nhỏ.

### FR-7 — UI/UX
- **FR-7.1** HUD: máu, tài nguyên kỹ năng, thanh Huyết Nhiễm, vũ khí hiện tại — tối giản.
- **FR-7.2** Menu: tựa game, chọn slot, cài đặt, bản đồ, kho đồ, cây kỹ năng, bộ sưu tập nhật ký.
- **FR-7.3** Trợ năng (xem §3.1) — làm từ đầu.
- **FR-7.4** **Không hard-code chuỗi text** — toàn bộ qua localization CSV (EN + VI).

---

## 5. Yêu cầu phi chức năng (Non-Functional)

- **NFR-1 Hiệu năng:** 60 FPS trên PC tầm trung và Steam Deck; thời gian load màn ngắn.
- **NFR-2 Engine/ngôn ngữ:** Godot 4.x, GDScript (C# chỉ khi chốt rõ).
- **NFR-3 Kiến trúc:** autoload singletons (`GameManager`, `SaveManager`, `AudioManager`, `CorruptionManager`); player state machine; dữ liệu hướng resource (`.tres`); scene-per-entity. (Chi tiết: [CLAUDE.md](CLAUDE.md) và GDD §12.6.)
- **NFR-4 Mã nguồn:** Git + Git LFS cho asset nhị phân; cấu trúc thư mục theo GDD §12.3.
- **NFR-5 Nghệ thuật:** pixel art độ phân giải cao (khuyến nghị); độ phân giải nội bộ chốt sớm (vd 480p scale up); bảng màu tối + đỏ huyết làm nhấn.
- **NFR-6 Bản quyền:** chỉ dùng *Dracula* 1897 (public domain); **mọi asset đồ họa/âm thanh phải gốc**; không đụng IP hiện đại (phim, Castlevania/Konami).

---

## 6. Nội dung màn chơi

| # | Ải | Boss |
|---|---|---|
| 1 | Làng Biên Ải | Kẻ Nhiễm Đầu Tiên (boss dạy chơi) |
| 2 | Đèo Borgo & Rừng Carpathian | Sói Trắng Khổng Lồ |
| 3 | Tường Thành Lâu Đài | Renfield — Kẻ Tiên Tri Điên |
| 4 | Hầm Mộ & Nội Điện | Cô Dâu Thứ Nhất |
| 5 | Thánh Đường Ba Cô Dâu | Hai Cô Dâu còn lại (song đấu) |
| 6 | Vực Huyết — Ngai Phòng | Dracula (nhiều giai đoạn, phân nhánh ending) |

+ 2–3 khu phụ tùy chọn (vd tu viện Carfax): nhật ký hiếm, vũ khí ẩn, đầu mối ending bí mật.

---

## 7. Mốc phát hành (Release Milestones)

| GĐ | Mục tiêu | Ước tính (đội nhỏ) |
|---|---|---|
| 0 Tiền sản xuất | Chốt GDD, prototype combat, chốt art style | 1–2 tháng |
| 1 Vertical Slice | Ải 1 + 1 boss + combat/save chất lượng phát hành | 3–5 tháng |
| 2 Demo | Đánh bóng Ải 1 cho Steam Next Fest | +2 tháng |
| 3 Sản xuất chính | Ải 2–6, toàn bộ boss, tiến triển, 3 ending | 8–16 tháng |
| 4 Đánh bóng & QA | Test, cân bằng, lỗi, trợ năng, bản địa hóa | 3–5 tháng |
| 5 Ra mắt | Early Access hoặc 1.0 | — |

Thứ tự kỹ thuật ưu tiên: combat cơ bản → save/respawn → 1 quái + 1 boss → Huyết Nhiễm → 1 ải khép kín.

---

## 8. Chỉ số thành công (KPIs)

- **Tiền ra mắt:** vài nghìn wishlist trên Steam trước khi launch; tham gia Steam Next Fest với demo.
- **Vertical Slice:** người chơi thử thấy combat "sướng" (đánh giá định tính + playtest).
- **Sau ra mắt:** tỷ lệ review tích cực trên Steam; số người mở được >1 ending (đo qua achievement).

---

## 9. Câu hỏi mở (Open Questions — cần chốt)

1. **Tên game chính thức** (hiện tạm *Crimson Veil*; phương án: SANGUINE, THE SEVERED LINE, CARFAX, VEINS OF NIGHT).
2. **Tài nguyên khi chết:** Phương án A (nhẹ) hay B (kiểu Souls)? — PRD đang khuyến nghị A.
3. **Phong cách art cuối cùng:** pixel art HD vs 3D-to-2D vs vẽ tay.
4. **Ngôn ngữ code:** GDScript (mặc định) hay C#.
5. **Mô hình ra mắt:** Early Access (sau ~3 ải) hay thẳng 1.0.
6. **Độ phân giải nội bộ** chốt cụ thể (ảnh hưởng mọi asset).
