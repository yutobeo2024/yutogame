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

## 4b · Đào sâu Cảnh 2 Ải 1 — Đường Làng (đã dựng, bổ sung chiều sâu)

> Hiện trạng code (`scripts/levels/lang_bien_ai.gd`, zone `ZONE_STREET`, x 700–1500): hành lang đi ngang với dân làng nhiễm + dơi, Sanctuary đầu tiên (x≈760), nhật ký #2 trên bệ cao (x≈820, y 168). Đủ chức năng nhưng còn "trống" về kể chuyện. Bổ sung dưới đây *không phá* khung zone hiện có.

- **Nhánh phụ ngắn — "Căn nhà còn đèn sáng"**: một cửa sổ rỉ ánh hổ phách bệnh hoạn (đã có lantern flicker). Một bệ dẫn lên gác xép → **nhật ký phụ + túi Ichor**. Thưởng khám phá, không bắt buộc. Tái dùng `_platform()` + `journal_page`.
- **NPC sống sót đầu tiên — "Bà lão cài cửa"**: nép trong khung cửa, *không* tấn công. Đây là NPC sống **đầu tiên** người chơi gặp → dạy cơ chế phản ứng theo Huyết Nhiễm:
  - Huyết Nhiễm **thấp**: hé cửa, lẩm bẩm cảnh báo về quảng trường, *gợi ý* boss ("Đừng nhìn vào mắt nó… nó vẫn cười như trưởng làng ngày xưa").
  - Huyết Nhiễm **cao**: sập cửa, cài then; nếu lại gần, tiếng nức nở sau cánh cửa. Người chơi *có thể* phá cửa giết (tăng Huyết Nhiễm mạnh) — gieo hạt cho lựa chọn NPC ở Ải 2.
  - Là **lần dạy chơi đầu tiên** của trục "NPC sống thì sợ" (§8) — đặt nền trước khi NPC trao-nhật-ký-Harker ở Ải 2 trở thành điểm phân nhánh thật.
- **Kể chuyện môi trường**: giếng nước (`prop_well`) đặt giữa đường, **viền đỏ gỉ** — đây chính là cái giếng nói trong nhật ký #2. Đứng gần → tiếng nhỏ giọt + thì thầm rất khẽ (SFX). Liên kết chữ ↔ không gian.
- **Nhịp combat**: đặt 1 đợt "đông nhẹ" (2 dân làng + 1 dơi cùng lúc) ngay trước Sanctuary — bản xem trước thu nhỏ của thử thách-đám-đông sẽ nở rộ ở Ải 2.

> Mục tiêu: biến Đường Làng từ "hành lang nối" thành nơi *gặp người sống đầu tiên* và *thấy bằng chứng* trùng khớp với nhật ký — củng cố tông cô độc & cơ chế Huyết Nhiễm trước khi sang ải mới.

---

## 5 · Ải 2 — "Đèo Huyết Tuyết" (Đèo Borgo & Rừng Carpathian)

> Ải thứ hai. Sau khi ngôi làng trút hơi thở cuối, Lữ Hành men theo con đèo **Borgo** lên dãy **Carpathian** — ba ngày đường về phía bắc tới lâu đài. Tuyết đầu mùa đã rơi, nhưng tuyết ở đây *không còn trắng*: từng mảng ngả hồng nơi Huyết Nhiễm thấm qua. Đây là ải dạy người chơi **sinh tồn giữa môi trường thù địch và kẻ thù bầy đàn**, đối lập với combat 1-1 của Ải 1.

### 5.0 · Tương phản thiết kế với Ải 1

| Trục | Ải 1 (Làng) | Ải 2 (Đèo/Rừng) |
|---|---|---|
| Bảng màu | Đen + hổ phách/đỏ ấm | **Trắng-xanh lạnh**, đỏ huyết là điểm nhấn duy nhất |
| Bố cục | Đi ngang, phẳng | **Leo dốc** (vertical), vực sâu bên cạnh |
| Đe doạ | Đơn lẻ, lừ đừ | **Bầy đàn phối hợp**, nhanh, bao vây |
| Tầm nhìn | Rõ | **Bão tuyết che khuất** theo đợt |
| Boss | To, chậm, đơn (dạy đọc telegraph) | Nhanh, cơ động, gọi quân (kiểm tra xử lý đám đông) |

