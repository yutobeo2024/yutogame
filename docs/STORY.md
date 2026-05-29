# CRIMSON VEIL — MÀN HUYẾT · Cốt truyện

> Game 2D action-platformer Soulslike-Metroidvania lấy bối cảnh tiểu thuyết *Dracula* của Bram Stoker (1897 — phạm vi công cộng). Chỉ dùng các yếu tố công khai (Dracula, Van Helsing, nhà Harker, Renfield, Ba Cô Dâu) — KHÔNG mượn art/cốt từ Castlevania, phim hay tác phẩm có bản quyền.

---

## 1 · Thế giới & bối cảnh

Mùa thu năm **1897**, ở rìa đông dãy **Carpathian** thuộc Transylvania, một dải bóng tối lan ra từ tòa lâu đài cổ của bá tước **Dracula**. Người dân gọi hiện tượng này là "Huyết Nhiễm" (*Tainted Blood*) — một dòng máu nguyền rủa thấm qua đất, qua nước giếng, qua hơi thở của những kẻ chết-không-yên-nghỉ. Ai dính phải bắt đầu mất ngủ, mất bóng phản chiếu trên mặt nước, rồi từ từ trở thành thứ-không-còn-là-người.

Các thợ săn quái lang thang — *vampire hunters* — kéo về vùng biên, nhưng ít người trở về. Đoàn truyền giáo cuối cùng đã bị cắt liên lạc tuần trước. Sương đỏ đặc tới mức ngay cả ánh trăng cũng nhuốm máu.

**Trọng tâm**: cảm giác *cô độc giữa vùng đất bị nuốt chửng dần*, lựa chọn nhân tính ↔ sức mạnh hắc ám, và một thợ săn không hoàn toàn là người.

---

## 2 · Nhân vật chính — "Lữ Hành" (The Hunter)

Một thợ săn quái lang thang **đã từng bị cắn**. Lưỡi mã tấu cũ ở thắt lưng, áo choàng tả tơi lót đỏ huyết, mắt phải lóe ánh đỏ — dấu của Huyết Nhiễm đã ăn vào mạch máu.

- **Quá khứ**: gia đình bị quái ăn thịt khi còn nhỏ; được một dòng tu Áo bí mật cứu, dạy nghệ thuật săn ma cà rồng. Nhiều năm trước đã bị một thuộc hạ của Dracula cắn — sống sót, nhưng máu nhiễm.
- **Hiện tại**: theo dấu Huyết Nhiễm về tận biên ải Carpathian để **diệt nguồn** trước khi mất hẳn nhân tính. Không nhận sứ mệnh từ ai. Không đồng bọn. Im lặng, lạnh, dứt khoát.
- **Vũ khí & kỹ năng**: mã tấu cận chiến (3-combo), dao ném, **nỏ** (vũ khí con người — giảm Huyết Nhiễm). Năng lực ma cà rồng: **lướt máu (dash)**, **hút sinh lực**, **hóa dơi**, **đòn hắc ám**. Phòng thủ: **lăn né**, **đỡ đòn (parry)**. Di chuyển: **móc đu**.

> Lữ Hành không có tên chính thức trong game — người chơi tự nghĩ. Mọi nhân vật khác gọi: *thợ săn, lữ khách, kẻ-mang-vết*.

---

## 3 · Cơ chế lõi — Huyết Nhiễm (Tainted Blood)

Một thang đo **0–100** đặc trưng nhất của game, hiện ngay dưới thanh máu.

| Hành động | Đổi |
|---|---|
| Lướt máu (dash) | +4 |
| Hút sinh lực | +6 |
| Hóa dơi | +8 |
| Đòn hắc ám | +6 (nhưng mạnh hơn theo % nhiễm) |
| Giết NPC vô tội | +nhiều |
| Vũ khí ma cà rồng dính đòn | +1 / hit |
| **Đỡ đòn parry hoàn hảo** | −3 (kỹ thuật con người) |
| **Nỏ / dao ném / nước thánh** | −1 đến −3 / hit |
| **Thanh tẩy tại Sanctuary** | −25 (tốn Ichor) |

Huyết Nhiễm tác động kép:
- **Buff**: đòn hắc ám và vài năng lực ma cà rồng mạnh dần.
- **Debuff**: NPC sợ/từ chối tương tác, đôi mắt nhân vật càng đỏ, **toàn màn hình phủ sương đỏ shader** đậm dần.
- **Quyết định ending** ở chương cuối (xem §7).

