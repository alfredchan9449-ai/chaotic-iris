# Chaotic Iris — Episode 1 demo

A playable 2D Godot 4 tactics demo of episode 1. Placeholder tiles and letter markers stand in for art.

## Open and play

1. Install [Godot 4](https://godotengine.org/download) (4.4 or another 4.x build).
2. Open Godot, choose **Import**, and select this folder’s `project.godot`.
3. Press **Play** (F5). The main scene is `scenes/main.tscn`.

## How to play

1. Start a new game and read the intro.
2. Chapter 1 asks you to take **Hectarra** or **Feil**. The one not chosen never appears.
3. Place the party: click a name, then a numbered start slot. **Auto-place** is available.
4. In battle:
   - Click a blue unit.
   - Click a blue tile to move.
   - Click a red enemy in range to attack.
   - **Spell** casts a known attack spell. **Heal** is for sorcerers who know Heal.
   - **Potion** restores 10 HP.
   - **Wait** ends that unit’s action. **End Turn** starts the enemy phase.
5. After a chapter, use the rest station, then continue. Recruitment is a player choice after chapter 3 and costs 1000 gael.

Tiles: `.` open, `*` tall obstacle (blocks move and sight), `#` short barricade (blocks move, shots pass). Treasures stay fixed.

## What is implemented

Chapters 1 through 6 use the locked maps, start slots, enemy tables, spawn turns, treasures, class stats, gear order (upper, lower, accessory or helmet), EXP, shop opening after chapter 3, rest, Essence unlock costs, and the chapter 6 reward of 7000 gael.

## Unset rules (stubs)

The notes do not lock every combat formula. This demo labels those gaps in the battle log and uses temporary stubs so the fights can be played:

- Hit, damage, crit chance, and crit multiplier
- Follow-up chance when Karl’s AGI rule does not apply
- Level-up growth rolls
- Enemy movement, facing, retaliation, and enemy AI
- Rest HP recovery
- Starting gael and gael rewards before chapter 6
- Basic school spell power other than Blind and Cauldron
- Chapter 1 enemy levels
- Shield stats

Do not treat those stubs as locked design.
