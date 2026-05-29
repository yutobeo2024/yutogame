# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project status: pre-production

This repo currently contains **only the Game Design Document** ([CRIMSON_VEIL_Game_Design_Document.md](CRIMSON_VEIL_Game_Design_Document.md), written in Vietnamese). There is no Godot project, no source code, and no asset pipeline yet. The GDD is the single source of truth — read it before scaffolding anything, and treat its Section 12 (Kỹ thuật & chuẩn bị VS Code) as the spec for the initial project setup.

When asked to "start the project," scaffold the structure described below rather than inventing a different layout, and move the GDD into `docs/GDD.md`.

## What this game is (so design decisions stay consistent)

*Crimson Veil* (*Màn Huyết*) is a 2D action-platformer / Soulslike-Metroidvania: Dead Cells-style combat but **progress is never reset on death** (respawn at the nearest Sanctuary; maps are fixed and hand-designed, not roguelite-random). Three core systems define almost every gameplay decision:

- **Tainted Blood / Huyết Nhiễm** — a 0–100 corruption stat. Using vampire powers raises it; human weapons and Sanctuary rituals lower it. It simultaneously buffs dark powers, changes NPC/world reactions, tints the screen red, and **selects which of 3 endings the player gets**. Any feature touching combat, NPCs, environment, or story branching must account for it.
- **Sanctuary save/respawn** — save points that also heal, upgrade, purify corruption, and host NPCs. On death: common enemies respawn (Souls-style), but defeated bosses and opened shortcuts stay cleared. A save file records position, HP/resources, corruption level, story flags, collected journal pages, unlocked Sanctuaries/shortcuts, and skill tree.
- **Three endings** branch *only* in the final chapter; earlier "choices" change minor details (NPC dialogue, a few side rooms) so a single playthrough stays seamless.

## Planned engine and stack

- **Godot 4.x**, **GDScript** as the primary language. C# is acceptable only if explicitly chosen — Godot supports both, but default to GDScript per the GDD.
- **Git LFS** is mandatory for binary assets (`.png`, `.aseprite`, `.ogg`, `.wav`, `.mp3`) — see GDD §12.5 for the `.gitattributes` rules.
- External editor flow: code in VS Code (godot-tools extension), build/run from the Godot editor.

## Architecture conventions (from GDD §12.6 — follow these)

- **Autoload singletons** for global state: `GameManager` (game state), `SaveManager` (save file read/write), `AudioManager`, `CorruptionManager` (Tainted Blood). Live in `scripts/autoload/`.
- **Player uses a state machine**: Idle / Run / Jump / Attack / Dash / Hurt / Dead.
- **Data-driven content via custom `.tres` resources** — weapons and enemy stats are defined as Godot Resources in `resources/`, so new content is added without touching core code. Prefer extending a resource over hard-coding values.
- **Scene-per-entity composition** — each enemy, boss, and level is a self-contained scene that can be tested in isolation.

## Localization (decide once, enforce from the start)

Ships in **English + Vietnamese**. **Never hard-code display strings** — all player-facing text goes through localization CSV files in `localization/`. This applies from the very first UI element.

## Intended folder structure (GDD §12.3)

```
crimson-veil/
├── project.godot
├── docs/GDD.md
├── assets/        sprites/{player,enemies,bosses,environment,vfx}, audio/{music,sfx}, fonts, ui
├── scenes/        player, enemies, bosses, levels (one folder per "ải"/stage), ui, systems
├── scripts/       player, enemies, systems (combat, corruption, save), ui, autoload
├── resources/     .tres data: weapon stats, enemy stats
└── localization/  CSV for VI/EN
```

## Hard constraint: copyright

The game draws on **Bram Stoker's 1897 *Dracula*, which is public domain** — its plot, locations, and characters (Dracula, Van Helsing, the Harkers, Renfield, the three Brides) are free to use. **Do NOT** reproduce character designs, names, or art from any modern/copyrighted version: films, Konami's *Castlevania* IP, modern cover art, etc. Genre inspiration is fine; specific graphic/audio assets must be original. Flag any suggestion that would copy a non-public-domain source.
