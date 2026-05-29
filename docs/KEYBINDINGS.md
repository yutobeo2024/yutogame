# Keybindings — Crimson Veil

> **Design**: Dead Cells-style. Mouse = combat (3 buttons), keyboard left hand = movement, keyboard right hand = 4 skill slots + 3 utility.

---

## 🎮 Layout chuẩn

### ⌨️ Tay trái — Movement & Mobility
| Action | Key |
|---|---|
| Move left | **A** / ← |
| Move right | **D** / → |
| Jump | **Space** / W / ↑ |
| **Glide (lượn cape)** | **Hold Space** khi đang rơi (vy > 80) |
| Dash (lướt máu) | **Shift** |
| Roll (lăn né) | **Ctrl** |

### 🖱️ Mouse — Combat (3 buttons)
| Action | Button |
|---|---|
| Light attack (combo) | **LMB** / J |
| Heavy attack (combo) | **RMB** / K |
| Parry / Block | **MMB** / H |

### 👉 Tay phải — Skill Slots (Dead Cells-style)
4 slot luôn-có-icon hiển thị dưới đáy màn hình:
| Slot | Action | Key |
|---|---|---|
| 1 | Lifesteal (hút máu) | **F** |
| 2 | Throw knife (ném dao) | **Q** |
| 3 | Crossbow (nỏ) | **E** |
| 4 | Blood Burst (đòn hắc ám) | **R** |

### 🦇 Skill phụ — transformation & utility
| Action | Key |
|---|---|
| Bat Form (hóa dơi) | **V** |
| Grapple (móc đu) | **G** |
| Interact (npc/cửa/sanctuary) | **T** |
| **Ultimate (Cây Nộ)** | **Y** |

---

## 🗺️ Bố cục bàn phím

```
[ Q ][ E ][ R ][ T ]      ← skill slots Q/E/R + interact
   ╲   ╲   ╲   ╲
   ném  nỏ  burst tương tác

[ A ][ S ][ D ][ F ][ G ][ H ][ J ][ K ]
  ←   ↓   →   ♥   🪝  🛡️  ⚔️  ⚔️H
move      hut  grap parry light heavy
                                (alts)

[ Z ][ X ][ C ][ V ][ B ][ N ][ M ]
                ╲
                bat form

[ Shift ][ Space ][ Ctrl ]
  dash    jump    roll

[ Y ] = Ultimate (Cây Nộ — đầy thanh nộ)
```

---

## 🎯 Logic phân bố

- **Tay trái** (A-D-S-Space-Shift-Ctrl): di chuyển + mobility — control giống mọi platformer chuẩn
- **Tay phải QER + F**: 4 skill slot luôn-có-icon dưới đáy (heal/throw/ranged/AOE)
- **Mouse 3 button**: combat trực tiếp — combo Light + Heavy + Parry
- **Phím trên cao (T/Y)**: utility & special — interact + ultimate
- **V/G**: transformation skill (bat / grapple) — ít dùng hơn nên đặt phím xa hơn

---

## 🎨 Controls HUD visual

Hiển thị 10 ô icon ở đáy màn hình (chia 3 nhóm):

```
┌──────────────────────────────────────────────────────────┐
│                                                          │
│                  Gameplay viewport                       │
│                                                          │
│                                                          │
│  [♥][🗡][🏹][💥]    [⇧][Ctrl][␣]    [LMB][RMB][MMB]      │
│   F  Q  E  R       dash roll jump    light heavy parry  │
└──────────────────────────────────────────────────────────┘
```

- **4 slot trái** (skill slots) — icon riêng + cooldown overlay đen mờ đếm ngược
- **3 slot giữa** (mobility) — chỉ key label, không icon
- **3 slot phải** (mouse combat) — chỉ key label

Code: [scripts/ui/controls_hud.gd](../scripts/ui/controls_hud.gd) + [scenes/ui/controls_hud.tscn](../scenes/ui/controls_hud.tscn)

## 📁 Art cần generate
4 icon vuông 64×64 cho 4 skill slot — xem prompt chi tiết ở [docs/PROMPTS_ICONS.md](PROMPTS_ICONS.md):
- `icon_lifesteal.png` (heart pierced)
- `icon_throw.png` (dagger in flight)
- `icon_crossbow.png` (hunter's crossbow)
- `icon_blood_burst.png` (radial blood starburst)

Khi 4 ảnh có ở `assets/concept/ui/` thì wire pipeline:
1. Process trắng-key, crop tight, resize 32×32 → `assets/sprites/ui/icon_*.png`
2. HUD đã load từ path → tự hiện icon
3. Cooldown overlay đã wire — đếm ngược thời gian theo `_lifesteal_cd`, `_ranged_cd`, `_ranged2_cd`, `_burst_cd`
