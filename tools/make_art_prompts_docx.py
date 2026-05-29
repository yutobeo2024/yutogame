# -*- coding: utf-8 -*-
"""Sinh tài liệu .docx: bộ prompt ảnh cần tạo cho game Crimson Veil / Màn Huyết.
Chạy: python tools/make_art_prompts_docx.py
Xuất:  docs/CRIMSON_VEIL_Art_Prompts.docx
"""
import os
from docx import Document
from docx.shared import Pt, RGBColor, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

CRIMSON = RGBColor(0xB3, 0x12, 0x1F)
INK = RGBColor(0x1A, 0x16, 0x20)
GREY = RGBColor(0x55, 0x55, 0x60)

doc = Document()

# ---- base styles ----
normal = doc.styles["Normal"]
normal.font.name = "Calibri"
normal.font.size = Pt(10.5)

def shade(cell, hexcolor):
    tcPr = cell._tc.get_or_add_tcPr()
    sh = OxmlElement("w:shd")
    sh.set(qn("w:val"), "clear")
    sh.set(qn("w:color"), "auto")
    sh.set(qn("w:fill"), hexcolor)
    tcPr.append(sh)

def boxed(text, fill="F3E6E8", italic=False, mono=False):
    """Đoạn văn trong khung 1 ô (dùng cho preamble / prompt)."""
    t = doc.add_table(rows=1, cols=1)
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.style = "Table Grid"
    cell = t.cell(0, 0)
    shade(cell, fill)
    p = cell.paragraphs[0]
    run = p.add_run(text)
    run.italic = italic
    if mono:
        run.font.name = "Consolas"
        run.font.size = Pt(9.5)
    return t

def label_para(label, text, color=CRIMSON):
    p = doc.add_paragraph()
    r = p.add_run(label + " ")
    r.bold = True
    r.font.color.rgb = color
    p.add_run(text)
    return p

def asset(name, usage, prompt, frames=None, note=None):
    h = doc.add_heading(name, level=3)
    label_para("Dùng để:", usage)
    if frames:
        label_para("Khung hình / biến thể cần:", frames, color=GREY)
    if note:
        label_para("Ghi chú:", note, color=GREY)
    p = doc.add_paragraph()
    r = p.add_run("Prompt (tiếng Anh — dán vào trình tạo ảnh, NHỚ thêm Style Preamble ở đầu):")
    r.bold = True
    r.font.color.rgb = CRIMSON
    boxed(prompt, fill="EEF1F6", mono=True)
    doc.add_paragraph()

def section(title):
    doc.add_page_break()
    doc.add_heading(title, level=1)

# =====================================================================
# TRANG BÌA
# =====================================================================
title = doc.add_heading("CRIMSON VEIL — MÀN HUYẾT", level=0)
sub = doc.add_paragraph("Bộ Prompt Ảnh / Art Asset Brief")
sub.runs[0].font.size = Pt(16)
sub.runs[0].bold = True
sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
meta = doc.add_paragraph(
    "2D action-platformer Soulslike–Metroidvania · Gothic horror lấy bối cảnh tiểu thuyết "
    "Dracula (Bram Stoker, 1897 — phạm vi công cộng). Tài liệu liệt kê CHI TIẾT mọi hình ảnh "
    "cần tạo cho game cùng prompt sẵn sàng dùng: nhân vật, quái, boss, vũ khí, năng lực/VFX, "
    "môi trường, vật phẩm, giao diện (UI/HUD), tranh ending và ảnh marketing."
)
meta.alignment = WD_ALIGN_PARAGRAPH.CENTER

doc.add_paragraph()
warn = boxed(
    "⚠ BẢN QUYỀN: Chỉ dùng thiết kế GỐC. Cốt truyện/nhân vật Dracula của Stoker (1897) là phạm vi "
    "công cộng và được phép dùng (Dracula, Van Helsing, nhà Harker, Renfield, Ba Cô Dâu). TUYỆT ĐỐI "
    "KHÔNG sao chép tạo hình/nghệ thuật từ Castlevania (Konami), bất kỳ bộ phim nào, hay ảnh bìa hiện đại "
    "có bản quyền. Mọi prompt dưới đây đã viết theo hướng nguyên bản.",
    fill="F3E6E8", italic=True,
)

# =====================================================================
# CÁCH DÙNG
# =====================================================================
section("0 · Cách dùng tài liệu này")
doc.add_paragraph(
    "Mỗi mục có 3 phần: (a) Dùng để — vai trò trong game; (b) Khung hình/biến thể cần — số frame "
    "hoạt ảnh hoặc các biến thể; (c) Prompt tiếng Anh sẵn sàng dán vào trình tạo ảnh "
    "(Midjourney / DALL·E / Stable Diffusion…).",
)
doc.add_paragraph(
    "QUY TẮC VÀNG: trước MỖI prompt, dán 'Style Preamble' (Mục 1) để giữ phong cách đồng nhất. "
    "Sau prompt, có thể nối thêm 'Negative Prompt' (Mục 1) nếu trình tạo hỗ trợ.",
)
doc.add_paragraph(
    "Sprite nhân vật/quái: tạo NỀN TRONG SUỐT (PNG alpha), góc nhìn NGANG (side-view), mỗi tư thế là "
    "một ảnh riêng, nhân vật canh theo 'điểm chân' (đáy giữa) để khớp hệ neo chân trong code "
    "(poses.json). Vẽ ở độ phân giải cao (~2–4×) rồi thu nhỏ để giữ nét 'pixel HD'.",
)

# =====================================================================
# 1 · PHONG CÁCH CHUNG + KỸ THUẬT
# =====================================================================
section("1 · Phong cách chung, kỹ thuật & bảng màu")

