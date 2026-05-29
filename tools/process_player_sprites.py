# -*- coding: utf-8 -*-
"""Xử lý các dải pose của player (từ AI) thành sprite frame dùng-trong-game.
- Tách nền trắng -> trong suốt
- Cắt mỗi dải thành N frame riêng (theo khoảng trắng; fallback chia đều)
- Neo 'điểm chân' (foot anchor): ax = tâm-x bàn chân, ay = đáy nội dung
- Lật ngang frame ATTACK cho cùng hướng (nhìn trái) với các pose khác
- Xuất frame vào assets/sprites/player/ + tạo poses.json
Chạy: python tools/process_player_sprites.py
"""
import os, json, glob
import numpy as np
from PIL import Image
from scipy.ndimage import label as cc_label

SRC = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "concept", "player"))
DST = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "sprites", "player"))
os.makedirs(DST, exist_ok=True)

# (file, key, n, flip, bg, trim_pct, common_floor)
# common_floor=True: chân tất cả frames đứng cùng đường-chân (cho ground anim — chân
# không chìm xuống đá khi đổi pose). False cho anim airborne (jump/wallslide/batform).
STRIPS = [
    # Chỉ idle vẽ quay PHẢI (làm ở bước đầu riêng) → lật về trái. Còn lại batch sau đều quay trái.
    ("player_idle.png",        "idle",   4, True,  "white", 0.0,  True),
    # Run: 12 file riêng (chuyển từ strip → multi-file để chân không bị bleed/cape lệch).
    (["player_run 1.png",  "player_run 2.png",  "player_run 3.png",  "player_run 4.png",
      "player_run 5.png",  "player_run 6.png",  "player_run 7.png",  "player_run 8.png",
      "player_run 9.png",  "player_run 10.png", "player_run 11.png", "player_run 12.png"],
                              "run",   12, False, "white", 0.0,  True),
    # Attack: 6 file riêng "player_attack 1.png"..."player_attack 6.png" để tránh
    # cắt sai (cape/sabre bleed giữa các frame). Processor sẽ load từng file.
    (["player_attack 1.png", "player_attack 2.png", "player_attack 3.png",
      "player_attack 4.png", "player_attack 5.png", "player_attack 6.png"],
                              "attack", 6, False, "white", 0.0,  True),
    # Heavy attack: 7 file. Heavy1 có 3 frame (1=windup, 7=strike mid, 2=aftermath).
    # Heavy2 (3,4) và Heavy3 (5,6) giữ 2 frame mỗi cái.
    (["player_heavy 1.png", "player_heavy 7.png", "player_heavy 2.png",
      "player_heavy 3.png", "player_heavy 4.png",
      "player_heavy 5.png", "player_heavy 6.png"],
                              "heavy",  7, False, "white", 0.0,  True),
    # Dash attacks: cú chém/đâm khi đang dash. 2 frame mỗi loại (windup → strike).
    # dash_light cần flip=True (AI vẽ ngược canonical → flip để khớp).
    (["player_dash_light 1.png", "player_dash_light 2.png"],
                              "dash_light",  2, True,  "white", 0.0,  True),
    (["player_dash_heavy 1.png", "player_dash_heavy 2.png"],
                              "dash_heavy",  2, False, "white", 0.0,  True),
    # Jump: 4 file riêng (airborne — không common floor, mỗi pose có vị trí tự do)
    (["player_jump 1.png", "player_jump 2.png", "player_jump 3.png", "player_jump 4.png"],
                              "jump",   4, False, "white", 0.0,  False),
    # Dash: 3 file riêng — lướt máu (vampire dash)
    (["player_dash 1.png", "player_dash 2.png", "player_dash 3.png"],
                              "dash",   3, False, "white", 0.0,  True),
    ("player_roll.png",        "roll",   4, False, "white", 0.0,  True),
    ("player_parry.png",       "parry",  3, False, "white", 0.0,  True),
    # Hurt/Death: 4 file riêng (1 hurt + 3 death frame).
    (["player_hurt_death 1.png", "player_hurt_death 2.png",
      "player_hurt_death 3.png", "player_hurt_death 4.png"],
                              "hd",     4, False, "white", 0.0,  True),
    # Pose 4 kỹ năng mới (batch sau, vẫn vẽ quay TRÁI).
    # Phi tiêu: 2 file riêng (1=windup, 2=release). multifile=True.
    (["player_throw 1.png", "player_throw 2.png"],
                               "throw",      2, False, "white", 0.0, True),
    # Throw combo (Slash & Toss): 3 file kết hợp light attack + throw.
    (["player_throw_combo 1.png", "player_throw_combo 2.png", "player_throw_combo 3.png"],
                               "throw_combo", 3, False, "white", 0.0, True),
    # Throw combo 2 (Double Toss): chain sau combo 1, rút knife thứ 2 từ belt + spin throw.
    (["player_throw_combo2 1.png", "player_throw_combo2 2.png", "player_throw_combo2 3.png"],
                               "throw_combo2", 3, False, "white", 0.0, True),
    ("player_crossbow.png",    "crossbow",   2, False, "white", 0.0, True),
    ("player_blood_burst.png", "burst",      3, False, "white", 0.0, True),
    ("player_bat_form.png",    "batform",    3, False, "white", 0.0, False),  # bay
    # Grapple: 2 file riêng (1=bắn móc, 2=bị kéo đu). multifile=True.
    (["player_grapple 1.png", "player_grapple 2.png"],
                               "grapple_t",  2, False, "white", 0.0, True),  # đu trên không
    # Glide: 3 file (deploy → mid → flap). Cape mở rộng như cánh dơi.
    # Source canonical (face nghiêng LEFT) → flip=False.
    (["player_glide 1.png", "player_glide 2.png", "player_glide 3.png"],
                               "glide",     3, False, "white", 0.0, True),
    # Bổ sung: pose hút máu + bám tường.
    ("player_lifesteal.png",   "lifesteal",  2, False, "white", 0.0, True),
    ("player_wallslide.png",   "wallslide",  1, False, "white", 0.0, False), # bám tường, không trên đất
    # Cực kỹ — Bình Minh trên nền trắng, Ngai Huyết trên nền đen.
    ("player_ult_dawn.png",    "ult_dawn",     3, False, "white", 0.0, True),
    ("player_ult_crimson.png", "ult_crimson",  3, False, "black", 0.0, True),
]