### 5.1 · Cơ chế mới (4 "hook" của ải)

1. **Bão tuyết theo đợt (blizzard pulse)** — chu kỳ ~12–18s: gió rít, **whiteout** che tầm nhìn, **gió đẩy ngang** nhẹ player. Trong whiteout, **mắt đỏ của quái vẫn sáng** → tầm nhìn trở thành cơ chế đọc telegraph. Kỹ thuật: lớp shader trắng theo pattern của `corruption_veil` (vignette + nhịp), một biến cường độ chạy theo chu kỳ.
2. **Bầy sói phối hợp (pack AI)** — sói không lao lẻ: 1 con *vờn* trước mặt, 1–2 con *tạt sườn/sau lưng*; có **tru triệu hồi** (telegraph ~1.5s) gọi thêm 1–2 con. Dạy dùng *không gian* + *parry phản công* thay vì cắm đầu combo.
3. **Leo dốc + băng trơn / bệ gãy** — bố cục dọc; vài bệ là **băng** (giữ đà trượt) hoặc **rơi sau 0.5s đứng lên** → ép di chuyển liên tục, hợp combat tốc độ.
4. **Mở khoá di chuyển (gating Metroidvania)** — Ải 2 mở **hai** năng lực băng vực, mỗi cái giải một loại chướng ngại khác nhau (đặt nền vòng-lại-khu-cũ cho các ải sau):
   - **Hóa Dơi** *(hoàn thiện — đang `✗` trong task.md)*: dash-lượn ngắn hóa dơi băng **khe ngang** rộng + né đòn. Tăng Huyết Nhiễm khi dùng (theo bảng §3: +8) → năng lực "hắc ám", có giá.
   - **Móc Đu** *(thêm mới — planned FR-2.2)*: bắn móc lên **mấu đá/cành cao** kéo người lên bệ trên — vượt **chướng ngại dọc**. Kỹ thuật con người, *không* tăng Huyết Nhiễm.
   - Hai cái bù nhau: Hóa Dơi cho khe ngang/né, Móc Đu cho leo cao — Cảnh 2 đặt mỗi loại một gate để dạy riêng từng năng lực.

### 5.2 · Cảnh 1 — Cửa Rừng (Treeline) · `ZONE_TREELINE`

Nối thẳng outro Ải 1. Tuyết rơi nhẹ, làng khuất sau lưng. Bên đường: **một xe ngựa truyền giáo bị lật, cháy dở**, vết máu kéo lê vào rừng — gieo điềm cho Cảnh 3.

- **Dạy quái mới**: đúng **1 con Sói Nhiễm Độc đơn lẻ** (như villager-intro trong nhà ở Ải 1 — không hồi sinh) → dạy đọc telegraph *lunge* và *parry*.
- Backdrop: bìa rừng thông phủ tuyết, trăng đỏ lọc qua cành.

*Nhịp*: trống lặng → tiếng tru xa vọng lại → con sói đầu tiên hiện ra trong tuyết.

### 5.3 · Cảnh 2 — Đường Đèo Trong Bão (The Pass) · `ZONE_PASS`

Phần **leo dốc chính** của ải. Bệ đá + bệ băng men theo vách, **vực sâu** bên trái (ngã = mất máu/đẩy về bệ trước, không chết tức thì để giữ tông ít trừng phạt — theo Phương án A).