doc.add_heading("Style Preamble (DÁN TRƯỚC MỖI PROMPT)", level=3)
boxed(
    "2D game sprite art for a Gothic-horror dark-fantasy action platformer set in a late-Victorian "
    "1897 world inspired by Bram Stoker's Dracula (public domain); high-resolution painterly pixel "
    "art (\"pixel HD\"), crisp readable silhouette, side-view orthographic for a 2D side-scroller, "
    "dramatic chiaroscuro lighting from the upper-left, moody volumetric fog; dark desaturated "
    "palette of void-black, charcoal, cold slate-blue and ash-grey, accented with vivid crimson "
    "blood-red and rare holy-gold; hand-painted texture, subtle film grain; fully transparent "
    "background (PNG with alpha), single subject centered, no baked ground shadow, no text, no "
    "watermark, no UI, no frame border; original concept, NOT imitating Castlevania, any film, or "
    "any modern copyrighted artwork. ",
    fill="EEF1F6", mono=True,
)

doc.add_heading("Negative Prompt (tùy trình tạo)", level=3)
boxed(
    "text, letters, watermark, signature, logo, UI, health bar, frame, border, modern clothing, "
    "guns, sci-fi, neon, cel-shaded anime, chibi, bright saturated cartoon, Castlevania, movie "
    "still, photo, 3D render, low-effort, extra limbs, blurry, jpeg artifacts, cropped",
    fill="F2F2F2", mono=True,
)

doc.add_heading("Thông số kỹ thuật", level=3)
for line in [
    "Độ phân giải nội bộ game: 640×360. Nhân vật cao ~50px trên màn; vẽ nguồn lớn (~512px) rồi thu nhỏ.",
    "Sprite: PNG nền trong suốt, mỗi frame một file, canh theo điểm chân (đáy-giữa).",
    "Bố cục thư mục: assets/sprites/{player,enemies,bosses,environment,vfx}, assets/ui, assets/fonts.",
    "Tile môi trường: vẽ dạng ô lát ghép liền mạch (seamless/tileable) khi có thể; bệ & nền riêng lớp.",
    "Parallax: 3 lớp (far/mid/near), mỗi lớp ảnh rộng có thể lặp ngang (tileable theo trục X).",
    "Game đã có outline-shader: art có thể KHÔNG cần viền đen, engine tự thêm khi cần.",
]:
    doc.add_paragraph(line, style="List Bullet")

doc.add_heading("Bảng màu chủ đạo (đưa mã HEX vào prompt nếu cần)", level=3)
pal = [
    ("Void Black — nền sâu", "#0D0A10"),
    ("Charcoal — bóng tối", "#1A1620"),
    ("Slate Blue — ánh đêm", "#2B3550"),
    ("Moonlight — sáng lạnh", "#9FB8D6"),
    ("Ash Grey — trung tính", "#8C8A99"),
    ("Bone / Parchment — giấy, xương", "#D8C9A0"),
    ("Crimson — Huyết Nhiễm (nhấn)", "#B3121F"),
    ("Blood Glow — máu rực", "#E01E2B"),
    ("Holy Gold — thánh khí", "#E8C46A"),
]
tbl = doc.add_table(rows=1, cols=2)
tbl.style = "Light Grid Accent 1"
tbl.cell(0, 0).paragraphs[0].add_run("Màu").bold = True
tbl.cell(0, 1).paragraphs[0].add_run("HEX").bold = True
for nm, hx in pal:
    row = tbl.add_row().cells
    row[0].text = nm
    row[1].text = hx

# =====================================================================
# 2 · NHÂN VẬT CHÍNH
# =====================================================================
section("2 · Nhân vật chính (Player)")
doc.add_paragraph(
    "Nhân vật do người chơi điều khiển: một thợ săn quái lang thang đã bị nhiễm 'Huyết Nhiễm' "
    "(Tainted Blood) — nửa người nửa ma cà rồng, giằng co giữa nhân tính và sức mạnh hắc ám. "
    "Thiết kế GỐC, không dựa theo nhân vật phim/game có bản quyền.",
)

