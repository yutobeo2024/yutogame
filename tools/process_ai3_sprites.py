# -*- coding: utf-8 -*-
"""Xử lý art Ải 3 "Tường Thành Lâu Đài": concept/ -> sprites/.

Tái dùng kỹ thuật Ải 2 (process_ai2_sprites.py): ảnh nền phẳng (xám/tím) -> corner_key
flood-fill 4 góc; sprite 1-frame/pose -> chuẩn hoá cao 600 + poses.json (đúng format
villager.gd / first_tainted.gd / bat.gd). Boss Renfield 1 frame/pose (plain bg) qua
process_entity. Props là lưới 2x4 -> chia ô đều.

Chạy: python tools/process_ai3_sprites.py
"""
import os, json
import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
TARGET_SRC = 600.0
VIEW_H = 360


# ----------------------------------------------------------------- nền (key)
def corner_key(path, thresh=38):
    rgb = Image.open(path).convert("RGB")
    W, H = rgb.size
    sentinel = (255, 0, 255)
    for seed in [(1, 1), (W - 2, 1), (1, H - 2), (W - 2, H - 2)]:
        ImageDraw.floodfill(rgb, seed, sentinel, thresh=thresh)
    flat = np.array(rgb)
    rgba = np.array(Image.open(path).convert("RGBA"))
    bg = (flat[:, :, 0] == 255) & (flat[:, :, 1] == 0) & (flat[:, :, 2] == 255)
    rgba[:, :, 3] = np.where(bg, 0, rgba[:, :, 3])
    return rgba


def bbox(alpha):
    ys, xs = np.where(alpha > 16)
    if len(xs) == 0:
        return None
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def cut_single(src_path, dst_path, thresh=38):
    if not os.path.exists(src_path):
        return f"   MISSING {os.path.basename(src_path)}"
    a = corner_key(src_path, thresh)
    bb = bbox(a[:, :, 3])
    if bb is None:
        return f"   EMPTY {os.path.basename(src_path)}"
    crop = a[bb[1]:bb[3], bb[0]:bb[2], :]
    Image.fromarray(crop, "RGBA").save(dst_path)
    return f"   {os.path.basename(dst_path)} {crop.shape[1]}x{crop.shape[0]}"


def resize_h(src_path, dst_path, h=VIEW_H):
    if not os.path.exists(src_path):
        return f"   MISSING {os.path.basename(src_path)}"
    im = Image.open(src_path).convert("RGBA")
    scl = h / im.height
    im = im.resize((max(1, round(im.width * scl)), h), Image.LANCZOS)
    im.save(dst_path)
    return f"   {os.path.basename(dst_path)} {im.size}"


# ----------------------------------------------------------------- backgrounds
def do_backgrounds():
    src = os.path.join(ROOT, "assets/concept/environment")
    dst = os.path.join(ROOT, "assets/sprites/environment")
    os.makedirs(dst, exist_ok=True)
    out = []
    for s, d in [("env_bg_gatehouse.png", "bg_gatehouse.png"),
                 ("env_bg_ramparts.png", "bg_ramparts.png"),
                 ("env_bg_cells.png", "bg_cells.png"),
                 ("env_bg_belfry.png", "bg_belfry.png")]:
        out.append(resize_h(os.path.join(src, s), os.path.join(dst, d)))
    return out


# ----------------------------------------------------------------- sanctuary, npc, vfx
def do_singles():
    envsrc = os.path.join(ROOT, "assets/concept/environment")
    envdst = os.path.join(ROOT, "assets/sprites/environment")
    vfxsrc = os.path.join(ROOT, "assets/concept/vfx")
    vfxdst = os.path.join(ROOT, "assets/sprites/vfx")
    edst = os.path.join(ROOT, "assets/sprites/enemies")
    for d in (envdst, vfxdst, edst):
        os.makedirs(d, exist_ok=True)
    out = []
    out.append(cut_single(os.path.join(envsrc, "env_sanctuary_rampart.png"),
                           os.path.join(envdst, "sanctuary_rampart_cut.png")))
    out.append(cut_single(os.path.join(ROOT, "assets/concept/enemies/npc_prisoner_survivor.png"),
                           os.path.join(edst, "npc_prisoner.png")))
    # lightning overlay: giữ nguyên (overlay khổ màn), resize 360h
    out.append(resize_h(os.path.join(vfxsrc, "vfx_lightning_strobe.png"),
                         os.path.join(vfxdst, "lightning_strobe.png"), 360))
    out.append(cut_single(os.path.join(vfxsrc, "vfx_vermin_swarm.png"),
                           os.path.join(vfxdst, "vermin_swarm.png")))
    return out


# ----------------------------------------------------------------- props (lưới 2x4)
PROP_NAMES = ["prop_torch_cut.png", "prop_statue_cut.png", "prop_bars_cut.png",
              "prop_crate_cut.png", "prop_banner_cut.png", "prop_bell_cut.png",
              "prop_ironbarrel_cut.png", "prop_skulls_cut.png"]