> Không có "đúng / sai" — chỉ có *chọn lựa*. Người chơi có thể chọn nhẫn tâm nhanh hơn bằng cách sa ngã, hoặc đi chậm hơn nhưng giữ nhân tính.

---

## 3b · Cây Nộ & Cực Kỹ (Blood Fury / Ultimate)

**Cây Nộ** là thanh thứ ba dưới HP & Huyết Nhiễm — đầy 0–100, **tách riêng** khỏi Huyết Nhiễm. Nó nạp từ những khoảnh khắc bạo lực thuần khiết:

| Hành động | Nộ |
|---|---|
| Chém trúng quái | +3 |
| Đỡ đòn parry hoàn hảo | +10 |
| Hút máu thành công | +8 |
| Đòn Hắc Ám trúng quái | +5/quái |
| Bị đánh trúng (tuyệt vọng) | +3 |
| 8 giây không combat | bắt đầu suy giảm 6/s |

Khi đầy 100 + bấm phím **Y**, game đọc **Huyết Nhiễm hiện tại** rồi triệu hồi một trong hai cực kỹ:

### 🌅 Bình Minh Phẫn Nộ *(Dawn's Wrath)* — khi Huyết Nhiễm < 50
Hào quang vàng-cam thánh bao quanh người. **6 giây**:
- +50% sát thương cận chiến, đòn xuyên giáp
- Mỗi đòn trúng giảm Huyết Nhiễm 1.5 điểm — đánh cho mình thanh tẩy
- Hồi 30 HP ngay khi cast
- Cast: **−10 Huyết Nhiễm**

> Hình tượng: người-nửa-ma giữ chặt phần người, gồng cuối cùng trước khi chìm.

### 🩸 Ngai Huyết Giáng Lâm *(Crimson Throne Descent)* — khi Huyết Nhiễm ≥ 50
Bóng huyết vương có cánh chồng lên hình hài người chơi, 3 dơi ma vây quanh. **6 giây**:
- Bất tử hoàn toàn
- +80% sát thương, mọi đòn trúng hồi 4 HP
- Cast: **+10 Huyết Nhiễm**

> Hình tượng: bộ mặt thật của giống Dracula trỗi dậy — sức mạnh tuyệt đối nhưng phải trả bằng nhân tính.

### Vì sao "1 nút, 2 hình thái"
- **Củng cố 3 endings** — né ult tối → đẩy về [Bình Minh]; lạm dụng → đẩy về [Ngai Huyết]; cân bằng (ít dùng) → ngả về [Huyết Mạch Đứt Đoạn] bí mật.
- Mỗi lần cast là một **quyết định có ý nghĩa**, không phải "nút thắng game" rẻ tiền.
- Người chơi có thể *chủ động* trung hòa Huyết Nhiễm bằng cách giữ nó dưới 50 trước khi nộ đầy.

### Cross-ref
- Code: [`scripts/player/player.gd`](../scripts/player/player.gd) — `_try_ultimate / _do_ultimate / _on_ult_end`, exports `@export_group("Ultimate")`.
- HUD: [`scenes/ui/hud.tscn`](../scenes/ui/hud.tscn) — `RageBar`.
- Strings: `HUD_RAGE`, `ULT_READY`, `ULT_DAWN`, `ULT_CRIMSON` ở [`localization/strings.csv`](../localization/strings.csv).

---

## 4 · Ải 1 — "Làng Biên Ải" (Border Village)

Mở đầu game. Làng nhỏ ở chân đèo Borgo, cách lâu đài Dracula ba ngày đi bộ về phía bắc. Một tuần trước, **giếng nước trung tâm chuyển màu gỉ rồi màu máu**. Ai uống nhiều nhất sẽ đổi thay trước.

### Cảnh 1 — Trong căn nhà (Inside the Cottage)

Lữ Hành nhận tin báo, trú đêm trong căn nhà tranh đầu làng. Người chủ nhà mất tích từ chiều. Đêm khuya, **cánh cửa bị đập từ phía bên kia** — một dân làng nhiễm độc đột nhập, mắt đỏ rực, môi nhếch máu khô.