asset(
    "Bảng thiết kế nhân vật (Character Design Sheet)",
    "Chốt tạo hình gốc trước khi vẽ hoạt ảnh; làm tham chiếu cho mọi frame sau.",
    "A full character turnaround sheet (front, 3/4, side, back) of an original protagonist: a lean, "
    "weather-worn monster hunter of ambiguous gender, late-20s, pale skin with faint blue-grey "
    "undertone; one eye a normal cold grey, the other faintly glowing crimson (mark of the taint). "
    "Hooded dark traveller's coat with a high collar and a frayed crimson-lined cape, layered leather "
    "armor and buckled straps, fingerless gloves, worn boots; a curved sabre at the hip. Tattered "
    "fabric edges, dried blood flecks. Neutral standing pose, soft studio lighting, multiple angles "
    "lined up on one sheet.",
    frames="1 sheet turnaround + 1 cận mặt (close-up chân dung).",
    note="Sau khi chốt, mọi prompt hoạt ảnh nên mô tả LẠI ngắn gọn tạo hình này để giữ nhất quán.",
)
asset(
    "Idle (đứng yên)",
    "Tư thế mặc định khi không di chuyển.",
    "Side-view full-body sprite of the hooded vampire-hunter protagonist standing idle, weight on "
    "back foot, sabre lowered, cape and coat-hem swaying gently in night wind, breathing calm, "
    "alert gaze. Centered, foot at bottom-center, transparent background.",
    frames="2–4 frame thở nhẹ (idle loop).",
)
asset(
    "Run (chạy)",
    "Di chuyển ngang chủ đạo; nhịp chân theo tốc độ.",
    "Side-view run cycle of the hooded protagonist sprinting, coat and cape billowing back, sabre "
    "held low, determined lean-forward posture, dust kicked from heels. Smooth athletic gait.",
    frames="8 frame chu kỳ chạy.",
)
asset(
    "Jump / Fall / Land (nhảy / rơi / tiếp đất)",
    "Nhảy 2 tầng, rơi, và khuỵu gối khi đáp.",
    "Side-view set of the protagonist: (1) jump launch crouch-then-extend, body stretched upward, "
    "cape snapping up; (2) apex/fall pose, arms out for balance, coat fluttering; (3) landing "
    "crouch absorbing impact, one hand near ground, dust puff. Three distinct poses.",
    frames="Jump 2f, Fall 1–2f, Land 1f (khuỵu gối).",
)
asset(
    "Wall-slide & Wall-jump (bám/bật tường)",
    "Bám trượt xuống tường rồi bật nhảy.",
    "Side-view of the protagonist clinging to a vertical wall, one hand and one boot braced against "
    "it, body angled, cape pressed flat, sliding down with friction sparks; plus a second pose "
    "kicking off the wall mid-leap.",
    frames="Wall-slide 1–2f + Wall-jump 1f.",
)
asset(
    "Attack combo (combo chém 3 nhát)",
    "Combo cận chiến chính bằng mã tấu (FR-1).",
    "Side-view 3-hit sabre combo of the hooded protagonist: nhát 1 — diagonal downward slash; nhát 2 "
    "— horizontal reverse slash; nhát 3 — heavy lunging thrust/spin finisher. Each pose shows a "
    "glowing crimson motion arc trailing the blade, dynamic weight and follow-through.",
    frames="attack1 (3–4f), attack2 (3–4f), attack3 (4–5f) — mỗi nhát một chuỗi.",
)
asset(
    "Dash — Lướt máu (Blood Dash)",
    "Năng lực ma cà rồng: lướt nhanh có i-frame, tăng Huyết Nhiễm.",
    "Side-view of the protagonist mid blood-dash: body dissolving into a streak of crimson mist and "
    "scattering bats/blood droplets, leaning into a horizontal lunge, ghosted afterimage in red. "
    "Fast, supernatural, weightless.",
    frames="2–3f (lao đi + tan thành sương máu).",
)
asset(
    "Roll (lăn né)",
    "Lăn tránh có i-frame (kỹ thuật con người, không tăng Huyết Nhiễm).",
    "Side-view tucked combat roll of the protagonist, coat and cape wrapping around the curled body "
    "as it rolls forward low to the ground, dust trail.",
    frames="4 frame chu kỳ lăn.",
)
asset(
    "Block / Parry — Đỡ đòn (MỚI)",
    "Thế thủ; parry đúng lúc chặn sạch + choáng địch + mở đòn phản công.",
    "Side-view of the protagonist in a tight defensive guard: sabre raised across the body, shoulder "
    "forward, knees bent, a faint translucent steel-blue ward/shield arc shimmering in front; plus a "
    "second 'perfect parry' pose with a bright cyan-white burst flaring out from the blade as it "
    "deflects a strike.",
    frames="Guard 1–2f + Parry-flash 1–2f (lóe sáng xanh).",
)
asset(
    "Lifesteal — Hút sinh lực",
    "Đổi sát thương lấy hồi máu; tăng Huyết Nhiễm.",
    "Side-view of the protagonist performing a vampiric lifesteal: lunging hand outstretched, a "
    "ribbon of glowing red blood-essence streaming from an unseen target into the hunter's chest, "
    "veins briefly glowing crimson, expression caught between hunger and restraint.",
    frames="2–3f.",
)
asset(
    "Hurt & Death (trúng đòn & gục ngã)",
    "Phản hồi khi bị đánh và khi hết máu.",
    "Side-view set: (1) hurt/flinch — body recoiling backward, head snapped aside, red impact "
    "flash; (2) death — collapsing to knees then onto the ground, sabre slipping from hand, cape "
    "settling, wisps of red mist rising.",
    frames="Hurt 1–2f, Death 3–5f (gục dần).",
)
asset(
    "Biến thể Huyết Nhiễm cao (Corruption variant)",
    "Khi Huyết Nhiễm lên cao, nhân vật ngả về hình hài hắc ám (phản hồi cơ chế lõi FR-3.3).",
    "An alternate 'high-corruption' version of the same protagonist: paler near-white skin with "
    "bulging crimson veins, both eyes glowing blood-red, claw-like fingertips, the crimson cape "
    "lining spreading like living shadow, faint floating blood motes. Same silhouette and outfit so "
    "it can be a recolor/overlay of the base sprite. Idle pose.",
    frames="Tối thiểu Idle; lý tưởng làm lớp overlay/đổi màu cho các frame chính.",
)