- **Bão tuyết theo đợt** bật ở đây (hook #1).
- **Bầy sói săn** (2–3 con phối hợp) tại 2–3 "ổ" — hook #2 thể hiện rõ nhất.
- **Sanctuary #2** (`sanctuary.tscn`, id `sanctuary_pass`): một **tháp canh đá bỏ hoang** nép vào vách — lưu/hồi/thanh tẩy/nâng cấp.
- **Hai gate năng lực di chuyển** (hook #4): một **khe ngang rộng** dạy **Hóa Dơi** (lượn qua), một **vách dựng đứng** có mấu đá dạy **Móc Đu** (kéo lên). Trước khi mở khoá thì không qua được → nhánh phụ khoá tạm (chất Metroidvania). Tìm/mở khoá năng lực có thể đặt ngay trước mỗi gate (vật phẩm cốt truyện) hoặc mua tại Sanctuary #2.

*Nhịp*: căng nhất ải — vừa leo, vừa né gió whiteout, vừa chống bầy.

### 5.4 · Cảnh 3 — Trại Đoàn Truyền Giáo (The Massacre) · `ZONE_CAMP`

Nhịp **lặng kể chuyện** (đối ứng với Nghĩa Địa Ải 1, nhưng đậm bi kịch *người thật* thay vì xác sống).

- Trại bị xé nát: lều rách, máu đông trên tuyết, **xác đoàn truyền giáo**, cây thánh giá gãy cắm xuống đất.
- **Ít/không quái thường** — để người chơi *đọc hiện trường*.
- **NPC: Người Truyền Giáo Sống Sót** (hấp hối, nép sau xe đổ) — **điểm phân nhánh ending bí mật**:
  - Huyết Nhiễm **thấp** → tin tưởng, **trao nhật ký Jonathan Harker** (bằng chứng đầu tiên Dracula còn sống), thì thào về "con quái trắng canh hẻm". Tha anh ta = đếm vào điều kiện *không-giết-NPC* của ending Huyết Mạch Đứt Đoạn.
  - Huyết Nhiễm **cao** → khiếp sợ mắt đỏ của Lữ Hành, *vẫn* run rẩy chìa nhật ký rồi tắt thở vì sợ; người chơi có thể giết sớm (Huyết Nhiễm tăng mạnh) hoặc kiềm chế. **Dù NPC chết theo cách nào, nhật ký Harker vẫn rơi ra để nhặt** — không khoá ending bí mật sớm (theo triết lý "ít trừng phạt" của GDD); cái mất khi giết là *điều kiện không-giết-NPC*, không phải bằng chứng cốt truyện.

*Nhịp*: rợn người, ám ảnh "điều gì đã xảy ra ở đây trước khi ta tới".

### 5.5 · Cảnh 4 — Hẻm Sói / Sào Huyệt (The Den) · `ZONE_DEN` · Boss

Hẻm núi hẹp ngập xương thú. **Cổng sương đỏ đóng sau lưng** (tái dùng nguyên `_build_boss_gate` + `_boss_intro_cinematic`). Giữa hẻm, **một đụn tuyết khẽ phập phồng** — rồi đứng dậy.

#### Boss: **SÓI TRẮNG KHỔNG LỒ** (*The Pale Warg*)

> Linh thú canh con đường lên lâu đài — *"con của màn đêm"* (children of the night — câu thoại công khai trong tiểu thuyết Stoker). Lông trắng ánh xanh, mắt đỏ rực, hơi thở băng giá; một vệt huyết loang trên ức đánh dấu nó đã nhiễm.

- **Cinematic thức tỉnh**: đụn tuyết → sói vươn vai đứng dậy → **tru dài** (whiteout phủ kín màn rồi tan) → vào trận.
- **Pha 1**: lunge xuyên màn, **vồ (pounce)** từ vách cao, quật đuôi. Telegraph rõ. **Parry hoàn hảo** phá đòn vồ (dạy lại bài học "kỹ thuật con người").
- **Pha 2 (≤50% máu)**: gầm → **bão tuyết dày đặc đột ngột** (whiteout mạnh + đẩy gió) → **hơi thở băng** (cone, để lại **vũng băng trơn** trên sàn) → **tru triệu hồi 2 sói thường** một lần. Đây là điểm 3 hook (bão tuyết + bầy + băng trơn) hội tụ thành thử thách đỉnh ải.
- Hạ xong: gục thành tuyết tan + **sương đỏ**; cổng mở; lộ đường lên **tường thành lâu đài** (Ải 3).

**Outro**: *"Con quái trắng tan vào tuyết. Trong tay Lữ Hành, nhật ký của Harker còn ấm. Lâu đài đã hiện ra trên đỉnh đèo — không còn là lời đồn."*

### 5.6 · Quái & nhật ký

- **Sói Nhiễm Độc** *(mới)* — kế thừa khung state `villager.gd` (windup→strike→recover) + thêm hành vi bầy (vờn/tạt sườn/tru triệu hồi).
- **Quạ / Ma trơi** *(reskin `bat.gd`)* — tái dùng gần như nguyên, đổi sprite (quạ đen hoặc đốm xanh ma trơi), giữ bay-bổ-nhào. Rẻ công.
- **Nhật ký #4–6** (đặt như Ải 1: 1 trang trên bệ cao thưởng khám phá):
  - `JOURNAL_PASS_1` — *"Tiếng Tru Đêm Đầu"*: thợ săn đi trước, không trở về.
  - `JOURNAL_PASS_2` — *"Tuyết Không Còn Trắng"*: người truyền giáo viết khi tuyết bắt đầu ngả hồng.
  - `JOURNAL_HARKER` — *Trích nhật ký Jonathan Harker*: bằng chứng đầu tiên Dracula vẫn ngự trong lâu đài (do NPC Cảnh 3 trao, không nhặt ngoài map).

### 5.7 · Quyết định đã chốt ✅

- **Hook #4 mở khoá**: **CẢ HAI** — hoàn thiện **Hóa Dơi** (lượn khe ngang, +Huyết Nhiễm) **và** thêm **Móc Đu** (leo cao, kỹ thuật con người, không +Huyết Nhiễm). Cảnh 2 đặt một gate cho mỗi năng lực (§5.3).
- **Nhật ký Harker**: **vẫn rơi ra để nhặt** dù NPC chết theo cách nào → không khoá ending bí mật sớm. Giết NPC chỉ mất điều kiện *không-giết-NPC*, không mất bằng chứng cốt truyện (§5.4).
- **Trạng thái "đóng băng"**: **không** thêm ở Ải 2 — bão tuyết giữ thuần về tầm nhìn + đẩy gió. Để dành debuff đóng băng cho ải sâu hơn.

---

## 6 · Ải 3 — "Tường Thành Lâu Đài" (Castle Ramparts)

> Ải thứ ba. Con quái trắng tan vào tuyết, con đèo mở ra — và **tòa lâu đài Dracula** dựng đứng trên đỉnh vách, đen kịt cắt vào trời bão. Lữ Hành vượt cây cầu đá gãy, đặt chân lên **tường thành** giữa cơn **giông sét tím**: mưa quất ngang, sấm rền trong đá, và những bóng đá trên thành lũy *không hẳn là tượng*. Đây là ải dạy người chơi **chiến đấu theo CHIỀU CAO và phòng kẻ phục kích từ trên**, đối lập với combat mặt-đất + bầy đàn của Ải 2 — đồng thời là lần đầu **dùng lại** hai năng lực mở khoá ở Ải 2 (Hóa Dơi / Móc Đu) như chìa khóa địa hình (chất Metroidvania vòng-lại).

### 6.0 · Tương phản thiết kế với Ải 2

| Trục | Ải 2 (Đèo/Rừng) | Ải 3 (Tường Thành) |
|---|---|---|
| Bảng màu | Trắng-xanh lạnh, đỏ huyết điểm nhấn | **Đen + tím thẫm hoàng tộc + đỏ huyết**, lửa đuốc hổ phách là điểm ấm hiếm |
| Bố cục | Leo dốc tự nhiên, vực tuyết | **Tháp + thành lũy nhân tạo**: nhịp ngang trên tường xen leo tháp dọc |
| Đe doạ | Bầy sói mặt đất, nhanh | **Phục kích từ TRÊN** (thạch quái đậu rồi bổ nhào) + **bầy sâu bọ** bò lan |
| Tầm nhìn | Bão tuyết whiteout (trắng xoá) | **Giông tối + chớp tím**: tối đen giữa hai lằn chớp, mắt quái/đuốc là nguồn sáng |
| Boss | To-nhanh, gọi quân (xử đám đông) | Gầy-điên, **không đánh trực diện mạnh** mà nguy hiểm qua *bầy triệu hồi* + thất thường |

### 6.1 · Cơ chế mới (4 "hook")

1. **Giông sét tím theo đợt (lightning strobe)** — chu kỳ ~14s: tối dần → **lằn chớp tím loé trắng màn** (0.1s) + sấm → tối lại. Giữa hai lằn chớp màn **tối hơn bình thường**; chỉ **mắt đỏ quái** + **đuốc tường** sáng → tầm nhìn thành cơ chế. Kèm **gió giật ngang** trên thành lũy hở (đẩy nhẹ player như blizzard Ải 2). Kỹ thuật: tái dùng khung `_build_blizzard`/`_update_blizzard` của Ải 2 nhưng lớp overlay loé NHANH (xung tím-trắng) thay vì trắng-dâng-chậm.
2. **Thạch quái phục kích (gargoyle perch-and-dive)** — tượng đá đậu trên lan can/đỉnh trụ, **bất động như tượng** cho tới khi player vào tầm → *nứt đá* (telegraph ~1s) → **bổ nhào**. Dạy người chơi **nhìn lên**. Tái dùng `bat.gd` (bay-bổ-nhào) + art thạch quái, thêm trạng thái "đậu" tĩnh ban đầu.
3. **Bầy sâu bọ của Renfield (vermin swarm hazard)** — vài "ổ" rỉ ra **thảm sâu bọ/chuột** bò lan trên sàn, gây sát thương rỉ (chip) khi đứng trong; **dập tắt được** bằng đứng trong **quầng sáng đuốc** hoặc phá ổ. Gieo mầm cho cơ chế boss (Renfield điều khiển bầy). Kỹ thuật: vùng `Area2D` + hại theo thời gian, tắt khi trùng quầng đuốc.
4. **Leo tháp bằng năng lực Ải 2 (gating vòng-lại)** — **không** mở năng lực mới; thay vào đó **bắt buộc dùng** Hóa Dơi (băng khe gió ngang giữa hai tháp) và Móc Đu (kéo lên mấu đá/xà gỗ của tháp chuông). Nếu save chưa có cờ `ability_*` (vào thẳng bằng F6) → relic dự phòng đặt đầu ải. Củng cố cảm giác "năng lực cũ mở đường mới".

### 6.2 · Cảnh 1 — Cổng Thành (Gatehouse) · `ZONE_GATEHOUSE`

Nối thẳng outro Ải 2. Cầu đá gãy bắc qua vực, **cổng thành (gatehouse)** sừng sững: cầu treo mục, lưới sắt (portcullis) rỉ kéo lên nửa chừng, hai bệ tượng hai bên.

- **Dạy quái mới**: đúng **1 Thạch Quái đơn lẻ** đậu trên cổng (như sói-intro Ải 2 — không hồi sinh) → dạy đọc telegraph *nứt-đá → bổ nhào* và né/đỡ.
- **Kể chuyện môi trường**: vết cào dài trên cánh cổng, một bộ giáp lính gác đổ gục rỗng không.
- **Nhật ký #7 — `JOURNAL_WALL_1` "Lính Gác Cuối Cùng"**: ở chân tường (lối chính).

*Nhịp*: ngưỡng cửa — bỏ lại tuyết, bước vào đá và bóng tối nhân tạo; tiếng sấm đầu tiên.

### 6.3 · Cảnh 2 — Thành Lũy Trong Giông (The Ramparts) · `ZONE_RAMPARTS`

Phần **chính** của ải: chạy ngang trên **tường thành hở gió**, xen các đoạn **leo tháp** dọc. Giông sét tím bật ở đây (hook #1); gió giật trên đoạn lan can vỡ.

- **Thạch quái phục kích** (hook #2) tại 2–3 trụ; **ổ sâu bọ đầu tiên** (hook #3) ở một góc khuất đuốc.
- **Sanctuary #3** (`sanctuary.tscn`, id `sanctuary_rampart`): một **hốc nguyện đường** nép trong tường — lưu/hồi/thanh tẩy/nâng cấp; ngọn nến đỏ-vàng là điểm ấm duy nhất.
- **Hai gate địa hình** (hook #4): **khe gió ngang** giữa hai tháp → **Hóa Dơi** lượn qua (lối chính); **vách tháp dựng** có xà gỗ → **Móc Đu** kéo lên **alcove thưởng** (nhật ký #8). Lối chính vẫn đi tiếp được nếu bỏ alcove.
- **Nhật ký #8 — `JOURNAL_WALL_2` "Kẻ Ăn Ruồi"** trên alcove (sau gate Móc Đu): lời đồn về kẻ hầu điên dưới ngục.

*Nhịp*: căng nhất ải — vừa chạy né bổ nhào từ trên, vừa đọc chớp, vừa tránh bầy bọ.

### 6.4 · Cảnh 3 — Ngục Tối (The Cells) · `ZONE_CELLS`

Nhịp **lặng kể chuyện** (đối ứng Trại Massacre Ải 2, nhưng là *điên loạn người sống* thay vì xác chết). Tụt xuống khỏi giông, vào dãy **ngục đá** dưới chân tháp — đây là lãnh địa của Renfield.

- Tường khắc đầy nét cào nguệch ngoạc, **lọ thủy tinh nuôi ruồi/nhện**, rơm bẩn, vài tù nhân đã hóa-không-còn-là-người gục trong song sắt. **Ít/không quái thường** — để player *đọc hiện trường*.
- **NPC: Tù Nhân Sống Sót** (co rúm trong xà lim mở) — **điểm phân nhánh ending bí mật**, khóa theo Huyết Nhiễm:
  - Huyết Nhiễm **thấp** → tin tưởng, **trao trang nhật ký của Bác sĩ Seward** (`JOURNAL_SEWARD` — bằng chứng công khai Stoker về Renfield & "Chủ Nhân đang tới"), thì thào về tháp chuông. Tha = đếm vào điều kiện *không-giết-NPC* (ending Huyết Mạch Đứt Đoạn).
  - Huyết Nhiễm **cao** → khiếp sợ mắt đỏ, lắp bắp rồi tắt thở vì sợ; player có thể giết sớm (tăng Huyết Nhiễm mạnh) hoặc kiềm chế. **Dù chết kiểu nào, trang Seward vẫn rơi để nhặt** (đồng nhất triết lý §5.4) — giết chỉ mất điều kiện không-giết-NPC, không mất bằng chứng.

*Nhịp*: rợn người, "ai đã sống ở đây — và họ đã thành gì".

### 6.5 · Cảnh 4 — Tháp Chuông / Tổ Renfield (The Belfry) · `ZONE_BELFRY` · Boss

Đỉnh tháp chuông, chuông đồng nứt phủ mạng nhện và sâu bọ. **Cổng sương đỏ đóng sau lưng** (tái dùng `_build_boss_gate` + `_boss_intro_cinematic`). Giữa sàn, **một đống giẻ rách khẽ rung** — rồi ngẩng lên, cười.

#### Boss: **RENFIELD** (kẻ hầu điên — *zoophagous*, kẻ-ăn-sinh-mạng)

> Nhân vật công khai trong tiểu thuyết Stoker: tù nhân của Bác sĩ Seward, ăn ruồi → nhện → chim để "thu nạp sinh lực", tôn thờ "Chủ Nhân". Ở đây hắn đã uống/ăn **bầy sâu bọ nhiễm Huyết**, trở thành **vật-chủ-tổ-ong** sưng phù: da lúc nhúc, miệng đầy cánh côn trùng, mắt long lanh điên dại nhưng *vui sướng*. **Không** to-khỏe như Kẻ Nhiễm Đầu Tiên — nguy hiểm ở **bầy triệu hồi** và sự thất thường.

- **Cinematic thức tỉnh**: đống giẻ → Renfield bò dậy lắp bắp "Chủ Nhân… Chủ Nhân đang tới" → dang tay, bầy bọ ùa lên từ sàn → vào trận.
- **Pha 1**: *phun đám bọ* (đạn-mây bay chậm, né được), *gọi 1–2 Thạch Quái* đậu sẵn bổ xuống, *lao cắn* thất thường. Telegraph rõ. **Đỡ đòn hoàn hảo** phá đòn lao (nhắc lại bài "kỹ thuật con người").
- **Pha 2 (≤50% máu)**: gào "Chủ Nhân ban thưởng!" → thân **nứt phình thành tổ**: **thảm sâu bọ phủ sàn liên tục** (hook #3 đỉnh điểm — phải đứng quầng đuốc/di chuyển liên tục) + **chớp sét dày hơn** + **triệu hồi 2 Thạch Quái** một lần. Ba hook (chớp + bầy bọ + phục kích trên cao) hội tụ.
- Hạ xong: gục, bầy bọ tan thành **sương đỏ**; cổng mở; lộ cầu thang **xuống hầm mộ / nội điện** (Ải 4).

**Outro**: *"Tiếng cười điên tắt lịm, bầy bọ rã thành máu đỏ thấm xuống đá. Trong tay Lữ Hành là trang nhật ký của Seward — 'Chủ Nhân' không còn là lời mê sảng. Dưới chân tháp, hầm mộ lâu đài há miệng chờ, và đâu đó trong bóng tối, ba Cô Dâu đang thức giấc."*

### 6.6 · Quái & nhật ký

- **Thạch Quái** *(mới)* — kế thừa `bat.gd` (bay/bổ-nhào/chết) + trạng thái **"đậu" tĩnh** ban đầu; art tượng đá hoàng tộc tím-xám, mắt đỏ.
- **Cuồng Đồ Ngục Tối** *(reskin `villager.gd`)* — kẻ-hầu hóa điên đi lảo đảo (windup→strike→recover), tái dùng gần nguyên khung Ải 1, đổi sprite tù nhân rách rưới. Rẻ công — đặt thưa ở Cảnh 2–3.
- **Nhật ký #7–9** (đặt như các ải trước):
  - `JOURNAL_WALL_1` — *"Lính Gác Cuối Cùng"*: người lính cuối bỏ vọng gác khi tường thành "bắt đầu thở".
  - `JOURNAL_WALL_2` — *"Kẻ Ăn Ruồi"*: lời đồn về tù nhân dưới ngục nuốt sống sinh vật.
  - `JOURNAL_SEWARD` — *Trích nhật ký Bác sĩ Seward*: chẩn đoán Renfield & câu "the Master is at hand" (do NPC Cảnh 3 trao, không nhặt ngoài map).

### 6.7 · Quyết định đã chốt ✅

- **Bảng màu**: **đen + tím thẫm hoàng tộc + đỏ huyết**, đuốc hổ phách là điểm ấm hiếm (chốt từ phiên 2026-05-31).
- **Hook #4**: **KHÔNG** mở năng lực mới — *tái dùng* Hóa Dơi + Móc Đu của Ải 2 làm chìa khóa địa hình (relic dự phòng đầu ải cho ai vào thẳng).
- **Boss Renfield**: nguy hiểm qua **bầy triệu hồi + thất thường**, không phải bruiser; tái dùng khung `first_tainted.gd` (cùng bộ pose key: dormant/rise/idle/walk/windup/roar/lunge/slam/pound/enrage/death).
- **Trạng thái mới**: **không** thêm debuff đóng băng/độc lâu dài — bầy bọ chỉ gây chip khi đứng trong, để dành cơ chế nặng hơn cho Ải 4+.

---

## 6b · Ải 4-6 — Sâu trong lâu đài (sketch)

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
- **Nhật ký nội dung**: localization keys `JOURNAL_LANG_1/2/3_TITLE/BODY` (Ải 1) trong [localization/strings.csv](../localization/strings.csv)
- **Cutscene Ải 1**: localization keys `CUT_AI1_INTRO_1..3`, `CUT_AI1_OUTRO_1..2`
- **Key Ải 2** *(đã thêm vào CSV)*: zone `ZONE_TREELINE / ZONE_PASS / ZONE_CAMP / ZONE_DEN`; cutscene `CUT_AI2_INTRO_1..3`, `CUT_AI2_OUTRO_1..2`; nhật ký `JOURNAL_PASS_1/2_TITLE/BODY`, `JOURNAL_HARKER_TITLE/BODY`; boss `BOSS_PALE_WARG`; NPC `NPC_SURVIVOR_*` (nhánh theo Huyết Nhiễm)
- **Key dự kiến Ải 3** *(thêm khi dựng)*: zone `ZONE_GATEHOUSE / ZONE_RAMPARTS / ZONE_CELLS / ZONE_BELFRY`; cutscene `CUT_AI3_INTRO_1..3`, `CUT_AI3_OUTRO_1..2`; nhật ký `JOURNAL_WALL_1/2_TITLE/BODY`, `JOURNAL_SEWARD_TITLE/BODY`; boss `BOSS_RENFIELD`; NPC `NPC_PRISONER_*` (nhánh theo Huyết Nhiễm); skill nhắc lại `SKILL_UNLOCK_BAT/GRAPPLE`; cờ boss `boss_renfield_defeated`

---

*Cập nhật theo từng ải. Cốt truyện chính (Ải 1) đã chốt & dựng; **Ải 2 "Đèo Huyết Tuyết" (§5) đã sản xuất & dựng xong**; **Ải 3 "Tường Thành Lâu Đài" (§6) đã có thiết kế chi tiết** — đang vào sản xuất. Ải 4–6 còn là sketch (§6b).*
