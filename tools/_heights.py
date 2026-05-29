# -*- coding: utf-8 -*-
import os, json
from PIL import Image
DST = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "sprites", "player"))
for k in ["idle_0", "run_0", "attack_0", "jump_0", "dash_0", "roll_0", "parry_0", "hd_0"]:
    p = os.path.join(DST, k + ".png")
    if os.path.exists(p):
        w, h = Image.open(p).size
        print(f"{k:10s} {w} x {h}")
