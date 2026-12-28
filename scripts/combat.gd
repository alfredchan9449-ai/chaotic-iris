extends Node

## Combat math.
## Locked pieces used here: weapon power/hit/range/crit, DEF vs physical, WIL vs magic,
## class Precision/Wisdom/Resistance, gear hit/avoid/damage reduction, Dark miss 70%,
## Fading echo miss = original damage × hit rate, heal = 100% INT, follow-up 20% to 40%.
##
## UNSET and stubbed so the demo can be played:
## - Hit chance combination of weapon hit, TAL, AGI, INS, and avoid
## - Damage combination of STR/INT, weapon power, and DEF/WIL
## - Crit chance and crit multiplier
## - Follow-up chance when it is not guaranteed
## - Retaliation rules
## - Facing
## These stubs are labeled in the battle log.

const STUB_NOTE := "STUB combat math: notes do not lock hit, damage, crit, or follow-up formulas."


func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func hit_chance(attacker: Dictionary, defender: Dictionary, weapon_hit: int) -> int:
	# STUB: weapon hit + TAL + locked hit bonuses - defender AGI - locked avoid.
	var hit := weapon_hit + int(attacker["tal"]) + Catalog.hit_bonus(attacker)
	hit -= int(defender["agi"]) + Catalog.avoid_bonus(defender)
	return clampi(hit, 0, 100)


func crit_chance(attacker: Dictionary) -> int:
	# STUB: INS + locked crit bonuses. Crit multiplier is also unset; this demo uses 2x.
	return clampi(int(attacker["ins"]) + Catalog.crit_bonus(attacker), 0, 100)


func physical_damage(attacker: Dictionary, defender: Dictionary, power: int) -> int:
	var defense := int(defender["def"])
	if defender["class"] == "tank":
		if int(defender["def"]) <= int(defender["wil"]):
			defense += 1 + int(defender.get("promotions", 0))
	var dmg := int(attacker["str"]) + power - defense - Catalog.damage_reduction(defender)
	return maxi(0, dmg)


func magic_damage(attacker: Dictionary, defender: Dictionary, power: int) -> int:
	var resist := int(defender["wil"])
	if defender["class"] == "tank":
		if int(defender["wil"]) < int(defender["def"]):
			resist += 1 + int(defender.get("promotions", 0))
	var dmg := int(attacker["int"]) + power - resist - Catalog.damage_reduction(defender)
	if attacker.get("promoted", "") == "purifier" or attacker.get("type", "") == "purifier":
		dmg += 1
	if "wisdom" in attacker.get("essence_equipped", []):
		dmg += 2
	return maxi(0, dmg)


func heal_amount(healer: Dictionary) -> int:
	var amount := int(healer["int"])
	if healer["name"] == "Resa":
		amount = int(round(amount * 1.2))
	if "mercy" in healer.get("essence_equipped", []):
		amount = int(round(amount * 1.2))
	return amount


func preview(attacker: Dictionary, defender: Dictionary, spell: Dictionary = {}) -> Dictionary:
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	var hit_src := int(weapon["hit"])
	var power := int(weapon["power"])
	var magic: bool = weapon.get("magic", false) or attacker["class"] == "magic_tank"
	if not spell.is_empty():
		hit_src = int(spell.get("hit", hit_src))
		power = int(spell.get("power", power))
		magic = spell.get("kind", "") == "magic"
	var hit := hit_chance(attacker, defender, hit_src)
	var dmg := magic_damage(attacker, defender, power) if magic else physical_damage(attacker, defender, power)
	return {"hit": hit, "damage": dmg, "crit": crit_chance(attacker), "magic": magic, "stub": true}