# =====================================================================
# 3 · QUÁI THƯỜNG
# =====================================================================
section("3 · Quái thường (Common Enemies)")
doc.add_paragraph(
    "Ải 1 cần Dân làng nhiễm độc và Dơi. Các ải sau bổ sung quái Carpathian/lâu đài (liệt kê sẵn "
    "để bạn vẽ dần). Tất cả side-view, nền trong suốt, mỗi tư thế một frame.",
)
asset(
    "Dân làng nhiễm độc (Tainted Villager) — Ải 1",
    "Quái cận chiến cơ bản; AI tuần tra → đuổi → bổ.",
    "Side-view sprite of a tainted Carpathian peasant, 1897 rural clothing (rough tunic, apron, "
    "wool trousers, clogs) torn and blood-stained; skin grey-veined, eyes solid crimson, mouth "
    "smeared dark, posture hunched and twitching, hands curled into claws or gripping a crude "
    "farming tool. Pitiable yet menacing.",
    frames="idle, walk (3–4f), windup (lấy đà), strike (bổ), recover, hurt, death (2f).",
)
asset(
    "Dơi nhiễm độc (Tainted Bat) — Ải 1",
    "Quái bay; lượn quanh tổ rồi bổ nhào player.",
    "Side-view sprite of a large corrupted bat, leathery tattered crimson-black wings, oversized "
    "fangs, glowing red eyes, wisps of blood-mist trailing the wingtips, gaunt body. Menacing but "
    "small (about the size of a cat).",
    frames="fly (4f vỗ cánh), swoop (bổ nhào, cánh cụp), hurt, death.",
)
asset(
    "Chó săn nhiễm độc (Tainted Hound) — quái mở rộng",
    "Quái 4 chân nhanh, lao cắn (ải đầu/giữa).",
    "Side-view sprite of a corrupted hunting hound, ribs showing, matted dark fur, crimson eyes, "
    "jaws dripping black ichor, hackles raised. Lean and fast.",
    frames="idle, run (6f), lunge-bite, hurt, death.",
)
asset(
    "Quạ dịch (Plague Crow) — quái bay mở rộng",
    "Quái bay nhỏ theo bầy, bổ nhanh.",
    "Side-view sprite of an unnaturally large black crow tainted by blood-plague, oily feathers with "
    "crimson sheen, milky red eyes, beak stained dark.",
    frames="fly (4f), dive-peck, death.",
)
asset(
    "Tử thi lâu đài (Castle Ghoul) — quái ải sau",
    "Quái cận chiến nặng ở khu lâu đài/hầm mộ.",
    "Side-view sprite of a shambling castle ghoul: a long-dead servant in rotted 1897 livery, "
    "exposed greyed flesh, crimson glow in hollow eyes, dragging one foot, clawed reach.",
    frames="idle, walk (4f), grab/strike, hurt, death.",
)

# =====================================================================
# 4 · BOSS
# =====================================================================
section("4 · Boss (mỗi ải một boss)")
doc.add_paragraph(
    "Boss to gấp ~2–3 lần nhân vật, cần nhiều frame telegraph rõ ràng (đặc trưng Soulslike). "
    "Ải 1 đã có trong game (placeholder). Các boss sau theo cốt Dracula công khai.",
)
asset(
    "Kẻ Nhiễm Đầu Tiên (The First Tainted) — Boss Ải 1",
    "Boss dạy chơi 2 pha; pha 2 'nổi điên' đỏ rực.",
    "Side-view sprite of a hulking boss: the first villager fully consumed by the Tainted Blood, now "
    "a towering bloated brute twice human height, skin split by glowing crimson veins, one arm "
    "swollen into a massive club-like limb, tattered peasant rags, blood weeping from cracks, face "
    "frozen in a serene unsettling smile. PHASE 2 variant: engorged further, radiating red light, "
    "blood aura, eyes like coals.",
    frames="idle, walk, windup (telegraph), slam (bổ trên đầu), lunge (lao húc), combo, ground-pound, "
           "phase-shift (gầm), pha-2 recolor các frame, death.",
)
asset(
    "Sói Trắng Khổng Lồ (Giant White Wolf) — Boss Ải 2 (Đèo Borgo)",
    "Boss thú nhanh, nhiều đòn vồ/lao.",
    "Side-view sprite of a colossal spectral white wolf, the size of a wagon, fur like frost and "
    "moonlight, crimson eyes, breath steaming, claws and fangs streaked with red; an air of ancient "
    "predatory intelligence. Carpathian-pass blizzard mood.",
    frames="idle, run, pounce, bite-combo, howl (buff), hurt, death.",
)
asset(
    "Renfield — Boss Ải 3 (Tường thành lâu đài)",
    "Boss người-cuồng, thất thường, gọi côn trùng (theo Stoker).",
    "Side-view sprite of Renfield as an original design: a gaunt, wild-eyed madman in a filthy "
    "1897 asylum gown, restraint straps hanging loose, fingers stained from devouring insects, a "
    "swarm of flies and spiders orbiting him, alternating between cringing and manic lunges. Tragic "
    "and unnerving — original interpretation, no film likeness.",
    frames="idle, scuttle, lunge, summon-swarm (telegraph), hurt, death.",
)
asset(
    "Cô Dâu Thứ Nhất (The First Bride) — Boss Ải 4 (Hầm mộ)",
    "Boss ma cà rồng nữ, nhanh nhẹn, hút máu.",
    "Side-view sprite of an original vampire bride: a pale aristocratic woman in a flowing, decayed "
    "Victorian burial gown of faded white and crimson, raven hair, elongated fangs, graceful "
    "predatory poise, claws, drifting slightly off the ground, blood-mist skirts.",
    frames="idle (lơ lửng), glide, claw-combo, blood-drain attack, teleport-mist, hurt, death.",
)
asset(
    "Song Đấu Hai Cô Dâu (Two Brides) — Boss Ải 5 (Thánh đường)",
    "Đấu 2 boss cùng lúc, phối đòn.",
    "Side-view duo of two more vampire brides, visually distinct from the first and each other "
    "(one fair with golden-touched gown, one dark-haired in deep crimson), elegant and lethal, "
    "mirrored combat poses suggesting tag-team attacks, cathedral of broken stained glass behind "
    "(transparent bg for the sprites themselves).",
    frames="Mỗi cô: idle, glide, combo, hỗ trợ (combo đôi), hurt, death.",
)
asset(
    "Dracula — Boss cuối Ải 6 (Vực Huyết / Ngai phòng)",
    "Boss cuối nhiều giai đoạn; quyết định ending.",
    "Side-view sprite of an original Count Dracula: a tall, gaunt, ancient nobleman in a high-"
    "collared black cloak lined with deep crimson, sharp aristocratic features, long white hair, "
    "clawed hands, regal and terrifying. PHASE 2: a monstrous bat-demon transformation — vast "
    "leathery wings, beast skull, body of writhing shadow and blood. PHASE 3: a towering ocean of "
    "blood given form, a colossal silhouette of pure crimson. Original design — NOT based on any "
    "film Dracula.",
    frames="P1: idle, cloak-swirl, blood-spear, summon-bats, teleport; P2: fly, dive, screech; "
           "P3: giant blood-form đòn diện rộng; mỗi pha có telegraph + death.",
)

