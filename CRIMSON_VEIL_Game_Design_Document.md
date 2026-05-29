# CRIMSON VEIL — *Màn Huyết*
### Game Design Document (GDD) v1.0 — Tài liệu chuẩn bị tiền sản xuất

> Tài liệu này dùng để đọc, chốt phạm vi, rồi đưa vào repo (`docs/GDD.md`) trước khi mở VS Code.
> Tên *Crimson Veil* là tên tạm. Phương án thay thế: **SANGUINE**, **THE SEVERED LINE**, **CARFAX**, **VEINS OF NIGHT**.

---

## 0. Tóm tắt nhanh & các quyết định then chốt

**Elevator pitch:** *Crimson Veil* là game hành động chặt chém phiêu lưu 2D kinh dị, lấy cảm giác combat mượt và đa dạng vũ khí của **Dead Cells**, nhưng đặt trong cấu trúc cốt truyện cố định kiểu **Blasphemous / Hollow Knight**: bạn không reset về đầu khi chết mà hồi sinh tại điểm lưu gần nhất. Người chơi đóng vai hậu duệ dòng họ Harker, vượt 6 ải để vào lâu đài Dracula, và mở ra **3 kết thúc khác nhau** tùy theo mức độ "Huyết Nhiễm" tích lũy trong quá trình chơi.

**4 quyết định nền tảng đã chốt trong tài liệu này (bạn có thể đổi):**

| Quyết định | Lựa chọn | Lý do |
|---|---|---|
| Tiểu thuyết nền | **Dracula** (Bram Stoker, 1897) | Thuộc **phạm vi công cộng (public domain)** — an toàn 100% về bản quyền để làm game thương mại trên Steam. Thế giới Gothic giàu quái vật, địa danh, hợp cấu trúc "vượt ải". |
| Mô hình tham chiếu | Combat = **Dead Cells**; cấu trúc/lưu game = **Blasphemous** | Bạn yêu cầu "không reset về đầu" — đó chính là thể loại *2D Soulslike-Metroidvania*, không phải roguelite. |
| Cơ chế ra 3 ending | Chỉ số **Huyết Nhiễm (Tainted Blood)** + lựa chọn cốt truyện | Một hệ thống vừa là gameplay vừa là công cụ phân nhánh kết thúc. |
| Engine | **Godot 4.x** (GDScript) | Miễn phí, mã nguồn mở, mạnh nhất cho game 2D, tích hợp VS Code tốt. |

> ⚠️ **Cảnh báo bản quyền quan trọng:** Chỉ **bản tiểu thuyết gốc 1897** của Bram Stoker là public domain. Bạn được tự do dùng cốt truyện, nhân vật (Dracula, Van Helsing, Mina/Jonathan Harker, Renfield, ba Cô Dâu...). **KHÔNG** được sao chép thiết kế nhân vật/hình ảnh từ các phiên bản hiện đại có bản quyền: phim điện ảnh, series Castlevania (IP của Konami), tranh bìa hiện đại, v.v. Cảm hứng thể loại thì lấy thoải mái; tài sản đồ họa cụ thể thì phải tự thiết kế gốc.

---

## 1. Tổng quan dự án

- **Tên tạm:** Crimson Veil (*Màn Huyết*)
- **Thể loại:** Hành động chặt chém phiêu lưu 2D (Action-Platformer) · Soulslike-Metroidvania · Kinh dị Gothic
- **Nền tảng:** PC (Steam) trước, ưu tiên hỗ trợ Steam Deck. Console (Switch/PS/Xbox) cân nhắc sau bản 1.0.
- **Chế độ:** Chơi đơn, một mạch cốt truyện.
- **Đối tượng:** Người chơi 18+ thích game indie hành động khó vừa, kinh dị không khí, thích Dead Cells / Blasphemous / Hollow Knight / Castlevania.
- **Thời lượng chơi:** 8–14 giờ cho một lần chơi; ~25–30 giờ nếu mở cả 3 ending.
- **Điểm bán hàng độc nhất (USP):**
  1. Combat nhanh, mượt, đa vũ khí kiểu Dead Cells nhưng **giữ tiến trình khi chết**.
  2. Chỉ số Huyết Nhiễm vừa thay đổi sức mạnh, vừa thay đổi môi trường, vừa quyết định kết thúc.
  3. Cốt truyện kinh dị Gothic chỉn chu với 3 kết thúc thật sự khác biệt, khuyến khích chơi lại.

