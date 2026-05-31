# -*- coding: utf-8 -*-
"""Xử lý art Ải 2 "Đèo Huyết Tuyết": concept/ -> sprites/.

Khác Ải 1: ảnh AI nền KHÔNG trắng (xám/xanh nhạt) -> tách nền bằng FLOOD-FILL từ
4 góc (an toàn cho lông sói trắng, không nuốt nội dung sáng). Props là lưới 2x4
-> cắt bằng connected-components. Sprite 1-frame/pose -> chuẩn hoá cao 600 + poses.json
(đúng format villager.gd/first_tainted.gd/bat.gd đọc).

Chạy: python tools/process_ai2_sprites.py
"""
import os, json
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
TARGET_SRC = 600.0
VIEW_H = 360


# ----------------------------------------------------------------- nền (key)
def corner_key(path, thresh=36):
    """Tách nền phẳng: flood-fill từ 4 góc bằng màu sentinel rồi set alpha=0."""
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


def green_key(path, thresh=60):
    """Tách nền XANH CHROMA (#00FF00) + khử viền xanh (despill). Cho frame img2img boss."""
    rgb = Image.open(path).convert("RGB")
    W, H = rgb.size
    sentinel = (255, 0, 255)
    for seed in [(1, 1), (W - 2, 1), (1, H - 2), (W - 2, H - 2)]:
        ImageDraw.floodfill(rgb, seed, sentinel, thresh=thresh)
    flat = np.array(rgb)
    rgba = np.array(Image.open(path).convert("RGBA"))
    o = np.array(Image.open(path).convert("RGB")).astype(np.int32)
    bg = (flat[:, :, 0] == 255) & (flat[:, :, 1] == 0) & (flat[:, :, 2] == 255)
    greenish = (o[:, :, 1] > 150) & (o[:, :, 1] - o[:, :, 0] > 55) & (o[:, :, 1] - o[:, :, 2] > 55)
    rgba[:, :, 3] = np.where(bg | greenish, 0, rgba[:, :, 3])
    # despill viền xanh còn sót: kéo kênh G về mức R/B nếu lệch xanh.
    R = rgba[:, :, 0].astype(np.int32); G = rgba[:, :, 1].astype(np.int32); B = rgba[:, :, 2].astype(np.int32)
    vis = rgba[:, :, 3] > 0
    spill = vis & (G > (R + B) // 2 + 28)
    rgba[:, :, 1] = np.where(spill, np.minimum(G, (R + B) // 2 + 12), G).astype(np.uint8)
    return rgba


def bbox(alpha):
    ys, xs = np.where(alpha > 16)
    if len(xs) == 0:
        return None
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def cut_single(src_path, dst_path, thresh=36):
    a = corner_key(src_path, thresh)
    bb = bbox(a[:, :, 3])
    if bb is None:
        return f"   EMPTY {os.path.basename(src_path)}"
    crop = a[bb[1]:bb[3], bb[0]:bb[2], :]
    Image.fromarray(crop, "RGBA").save(dst_path)
    return f"   {os.path.basename(dst_path)} {crop.shape[1]}x{crop.shape[0]}"


# ----------------------------------------------------------------- backgrounds
def resize_h(src_path, dst_path, h=VIEW_H):
    im = Image.open(src_path).convert("RGBA")
    scl = h / im.height
    im = im.resize((max(1, round(im.width * scl)), h), Image.LANCZOS)
    im.save(dst_path)
    return f"   {os.path.basename(dst_path)} {im.size}"


def do_backgrounds():
    src = os.path.join(ROOT, "assets/concept/environment")
    dst = os.path.join(ROOT, "assets/sprites/environment")
    os.makedirs(dst, exist_ok=True)
    out = []
    for s, d in [("env_bg_treeline.png", "bg_treeline.png"),
                 ("env_bg_pass.png", "bg_pass.png"),
                 ("env_bg_camp.png", "bg_camp.png"),
                 ("env_bg_den.png", "bg_den.png"),
                 ("env_parallax_far_snow.png", "bg_far_snow_hd.png"),
                 ("env_parallax_mid_snow.png", "bg_mid_snow_hd.png"),
                 ("env_parallax_near_snow.png", "bg_near_snow_hd.png")]:
        p = os.path.join(src, s)
        if os.path.exists(p):
            out.append(resize_h(p, os.path.join(dst, d)))
    return out


# ----------------------------------------------------------------- sanctuary, vfx, icons
def do_singles():
    envsrc = os.path.join(ROOT, "assets/concept/environment")
    envdst = os.path.join(ROOT, "assets/sprites/environment")
    vfxsrc = os.path.join(ROOT, "assets/concept/vfx")
    vfxdst = os.path.join(ROOT, "assets/sprites/vfx")
    uisrc = os.path.join(ROOT, "assets/concept/ui")
    uidst = os.path.join(ROOT, "assets/sprites/ui")
    for d in (envdst, vfxdst, uidst):
        os.makedirs(d, exist_ok=True)
    out = []
    out.append(cut_single(os.path.join(envsrc, "env_sanctuary_pass.png"),
                           os.path.join(envdst, "sanctuary_pass_cut.png")))
    out.append(cut_single(os.path.join(vfxsrc, "vfx_ice_patch.png"),
                           os.path.join(vfxdst, "ice_patch.png")))
    out.append(cut_single(os.path.join(vfxsrc, "vfx_ice_breath_cone.png"),
                           os.path.join(vfxdst, "ice_breath_cone.png")))
    # whiteout: giữ nguyên (overlay), chỉ resize về khổ màn cho nhẹ
    p = os.path.join(vfxsrc, "vfx_blizzard_whiteout.png")
    if os.path.exists(p):
        out.append(resize_h(p, os.path.join(vfxdst, "blizzard_whiteout.png"), 360))
    # icons: giữ frame trang trí, resize 96x96
    for s, d in [("icon_bat_form.png", "icon_bat_form.png"),
                 ("icon_grapple.png", "icon_grapple.png")]:
        ps = os.path.join(uisrc, s)
        if os.path.exists(ps):
            im = Image.open(ps).convert("RGBA").resize((96, 96), Image.LANCZOS)
            im.save(os.path.join(uidst, d))
            out.append(f"   {d} 96x96")
    # NPC: tách nền + crop, dùng làm Sprite2D tĩnh
    npc = os.path.join(ROOT, "assets/concept/enemies/npc_survivor_missionary.png")
    npcdst_dir = os.path.join(ROOT, "assets/sprites/enemies")
    os.makedirs(npcdst_dir, exist_ok=True)
    out.append(cut_single(npc, os.path.join(npcdst_dir, "npc_survivor.png")))
    return out


# ----------------------------------------------------------------- props (lưới 2x4)
PROP_NAMES = ["prop_cross_cut.png", "prop_wagon_cut.png", "prop_gravestone_snow_cut.png",
              "prop_bones_cut.png", "prop_barrel_snow_cut.png", "prop_fence_snow_cut.png",
              "prop_watchtower_cut.png", "prop_stump_cut.png"]


def do_props(cols=4, rows=2):
    """Props là lưới 2x4 đều -> chia ô đều, bbox nội dung từng ô (gom prop nhiều mảnh)."""
    src = os.path.join(ROOT, "assets/concept/environment/env_props_snow.png")
    dst = os.path.join(ROOT, "assets/sprites/environment")
    a = corner_key(src, thresh=40)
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


def process_entity(name, src_dir, dst_rel, json_name, anchor, strips, thresh=36):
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


WOLF = [("wolf_idle.png", "idle", 3.0, False), ("wolf_walk.png", "walk", 7.0, True),
        ("wolf_windup.png", "windup", 1.0, False), ("wolf_lunge.png", "strike", 10.0, False),
        ("wolf_recover.png", "recover", 6.0, False), ("wolf_howl.png", "howl", 4.0, False),
        ("wolf_hurt.png", "hurt", 1.0, False), ("wolf_death.png", "death", 6.0, False)]

CROW =[("crow_fly.png", "fly", 12.0, True), ("crow_swoop.png", "swoop", 10.0, False),
        ("crow_death.png", "death", 6.0, False)]

# Boss Sói Trắng multi-frame: pose -> ([(file, is_green_bg)], fps, loop).
# idle/walk/windup nhiều frame (img2img nền xanh) cho mượt; còn lại 1 frame.
WARG_POSES = {
    "dormant": ([("warg_dormant.png", True)], 2.0, False),
    "rise":    ([("warg_rise.png", True)], 3.5, False),
    "idle":    ([("warg_idle_a.png", True), ("warg_idle_b.png", True), ("warg_idle_c.png", True)], 3.0, True),
    "walk":    ([("warg_walk_0.png", True), ("warg_walk_1.png", True), ("warg_walk_2.png", True), ("warg_walk_3.png", True)], 8.0, True),
    "windup":  ([("warg_windup_0.png", True), ("warg_windup_1.png", True)], 6.0, False),
    "roar":    ([("warg_roar.png", True)], 4.0, False),
    "lunge":   ([("warg_lunge.png", True)], 10.0, False),
    "slam":    ([("warg_lunge.png", True)], 12.0, False),
    "pound":   ([("warg_pound.png", True)], 10.0, False),
    "enrage":  ([("warg_enrage.png", True)], 4.0, False),
    "death":   ([("warg_death.png", True)], 6.0, False),
}


def _warg_crop(fname, is_green):
    p = os.path.join(ROOT, "assets/concept/bosses", fname)
    if not os.path.exists(p):
        return None
    a = green_key(p) if is_green else corner_key(p)
    bb = bbox(a[:, :, 3])
    return a[bb[1]:bb[3], bb[0]:bb[2], :] if bb else None


def do_pale_warg():
    """Multi-frame + SCALE CHUNG (theo idle đứng) → không giật cỡ giữa frame; neo chân."""
    dst_rel = "assets/sprites/bosses/pale_warg"
    dst = os.path.join(ROOT, dst_rel)
    os.makedirs(dst, exist_ok=True)
    for old in os.listdir(dst):                          # dọn frame cũ (single-frame)
        if old.endswith(".png"):
            os.remove(os.path.join(dst, old))
    poses = {}
    report = ["[pale_warg multiframe] -> " + dst_rel]
    for key, (frames, fps, loop) in WARG_POSES.items():
        out_frames = []
        for i, (fname, isg) in enumerate(frames):
            crop = _warg_crop(fname, isg)
            if crop is None:
                continue
            norm = TARGET_SRC / crop.shape[0]            # normalize TỪNG frame về cao 600 → cỡ nhất quán
            im = Image.fromarray(crop).resize(
                (max(1, round(crop.shape[1] * norm)), max(1, round(crop.shape[0] * norm))),
                Image.LANCZOS)
            arr = np.array(im)
            out = "%s_%d.png" % (key, i)
            im.save(os.path.join(dst, out))
            out_frames.append({"file": "res://%s/%s" % (dst_rel, out),
                               "ax": round(arr.shape[1] / 2.0, 1), "ay": float(arr.shape[0]),
                               "h": float(arr.shape[0]), "w": float(arr.shape[1])})
        poses[key] = {"fps": fps, "loop": loop, "frames": out_frames}
        report.append("   %-8s %df" % (key, len(out_frames)))
    with open(os.path.join(dst, "pale_warg_poses.json"), "w", encoding="utf-8") as f:
        json.dump({"poses": poses}, f, ensure_ascii=False, indent="\t")
    return "\n".join(report)


def main():
    print("[backgrounds]"); print("\n".join(do_backgrounds()))
    print("[singles]"); print("\n".join(do_singles()))
    print("[props]"); print("\n".join(do_props()))
    print(process_entity("wolf", "assets/concept/enemies",
                          "assets/sprites/enemies/wolf", "wolf_poses.json", "foot", WOLF))
    print(do_pale_warg())
    print(process_entity("crow", "assets/concept/enemies",
                          "assets/sprites/enemies/crow", "crow_poses.json", "center", CROW))


if __name__ == "__main__":
    main()
