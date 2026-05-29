# -*- coding: utf-8 -*-
import os
from PIL import Image, ImageDraw
DST = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "sprites", "player"))
reps = ["idle_0", "run_0", "attack_0", "jump_1", "dash_0", "roll_0", "parry_0", "hd_0"]
cell = 200
cols = 4
rows = (len(reps) + cols - 1) // cols
sheet = Image.new("RGBA", (cols * cell, rows * cell), (200, 200, 205, 255))
d = ImageDraw.Draw(sheet)
for i, name in enumerate(reps):
    p = os.path.join(DST, name + ".png")
    if not os.path.exists(p):
        continue
    im = Image.open(p).convert("RGBA")
    s = min((cell - 20) / im.width, (cell - 40) / im.height)
    im2 = im.resize((max(1, int(im.width * s)), max(1, int(im.height * s))))
    x = (i % cols) * cell
    y = (i // cols) * cell
    sheet.alpha_composite(im2, (x + (cell - im2.width) // 2, y + (cell - im2.height) // 2 + 16))
    d.text((x + 6, y + 4), name, fill=(0, 0, 0, 255))
out = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "_facing.png"))
sheet.convert("RGB").save(out)
print("ok ->", out)