**Định vị so với thị trường:**

| Game | Lấy gì làm tham chiếu | Khác gì với *Crimson Veil* |
|---|---|---|
| Dead Cells | Cảm giác combat, đa dạng vũ khí, hoạt họa mượt | Dead Cells là roguelite, chết là reset. Ta giữ tiến trình. |
| Blasphemous 1 & 2 | Cấu trúc checkpoint, kinh dị, nhiều ending | Đây là khuôn mẫu cấu trúc gần nhất với yêu cầu của bạn. |
| Hollow Knight | Bản đồ liên thông, không khí, độ chỉn chu | Ta tuyến tính hơn theo "ải", ít khám phá rối hơn. |
| Castlevania: SOTN | Tông Gothic ma cà rồng | Chỉ lấy cảm hứng *thể loại* — không đụng IP Konami. |

---

## 2. Nền tảng cốt truyện & vấn đề bản quyền

**Vì sao chọn *Dracula*:**
- Public domain → không tốn phí license, không rủi ro pháp lý khi bán trên Steam.
- Thế giới sẵn có hệ quái vật phong phú (ma cà rồng, sói, kẻ điên Renfield, ba Cô Dâu) — lý tưởng cho game hành động nhiều kẻ thù.
- Tiểu thuyết viết theo dạng nhật ký/thư từ → cực hợp để cài "tài liệu thu thập" (collectibles) làm công cụ kể chuyện và mở khoá ending.
- Thương hiệu "Dracula" nhận diện toàn cầu ngay lập tức → lợi thế marketing trên Steam.

**Phương án tiểu thuyết thay thế (đều public domain — xem Phụ lục để biết chi tiết):**
- *The King in Yellow* (Robert W. Chambers) — kinh dị siêu thực, điên loạn, hợp ending nhiều nhánh.
- *Frankenstein* (Mary Shelley) — bi kịch, sinh vật bị ruồng bỏ.
- *Carmilla* (Sheridan Le Fanu) — ma cà rồng Gothic gọn nhẹ.
- Tác phẩm của H.P. Lovecraft — kinh dị vũ trụ (phần lớn đã public domain).

---

## 3. Cốt truyện & thế giới

**Bối cảnh:** Khoảng 30 năm sau sự kiện trong tiểu thuyết gốc. Nhóm Van Helsing đã hạ Bá tước, nhưng cái chết của hắn không phải kết thúc — nó giải phóng một lời nguyền: **Màn Huyết** (Crimson Veil), một làn sương đỏ lan rộng, biến người sống thành kẻ bị nhiễm. Lâu đài Dracula trỗi dậy lần nữa giữa dãy Carpathian, hút về phía nó tất cả những ai mang dòng máu nhiễm độc.

**Nhân vật chính — Wren Harker** (người chơi có thể tự đặt tên):
- Cháu của Mina và Jonathan Harker. Vết cắn năm xưa Dracula để lại trên Mina không biến mất — nó ngủ yên trong huyết thống và thức dậy ở thế hệ này.
- Wren là một **"Kẻ Ngưỡng"** — bị nhiễm nhưng chưa hoá hẳn: nửa người, nửa ma cà rồng, đang chống lại quá trình biến đổi.
- Lâu đài đang gọi Wren về, vì máu Harker chính là chiếc chìa khoá để Dracula hồi sinh trọn vẹn.

**Phản diện:**
- *Bá tước Dracula* — đang hồi sinh, chưa đủ sức, cần máu Harker.
- *Tiết lộ giữa game:* một trong ba Cô Dâu (hoặc một hậu duệ của Renfield) đang giật dây để được Bá tước ban "ân huệ" — tạo một lớp phản diện trung gian trước trận cuối.