# =====================================================================
# 5 · VŨ KHÍ
# =====================================================================
section("5 · Vũ khí (Weapons)")
doc.add_paragraph(
    "Mỗi vũ khí cần: (a) icon kho đồ/HUD (vuông, nền trong suốt), và (b) tùy chọn ảnh 'cầm trên tay' "
    "để khớp tư thế chém. Vũ khí con người làm GIẢM Huyết Nhiễm; vũ khí ma cà rồng làm TĂNG.",
)
asset(
    "Mã Tấu Cũ (Worn Sabre) — vũ khí khởi đầu",
    "Vũ khí cận chiến mặc định.",
    "Game inventory icon of a worn cavalry sabre, slightly curved single-edged blade nicked and "
    "tarnished, leather-wrapped grip, simple brass guard, faint old bloodstains; 3/4 angled icon, "
    "subtle rim light, transparent background, no text.",
    frames="1 icon (vuông) + 1 ảnh ngang cho frame chém (tùy chọn).",
)
asset(
    "Nhóm Roi (Whip)",
    "Vũ khí tầm trung, đánh vòng cung dài (FR-1.1).",
    "Game inventory icon of a long braided leather whip with a steel-weighted tip and a worn handle, "
    "coiled elegantly; transparent background. Plus a stretched 'cracked/extended' version showing "
    "the whip mid-snap as a crescent arc for the attack frame.",
    frames="1 icon cuộn + 1 ảnh roi vung (arc).",
)
asset(
    "Vũ khí nặng (Heavy — Đại Chùy / Lưỡi Hái Chiến)",
    "Đòn chậm, sát thương lớn (FR-1.1).",
    "Game inventory icon of a brutal heavy weapon — choose a massive iron war-mace OR a great "
    "war-scythe — crude, heavy, blood-darkened metal, wrapped haft; conveys weight and slow power; "
    "transparent background.",
    frames="1 icon (làm cả 2 biến thể nếu được).",
)
asset(
    "Nỏ (Crossbow) — tầm xa",
    "Bắn bolt tầm xa, hồi đạn (FR-1.2).",
    "Game inventory icon of an antique 1897 hunter's crossbow, dark wood stock, iron limbs, a "
    "loaded silver-tipped bolt, leather strap; transparent background. Plus a single bolt projectile "
    "sprite (silver tip, fletching, faint motion blur).",
    frames="1 icon nỏ + 1 sprite mũi tên (bolt).",
)
asset(
    "Dao ném (Throwing Knives) — tầm xa",
    "Phóng nhanh, đạn nhẹ (FR-1.2).",
    "Game icon of a set of three slim throwing knives, blackened steel, leather-bound handles, fanned "
    "out; plus a single in-flight knife projectile sprite with a faint spin/motion arc; transparent "
    "background.",
    frames="1 icon bộ dao + 1 sprite dao bay.",
)
asset(
    "Chai Nước Thánh (Holy Water Vial) — tầm xa",
    "Ném tạo vùng lửa thánh; GIẢM Huyết Nhiễm mạnh (FR-1.2).",
    "Game icon of a small corked glass vial of glowing holy water, holy-gold luminescence within, "
    "wax seal and a tiny cross etched on the glass; transparent background. Plus a 'shatter/holy "
    "flame burst' effect sprite (golden-white flames with faint sacred glow) for the impact.",
    frames="1 icon chai + 1 hiệu ứng lửa thánh khi vỡ.",
)
asset(
    "Icon nâng cấp & rune",
    "Hiển thị trong cây nâng cấp/kho rune (FR-5.3).",
    "A small set of 6–8 square game icons on transparent background, unified style: a whetstone "
    "(weapon level-up), a glowing crimson rune stone, a holy-gold rune stone, a vial of ichor, a "
    "blood-crystal, a tattered upgrade scroll. Cohesive, dark fantasy, subtle glow.",
    frames="6–8 icon nhỏ đồng bộ.",
)

# =====================================================================
# 6 · NĂNG LỰC & VFX
# =====================================================================
section("6 · Năng lực & Hiệu ứng (Abilities & VFX)")
doc.add_paragraph(
    "VFX nên vẽ trên nền trong suốt, dạng 'sprite sheet' hoặc vài frame liên tiếp để game phát "
    "tuần tự. Tông màu bám bảng màu (đỏ huyết / vàng thánh / xanh thép cho parry).",
)
asset(
    "Cung chém (Slash Arc)",
    "Vệt sáng theo lưỡi kiếm mỗi đòn chém.",
    "A set of crescent slash-arc effects on transparent background: thin curved swooshes of crimson "
    "and white light, motion-smeared, 3 variants (light quick, medium, heavy wide). Sprite-sheet of "
    "2–3 frames each fading out.",
    frames="3 biến thể × 2–3f.",
)
asset(
    "Tia chớp đòn trúng & máu bắn (Hit Spark & Blood Splatter)",
    "Phản hồi khi đòn trúng (kèm hitstop).",
    "Transparent-background impact VFX: (1) a sharp white-crimson hit spark/star burst; (2) a "
    "splatter of crimson blood droplets flying outward; small, punchy, a few frames dissipating.",
    frames="Spark 3f + Blood splatter 4f.",
)
asset(
    "Sương máu lướt (Blood Dash Trail)",
    "Vệt mờ khi lướt máu / né.",
    "A horizontal streak effect of crimson mist dissolving into tiny bats and blood motes, "
    "afterimage trail, fading tail; transparent background, side-view.",
    frames="3–4f tan dần.",
)
asset(
    "Khiên Parry (Parry Ward / Flash)",
    "Hiện vành khiên khi thủ; lóe sáng khi parry chuẩn (kỹ năng MỚI).",
    "Transparent-background effect: a translucent steel-blue circular ward/shield arc in front of the "
    "hero (held state), plus a brilliant cyan-white radial flash + expanding ring for the perfect "
    "parry moment (deflection burst).",
    frames="Ward 1–2f + Parry burst 3f (nở ra).",
)
asset(
    "Màn đỏ Huyết Nhiễm (Corruption Screen Overlay)",
    "Phủ toàn màn hình, đậm dần theo Huyết Nhiễm (NFR-5/FR-3.3).",
    "A full-screen 640x360 overlay texture: vignette of pulsing crimson at the edges, faint drifting "
    "blood motes and vein-like tendrils creeping inward, semi-transparent; provide 3 intensity "
    "levels (subtle / medium / heavy near-total red veil). Designed to be layered with additive/"
    "multiply blending.",
    frames="3 mức độ (nhẹ / vừa / nặng), tỉ lệ 640×360.",
)
asset(
    "Sóng xung kích & bụi (Shockwave & Dust)",
    "Sóng khi boss giậm đất; bụi khi chạy/đáp.",
    "Transparent-background VFX: (1) a low expanding ground shockwave ring of dust and crimson "
    "energy; (2) small dust puffs for running/landing. Side-view, a few frames expanding and "
    "fading.",
    frames="Shockwave 4f + Dust puff 3f.",
)
asset(
    "Hào quang Sanctuary (Sanctuary Glow)",
    "Ánh sáng dịu quanh điểm lưu/hồi.",
    "Transparent-background soft holy-gold light bloom with gently rising warm motes and a faint "
    "protective aura, calm and safe in mood; loopable shimmer.",
    frames="2–4f nhấp nháy dịu (loop).",
)

