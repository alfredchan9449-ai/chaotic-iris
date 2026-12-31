# Chaotic Iris — Episode 1 demo

A playable 2D Godot 4 tactics demo of episode 1. Placeholder tiles and letter markers stand in for art. The battle map labels and game screens use Cinzel, with the SIL Open Font License in `fonts/OFL.txt`.

## Open and play

1. Install [Godot 4](https://godotengine.org/download) (4.4 or another 4.x build).
2. Open Godot, choose **Import**, and select this folder’s `project.godot`.
3. Press **Play** (F5). The main scene is `scenes/main.tscn`.

## How to play

1. The title screen shows **Chaotic Iris**, then **Start game**, **Load game**, and **Exit game**. Load game restores the last save. If there is no save, it says **No save yet.** Exit game quits.
2. Start a new game and read the intro.
3. After the intro, the choice reads **Would you**. **Stay in the dark** brings Feil. **Rush in and fight** brings Hectarra. The one not chosen never appears.
4. Place the party: click a name, then a numbered start slot. The bottom bar shows each name only. A placed name is grayed out. A retreated character stays grayed out until treated. Hover a name on the bottom bar to see that character's name, occupation, HP, STR, TAL, AGI, INT, DEF, WIL, INS, and attack. **Auto-place** is available. Starting enemies stay visible on their tiles while the party is placed. The map sits in the center. The right-hand panel shows the hovered character, with level instead of the map tile. Chapter 1 music loops from each chapter's deploy until that chapter's fight ends, for chapters 1 through 6. Title and intro stay silent. The rest station loops its own music until the player leaves. Chapter 2 starts with Bryon already on G2, and that tile does not move. The other party members are placed from the bottom bar onto the numbered start hexes, the same way as chapter 1.
5. In battle:
   - Click a blue unit, then a blue tile to move. A character who has moved or finished their action is grayed out and cannot move again that turn.
   - Click that unit's own hex to open the action menu without moving, so a character such as Resa can stay and cast Heal. After a move, the same popup opens. Clicking a nearby enemy also opens it. The popup sits beside the unit, to the right when there is room, otherwise to the left. The popup lists **Attack**, **Use skill**, **Use item**, **Defend**, and **Cancel movement**. Cancel movement undoes the move.
   - At the start of the player turn and the enemy turn, the map shows **Player's turn** or **Enemy's turn**.
   - The right-hand panel is a framed card. The top is always the moving player character. The bottom is the hovered enemy, heal target, or teammate. Stat labels match the rest-station party menu. Level is shown in place of the map tile.
   - Hover a hex with an enemy to light the hexes that enemy can attack after moving, using movement plus weapon range. The lights turn off when the hover leaves that enemy.
   - Hover a character before choosing Attack to see HP, STR, TAL, AGI, INT, DEF, WIL, INS, level, weapon, gear, raw attack, hit rate, crit rate, avoid, and an EXP bar. Raw attack is the character's own attack with gear and other bonuses, before any target defense. Magic damage dealers show magical raw attack.
   - The boss uses a gold frame and a short **BOSS** label.
   - **Attack**: hover a red enemy. The panel shows only HP, Attack, Hit, and Crit for both the character and the enemy. A `*` next to Attack means a follow-up is possible. Left click the enemy to start the attack. Two windows open: the player character on the left and the enemy on the right. Each window shows the name in the center, with room left for later art, then the level above HP as a bar, plus the weapon name, Attack, Hit, and Crit. Hit is the chance after the target's Avoid is already counted. The initiator attacks first. The attacker's frame crashes toward the other frame, then returns. A connecting sword, axe, lance, or mace hit then plays that weapon's hit sound. Water magic plays the water magic hit. Other magic schools, and Resa's unspecialized Magic spear, play no hit sound yet. The windows show Hit, or a fading **Dodged** when the attack misses. A landed hit that deals no damage shows **nullified**. A landed hit shrinks the target's HP bar. Follow-up needs the attacker to have higher AGI than the defender. Karl's follow-up is guaranteed when his AGI is higher. If follow-up damage is dealt, a second crash plays and the HP bar shrinks again for that hit. After a successful hit, the character's EXP bar grows on their fight window before Continue. After the first attack, retaliation starts automatically after 1 second. After the whole combat exchange, click **Continue**, or click the dimmed area outside the two fight windows. Clicking inside either window does not dismiss it. After Karl attacks, the enemy retaliates. When an enemy initiates, the target retaliates after.
   - A hit that does not kill grants 18 EXP. A kill grants only 36 EXP, or 80 EXP for a boss. Hit EXP is not added on top of kill EXP.
   - The boss does not move. The boss waits for characters to come to him.
   - When an enemy starts a fight, the map first shows that enemy move slowly toward the character. The combat window opens after that move.
   - **Use skill** opens usable skills. Hovering a skill target shows both sides' HP, Attack, Hit, and Crit, the same way Attack does. A sorcerer uses only equipped spells, up to 3. Resa starts with Heal and Magic spear. Mercy and Wisdom are passives. When a sorcerer heals, the target HP bar rises slowly and the healer EXP bar grows slowly. Archers, including Feil, start with Aimed shot: power +3, hit +10, follow-up damage possible, cooldown 2 turns. After the first promotion, an archer can learn another skill from a school.
   - **Use item** uses a potion, which restores 10 HP.
   - **Defend** is a stay-still action. Damage received −1.
   - **End Turn** starts the enemy phase.
   - If a playable character's HP falls to 0 or below, the fight shows **"<Name> has retreated"**. That character leaves the map and stays in the party.
6. EXP applies during the fight. After a successful hit, that character's EXP bar grows on the fight window. When a character reaches 100 EXP, they level up immediately. A small window shows HP, STR, TAL, AGI, INT, DEF, WIL, and INS, then each boosted stat gains +1 on the right, one stat at a time. The stat boost sound plays once as each +1 appears. After the stats are boosted, the level-up window stays open until Continue or a click outside the window. Clicking inside the window does not close it. After a fight, each character's EXP bar still fills as a recap.
7. After each chapter with a prize choice, the prizes sit in the center of the reward screen. Hover a prize to see the class it suits and the current party members who can equip it. After chapter 1 those prizes are Squire pants on the left, Squire pauldron in the middle, and Squire sash on the right. If Hectarra joined, Squire shield is also offered. Squire shield gives damage received −1 and Max HP +2. After chapter 2 the prizes are Squire gloves, Squire helmet, and Squire brooch.
8. After a chapter, use the rest station, then continue. Rest station music loops while that station is open, including Party, Shop, inventory, and school. Leaving the rest station stops it. The rest station shows GAEL, potions, and seeds of life in a framed panel at the top right. A new game starts with 2 seeds of life. Rest station buttons sit in a vertical column on the left. Party opens a center panel of characters. A retreated character's name box is red. Clicking it shows the usual info, and after the skills a **treat to recover** button spends 1 seed of life and 1000 gael. Hover a character to see HP, STR, TAL, AGI, INT, DEF, WIL, and INS in fixed columns. The same panel lists that character's active and passive skills, including class skills, by name. Hover a skill name to see its description. **Consume elixir** lists available elixirs. Hover an elixir to see its effect, click it to show **consume**, then click a party member at the top. Elixir of Power then asks STR+1 or INT+1. Click a sorcerer, then **Spell management**, to equip or unequip known spells, including Magic spear, Heal, and later school spells. A sorcerer can equip 3 spells. Empty slots stay visible so the 3-slot count is clear. If more members sit past the visible row, an arrow on the right pages to them. A left arrow returns to the earlier page. The right arrow is hidden when there is no further member. Hover the weapon or a gear piece for its stats. Gear is listed upper half, lower half, then accessory or helmet. An empty slot shows none. Hovering a gear piece also shows the two-piece and three-piece set bonuses, and a bonus lights up when it is active. A new game starts with 2000 gael. Killing a boss gives 2000 gael. The shop stays closed until after chapter 3. After chapter 3 the shop sells potions for 300 gael, Squire weapons, and Squire gear. Adventurer prices are 1.6 times the matching Squire price, rounded to the nearest 10, and Adventurer grade is listed after chapter 6. Essence stays grayed out. Equip inventory opens a center panel: click a character, then Equip or Unequip. The inventory panel shows that character's live HP, STR, TAL, AGI, INT, DEF, WIL, and INS, including gear and skill bonuses. The same weapon and gear hover prompts appear there. School and promotion shows the party in a center panel, with a **Back** button on the panel. Non-sorcerers are grayed out. The panel reads **Sorcerer can choose a school at level 3.** Hovering an element shows the spells she will learn. Each spell is labeled **damage spell**, **buff spell**, or **heal spell**. After Resa chooses a school, a window shows the new spell and its stats. Resa starts at level 1 with no school, holds the Squire spellbook, and knows Magic spear as an inborn skill, power 1. Recruitment is a player choice after chapter 3 and costs 1000 gael. The game saves at chapter start, fight start, and rest.

Tiles: `.` open, `*` tall obstacle (blocks move and sight), `#` short barricade (blocks move, shots pass). Treasures stay fixed.

## What is implemented

Chapters 1 through 6 use the locked maps, start slots, enemy tables, spawn turns, treasures, class stats, gear order (upper, lower, accessory or helmet), EXP, shop opening after chapter 3, rest, Essence unlock costs, and the chapter 6 reward of 7000 gael.

## Unset rules (stubs)

Attack uses the locked formula: physical is STR + weapon + gear + Essence bonus + other bonuses − enemy DEF − enemy damage-received reduction. Magical uses INT instead of STR and WIL instead of DEF. Gear STR, INT, DEF, and WIL already sit on the unit after pieces are applied.

The notes do not lock every combat formula. This demo uses temporary stubs so the fights can be played. The attack windows show Hit or a fading Dodged and the HP bars:

- Hit chance, crit chance, and crit multiplier
- Follow-up chance when Karl’s AGI rule does not apply
- How a level-up spends the locked growth rates. The demo rolls each stat against that character's growth rate and shows each +1 on the right of that stat.
- Enemy movement, facing, and enemy AI for regular enemies. The boss does not move.
- Rest HP recovery
- Chapter gael rewards other than the 2000 gael boss kill and the chapter 6 reward of 7000 gael
- Basic school spell power other than Blind and Cauldron
- Chapter 1 enemy levels

Do not treat those stubs as locked design.