**Tông & không khí:** Gothic u tối, kinh dị không khí hơn là hù doạ giật mình. Nhật ký rách nát, ánh nến, sương đỏ, tiếng tụng kinh. Bạo lực có nhưng phục vụ tâm trạng, không phô trương gore.

**Cấu trúc kể chuyện:** Cốt truyện chính qua các đoạn cắt cảnh ngắn ở đầu/cuối mỗi ải + đối thoại với NPC tại Sanctuary. Cốt truyện phụ qua **trang nhật ký thu thập** (gợi nhớ đúng văn phong epistolary của tiểu thuyết gốc) — và việc thu thập đủ nhật ký là điều kiện mở ending bí mật.

---

## 4. Ba kết thúc & hệ thống phân nhánh

### 4.1. Cơ chế lõi — chỉ số Huyết Nhiễm (Tainted Blood)

Một thanh đo từ 0–100 hiển thị trên HUD:
- **Tăng** khi dùng năng lực ma cà rồng (lướt máu, hút sinh lực, hoá dơi), khi giết NPC, khi chọn lựa "tối".
- **Giảm** khi dùng vũ khí/đạo cụ "con người" (nỏ, nước thánh, kiếm ban phước) và khi thực hiện nghi thức thanh tẩy tại Sanctuary.
- **Tác động kép:** Huyết Nhiễm cao → năng lực hắc ám mạnh hơn, nhưng NPC sợ hãi/từ chối giao dịch, môi trường ngả đỏ, một số kẻ thù phản ứng khác. Đây là đánh đổi *sức mạnh tức thời ↔ hướng kết thúc*.

### 4.2. Ba kết thúc

| Kết thúc | Điều kiện | Nội dung | Sắc thái |
|---|---|---|---|
| **Bình Minh** (Dawn) | Huyết Nhiễm thấp khi đánh trận cuối; phá huỷ "chìa khoá huyết thống" | Wren giữ được nhân tính, Màn Huyết tan. Wren sống sót nhưng cô độc. | Kết thúc "tốt", hơi buồn |
| **Ngai Huyết** (The Crimson Throne) | Huyết Nhiễm cao; rút cạn Bá tước thay vì tiêu diệt | Wren trở thành chủ nhân ma cà rồng mới, Màn Huyết lan rộng. | Kết thúc "tối" |
| **Huyết Mạch Đứt Đoạn** (The Severed Line) | Thu thập đủ 100% trang nhật ký + tha một NPC then chốt + giữ Huyết Nhiễm cân bằng (vùng giữa) | Wren phá vỡ lời nguyền, đổi bằng chính sự tồn tại của mình — chấm dứt dòng họ Harker và lời nguyền vĩnh viễn. | Kết thúc thật / bí mật |

### 4.3. Triết lý thiết kế phân nhánh
- Hai ending chính (Bình Minh / Ngai Huyết) đạt được tự nhiên qua phong cách chơi — không cần hướng dẫn.
- Ending bí mật đòi hỏi chơi kỹ + khám phá → tạo lý do chơi lại và là "phần thưởng cộng đồng" (rất tốt cho thảo luận trên Steam, YouTube).
- Phân nhánh chỉ thật sự khoá lại ở **chương cuối**, để một lần chơi vẫn liền mạch; nhánh sớm chỉ thay đổi chi tiết nhỏ (lời thoại NPC, vài phòng phụ).

---

## 5. Lối chơi cốt lõi

### 5.1. Vòng lặp gameplay
Khám phá ải → đánh quái, nhặt tài nguyên & nhật ký → tìm Sanctuary (lưu/nâng cấp) → mở đường tắt → đánh boss cuối ải → mở ải kế tiếp.