# =====================================================================
# 7 · MÔI TRƯỜNG
# =====================================================================
section("7 · Môi trường — Tileset, nền & prop")
doc.add_paragraph(
    "Ải 1 'Làng Biên Ải' là vertical slice ưu tiên. Vẽ tileset lát liền mạch + 3 lớp nền parallax + "
    "prop rời. Các ải sau cung cấp 'moodboard'/concept để mở rộng.",
)
asset(
    "Tileset Ải 1 — Làng Biên Ải (Gothic village)",
    "Đất, bệ đứng, vách, mép — ghép thành màn.",
    "A seamless 2D platformer tileset for a decaying 1897 Carpathian border village at night: "
    "cobblestone and frozen mud ground tiles with grass/snow edges, stone-block platform tiles, "
    "timber-and-plaster wall tiles, broken cobble edges and corner pieces; weathered, mossy, "
    "blood-darkened in places; dark slate-blue and charcoal palette with crimson accents; "
    "tileable, transparent where appropriate, laid out as a tile grid.",
    frames="1 bảng tile (ground/platform/wall + mép & góc).",
)
asset(
    "Nền parallax Ải 1 — Lớp XA (Far)",
    "Lớp nền xa nhất, cuộn chậm; lặp ngang.",
    "A wide horizontally-tileable parallax background layer, far distance: jagged Carpathian "
    "mountain peaks silhouetted against a cold moonlit night sky, a huge pale moon wreathed in "
    "thin cloud, faint stars, deep slate-blue to charcoal gradient; atmospheric, hazy, very dark.",
    frames="1 ảnh rộng (tileable trục X).",
)
asset(
    "Nền parallax Ải 1 — Lớp GIỮA (Mid)",
    "Rừng thông + bóng lâu đài; cuộn vừa.",
    "A horizontally-tileable mid parallax layer: a misty dense pine forest on rolling hills with, "
    "far off, the jagged silhouette of Dracula's castle on a crag, low ground fog, cold moonlight "
    "rim on the trees; muted blue-grey, eerie.",
    frames="1 ảnh rộng (tileable trục X).",
)
asset(
    "Nền parallax Ải 1 — Lớp GẦN (Near)",
    "Mái nhà/hàng rào làng; cuộn nhanh.",
    "A horizontally-tileable near parallax layer: the rooftops, leaning timber houses, fences and "
    "bare trees of a derelict village foreground, partly in shadow, a couple of dim lit windows in "
    "sickly amber, crows on a fence; darker and more detailed than mid layer.",
    frames="1 ảnh rộng (tileable trục X).",
)
asset(
    "Prop trang trí Ải 1",
    "Vật thể rời rải khắp màn (đã có placeholder).",
    "A set of standalone Gothic village prop sprites on transparent background, unified style, "
    "side-view: a gnarled dead tree, a leaning mossy gravestone, a broken wooden fence segment, an "
    "iron street lantern with dim flame, an old stone well, a wooden barrel, a hay cart, a "
    "wayside crucifix. Weathered, night-lit, crimson-tinged shadows.",
    frames="~8 prop rời.",
)
asset(
    "Sanctuary — Đền lưu/hồi sinh",
    "Điểm lưu game, hồi máu, thanh tẩy, gặp NPC (FR-4.1).",
    "A side-view sprite of an original wayside sanctuary shrine: a small weather-worn stone altar "
    "with a soft holy-gold flame in a brazier, a draped white cloth, melted candles, a simple "
    "cross and hanging lanterns, faint warm protective glow contrasting the cold night; safe, "
    "sacred, inviting. Transparent background.",
    frames="1 sprite + lớp 'glow' bật khi kích hoạt.",
)
for nm, usage, prompt in [
    ("Moodboard Ải 2 — Đèo Borgo & Rừng Carpathian",
     "Concept môi trường cho ải 2.",
     "Environment concept art (mood reference, not a sprite) of the Borgo Pass: a treacherous "
     "snow-blown mountain pass and dark Carpathian forest at night, frozen cliffs, twisted pines, "
     "a narrow road, distant wolves' eyes glowing, blizzard and moonlight, oppressive cold; dark "
     "palette with crimson accents."),
    ("Moodboard Ải 3 — Tường Thành Lâu Đài",
     "Concept môi trường cho ải 3.",
     "Environment concept art of the outer walls and ramparts of Dracula's castle: towering "
     "weathered stone battlements, gargoyles, iron gates, crumbling stairs, torch sconces with low "
     "flames, fog pooling below, a blood-red moon behind the spires."),
    ("Moodboard Ải 4 — Hầm Mộ & Nội Điện",
     "Concept môi trường cho ải 4.",
     "Environment concept art of the castle catacombs and inner halls: vaulted crypts, stacked "
     "coffins, cobwebbed chandeliers, dripping candles, faded portraits, dust and crimson "
     "moonlight through broken windows, claustrophobic and haunted."),
    ("Moodboard Ải 5 — Thánh Đường Ba Cô Dâu",
     "Concept môi trường cho ải 5.",
     "Environment concept art of a desecrated grand cathedral: shattered stained-glass windows "
     "bleeding red light, toppled pews, a profaned altar, vast columns, drifting petals and blood "
     "mist, beautiful and unholy."),
    ("Moodboard Ải 6 — Vực Huyết / Ngai Phòng",
     "Concept môi trường cho ải cuối.",
     "Environment concept art of the Crimson Abyss throne room: a colossal hall of black stone "
     "above an endless sea of churning blood, a towering throne of bone and iron, floating "
     "platforms, pillars of crimson light, apocalyptic and grand."),
]:
    asset(nm, usage, prompt, frames="1–2 ảnh concept (tham chiếu, vẽ tileset/nền sau).")