WHITE = 244        # ngưỡng nền trắng
BLACK = 24         # ngưỡng nền đen
TARGET_SRC = 600.0 # chiều cao chuẩn hoá mỗi frame strip (idle baseline)
# Body height reference — set sau khi xử lý idle. Mọi multifile dùng làm target
# để character body display SIZE bằng idle ở mọi pose. Xem docs/SCALE_RULES.md.
_IDLE_BODY_H = TARGET_SRC  # fallback nếu idle chưa process được

def load_rgba_keyed(path, bg="white"):
    im = Image.open(path).convert("RGBA")
    a = np.array(im)
    rgb = a[:, :, :3].astype(np.int32)
    if bg == "black":
        # nền = gần đen ở cả 3 kênh (cho ảnh ult_crimson vẽ trên nền đen).
        mask = (rgb[:, :, 0] < BLACK) & (rgb[:, :, 1] < BLACK) & (rgb[:, :, 2] < BLACK)
    else:
        # nền = gần trắng ở cả 3 kênh (mặc định).
        mask = (rgb[:, :, 0] > WHITE) & (rgb[:, :, 1] > WHITE) & (rgb[:, :, 2] > WHITE)
    a[:, :, 3] = np.where(mask, 0, a[:, :, 3])
    return a

def content_columns(alpha):
    H = alpha.shape[0]
    # Đếm pixel alpha cao (> 64 thay vì > 16) để bỏ qua anti-alias mờ ở rìa,
    # threshold cao hơn (3% chiều cao thay vì 0.4%) để stray pixel trong gap
    # không bị nhận diện là content → gap detection thành công thường xuyên hơn.
    col = (alpha > 64).sum(axis=0)
    thr = max(4, int(0.03 * H))
    return col > thr

def _find_runs(mask, gap_min, min_w):
    """Gom cột content thành các run, nối qua khe nhỏ < gap_min."""
    W = mask.shape[0]
    runs = []
    x = 0
    while x < W:
        if mask[x]:
            x0 = x
            while x < W and mask[x]:
                x += 1
            x1 = x
            if runs and x0 - runs[-1][1] < gap_min:
                runs[-1] = (runs[-1][0], x1)
            else:
                runs.append((x0, x1))
        else:
            x += 1
    return [r for r in runs if (r[1] - r[0]) >= min_w]