### 5.2. Combat (DNA Dead Cells)
- **Cận chiến:** 3 nhóm vũ khí — *kiếm/dao* (nhanh, cân bằng), *roi* (tầm xa, gợi nhớ thợ săn ma cà rồng), *vũ khí nặng* (búa/rìu — chậm, sát thương cao). Mỗi vũ khí có combo riêng.
- **Tầm xa:** nỏ, dao ném, chai nước thánh (gây sát thương vùng + giảm Huyết Nhiễm).
- **Năng lực ma cà rồng:** lướt máu (dash xuyên đòn), hút sinh lực (đổi sát thương lấy hồi máu), hoá dơi ngắn (né + di chuyển). Mỗi lần dùng → **tăng Huyết Nhiễm**.
- **Phòng thủ:** lăn né (i-frame) + đỡ đòn/parry. Không có thanh thể lực để giữ nhịp nhanh kiểu Dead Cells; sức nặng đến từ cơ chế checkpoint, không phải từ stamina.
- Hệ thống "đòn kết liễu" khi quái thủ HP thấp → hồi một phần tài nguyên, tạo nhịp combat thưởng.

### 5.3. Platforming
Nhảy 2 tầng, bám tường, lao xuống, về sau mở khoá lướt-xuyên và móc đu. Độ nền vừa phải — đây là game combat, không phải game đố nhảy thuần.

### 5.4. ★ Điểm khác Dead Cells (yêu cầu cốt lõi của bạn)
- **Dead Cells:** chết = mất hết, chơi lại từ đầu, màn random.
- **Crimson Veil:** chết = hồi sinh tại **Sanctuary gần nhất**. Bản đồ **cố định, thiết kế tay** (không random). Giữ toàn bộ: nâng cấp đã mua, vũ khí, tiến trình cốt truyện, đường tắt đã mở. → Áp lực đến từ "đi lại đoạn đường", không từ "mất tất cả".

---

## 6. Hệ thống lưu game & hồi sinh *(tính năng đặc trưng — thiết kế kỹ)*

- **Sanctuary (Hồ Cầu Nguyện):** điểm lưu rải khắp các ải. Tại đây: lưu game, hồi đầy máu, nâng cấp, thanh tẩy Huyết Nhiễm, trò chuyện NPC, đổi trang bị.
- **Khi chết:** hồi sinh tại Sanctuary đã kích hoạt gần nhất. Quái thường hồi lại (kiểu Souls), nhưng **boss đã hạ thì không hồi**, đường tắt đã mở vẫn mở.
- **Tài nguyên khi chết — chọn 1 trong 2 (khuyến nghị A vì bạn muốn ít trừng phạt hơn Dead Cells):**
  - **A — Nhẹ nhàng:** giữ nguyên tiền tệ "Ichor". Chết chỉ tốn thời gian đi lại. Thân thiện, hợp game thiên cốt truyện.
  - **B — Kiểu Souls:** rơi Ichor tại chỗ chết, quay lại nhặt; chết lần nữa thì mất. Căng hơn.
- **Auto-save** tại mỗi Sanctuary + checkpoint trước boss. Thêm **3 slot lưu thủ công**.
- **Steam Cloud** bật ngay từ đầu để đồng bộ giữa PC và Steam Deck.
- Một file lưu nên ghi: vị trí, máu/tài nguyên, mức Huyết Nhiễm, cờ cốt truyện, danh sách nhật ký đã nhặt, đường tắt/Sanctuary đã mở, cây kỹ năng.

---

## 7. Cấu trúc màn chơi — "Vượt ải"

Bản đồ liên thông kiểu Metroidvania-nhẹ: tuyến tính theo cốt truyện nhưng có nhánh phụ và đường tắt vòng lại. Mỗi ải có một boss canh cửa sang ải sau.

| # | Ải | Cảm hứng từ tiểu thuyết | Kẻ thù tiêu biểu | Boss |
|---|---|---|---|---|
| 1 | Làng Biên Ải | Bistritz / làng mở đầu | dân làng nhiễm độc, dơi | Kẻ Nhiễm Đầu Tiên (boss dạy chơi) |
| 2 | Đèo Borgo & Rừng Carpathian | hành trình của Jonathan Harker | bầy sói, ma trơi | Sói Trắng Khổng Lồ |
| 3 | Tường Thành Lâu Đài | tường ngoài lâu đài Dracula | lính giáp, gargoyle | Renfield — Kẻ Tiên Tri Điên |
| 4 | Hầm Mộ & Nội Điện | nội thất lâu đài, hầm mộ | ma cà rồng tay sai, bóng ma | Cô Dâu Thứ Nhất |
| 5 | Thánh Đường Ba Cô Dâu | ba Cô Dâu của Dracula | đàn quái triệu hồi | Hai Cô Dâu còn lại (song đấu) |
| 6 | Vực Huyết — Ngai Phòng | sào huyệt Bá tước | tinh thể máu, bóng tối sống | **Dracula** (nhiều giai đoạn) — trận cuối phân nhánh ending |