func resolve_attack(attacker: Dictionary, defender: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var spell: Dictionary = opts.get("spell", {})
	var retaliate: bool = opts.get("retaliate", false)
	var from_behind: bool = opts.get("from_behind", false)
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	var preview_data := preview(attacker, defender, spell)
	var result := {
		"hit": false,
		"crit": false,
		"damage": 0,
		"follow_up": false,
		"follow_damage": 0,
		"healed": 0,
		"log": STUB_NOTE,
		"killed": false,
	}
	var roll := randi() % 100
	var connected := roll < int(preview_data["hit"])
	var fading: bool = weapon.get("fading_echo", false) and spell.is_empty()
	var dark_glance: bool = (not spell.is_empty() and spell.get("school", "") == "Dark" and not connected)
	if not connected and not fading and not dark_glance:
		result["log"] = "%s missed %s. Hit %d%% (STUB)." % [attacker["name"], defender["name"], preview_data["hit"]]
		return result
	result["hit"] = connected or fading or dark_glance
	var dmg := int(preview_data["damage"])
	if fading and not connected:
		dmg = int(round(float(dmg) * float(preview_data["hit"]) / 100.0))
	if dark_glance:
		dmg = int(round(float(dmg) * 0.7))
	if from_behind and attacker["class"] == "rogue":
		dmg += 2
	if attacker["name"] == "Ignar" and int(attacker["str"]) > int(defender["str"]):
		dmg += 3
	if attacker["name"] == "Loreina":
		var key: String = defender["id"]
		var prior := int(attacker.get("expose_hits", {}).get(key, 0))
		if prior > 0:
			dmg += 1
		attacker["expose_hits"][key] = prior + 1
	if attacker["name"] == "Norton" and not spell.is_empty() and spell.get("school", "") == "Fire":
		dmg += 1
	var crit_roll := randi() % 100
	if connected and crit_roll < int(preview_data["crit"]):
		result["crit"] = true
		dmg *= 2
		var mail_flat := 0
		var mail_pieces := 0
		for slot in defender["gear"]:
			if slot != "" and Catalog.armor.has(slot) and Catalog.armor[slot]["set"] == "mail":
				mail_pieces += 1
				mail_flat += absi(int(Catalog.armor[slot].get("crit_dmg", 0)))
		dmg = maxi(0, dmg - mail_flat)
		if mail_pieces >= 2:
			dmg = int(round(dmg * 0.85))
	if defender.get("guard_next", false):
		dmg = maxi(0, dmg - 2)
		defender["guard_next"] = false
	if "resilience" in defender.get("essence_equipped", []):
		dmg = maxi(0, dmg - 2)
	if int(defender.get("shield", 0)) > 0:
		var absorbed := mini(int(defender["shield"]), dmg)
		defender["shield"] = int(defender["shield"]) - absorbed
		dmg -= absorbed
	result["damage"] = dmg
	defender["hp"] = int(defender["hp"]) - dmg
	if attacker["class"] == "magic_tank" and weapon["kind"] == "mace":
		var drain := int(round(dmg * 0.5))
		attacker["hp"] = mini(int(attacker["max_hp"]), int(attacker["hp"]) + drain)
		result["healed"] = drain
	if attacker["class"] == "jockey" and result["hit"]:
		attacker["guard_next"] = true
	if weapon.get("bleed", false) or (attacker["name"] == "Norton" and not spell.is_empty() and spell.get("school", "") == "Fire"):
		defender["bleed"] = 2
	if not spell.is_empty() and spell.get("drain", false):
		attacker["hp"] = mini(int(attacker["max_hp"]), int(attacker["hp"]) + dmg)
	if not spell.is_empty() and int(spell.get("move_down", 0)) > 0:
		defender["move"] = maxi(1, int(defender["move"]) - int(spell["move_down"]))
	if "vengeance" in attacker.get("essence_equipped", []) and dmg > 0:
		attacker["hp"] = mini(int(attacker["max_hp"]), int(attacker["hp"]) + int(round(dmg * 0.15)))
	# Follow-up: Karl guaranteed if AGI higher. Otherwise STUB 30% chance and 30% damage, inside the locked 20-40 band.
	var can_follow := not retaliate
	if can_follow and int(defender["hp"]) > 0:
		var guaranteed: bool = attacker["name"] == "Karl" and int(attacker["agi"]) > int(defender["agi"])
		var follow_roll := guaranteed or (randi() % 100) < 30
		if follow_roll:
			var fdmg := int(round(float(dmg) * 0.3))
			if "spark" in attacker.get("essence_equipped", []):
				fdmg += 1
			if attacker["name"] == "Loreina":
				fdmg += 1
			result["follow_up"] = true
			result["follow_damage"] = fdmg
			defender["hp"] = int(defender["hp"]) - fdmg
	if int(defender["hp"]) <= 0:
		defender["hp"] = 0
		defender["alive"] = false
		result["killed"] = true
	var bits := "%s hit %s for %d" % [attacker["name"], defender["name"], result["damage"]]
	if result["crit"]:
		bits += " (crit STUB 2x)"
	if result["follow_up"]:
		bits += ", follow-up %d" % result["follow_damage"]
	if result["killed"]:
		bits += ", %s fell" % defender["name"]
	result["log"] = bits + ". Hit %d%% (STUB)." % preview_data["hit"]
	return result


func apply_end_action_bleed(unit: Dictionary) -> String:
	if int(unit.get("bleed", 0)) <= 0 or not unit.get("alive", true):
		return ""
	unit["hp"] = int(unit["hp"]) - 2
	unit["bleed"] = int(unit["bleed"]) - 1
	if int(unit["hp"]) <= 0:
		unit["hp"] = 0
		unit["alive"] = false
		return "%s died from bleed." % unit["name"]
	return "%s bleeds for 2 HP." % unit["name"]


func exp_for_hit(attacker_level: int, enemy_level: int, chapter: int) -> int:
	var amount := 18
	if attacker_level > enemy_level:
		amount -= 3 * (attacker_level - enemy_level)
	amount = maxi(5, amount)
	if chapter == 6:
		amount = int(round(amount * 0.8))
	return amount


func exp_for_kill(attacker_level: int, enemy_level: int, chapter: int, boss: bool) -> int:
	var amount := 80 if boss else 36
	if attacker_level > enemy_level:
		amount -= 5 * (attacker_level - enemy_level)
	amount = maxi(10, amount)
	if chapter == 6:
		amount = int(round(amount * 0.8))
	return amount


func grant_exp(unit: Dictionary, amount: int) -> Array:
	var notes: Array = []
	if unit["name"] == "Hectarra":
		amount = int(round(amount * 1.3))
	if "learning" in unit.get("essence_equipped", []):
		amount = int(round(amount * 1.15))
	unit["exp"] = int(unit["exp"]) + amount
	notes.append("%s gained %d EXP." % [unit["name"], amount])
	while int(unit["exp"]) >= 100:
		unit["exp"] = int(unit["exp"]) - 100
		unit["level"] = int(unit["level"]) + 1
		notes.append("%s reached level %d." % [unit["name"], unit["level"]])
		notes.append_array(level_up(unit))
	return notes


func level_up(unit: Dictionary) -> Array:
	# STUB: growth rates are locked, but the notes do not say how a level-up spends them.
	# This demo rolls each stat against its growth rate, Fire Emblem style.
	var notes: Array = ["STUB level-up: each stat rolls against its growth rate."]
	var gained: Array = []
	for i in Catalog.STAT_KEYS.size():
		var key: String = Catalog.STAT_KEYS[i]
		var rate := int(unit["growth"][i])
		var ups := 0
		while rate >= 100:
			ups += 1
			rate -= 100
		if (randi() % 100) < rate:
			ups += 1
		if ups > 0:
			if unit.has("base_stats"):
				unit["base_stats"][i] = int(unit["base_stats"][i]) + ups
			if key == "hp":
				unit["max_hp"] = int(unit["max_hp"]) + ups
				unit["hp"] = int(unit["hp"]) + ups
			else:
				unit[key] = int(unit[key]) + ups
			gained.append("%s+%d" % [key.to_upper(), ups])
	if gained.is_empty():
		notes.append("No stats rose.")
	else:
		notes.append("Gains: " + ", ".join(gained))
	return notes