def segment(alpha, n_expected):
    W = alpha.shape[1]
    mask = content_columns(alpha)
    min_w = max(6, int(0.012 * W))
    # Thử nhiều ngưỡng gap từ rộng → hẹp; chọn cái cho ĐÚNG n_expected runs.
    # Cần thiết khi AI vẽ frame sát nhau (run cycle 12 frame), không có gap to để bắt.
    for gap_pct in [0.012, 0.008, 0.005, 0.003, 0.002]:
        gap_min = max(3, int(gap_pct * W))
        runs = _find_runs(mask, gap_min, min_w)
        if len(runs) == n_expected:
            # EXPAND mỗi slot ra ngoài (bằng alpha thấp) để bắt sabre/limb thin extending
            # khỏi body — content_columns ngưỡng cao có thể bỏ qua những phần đó.
            # Cap expansion tại MIDPOINT đến body kế bên để slots không chồng nhau quá.
            runs = _expand_slots(alpha, runs)
            return runs, "gaps@%.3f" % gap_pct
    # Fallback: chia đều theo bbox nội dung tổng (sẽ trim bleed sau ở process_strip).
    xs = np.where(mask)[0]
    if len(xs) == 0:
        return [(0, W)], "empty"
    lo, hi = xs.min(), xs.max() + 1
    step = (hi - lo) / n_expected
    return [(int(lo + i * step), int(lo + (i + 1) * step)) for i in range(n_expected)], "equal"

def _expand_slots(alpha, runs):
    """Dùng connected-components: mỗi sabre/cape extending CHỈ thuộc body nó kết nối
    vật lý. Sabre của frame N+1 extending vào gap KHÔNG dính vào slot N (không bleed).

    Cách làm:
    1. Label tất cả connected blobs theo alpha low-threshold (alpha > 16)
    2. Với mỗi body slot, tìm tất cả label IDs nằm TRONG slot đó
    3. Bbox của UNION những blob đó = bbox đúng của body + sabre của nó"""
    W = alpha.shape[1]
    mask = alpha > 16
    labels, _ = cc_label(mask)             # 4-connectivity (default)
    expanded = []
    for (x0, x1) in runs:
        # Tìm tất cả label IDs xuất hiện trong slot này (chiều dọc full, ngang x0..x1)
        slot_labels = np.unique(labels[:, x0:x1])
        slot_labels = slot_labels[slot_labels != 0]    # bỏ background (label 0)
        if len(slot_labels) == 0:
            expanded.append((x0, x1))
            continue
        # Bbox của tất cả pixels thuộc các labels này, TRÊN TOÀN ảnh
        # (sabre extending ra ngoài slot vẫn được capture vì label connected)
        belongs = np.isin(labels, slot_labels)
        xs = np.where(belongs.any(axis=0))[0]
        if len(xs) == 0:
            expanded.append((x0, x1))
        else:
            expanded.append((int(xs.min()), int(xs.max()) + 1))
    return expanded

def tight_bbox(alpha):
    ys, xs = np.where(alpha > 16)
    if len(xs) == 0:
        return None
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1

def foot_anchor(frame_alpha):
    """ax = tâm-x của ~18% hàng dưới cùng (bàn chân); ay = đáy."""
    h, w = frame_alpha.shape
    band = max(1, int(h * 0.18))
    sub = frame_alpha[h - band:h, :]
    ys, xs = np.where(sub > 16)
    ax = float(xs.mean()) if len(xs) else w / 2.0
    return round(ax, 1), float(h)

def _body_height(alpha, col_ratio=0.30):
    """Estimate BODY HEIGHT = MEDIAN column density of body columns.

    Rationale: for a character pose, body columns each contain ~body_height pixels
    of alpha. Median of body-col densities = typical body extent vertically. This is
    robust against:
    - Sabre extending horizontally (sabre cols have low density, excluded)
    - Cape extending up from head (only adds to SOME cols, median ignores outliers)
    - Empty top/bottom space (median = central tendency, not extremes)

    Algorithm:
    1. Find BODY columns: col_density >= max(15% of H, col_max × col_ratio)
    2. Return median col_density of body columns (= body height in pixels)"""
    H, W = alpha.shape
    mask = alpha > 16
    col_density = mask.sum(axis=0)
    col_max = int(col_density.max()) if col_density.size else 0
    if col_max == 0:
        return H
    col_thr = max(int(H * 0.15), int(col_max * col_ratio))
    body_cols_mask = col_density >= col_thr
    if not body_cols_mask.any():
        return H
    body_col_densities = col_density[body_cols_mask]
    # Median = typical body height per column. More stable than max/min.
    return int(np.median(body_col_densities))

