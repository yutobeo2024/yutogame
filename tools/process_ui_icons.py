# -*- coding: utf-8 -*-
"""Xử lý 4 icon UI cho controls HUD (slot F/Q/E/R).
- White-key alpha (background trắng → trong suốt)
- Tight bbox crop
- Resize về 64x64 px (sprite hiển thị in-game)
- Xuất vào assets/sprites/ui/
Chạy: python tools/process_ui_icons.py
"""
import os
import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC = os.path.join(ROOT, "assets/concept/ui")
DST = os.path.join(ROOT, "assets/sprites/ui")
os.makedirs(DST, exist_ok=True)

WHITE = 240
TARGET = 64

ICONS = [
    "icon_lifesteal.png",
    "icon_throw.png",
    "icon_crossbow.png",
    "icon_blood_burst.png",
]

def process_menu_bg(name="menu_bg.png"):
    """Menu BG: copy nguyên ảnh sang sprites/ui (full-screen, không key/crop)."""
    src_path = os.path.join(SRC, name)
    if not os.path.exists(src_path):
        return f"  MISSING {name}"
    im = Image.open(src_path).convert("RGBA")
    im.save(os.path.join(DST, name))
    return f"  {name} -> {im.width}x{im.height} (no-key)"

def process_menu_title(name="menu_title.png"):
    """Menu title logo: white-key cho transparent overlay, tight crop, giữ aspect."""
    src_path = os.path.join(SRC, name)
    if not os.path.exists(src_path):
        return f"  MISSING {name}"
    im = Image.open(src_path).convert("RGBA")
    a = np.array(im)
    rgb = a[:, :, :3].astype(np.int32)
    bg = (rgb[:, :, 0] > WHITE) & (rgb[:, :, 1] > WHITE) & (rgb[:, :, 2] > WHITE)
    a[:, :, 3] = np.where(bg, 0, a[:, :, 3])
    # Tight bbox
    ys, xs = np.where(a[:, :, 3] > 16)
    if len(xs) == 0:
        return f"  EMPTY {name}"
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    cropped = a[y0:y1, x0:x1, :]
    Image.fromarray(cropped, "RGBA").save(os.path.join(DST, name))
    return f"  {name} -> {cropped.shape[1]}x{cropped.shape[0]} (white-keyed)"

def process(name):
    src_path = os.path.join(SRC, name)
    if not os.path.exists(src_path):
        return f"  MISSING {name}"
    im = Image.open(src_path).convert("RGBA")
    a = np.array(im)
    rgb = a[:, :, :3].astype(np.int32)
    bg = (rgb[:, :, 0] > WHITE) & (rgb[:, :, 1] > WHITE) & (rgb[:, :, 2] > WHITE)
    a[:, :, 3] = np.where(bg, 0, a[:, :, 3])
    # Tight bbox
    ys, xs = np.where(a[:, :, 3] > 16)
    if len(xs) == 0:
        return f"  EMPTY {name}"
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    cropped = a[y0:y1, x0:x1, :]
    # Resize to TARGET×TARGET fitting longest side, pad center
    im2 = Image.fromarray(cropped, "RGBA")
    longest = max(cropped.shape[0], cropped.shape[1])
    scale = TARGET / longest
    nw = max(1, round(cropped.shape[1] * scale))
    nh = max(1, round(cropped.shape[0] * scale))
    im2 = im2.resize((nw, nh), Image.LANCZOS)
    # Center pad to TARGET×TARGET
    canvas = Image.new("RGBA", (TARGET, TARGET), (0, 0, 0, 0))
    canvas.paste(im2, ((TARGET - nw) // 2, (TARGET - nh) // 2), im2)
    out = canvas.resize((TARGET, TARGET), Image.LANCZOS)
    out.save(os.path.join(DST, name))
    return f"  {name} -> {TARGET}x{TARGET}"

if __name__ == "__main__":
    print("=== UI ICONS ===")
    for n in ICONS:
        print(process(n))
    print("=== MENU ===")
    print(process_menu_bg())
    print(process_menu_title())
    print("DONE →", DST)
