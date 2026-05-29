a# Prompt ChatGPT — Skill Icons (4 ô slot dưới đáy màn hình)

> **Mục đích**: 4 icon vuông 64×64 px cho controls HUD (slot F / Q / E / R) — giống Dead Cells. Style đồng nhất, dễ phân biệt khi player liếc mắt nhanh.

---

## ⚠️ Style chung — bắt buộc cho cả 4 icon

Trong cùng 1 hội thoại ChatGPT, gửi câu mở đầu:

> *"I need 4 game skill icons for a 2D Soulslike — Crimson Veil. Each icon is a 64×64 pixel square with a SAME STYLE so they read as a set: dark gothic theme, deep crimson red + black + dirty gold palette, painterly stylized look (not photoreal, not flat vector). Subtle inner glow at center, slight wear texture, like medieval grimoire engravings carved in dark metal. All 4 icons on PURE WHITE BACKGROUND (#FFFFFF). I will request them one at a time. Confirm and I'll send Icon 1."*

Đợi confirm rồi paste từng prompt.

---

## 1. `icon_lifesteal.png` (F slot — hút máu)

```
Please generate ONE image: a single 64×64 pixel square game skill icon on PURE WHITE BACKGROUND (#FFFFFF), no text, no border, no key label.

Subject: a dark crimson HEART pierced by a curved fang/dagger. The heart is split open with a single drop of glowing red blood escaping downward. A subtle dark-gold rim frames the silhouette. A faint inner glow at the heart's center pulses warm crimson.

Style: dark gothic engraving inside dark metal, painterly stylized like medieval grimoire art. Palette: deep crimson red, near-black, dirty gold accents. NO bright pink, NO neon, NO photoreal blood.

Composition: subject occupies center 80% of frame, with comfortable white margin around. Readable at thumbnail size (must communicate "blood drain / lifesteal" at a glance).

Do NOT: add text, key label "F", border, scenery, character figures, multi-color rainbow effects.
```

---

## 2. `icon_throw.png` (Q slot — ném dao)

```
Please generate ONE image: a single 64×64 pixel square game skill icon on PURE WHITE BACKGROUND (#FFFFFF), no text, no border, no key label.

Subject: a curved THROWING DAGGER frozen in mid-air, blade pointing forward-up at a 30° angle, trailing 3 faint motion ghosts behind it (suggesting it just left the hand). Tip glints with a small white-silver highlight. A few tiny droplets of crimson trail from the blade's edge (subtle, not gore).

Style: SAME as the lifesteal icon — dark gothic engraving in dark metal, painterly stylized, palette: dark crimson, near-black, dirty gold accents. NO neon, NO chrome.

Composition: dagger diagonally across the center, occupies ~80% of frame, white margin. Readable at thumbnail size — must say "throw / projectile" instantly.

Do NOT: add text, key label, border, scenery, character figures, multiple weapons.
```

---

## 3. `icon_crossbow.png` (E slot — nỏ)

```
Please generate ONE image: a single 64×64 pixel square game skill icon on PURE WHITE BACKGROUND (#FFFFFF), no text, no border, no key label.

Subject: a small HUNTER'S CROSSBOW viewed head-on (3/4 angle), bolt loaded ready to fire, tip pointing forward-down-left. The crossbow body is dark stained wood with iron fittings. The bowstring is taut. A faint glowing white-blue spark near the trigger suggests "ready to fire". Optionally a small bolt fletching feather visible at the back.

Style: SAME as previous icons — dark gothic engraving in dark metal, painterly stylized, palette: dark crimson, near-black, dirty gold/iron accents. NO modern crossbow, NO scope, NO tactical look — this is a 19th century hunter's weapon.

Composition: crossbow occupies ~80% of frame center, white margin. Readable at thumbnail size — must say "crossbow / bolt".

Do NOT: add text, key label, border, scenery, character figures, modern firearms.
```

---

## 4. `icon_blood_burst.png` (R slot — đòn hắc ám)

```
Please generate ONE image: a single 64×64 pixel square game skill icon on PURE WHITE BACKGROUND (#FFFFFF), no text, no border, no key label.

Subject: a STARBURST of deep crimson BLOOD radiating outward from a central black point — like a small explosion frozen in time. The burst has 8 sharp angular slash-arc spikes radiating in all directions, with smaller secondary blood droplets between them. Center is darkest (near-black), edges fade to crimson.

Style: SAME as previous icons — dark gothic engraving in dark metal, painterly stylized, palette: dark crimson, near-black, dirty gold rim accents. NO neon, NO bright pink, NO fireball — this is a violent blood AOE, sharp and visceral.

Composition: starburst centered, occupies ~85% of frame, white margin. Readable at thumbnail size — must say "AOE blood burst / radial damage".

Do NOT: add text, key label, border, scenery, character figures, multiple bursts, soft cloud shapes.
```

---

## Sau khi generate xong 4 icon

1. Drop vào folder `assets/concept/ui/`:
   - `icon_lifesteal.png`
   - `icon_throw.png`
   - `icon_crossbow.png`
   - `icon_blood_burst.png`
2. Báo tôi "đã add" — tôi sẽ:
   - Process từng icon (white-key, crop tight, resize to 32×32 in-game) → `assets/sprites/ui/icon_*.png`
   - Wire vào `scripts/ui/controls_hud.gd` (đã sẵn sàng load từ path)
   - Verify --import + relaunch

---

## 📝 Checklist
| Hạng mục | Phải có |
|---|---|
| Style đồng nhất | dark gothic engraving, palette crimson/black/gold |
| Background | pure white #FFFFFF |
| Kích thước | 64×64 (sau resize sẽ thành 32×32 in-game) |
| Đọc được ở thumbnail | nhìn 0.5s biết là skill gì |
| KHÔNG text/border | clean icon thuần |
| Subject chiếm 80-85% khung | margin trắng quanh |

Sai style/palette → câu fix:
> *"The icon doesn't match the style of the previous ones — please regenerate keeping the same dark gothic engraving look, dark crimson + black + dirty gold palette, painterly stylized, all on pure white background. The 4 icons must read as a SET."*