Ngoài tuyến chính có **2–3 khu phụ tuỳ chọn** (ví dụ: tu viện Carfax) chứa nhật ký hiếm, vũ khí ẩn, và đầu mối cho ending bí mật.

---

## 8. Hệ thống tiến triển

- **Tiền tệ "Ichor":** rơi ra từ quái, dùng để nâng cấp tại Sanctuary.
- **Cây kỹ năng 3 nhánh:** *Thợ Săn* (vũ khí con người, nỏ), *Huyết Tộc* (năng lực ma cà rồng), *Sinh Tồn* (máu, né, tiện ích). Nhánh chọn cũng nghiêng nhẹ hướng ending.
- **Nâng cấp vũ khí:** tăng cấp từng vũ khí; gắn "dấu khắc" (rune) thêm hiệu ứng.
- **Mở khoá năng lực di chuyển:** lao-xuyên, móc đu — mở dần để vòng lại khu cũ (chất Metroidvania).
- **Tất cả tiến trình đều bền vững** — không reset khi chết. Đây là khác biệt cốt lõi với Dead Cells.

---

## 9. Nghệ thuật & hoạt họa

**Lựa chọn phong cách (chọn theo quy mô đội ngũ):**

| Phong cách | Mô tả | Phù hợp khi | Tham chiếu |
|---|---|---|---|
| Pixel art độ phân giải cao | Pixel chi tiết, hoạt họa khung-tay | Đội nhỏ, có 1 pixel artist giỏi | Blasphemous |
| Pixel "3D-to-2D" | Dựng mô hình 3D rồi render thành sprite | Cần animation siêu mượt, có pipeline kỹ thuật | Dead Cells |
| Vẽ tay 2D | Nét vẽ minh hoạ, cử động uyển chuyển | Có hoạ sĩ vẽ tay, muốn nét riêng | Hollow Knight |

> **Khuyến nghị:** bắt đầu bằng **pixel art độ phân giải cao** — chi phí/độ rủi ro thấp nhất cho đội indie, vẫn cho ra không khí Gothic đậm. Quy trình "3D-to-2D" cho animation đẹp hơn nhưng tốn pipeline; chỉ chọn nếu đội có kỹ năng 3D.

- **Bảng màu:** nền tối (đen/xám lam) làm chủ đạo, **đỏ huyết** là màu nhấn báo nguy hiểm & Màn Huyết. Khi Huyết Nhiễm tăng, tông đỏ lấn dần khung hình — phản hồi thị giác trực tiếp cho cơ chế.
- **Độ phân giải nội bộ:** ví dụ 480p, scale lên; chốt sớm vì ảnh hưởng mọi asset.
- **Công cụ:** Aseprite (pixel + animation), hoặc Krita (vẽ tay) — đều rẻ/miễn phí.
- **Pipeline animation:** mỗi nhân vật làm bộ trạng thái (idle, chạy, nhảy, tấn công 1/2/3, né, trúng đòn, chết). Xuất sprite sheet → Godot dùng AnimationPlayer / AnimatedSprite2D.

---

## 10. Âm thanh

- **Nhạc nền:** không khí Gothic — dây đàn, organ, hợp xướng nhỏ, ambient. Mỗi ải một chủ đề; nhạc boss riêng. Cân nhắc thuê nhạc sĩ freelance (Fiverr, Bandcamp, hội indie) hoặc license nhạc royalty-free chất lượng cao.
- **SFX:** đòn đánh, bước chân theo bề mặt, tiếng quái, tiếng môi trường (gió, nước nhỏ giọt, tụng kinh xa xa). Âm thanh đóng vai trò chính tạo sợ.
- **Lồng tiếng:** bản đầu nên giữ tối thiểu (vài câu lẩm bẩm) để tiết kiệm; chữ là kênh kể chính.
- **Công cụ:** Audacity / Reaper; thư viện SFX có license thương mại.

