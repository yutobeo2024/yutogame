# -*- coding: utf-8 -*-
"""Đọc docx prompt → xuất file .md chia LÔ 10 prompt/lô để dán vào ChatGPT.
Mỗi lô: 1 khối copy-dán, đầu lô có Style Preamble + Negative áp cho cả 10 ảnh.
Chạy: python tools/make_chatgpt_batches.py
"""
import os, math, docx

SRC = os.path.join(os.path.dirname(__file__), "..", "docs", "CRIMSON_VEIL_Art_Prompts.docx")
OUT = os.path.join(os.path.dirname(__file__), "..", "docs", "CRIMSON_VEIL_Prompts_ChatGPT_batches.md")
SRC = os.path.abspath(SRC); OUT = os.path.abspath(OUT)

doc = docx.Document(SRC)
body = doc.element.body

P = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}p"
TBL = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}tbl"

def para_text(el):
    return docx.text.paragraph.Paragraph(el, doc)

def tbl_text(el):
    t = docx.table.Table(el, doc)
    return t.cell(0, 0).text.strip()

preamble = ""
negative = ""
prompts = []                # (section, name, prompt)
current_section = ""
current_name = ""
expect = None               # 'preamble' | 'negative' | 'prompt' | None

for el in body.iterchildren():
    if el.tag == P:
        p = para_text(el)
        style = p.style.name if p.style else ""
        txt = p.text.strip()
        if style == "Heading 1":
            current_section = txt
        elif style == "Heading 3":
            current_name = txt
            if "Style Preamble" in txt:
                expect = "preamble"
            elif "Negative Prompt" in txt:
                expect = "negative"
        elif txt.startswith("Prompt"):
            expect = "prompt"
    elif el.tag == TBL:
        if expect == "preamble":
            preamble = tbl_text(el); expect = None
        elif expect == "negative":
            negative = tbl_text(el); expect = None
        elif expect == "prompt":
            prompts.append((current_section, current_name, tbl_text(el))); expect = None

# --- chia lô 10 ---
BATCH = 10
n = len(prompts)
nb = math.ceil(n / BATCH)
lines = []
lines.append("# CRIMSON VEIL — Prompt ảnh chia LÔ cho ChatGPT")
lines.append("")
lines.append(f"Tổng cộng **{n} prompt**, chia **{nb} lô** (10 ảnh/lô — đúng khuyến cáo ChatGPT).")
lines.append("Cách dùng: copy NGUYÊN một khối 'LÔ x/N' bên dưới → dán vào ChatGPT → chờ nó tạo xong "
             "10 ảnh → sang lô kế. Style đã gắn sẵn đầu mỗi lô nên ảnh đồng nhất.")
lines.append("Mẹo: nếu ChatGPT dừng giữa chừng, gõ 'tiếp tục' để nó làm nốt các ảnh còn lại trong lô.")
lines.append("")
lines.append("---")
lines.append("")

for b in range(nb):
    chunk = prompts[b * BATCH:(b + 1) * BATCH]
    lines.append(f"## ====== LÔ {b+1}/{nb} — copy cả khối dưới đây ======")
    lines.append("")
    lines.append("```text")
    lines.append(f"Hãy tạo {len(chunk)} ảnh sprite/nghệ thuật game (lần lượt từng ảnh). "
                 "ÁP DỤNG phong cách chung sau cho MỌI ảnh trong danh sách:")
    lines.append("")
    lines.append("STYLE: " + preamble.strip())
    lines.append("")
    lines.append("TRÁNH (negative): " + negative.strip())
    lines.append("")
    lines.append("Với sprite nhân vật/quái/vũ khí: nền TRONG SUỐT, góc nhìn NGANG (side-view), "
                 "một chủ thể ở giữa. Danh sách ảnh:")
    lines.append("")
    for i, (sec, name, pr) in enumerate(chunk, 1):
        sec_short = sec.split("·")[-1].strip() if "·" in sec else sec
        lines.append(f"{i}) [{sec_short}] {name} — {pr.strip()}")
        lines.append("")
    lines.append("```")
    lines.append("")

with open(OUT, "w", encoding="utf-8") as f:
    f.write("\n".join(lines))

print("PROMPTS:", n, "| BATCHES:", nb)
print("SAVED:", OUT)
