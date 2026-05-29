# -*- coding: utf-8 -*-
import glob, os, re
from PIL import Image, ImageDraw
DST = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "sprites", "player"))
pat = re.compile(r"^(idle|run|attack|jump|dash|roll|parry|hd)_\d+\.png$")
files = sorted([f for f in glob.glob(os.path.join(DST, "*.png")) if pat.match(os.path.basename(f))])
cell = 120
cols = 8
rows = (len(files) + cols - 1) // cols
sheet = Image.new("RGBA", (cols * cell, rows * cell), (90, 90, 98, 255))
d = ImageDraw.Draw(sheet)
for i, f in enumerate(files):
    im = Image.open(f).convert("RGBA")
    s = min((cell - 16) / im.width, (cell - 24) / im.height)
    im2 = im.resize((max(1, int(im.width * s)), max(1, int(im.height * s))))
    x = (i % cols) * cell
    y = (i // cols) * cell
    sheet.alpha_composite(im2, (x + (cell - im2.width) // 2, y + (cell - im2.height) // 2))
    d.text((x + 3, y + 2), os.path.basename(f)[:15], fill=(255, 255, 255, 255))
out = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "_preview_frames.png"))
sheet.convert("RGB").save(out)
print("frames:", len(files), "->", out)