# =====================================================================
# 8 · VẬT PHẨM & THU THẬP
# =====================================================================
section("8 · Vật phẩm & Thu thập")
asset(
    "Trang nhật ký (Journal Page)",
    "Vật phẩm thu thập kể chuyện; đầu vào ending bí mật (FR-6.2) — đã có placeholder.",
    "A side-view sprite of a single aged parchment journal page on transparent background, edges "
    "burnt and torn, faded handwritten ink, a wax-seal fragment, a faint warm holy-gold glow "
    "around it so it reads as a collectible; floating slightly.",
    frames="1 sprite + lớp glow nhấp nháy.",
)
asset(
    "Tinh Huyết (Ichor pickup)",
    "Tiền tệ rơi ra khi diệt quái (FR-5.1).",
    "A small transparent-background pickup sprite of crystallized blood-essence 'Ichor': a glowing "
    "crimson droplet/shard hovering and pulsing with inner light, faint red sparks.",
    frames="2–4f nhấp nháy (loop) + biến thể cụm lớn.",
)
asset(
    "Cổng sương đỏ & Đòn bẩy đường tắt (Fog Gate & Shortcut Lever)",
    "Cổng chặn đấu trường boss; đòn bẩy mở đường tắt (FR-4.2).",
    "Transparent-background set: (1) a shimmering vertical 'fog gate' wall of dense crimson mist "
    "with faint runic glow (boss arena seal); (2) a rusted iron wall-lever/winch and a heavy "
    "iron-banded wooden door (shortcut), shown closed and open.",
    frames="Cổng sương 2–3f (cuộn) + đòn bẩy (2 trạng thái) + cửa (đóng/mở).",
)

# =====================================================================
# 9 · UI / HUD
# =====================================================================
section("9 · Giao diện (UI / HUD)")
doc.add_paragraph(
    "UI cần phong cách Gothic đồng bộ: khung kim loại/đá cũ, chữ serif cổ, nhấn đỏ huyết & vàng "
    "thánh. KHÔNG nhúng chữ vào ảnh (chữ do game render qua localization). Nền trong suốt cho khung.",
)
asset(
    "Khung HUD — Máu, Huyết Nhiễm, Tinh Huyết",
    "Thanh trạng thái góc màn (FR-7.1) — hiện đang là placeholder.",
    "A cohesive Gothic game HUD frame set on transparent background (no text): an ornate worn-metal "
    "health bar frame (fills crimson), a separate 'Tainted Blood' meter frame styled with "
    "vein/blood motifs (fills from grey to glowing crimson), and a small ichor-droplet counter "
    "icon. Dark iron filigree, subtle gold trim, fits a 640x360 screen (compact).",
    frames="Khung máu + khung Huyết Nhiễm + icon Tinh Huyết (rỗng để game đổ thanh).",
)
asset(
    "Thanh máu Boss",
    "Thanh máu lớn dưới đáy màn khi đánh boss (đã có bản đơn giản).",
    "A wide ornate boss health-bar frame on transparent background, no text: tarnished iron and "
    "bone filigree, a crimson fill area, small skull or crest at the ends; menacing, fits bottom-"
    "center of a 640x360 screen. Provide a phase-2 'enraged' variant with brighter red/gold trim.",
    frames="1 khung (rỗng) + biến thể pha-2.",
)
asset(
    "Bảng nhật ký (Journal Toast + Menu sưu tập)",
    "Toast khi nhặt + trang xem lại trong menu (FR-6.2/6.4).",
    "A Gothic parchment-and-iron UI panel on transparent background, no text: a small notification "
    "toast panel and a larger collection page styled like an aged book/ledger with a wax seal "
    "corner and ribbon bookmark; warm parchment fill, dark border filigree.",
    frames="1 panel toast nhỏ + 1 panel lớn (menu).",
)
asset(
    "Icon cây kỹ năng — 3 nhánh (Thợ Săn / Huyết Tộc / Sinh Tồn)",
    "Node kỹ năng trong cây nâng cấp (FR-5.2).",
    "A set of ~15 cohesive circular skill-node icons on transparent background for three branches: "
    "HUNTER (crossbow, holy cross, silver stake, trap, eagle eye), VAMPIRE (fangs, bat, blood "
    "claw, blood drain, mist form), SURVIVAL (heart/vitality, shield/parry, boot/agility, potion, "
    "resolve). Dark fantasy engraved-metal style, branch-tinted (steel-gold hunter, crimson "
    "vampire, bronze-green survival), locked vs unlocked variants.",
    frames="~15 icon + biến thể khóa/mở.",
)
asset(
    "Màn hình tựa game (Title Screen Background)",
    "Nền menu chính (FR-7.2).",
    "A moody Gothic title-screen key background (16:9), no text: the lone hooded hunter standing on "
    "a cliff before the distant blood-moonlit silhouette of Dracula's castle, crimson mist and "
    "crows, dramatic chiaroscuro, vast and ominous, space left in the upper area for a logo.",
    frames="1 ảnh 16:9 (chừa chỗ logo).",
)
asset(
    "Logo / Tên game (Title Treatment)",
    "Logo 'Crimson Veil / Màn Huyết' (FR-7.2).",
    "An original ornate game-logo lockup for the title 'CRIMSON VEIL' with subtitle 'Màn Huyết': "
    "Gothic blackletter-inspired but readable lettering carved from dark iron, a crimson veil/"
    "blood-drip motif threading through the letters, faint holy-gold edge light, transparent "
    "background. (Provide as art; final text can also be set in engine.)",
    frames="1 logo ngang + 1 biến thể dọc/đơn sắc.",
)
asset(
    "Thẻ ô lưu (Save Slot Card) & nút bấm",
    "Khung chọn slot lưu + nút menu (FR-7.2).",
    "Cohesive Gothic UI widgets on transparent background, no text: a save-slot card frame (aged "
    "parchment inset in dark iron, space for a thumbnail and stats), plus button frames in normal/"
    "hover/pressed states and a simple ornate cursor. Dark filigree, crimson highlight on hover.",
    frames="Thẻ slot + nút (3 trạng thái) + con trỏ.",
)
asset(
    "Bản đồ (Map Screen style)",
    "Phong cách bản đồ Metroidvania (FR-7.2).",
    "A hand-drawn Gothic map UI style frame on transparent background, no text: an aged cartographer "
    "look — parchment with ink room outlines, a wax-seal legend corner, iron frame; plus simple "
    "map marker icons (sanctuary, boss skull, shortcut, you-are-here, undiscovered fog).",
    frames="Khung bản đồ + ~5 icon đánh dấu.",
)