def do_props(cols=4, rows=2):
    src = os.path.join(ROOT, "assets/concept/environment/env_props_castle.png")
    dst = os.path.join(ROOT, "assets/sprites/environment")
    if not os.path.exists(src):
        return ["   MISSING env_props_castle.png"]
    a = corner_key(src, thresh=42)
    H, W = a.shape[:2]
    cw, ch = W / cols, H / rows
    out = ["   props: grid %dx%d" % (rows, cols)]
    idx = 0
    for r in range(rows):
        for c in range(cols):
            if idx >= len(PROP_NAMES):
                break
            cell = a[int(r * ch):int((r + 1) * ch), int(c * cw):int((c + 1) * cw), :]
            bb = bbox(cell[:, :, 3])
            if bb is None:
                out.append(f"      {PROP_NAMES[idx]} EMPTY-CELL")
                idx += 1
                continue
            crop = cell[bb[1]:bb[3], bb[0]:bb[2], :]
            Image.fromarray(crop, "RGBA").save(os.path.join(dst, PROP_NAMES[idx]))
            out.append(f"      {PROP_NAMES[idx]} {crop.shape[1]}x{crop.shape[0]}")
            idx += 1
    return out


# ----------------------------------------------------------------- sprites + poses.json
def anchor_foot(arr):
    return round(arr.shape[1] / 2.0, 1), float(arr.shape[0])


def anchor_center(arr):
    return round(arr.shape[1] / 2.0, 1), round(arr.shape[0] / 2.0, 1)


def process_entity(name, src_dir, dst_rel, json_name, anchor, strips, thresh=38):
    src = os.path.join(ROOT, src_dir)
    dst = os.path.join(ROOT, dst_rel)
    os.makedirs(dst, exist_ok=True)
    poses = {}
    report = [f"[{name}] -> {dst_rel}"]
    for fname, key, fps, loop in strips:
        p = os.path.join(src, fname)
        if not os.path.exists(p):
            report.append(f"   MISSING {fname}")
            continue
        a = corner_key(p, thresh)
        bb = bbox(a[:, :, 3])
        if bb is None:
            report.append(f"   EMPTY {fname}")
            continue
        crop = a[bb[1]:bb[3], bb[0]:bb[2], :]
        norm = TARGET_SRC / crop.shape[0]
        im = Image.fromarray(crop, "RGBA").resize(
            (max(1, round(crop.shape[1] * norm)), max(1, round(crop.shape[0] * norm))),
            Image.LANCZOS)
        arr = np.array(im)
        ax, ay = (anchor_foot(arr) if anchor == "foot" else anchor_center(arr))
        out = f"{key}_0.png"
        im.save(os.path.join(dst, out))
        poses[key] = {"fps": fps, "loop": loop, "frames": [
            {"file": "res://%s/%s" % (dst_rel, out), "ax": ax, "ay": ay,
             "h": float(arr.shape[0]), "w": float(arr.shape[1])}]}
        report.append(f"   {key:10s} {arr.shape[1]}x{arr.shape[0]}")
    with open(os.path.join(dst, json_name), "w", encoding="utf-8") as f:
        json.dump({"poses": poses}, f, ensure_ascii=False, indent="\t")
    report.append("   keys: " + ", ".join(poses.keys()))
    return "\n".join(report)


# Boss Renfield: cùng bộ pose key như first_tainted/pale_warg (1 frame/pose, plain bg).
RENFIELD = [("renfield_dormant.png", "dormant", 2.0, False),
            ("renfield_rise.png", "rise", 3.5, False),
            ("renfield_idle.png", "idle", 3.0, True),
            ("renfield_walk.png", "walk", 7.0, True),
            ("renfield_windup.png", "windup", 1.0, False),
            ("renfield_roar.png", "roar", 4.0, False),
            ("renfield_lunge.png", "lunge", 10.0, False),
            ("renfield_slam.png", "slam", 12.0, False),
            ("renfield_pound.png", "pound", 10.0, False),
            ("renfield_enrage.png", "enrage", 4.0, False),
            ("renfield_death.png", "death", 6.0, False)]

# Thạch quái (reskin bat.gd): fly/swoop/death + perch (extra, vô hại nếu script bỏ qua).
GARGOYLE = [("gargoyle_perch.png", "perch", 2.0, False),
            ("gargoyle_fly.png", "fly", 12.0, True),
            ("gargoyle_swoop.png", "swoop", 10.0, False),
            ("gargoyle_death.png", "death", 6.0, False)]

# Cuồng đồ ngục tối (reskin villager.gd): idle/walk/windup/strike/death.
THRALL = [("thrall_idle.png", "idle", 3.0, True),
          ("thrall_walk.png", "walk", 7.0, True),
          ("thrall_windup.png", "windup", 1.0, False),
          ("thrall_strike.png", "strike", 10.0, False),
          ("thrall_death.png", "death", 6.0, False)]


def main():
    print("[backgrounds]"); print("\n".join(do_backgrounds()))
    print("[singles]"); print("\n".join(do_singles()))
    print("[props]"); print("\n".join(do_props()))
    print(process_entity("renfield", "assets/concept/bosses",
                         "assets/sprites/bosses/renfield", "renfield_poses.json", "foot", RENFIELD))
    print(process_entity("gargoyle", "assets/concept/enemies",
                         "assets/sprites/enemies/gargoyle", "gargoyle_poses.json", "center", GARGOYLE))
    print(process_entity("thrall", "assets/concept/enemies",
                         "assets/sprites/enemies/thrall", "thrall_poses.json", "foot", THRALL))


if __name__ == "__main__":
    main()