→ **Trận đấu dạy chơi** (1 quái duy nhất, không hồi sinh).
→ Hạ xong, Lữ Hành mở cánh cửa, **bước ra ngoài**.

**Nhịp**: chật, ngột, đèn dầu lập lòe. Trống → giật mình → đánh → ra.

### Cảnh 2 — Đường Làng (Village Street)

Làng vắng tanh dưới trăng đỏ. Đèn lồng cháy nhấp nháy, vài cửa sổ rỉ ánh hổ phách bệnh hoạn. Dân làng đã nhiễm đứng ngẩn ra rồi lao tới khi thấy người.

- **Sanctuary đầu tiên**: một bàn thờ ven đường — nơi lưu, hồi máu, thanh tẩy, nâng cấp.
- **Nhật ký #1 — "Lời Cảnh Báo Của Lữ Khách"**: tìm thấy ở rìa đường. Một thương khách viết về cây thánh giá người ta dúi vào tay anh ở con đèo, không nhận lại.
- **Dơi nhiễm độc** lượn trên cao, bổ nhào xuống.

**Nhịp**: cảnh quan mở, khám phá, làm quen combat ngoài trời.

### Cảnh 3 — Nghĩa Địa (The Graveyard)

Cuối làng dẫn ra nghĩa địa cũ. Bia mộ nghiêng ngả, một hầm mộ nhỏ. Sương dày tới gối. Đây là nơi **những kẻ mới chết tiếp tục đứng dậy**.

- **Nhật ký #2 — "Giếng Nước Hóa Đỏ"**: một dân làng viết khi còn đang chống chọi sự biến đổi. "Tôi viết những dòng này khi đôi tay vẫn còn là của mình."
- Quái dày hơn, có dơi bay.
- Bệ nhảy + nhánh phụ (nhật ký trên bệ cao).

**Nhịp**: âm u, đối mặt với *điều gì đã xảy ra trước khi Lữ Hành tới*.

### Cảnh 4 — Quảng Trường Làng (Village Square) · Boss

Lữ Hành tới quảng trường trung tâm. Giá treo cổ cũ. Cây cổ thụ trụi lá. Và ở giữa, **một thứ to lớn nằm gục như xác chết** — nhưng máu vẫn chảy dưới làn da nứt nẻ.

- **Nhật ký #3 — "Kẻ Gục Ngã Đầu Tiên"** (gần cổng): *"Ông ấy là trưởng làng, người mạnh nhất trong chúng tôi. Khi huyết nhiễm chiếm lấy, ông không gào thét — ông mỉm cười."*
- Bước qua **cổng đá Gothic** vào quảng trường → **cổng sương đỏ đóng sau lưng** → cinematic boss bắt đầu.

#### Boss: **Kẻ Nhiễm Đầu Tiên** (The First Tainted)

> Nguyên là **trưởng làng**, người khỏe nhất, người uống từ giếng nhiều nhất — và là kẻ gục đầu tiên. Huyết Nhiễm dựng ông dậy thành một hình hài khổng lồ sưng phù, da nứt rỉ máu, tay trái biến thành chùy thịt, miệng vẫn nụ cười dịu dàng.

**Cinematic thức tỉnh**: gục → run rẩy đứng dậy → vươn cao đầy người → **gầm** → vào trận. Đây là boss dạy chơi: telegraph rõ, siêu giáp (parry hoàn hảo phá được), 2 pha. **Pha 2 (50% máu)**: nổi điên, da đỏ rực hẳn, thêm combo + giậm đất tạo sóng xung kích.

Hạ xong: gục về dáng gục ban đầu, **biến mất thành sương đỏ**. Cổng mở.

**Outro**: *"Kẻ Nhiễm Đầu Tiên gục xuống, ngôi làng trút hơi thở nguyền rủa cuối cùng. Bên kia con đèo, dãy Carpathian đang chờ — và hắn cũng vậy."*

---

## 5 · Ải 2 — Đèo Borgo & Rừng Carpathian (sketch)

Lên đèo trong bão tuyết. Sói nhiễm độc săn theo bầy. Boss: **Sói Trắng Khổng Lồ** — linh thú canh giữ con đường, mắt đỏ, hơi thở băng giá.

Tìm thấy xác đoàn truyền giáo. Một sống sót đưa cho Lữ Hành **cuốn nhật ký của Jonathan Harker** (NPC Stoker, công khai) — bằng chứng đầu tiên rằng Dracula vẫn ở lâu đài.