def process_multifile(paths, flip, bg, common_floor):
    """Mỗi file = 1 frame riêng. Crop tight bbox cho display (giữ sabre/cape),
    nhưng normalize size theo BODY BBOX (loại thin extensions) → character body
    luôn cùng chiều cao display ở mọi pose, dù bbox tổng to nhỏ khác nhau."""
    frames = []
    for p in paths:
        if not os.path.exists(p):
            continue
        a = load_rgba_keyed(p, bg)
        bb = tight_bbox(a[:, :, 3])
        if bb is None:
            continue
        # Crop full bbox để KHÔNG cắt mất sabre/cape extensions
        c = a[bb[1]:bb[3], bb[0]:bb[2], :]
        if flip:
            c = c[:, ::-1, :]
        # Estimate body height (excluding thin sabre/cape extensions).
        # Target = _IDLE_BODY_H (set sau khi process idle) → character body display
        # SIZE bằng idle ở mọi pose. Xem docs/SCALE_RULES.md "rebalance khi thay ảnh".
        body_h = _body_height(c[:, :, 3], col_ratio=0.30)
        # Normalize: body height = _IDLE_BODY_H (idle baseline). ITERATIVE — detect
        # noise sau resize → lặp scaling đến khi body_h converge EXACTLY về target.
        # Đảm bảo character body HEIGHT của mọi pose = idle (không lệch 1-8% như trước).
        target = float(_IDLE_BODY_H)
        for _attempt in range(4):
            if body_h <= 0:
                break
            scale = target / float(body_h)
            if abs(scale - 1.0) < 0.005:    # đã match trong 0.5%, dừng
                break
            new_w = max(1, round(c.shape[1] * scale))
            new_h = max(1, round(c.shape[0] * scale))
            im = Image.fromarray(c, "RGBA").resize((new_w, new_h), Image.LANCZOS)
            c = np.array(im)
            body_h = _body_height(c[:, :, 3], col_ratio=0.30)
        ax, ay = foot_anchor(c[:, :, 3])
        frames.append((c, ax, ay))
    return frames, "multifile"

def process_strip(path, n, flip, bg="white", trim_pct=0.0, common_floor=True):
    """common_floor=True: dùng CÙNG đường-chân (gbot global) cho mọi frame trong dải.
    Lunge/attack/run sẽ có chân chạm đường đó nhất quán, body cao thấp tùy pose
    (KHÔNG bị chìm xuống đá do per-frame bbox lệch). Đặt False cho jump/wallslide
    vì pose airborne không có 'floor' cố định."""
    a = load_rgba_keyed(path, bg)
    runs, method = segment(a[:, :, 3], n)
    # Common vertical baseline: top = highest content overall, bot = lowest content overall.
    # Mọi frame sẽ crop theo (gtop..gbot) thay vì bbox riêng → body bobs nhưng chân
    # luôn ở đúng đường-chân chung.
    gtop, gbot = None, None
    if common_floor:
        gbb = tight_bbox(a[:, :, 3])
        if gbb is not None:
            gtop, gbot = gbb[1], gbb[3]
    frames = []
    for (x0, x1) in runs:
        seg = a[:, x0:x1, :].copy()
        # Equal-split fallback + trim_pct > 0: tắt alpha mỗi rìa để loại bỏ
        # cape/limb của frame kế bên bleed sang. Strip có sabre extended (attack)
        # cần trim_pct=0 để không cắt mũi kiếm.
        if method.startswith("equal") and trim_pct > 0.0:
            sw = seg.shape[1]
            trim = max(2, int(sw * trim_pct))
            seg[:, :trim, 3] = 0
            seg[:, -trim:, 3] = 0
        if common_floor and gtop is not None:
            # Dùng baseline chung — crop theo gtop..gbot rồi tight-bbox HORIZONTAL only.
            sub = seg[gtop:gbot, :, :]
            hbb = tight_bbox(sub[:, :, 3])
            if hbb is None:
                continue
            crop = sub[:, hbb[0]:hbb[2], :]
        else:
            bb = tight_bbox(seg[:, :, 3])
            if bb is None:
                continue
            cx0, cy0, cx1, cy1 = bb
            crop = seg[cy0:cy1, cx0:cx1, :]
        if flip:
            crop = crop[:, ::-1, :]
        ax, ay = foot_anchor(crop[:, :, 3])
        frames.append((crop, ax, ay))
    return frames, method