---

## 11. UI/UX

- **HUD:** thanh máu, tài nguyên kỹ năng, **thanh Huyết Nhiễm**, vũ khí đang dùng. Tối giản để không che không khí.
- **Menu:** màn hình tựa game, chọn slot, cài đặt, bản đồ, kho đồ, cây kỹ năng, bộ sưu tập nhật ký.
- **Trợ năng (làm ngay từ đầu — Steam đánh giá cao):** chỉnh độ khó/hỗ trợ, đổi phím tuỳ ý, cỡ chữ, lựa chọn giảm hiệu ứng nhấp nháy, hỗ trợ tay cầm đầy đủ.
- **Ngôn ngữ:** ra mắt **Tiếng Anh + Tiếng Việt**. Tách toàn bộ chuỗi văn bản ra file localization (CSV) ngay từ đầu — không hard-code chữ trong code.

---

## 12. Kỹ thuật & chuẩn bị VS Code

### 12.1. Engine — Godot 4.x
- Miễn phí, mã nguồn mở (giấy phép MIT) — **không tốn phí bản quyền, không chia doanh thu**.
- 2D hạng nhất: tilemap, hệ vật lý 2D, AnimationPlayer, hệ ánh sáng 2D rất hợp game tối.
- Xuất được PC/Steam Deck/console; tích hợp Steam qua plugin **GodotSteam**.
- **Ngôn ngữ:** dùng **GDScript** (gần Python, học nhanh, đủ mạnh cho 2D). C# là lựa chọn khác nếu đội quen — Godot hỗ trợ cả hai.