---

## 6 · Ải 3-6 — Vào lâu đài (sketch)

- **Ải 3 — Tường Thành Lâu Đài**: leo lên ramparts, đèn đuốc, gargoyle. Boss: **Renfield** — kẻ hầu điên, gọi côn trùng.
- **Ải 4 — Hầm Mộ & Nội Điện**: catacomb, đèn nến. Boss: **Cô Dâu Thứ Nhất** — ma cà rồng nữ aristocratic, lơ lửng.
- **Ải 5 — Thánh Đường Ba Cô Dâu**: tag-team boss đôi (Cô Dâu Thứ Hai & Thứ Ba). Lữ Hành gặp **Mina Harker** (NPC) bị nhốt, một số NPC khác đang chờ định mệnh.
- **Ải 6 — Vực Huyết / Ngai Phòng**: gặp **Dracula**. Boss cuối **3 pha**:
  1. Bá tước trong y phục.
  2. Quỷ-dơi biến hình (cánh da khổng lồ).
  3. Biển máu hóa hình — silhouette đỏ rực khổng lồ.

---

## 7 · Ba Ending

Quyết định ở chương cuối dựa trên **Huyết Nhiễm** lúc đó:

### A. **Bình Minh** (Dawn) — Huyết Nhiễm thấp (< 34)
Lữ Hành cự tuyệt sức mạnh hắc ám, đánh bại Dracula bằng kỹ thuật con người. Lâu đài sụp đổ. Trời hửng sáng lần đầu sau nhiều tuần. Lữ Hành đứng trên đồi, mã tấu hạ xuống, ánh mắt phải hết đỏ — *thoát*.

### B. **Ngai Huyết** (Crimson Throne) — Huyết Nhiễm cao (> 67)
Lữ Hành ăn trọn Huyết Nhiễm để hạ Dracula bằng chính sức của hắn — rồi **kế vị ngai vàng**. Trở thành chúa tể máu mới. Đàn dơi quỳ lạy. Hoa Nhung Đỏ vĩnh viễn phủ Carpathian. *Sa ngã đẹp đẽ*.

### C. **Huyết Mạch Đứt Đoạn** (The Severed Line) — *bí mật*
- Điều kiện: **100% nhật ký**, **không giết NPC nào**, **Huyết Nhiễm cân bằng** (34–67).
- Lữ Hành **phá vỡ dòng máu nguyền rủa** chứ không kế vị cũng không trốn chạy. Một chuỗi xích huyết vĩ đại vỡ thành ánh sáng. Lâu đài tan biến. Lữ Hành đi vào bình minh xám — không hoàn toàn được chữa lành, cũng không sa ngã. Bittersweet.

---

## 8 · Tông & chủ đề

| Trục | Cảm xúc |
|---|---|
| **Cô độc** | Lữ Hành không nói. NPC sống thì sợ, NPC chết thì cười. |
| **Suy đồi** | Huyết Nhiễm ăn dần. Mỗi quyết định đẩy thanh đó. |
| **Nhân tính vs sức mạnh** | Đỡ đòn dạy bạn rằng *kỹ thuật con người* mới là sạch nhất. |
| **Vẻ đẹp của bóng tối** | Trăng đỏ, sương máu, đèn lồng vàng — Gothic 1897, không phải gore. |
| **Tự do chọn** | Không lecture đạo đức. Mỗi ending có vẻ đẹp riêng. |

---

## 9 · Tham chiếu chéo

- **GDD chính**: [CRIMSON_VEIL_Game_Design_Document.md](../CRIMSON_VEIL_Game_Design_Document.md)
- **Task & lộ trình**: [task.md](../task.md)
- **Prompt art**: [CRIMSON_VEIL_Art_Prompts.docx](CRIMSON_VEIL_Art_Prompts.docx)
- **Nhật ký nội dung**: localization keys `JOURNAL_LANG_1/2/3_TITLE/BODY` trong [localization/strings.csv](../localization/strings.csv)
- **Cutscene Ải 1**: localization keys `CUT_AI1_INTRO_1..3`, `CUT_AI1_OUTRO_1..2`

---

*Cập nhật theo từng ải. Cốt truyện chính (Ải 1) đã chốt; Ải 2–6 còn là sketch — sẽ chi tiết khi tới sản xuất.*