# =====================================================================
# 10 · TRANH ENDING
# =====================================================================
section("10 · Tranh kết game (Ending Splash Art)")
doc.add_paragraph("Ba ending phân nhánh ở chương cuối (FR-3.4 / FR-6.3). Mỗi ending một tranh lớn.")
asset(
    "Ending — Bình Minh (Dawn)",
    "Kết 'thanh tẩy': Huyết Nhiễm thấp, giữ nhân tính.",
    "A full ending splash illustration (16:9), no text: the hunter, taint cleansed, standing at "
    "dawn on a hill as the first warm sunlight breaks over the Carpathians, the castle crumbling in "
    "the distance, sabre lowered, a faint relieved exhale; hopeful warm light against the night, "
    "crimson receding to gold.",
)
asset(
    "Ending — Ngai Huyết (Crimson Throne)",
    "Kết 'sa ngã': Huyết Nhiễm cao, kế vị bóng tối.",
    "A full ending splash illustration (16:9), no text: the hunter fully consumed by the Tainted "
    "Blood, now a crimson-eyed vampire lord seated upon Dracula's throne of bone and iron above a "
    "sea of blood, cloak of living shadow, kneeling bats, triumphant and damned; oppressive red "
    "grandeur.",
)
asset(
    "Ending — Huyết Mạch Đứt Đoạn (The Severed Line, bí mật)",
    "Kết bí mật: 100% nhật ký + tha NPC + Huyết Nhiễm cân bằng.",
    "A full ending splash illustration (16:9), no text: the hunter shattering the bloodline curse "
    "itself — a great crimson chain/vein breaking apart into motes of light, the castle dissolving, "
    "the hunter walking away into a grey neutral dawn, neither fully cured nor fallen, bittersweet "
    "and quiet; balanced palette of ash, faint red and pale light.",
)

# ---- Mục lục cuối: checklist ----
section("Phụ lục · Checklist nhanh số lượng ảnh")
doc.add_paragraph(
    "Ước tính tối thiểu cho VERTICAL SLICE (Ải 1) — ưu tiên làm trước:",
)
for line in [
    "Player: 1 design sheet + ~13 bộ hoạt ảnh (idle/run/jump/fall/land/wallslide/attack×3/dash/roll/block/parry/lifesteal/hurt/death).",
    "Quái Ải 1: Dân làng (7 pose) + Dơi (4 pose).",
    "Boss Ải 1: Kẻ Nhiễm Đầu Tiên (~9 pose + biến thể pha 2).",
    "Vũ khí khởi đầu: Mã Tấu Cũ (icon).",
    "VFX: slash arc, hit spark, blood splatter, blood dash, parry flash, corruption overlay×3, shockwave, dust, sanctuary glow.",
    "Môi trường Ải 1: tileset + 3 lớp parallax + ~8 prop + Sanctuary.",
    "Vật phẩm: journal page, ichor, fog gate + lever.",
    "UI: khung HUD, thanh máu boss, journal panel, logo + title screen.",
]:
    doc.add_paragraph(line, style="List Bullet")
doc.add_paragraph(
    "Phần còn lại (vũ khí mở rộng, quái/boss/ải 2–6, cây kỹ năng đầy đủ, 3 tranh ending) làm dần "
    "theo lộ trình sản xuất chính (GĐ6 trong task.md).",
)

# ---- save ----
out_dir = os.path.join(os.path.dirname(__file__), "..", "docs")
out_dir = os.path.abspath(out_dir)
os.makedirs(out_dir, exist_ok=True)
out_path = os.path.join(out_dir, "CRIMSON_VEIL_Art_Prompts.docx")
doc.save(out_path)
print("SAVED:", out_path)