### 12.2. Cài đặt VS Code
1. Cài **Godot 4.x** (bản .NET nếu định dùng C#).
2. VS Code + extension:
   - **godot-tools** — hỗ trợ GDScript, gỡ lỗi gắn vào Godot.
   - **C# Dev Kit** — chỉ nếu chọn C#.
   - GitLens, EditorConfig (tuỳ chọn, tiện nhóm).
3. Trong Godot: *Editor Settings → Text Editor → External* → trỏ tới VS Code, để chỉnh code bằng VS Code, dựng/chạy bằng Godot.
4. Cài **Git** và bật **Git LFS** (asset đồ họa/âm thanh nặng).

### 12.3. Cấu trúc thư mục dự án (tạo sẵn trước khi mở VS Code)

```
crimson-veil/
├── project.godot
├── .gitignore
├── .gitattributes          # quy tắc Git LFS
├── README.md
├── docs/
│   └── GDD.md              # chính là tài liệu này
├── assets/
│   ├── sprites/{player,enemies,bosses,environment,vfx}/
│   ├── audio/{music,sfx}/
│   ├── fonts/
│   └── ui/
├── scenes/
│   ├── player/
│   ├── enemies/
│   ├── bosses/
│   ├── levels/             # mỗi ải một thư mục
│   ├── ui/
│   └── systems/
├── scripts/
│   ├── player/
│   ├── enemies/
│   ├── systems/            # combat, corruption, save
│   ├── ui/
│   └── autoload/           # GameManager, SaveManager, AudioManager (singleton)
├── resources/              # file .tres: dữ liệu vũ khí, chỉ số quái
└── localization/           # CSV cho VI/EN
```

### 12.4. `.gitignore` tối thiểu cho Godot
```
.godot/
.import/
export.cfg
export_presets.cfg
*.translation
.mono/
data_*/
builds/
```

### 12.5. `.gitattributes` cho Git LFS
```
*.png   filter=lfs diff=lfs merge=lfs -text
*.aseprite filter=lfs diff=lfs merge=lfs -text
*.ogg   filter=lfs diff=lfs merge=lfs -text
*.wav   filter=lfs diff=lfs merge=lfs -text
*.mp3   filter=lfs diff=lfs merge=lfs -text
```

### 12.6. Kiến trúc code khuyến nghị
- **Autoload singletons:** `GameManager` (trạng thái game), `SaveManager` (đọc/ghi file lưu), `AudioManager`, `CorruptionManager` (chỉ số Huyết Nhiễm).
- **Player** dùng máy trạng thái (state machine): Idle/Run/Jump/Attack/Dash/Hurt/Dead.
- **Dữ liệu hướng resource:** vũ khí và quái định nghĩa bằng file `.tres` custom → thêm nội dung không cần đụng code lõi.
- **Cảnh (scene) thành phần hoá:** mỗi quái/boss/màn là một scene độc lập, dễ test riêng.

---

## 13. Lộ trình phát triển

> Đây là game tham vọng (tầm cỡ Blasphemous là dự án nhiều năm, nhiều người). **Khuyến nghị mạnh: làm Vertical Slice trước, rồi mới quyết định mở rộng.**

| Giai đoạn | Mục tiêu | Thời lượng ước tính (đội nhỏ) |
|---|---|---|
| 0. Tiền sản xuất | Chốt GDD, dựng prototype combat, chốt phong cách art | 1–2 tháng |
| 1. Vertical Slice | 1 ải hoàn chỉnh + 1 boss + đầy đủ combat/lưu game ở chất lượng "bản phát hành" | 3–5 tháng |
| 2. Bản Demo | Đánh bóng Ải 1 thành demo công khai cho **Steam Next Fest** | +2 tháng |
| 3. Sản xuất chính | Làm các ải 2–6, toàn bộ boss, hệ tiến triển, 3 ending | 8–16 tháng |
| 4. Đánh bóng & QA | Test, cân bằng, sửa lỗi, trợ năng, bản địa hoá | 3–5 tháng |
| 5. Ra mắt | Early Access hoặc 1.0 | — |

**Tổng thực tế:** 18–36 tháng tuỳ quy mô đội. Vertical Slice là cột mốc "go/no-go" — nếu nó vui, hãy đi tiếp.

**Cột mốc kỹ thuật ưu tiên (làm sớm):** vòng combat cơ bản → hệ lưu/hồi sinh → một quái + một boss → chỉ số Huyết Nhiễm → một ải khép kín. Nếu năm thứ nhất có "1 ải chơi sướng", phần còn lại chủ yếu là nhân rộng nội dung.

---

## 14. Phát hành Steam

- **Phí Steam Direct:** khoảng **100 USD/mỗi app**, được hoàn lại sau khi game đạt mốc doanh thu tối thiểu. *Kiểm tra lại con số chính thức trên Steamworks khi nộp.*
- **Chia doanh thu:** Steam giữ ~30% (giảm còn 25% / 20% theo các mốc doanh thu lớn).
- **Trang Steam:** nên dựng **sớm** — capsule art, ảnh chụp, trailer, GIF, mô tả, tag. Trang lên càng sớm thì thời gian gom wishlist càng dài.
- **Chiến lược wishlist:** wishlist là chỉ số sống còn. Mục tiêu thường khuyên: vài nghìn wishlist trước khi ra mắt.
- **Steam Next Fest:** tham gia với bản demo — kênh tăng wishlist hiệu quả nhất cho game indie.
- **Early Access (EA):** cân nhắc ra EA sau khi có ~3 ải vững → có doanh thu sớm + cộng đồng góp ý cân bằng. Game thiên cốt truyện + nhiều ending vẫn ra thẳng 1.0 được; cần quyết định và truyền thông rõ ràng.
- **Giá:** game hành động indie tầm này thường ở khoảng 15–25 USD; chốt theo thời lượng & độ hoàn thiện.
- **Marketing:** devlog đều đặn (YouTube/TikTok/X), trang Steam sớm, gửi key cho streamer/báo indie, dựng cộng đồng Discord. *Đây là thế mạnh sẵn có của bạn — bộ máy media của FCY và kênh nội dung cá nhân hoàn toàn có thể trở thành nhật ký phát triển game, biến quá trình làm game thành nội dung marketing.*

---

## 15. Nhân sự & ngân sách

**Vai trò cần có:** lập trình (gameplay), hoạ sĩ/animator 2D, thiết kế màn chơi, nhạc & SFX (thuê ngoài được), biên kịch, QA. Một người có thể kiêm nhiều vai.

**Khung ngân sách tham khảo (chi phí tiền mặt, ngoài công sức bản thân):**

| Mô hình | Mô tả | Chi phí ước tính |
|---|---|---|
| Solo + thuê lẻ | Bạn làm phần lớn, thuê freelance 1–2 mảng (nhạc, art) | ~3.000–15.000 USD (phí Steam, asset pack, nhạc, marketing nhẹ) |
| Đội nhỏ 3–5 người, toàn thời gian | Trả lương 18–30 tháng | 100.000–400.000+ USD tuỳ lương |

> Chi phí nhân sự tại Việt Nam thấp hơn đáng kể so với mặt bằng phương Tây → đây là lợi thế thật sự cho bạn. Công cụ chủ lực (Godot, Git) miễn phí; phần lớn ngân sách rơi vào **thời gian con người**.

---

## 16. Rủi ro & cách giảm thiểu

| Rủi ro | Mức độ | Giảm thiểu |
|---|---|---|
| Phình phạm vi (game quá tham vọng) | Cao | Bám Vertical Slice; cắt mạnh nội dung "có thì tốt" |
| Hoạt họa mượt kiểu Dead Cells khó đạt | Cao | Chọn pixel art độ phân giải cao thay vì pipeline 3D-to-2D; đầu tư cho animator giỏi |
| Hết tiền / kiệt sức trước khi xong | Cao | Cân nhắc Early Access lấy doanh thu sớm; đặt cột mốc nhỏ |
| Ra mắt mà ít người biết | Cao | Trang Steam sớm, Next Fest, làm devlog từ đầu |
| Sai sót bản quyền (dùng asset hiện đại) | Trung bình | Chỉ bám tiểu thuyết gốc 1897; mọi asset tự thiết kế gốc |
| 3 ending khiến đoạn cuối quá phức tạp | Trung bình | Chỉ phân nhánh thật ở chương cuối; nhánh sớm chỉ là chi tiết nhỏ |

---

## 17. Bước tiếp theo ngay

1. **Chốt tên game** và phạm vi (đọc lại mục 0, đổi gì thì đổi).
2. **Quyết định:** pixel art hay vẽ tay; chọn phương án A hay B cho tài nguyên-khi-chết (mục 6).
3. Cài **Godot 4.x + VS Code + godot-tools + Git LFS**.
4. Tạo repo với **cấu trúc thư mục ở mục 12.3**; đưa file GDD này vào `docs/GDD.md`.
5. Dựng **prototype combat**: một sân tập, nhân vật di chuyển + 1 vũ khí cận chiến + 1 quái dummy. Mục tiêu duy nhất: combat có *cảm giác sướng* chưa.
6. Tiếp đó dựng **hệ lưu/hồi sinh** (Sanctuary + respawn) — vì đây là tính năng đặc trưng, cần đúng sớm.
7. Khi hai phần trên ổn → bắt tay vào **Vertical Slice (Ải 1)**.

---

## Phụ lục — phương án tiểu thuyết thay thế (đều public domain)

| Tiểu thuyết | Tác giả | Vì sao hợp game này |
|---|---|---|
| *The King in Yellow* | R. W. Chambers (1895) | Kinh dị siêu thực, điên loạn — phân nhánh thực tại rất hợp cơ chế nhiều ending |
| *Frankenstein* | Mary Shelley (1818) | Bi kịch sinh vật bị ruồng bỏ; có thể cho người chơi vào vai "quái vật" |
| *Carmilla* | J. S. Le Fanu (1872) | Ma cà rồng Gothic gọn, không khí ám ảnh, quy mô nhỏ dễ làm |
| Truyện của H.P. Lovecraft | (phần lớn public domain) | Kinh dị vũ trụ, sự điên loạn — hợp ending về "cái giá của tri thức" |

> Nếu muốn đổi nền tảng, *The King in Yellow* là lựa chọn thay thế mạnh nhất cho riêng yếu tố "nhiều kết thúc": chủ đề điên loạn và thực tại vỡ vụn khiến việc phân nhánh kết thúc trở nên rất tự nhiên.

---

*Hết tài liệu — Crimson Veil GDD v1.0.*