def main():
    global _IDLE_BODY_H
    poses = {}
    report = []
    saved = {}
    for fname, key, n, flip, bg, trim_pct, common_floor in STRIPS:
        # fname có thể là list (multi-file: từng frame 1 file riêng) hoặc str (strip).
        if isinstance(fname, list):
            paths = [os.path.join(SRC, f) for f in fname]
            missing = [f for f, p in zip(fname, paths) if not os.path.exists(p)]
            if missing:
                report.append(f"  MISSING (multifile) {missing}")
                continue
            frames, method = process_multifile(paths, flip, bg, common_floor)
        else:
            p = os.path.join(SRC, fname)
            if not os.path.exists(p):
                report.append(f"  MISSING {fname}")
                continue
            frames, method = process_strip(p, n, flip, bg, trim_pct, common_floor)
        # Strip mode: normalize cả dải về TARGET_SRC tall. Multifile mode đã normalize
        # per-frame về _IDLE_BODY_H body height, SKIP second normalize để không phá.
        if method == "multifile":
            norm = 1.0
        else:
            max_h = max((c.shape[0] for c, _, _ in frames), default=1)
            norm = TARGET_SRC / max_h
        fname_disp = fname if isinstance(fname, str) else f"[multifile x{len(fname)}]"
        report.append(f"  {key:8s} {fname_disp:24s} -> {len(frames)} frame ({method}), x{norm:.2f}")
        files = []
        for i, (crop, ax, ay) in enumerate(frames):
            im = Image.fromarray(crop, "RGBA")
            nw = max(1, round(crop.shape[1] * norm))
            nh = max(1, round(crop.shape[0] * norm))
            im = im.resize((nw, nh), Image.LANCZOS)
            arr = np.array(im)
            ax2, ay2 = foot_anchor(arr[:, :, 3])
            out = f"{key}_{i}.png"
            im.save(os.path.join(DST, out))
            files.append({"file": f"res://assets/sprites/player/{out}", "ax": ax2, "ay": ay2,
                          "h": float(nh), "w": float(nw)})
        saved[key] = files
        # SAU KHI process idle, lấy body_h của idle làm reference cho mọi multifile sau.
        # Idle là baseline — character body display size phải bằng idle ở mọi pose.
        if key == "idle" and files:
            first_idle = np.array(Image.open(os.path.join(DST, "idle_0.png")))
            _IDLE_BODY_H = float(_body_height(first_idle[:, :, 3], col_ratio=0.30))
            report.append(f"           IDLE BODY HEIGHT = {_IDLE_BODY_H:.0f} (reference cho multifile)")

    def frm(key, idxs):
        return [saved[key][i] for i in idxs if key in saved and i < len(saved[key])]

    # ---- map sang key mà player.gd dùng ----
    def pose(fps, loop, frames):
        return {"fps": fps, "loop": loop, "frames": frames}

    if "idle" in saved: poses["idle"] = pose(6.0, True, saved["idle"])
    if "run" in saved:  poses["run"] = pose(16.0, True, saved["run"])
    if "attack" in saved:
        af = saved["attack"]
        third = max(1, len(af) // 3)
        poses["attack1"] = pose(14.0, False, af[0:third])
        poses["attack2"] = pose(14.0, False, af[third:2*third])
        poses["attack3"] = pose(14.0, False, af[2*third:])
    if "heavy" in saved:
        hf = saved["heavy"]
        # Heavy chậm hơn — fps thấp hơn (8 thay vì 14)
        if len(hf) == 7:
            # 7 file: heavy1 có 3 frame (windup → strike → aftermath), heavy2/3 mỗi cái 2 frame.
            poses["heavy1"] = pose(8.0, False, hf[0:3])
            poses["heavy2"] = pose(8.0, False, hf[3:5])
            poses["heavy3"] = pose(8.0, False, hf[5:7])
        else:
            # Fallback: chia đều thành 3 phần (cấu hình cũ với 6 file).
            third_h = max(1, len(hf) // 3)
            poses["heavy1"] = pose(8.0, False, hf[0:third_h])
            poses["heavy2"] = pose(8.0, False, hf[third_h:2*third_h])
            poses["heavy3"] = pose(8.0, False, hf[2*third_h:])
    # Dash attack: 2 frame, fast snap (no loop). Mapping by code key.
    if "dash_light" in saved: poses["dash_light"] = pose(10.0, False, saved["dash_light"])
    if "dash_heavy" in saved: poses["dash_heavy"] = pose(6.0,  False, saved["dash_heavy"])
    if "jump" in saved:
        jf = saved["jump"]
        poses["jump"] = pose(10.0, False, jf[0:max(1, len(jf)-2)])
        poses["fall"] = pose(1.0, False, [jf[-2]] if len(jf) >= 2 else jf)
        poses["land"] = pose(1.0, False, [jf[-1]])
        # Wallslide: ưu tiên pose vẽ riêng; nếu chưa có thì tạm dùng frame fall.
        if "wallslide" in saved and saved["wallslide"]:
            poses["wallslide"] = pose(1.0, False, saved["wallslide"])
        else:
            poses["wallslide"] = pose(1.0, False, [jf[-2]] if len(jf) >= 2 else jf)
    if "dash" in saved:
        poses["dash"] = pose(12.0, False, [saved["dash"][0]])
    if "roll" in saved:
        poses["roll"] = pose(14.0, False, saved["roll"])
    if "parry" in saved:
        poses["block"] = pose(12.0, False, saved["parry"])
    if "hd" in saved:
        hd = saved["hd"]
        poses["hurt"] = pose(1.0, False, [hd[0]])
        poses["death"] = pose(6.0, False, hd[1:] if len(hd) > 1 else hd)
    # Pose kỹ năng mới.
    if "throw" in saved:     poses["throw"] = pose(11.0, False, saved["throw"])
    if "throw_combo" in saved: poses["throw_combo"] = pose(10.0, False, saved["throw_combo"])  # 3-frame chain
    if "throw_combo2" in saved: poses["throw_combo2"] = pose(10.0, False, saved["throw_combo2"])  # double toss
    if "crossbow" in saved:  poses["crossbow"] = pose(10.0, False, saved["crossbow"])
    if "burst" in saved:     poses["burst"] = pose(8.0, False, saved["burst"])
    if "batform" in saved:   poses["batform"] = pose(7.0, False, saved["batform"])
    if "grapple_t" in saved: poses["grapple_t"] = pose(10.0, False, saved["grapple_t"])
    if "glide" in saved:     poses["glide"] = pose(7.0, True, saved["glide"])    # loop 3-frame cape flap
    if "lifesteal" in saved: poses["lifesteal"] = pose(8.0, False, saved["lifesteal"])
    # Cực kỹ — Bình Minh / Ngai Huyết: 3 frame chậm vừa, không loop (cast một lần).
    if "ult_dawn" in saved:    poses["ult_dawn"] = pose(6.0, False, saved["ult_dawn"])
    if "ult_crimson" in saved: poses["ult_crimson"] = pose(6.0, False, saved["ult_crimson"])

    data = {"poses": poses}
    with open(os.path.join(DST, "poses.json"), "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent="\t")

    # ---- gợi ý GLOBAL_SCALE cho idle cao ~58px trên màn ----
    rec = ""
    if "idle" in saved and saved["idle"]:
        h_idle = saved["idle"][0]["h"]
        rec = round(58.0 / h_idle, 4)
    print("=== XỬ LÝ POSE PLAYER ===")
    print("\n".join(report))
    print("Keys:", ", ".join(sorted(poses.keys())))
    if rec:
        print("idle height(px):", saved["idle"][0]["h"], "-> GLOBAL_SCALE gợi ý:", rec)
    print("poses.json ->", os.path.join(DST, "poses.json"))

if __name__ == "__main__":
    main()
