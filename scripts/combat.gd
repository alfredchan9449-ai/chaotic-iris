extends Node

## Combat math.
## Locked by the play request:
## Physical attack = STR + weapon + gear + Essence bonus + other bonuses
##   - enemy DEF - enemy damage-received reduction.
## Magical attack uses INT instead of STR and WIL instead of DEF.
## A sorcerer normal attack still uses INT and WIL, then divides the result by 2, and is physical damage.
## Gear STR/INT/DEF/WIL already sit on the unit after Catalog applies pieces.
##
## UNSET and stubbed so the demo can be played:
## - Hit chance combination of weapon hit, TAL, AGI, INS, and avoid
## - Crit chance combination and crit multiplier
## - Follow-up chance when it is not guaranteed
## - Follow-up damage percent inside the locked 20-40 band
## - Facing
## Hit, crit, and follow-up chance remain stubs. The battle log shows the combat values only.


func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


const INS_FACTOR := 0.8
const HIGH_HIT_BONUS := 5


func raw_hit_rate(attacker: Dictionary, weapon_hit: int) -> int:
	# Weapon hit + TAL + locked hit bonuses. Not capped at 100, so avoid can still pull it down.
	return maxi(0, weapon_hit + int(attacker["tal"]) + Catalog.hit_bonus(attacker))


func hit_chance(attacker: Dictionary, defender: Dictionary, weapon_hit: int) -> int:
	# Final chance is raw hit minus the defender's avoid. Values above 100 stay above 100.
	# A final chance already above 75 gains 5, and the shown chance uses that same number.
	var hit := raw_hit_rate(attacker, weapon_hit) - avoid_rate(defender)
	hit = maxi(0, hit)
	if hit > 75:
		hit += HIGH_HIT_BONUS
	return hit


func crit_chance(attacker: Dictionary) -> int:
	# Crit uses INS. Hit and avoid do not. INS contributes at factor 0.8.
	var ins_part := int(round(float(attacker["ins"]) * INS_FACTOR))
	return clampi(ins_part + Catalog.crit_bonus(attacker), 0, 100)


func is_sorcerer_normal_attack(attacker: Dictionary, spell: Dictionary = {}) -> bool:
	return spell.is_empty() and str(attacker.get("class", "")) == "sorcerer"


func uses_magic_stats(attacker: Dictionary, spell: Dictionary = {}) -> bool:
	if not spell.is_empty():
		return spell.get("kind", "") == "magic"
	if is_sorcerer_normal_attack(attacker, spell):
		return true
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	return weapon.get("magic", false) or attacker["class"] == "magic_tank"


func is_magic_attack(attacker: Dictionary, spell: Dictionary = {}) -> bool:
	if is_sorcerer_normal_attack(attacker, spell):
		return false
	return uses_magic_stats(attacker, spell)


func skill_uses_weapon(spell: Dictionary) -> bool:
	return not spell.is_empty() and bool(spell.get("use_weapon_range", false) or spell.get("kind", "") == "physical")


func defense_value(defender: Dictionary, magic: bool) -> int:
	var defense := int(defender["wil"] if magic else defender["def"])
	if defender["class"] == "tank":
		var promotions := 1 + int(defender.get("promotions", 0))
		if magic:
			if int(defender["wil"]) < int(defender["def"]):
				defense += promotions
		elif int(defender["def"]) <= int(defender["wil"]):
			defense += promotions
	return defense


func essence_attack_bonus(attacker: Dictionary, magic: bool) -> int:
	var bonus := 0
	if magic and "wisdom" in attacker.get("essence_equipped", []):
		bonus += 2
	return bonus


func other_attack_bonus(attacker: Dictionary, defender: Dictionary, opts: Dictionary) -> int:
	var bonus := 0
	var spell: Dictionary = opts.get("spell", {})
	var from_behind: bool = opts.get("from_behind", false)
	var retaliate: bool = opts.get("retaliate", false)
	if from_behind and attacker["class"] == "rogue":
		bonus += 2
		if attacker.get("promoted", "") == "assassin":
			bonus += 2
	if attacker["name"] == "Ignar" and int(attacker["str"]) > int(defender["str"]):
		bonus += 3 + int(attacker.get("promotions", 0))
	if attacker["name"] == "Loreina":
		var key: String = defender["id"]
		if int(attacker.get("expose_hits", {}).get(key, 0)) > 0:
			bonus += 1
	if attacker["name"] == "Norton" and not spell.is_empty() and spell.get("school", "") == "Fire":
		bonus += 1
	if attacker.get("promoted", "") == "sentinel" and Catalog.weapon_of(attacker)["kind"] == "mace":
		bonus += 2
	if attacker.get("promoted", "") == "purifier" or attacker.get("type", "") == "purifier":
		if uses_magic_stats(attacker, spell):
			bonus += 1
	if attacker.get("promoted", "") == "knight" and int(opts.get("adjacent_allies", 0)) > 0:
		bonus += 2
	if attacker.get("promoted", "") == "hussar" and not retaliate:
		bonus += 1
	return bonus


func damage_received_reduction(defender: Dictionary, opts: Dictionary = {}) -> int:
	var reduction := Catalog.damage_reduction(defender)
	if defender.get("guard_next", false):
		reduction += 2
	if defender.get("defending", false):
		reduction += 1
	if "resilience" in defender.get("essence_equipped", []):
		reduction += 2
	if defender.get("promoted", "") == "knight" and int(opts.get("defender_adjacent_enemies", 0)) >= 2:
		reduction += 2
	return reduction


func mace_drain_ratio(unit: Dictionary) -> float:
	var promotions := int(unit.get("promotions", 0))
	if promotions >= 2:
		return 0.30
	if promotions >= 1:
		return 0.25
	return 0.20


func skill_power(unit: Dictionary, spell: Dictionary) -> int:
	var weapon: Dictionary = Catalog.weapon_of(unit)
	if spell.is_empty():
		return int(weapon["power"])
	if spell.has("power_bonus"):
		return int(weapon["power"]) + int(spell["power_bonus"])
	if skill_uses_weapon(spell):
		return int(weapon["power"])
	return int(spell.get("power", weapon["power"]))


func skill_hit_src(unit: Dictionary, spell: Dictionary) -> int:
	var weapon: Dictionary = Catalog.weapon_of(unit)
	if spell.is_empty():
		return int(weapon["hit"])
	if spell.has("hit_bonus"):
		return int(weapon["hit"]) + int(spell["hit_bonus"])
	if skill_uses_weapon(spell):
		return int(weapon["hit"])
	return int(spell.get("hit", weapon["hit"]))


func raw_attack(unit: Dictionary, spell: Dictionary = {}) -> int:
	# Own attack before any target defense or damage-received reduction.
	var magic := uses_magic_stats(unit, spell)
	var offense := int(unit["int"] if magic else unit["str"])
	var attack := offense + skill_power(unit, spell) + essence_attack_bonus(unit, magic)
	var weapon: Dictionary = Catalog.weapon_of(unit)
	if unit.get("promoted", "") == "sentinel" and weapon["kind"] == "mace":
		attack += 2
	if unit.get("promoted", "") == "purifier" or unit.get("type", "") == "purifier":
		if magic:
			attack += 1
	if unit.get("promoted", "") == "hussar":
		attack += 1
	attack = maxi(0, attack)
	if is_sorcerer_normal_attack(unit, spell):
		attack /= 2
	return attack


func own_hit_rate(unit: Dictionary, spell: Dictionary = {}) -> int:
	return raw_hit_rate(unit, skill_hit_src(unit, spell))


func avoid_rate(unit: Dictionary) -> int:
	return maxi(0, int(unit["agi"]) + Catalog.avoid_bonus(unit))


func calculated_attack(attacker: Dictionary, defender: Dictionary, opts: Dictionary = {}) -> int:
	var spell: Dictionary = opts.get("spell", {})
	var magic := uses_magic_stats(attacker, spell)
	var power := skill_power(attacker, spell)
	var offense := int(attacker["int"] if magic else attacker["str"])
	var gear := 0
	var attack := offense + power + gear + essence_attack_bonus(attacker, magic)
	attack += other_attack_bonus(attacker, defender, opts)
	attack -= defense_value(defender, magic)
	attack -= damage_received_reduction(defender, opts)
	attack = maxi(0, attack)
	if is_sorcerer_normal_attack(attacker, spell):
		attack /= 2
	return attack


func heal_amount(healer: Dictionary) -> int:
	var amount := int(healer["int"])
	if healer["name"] == "Resa":
		amount = int(round(amount * 1.2))
	if "mercy" in healer.get("essence_equipped", []):
		amount = int(round(amount * 1.2))
	return amount


func follow_up_possible(attacker: Dictionary, defender: Dictionary, opts: Dictionary = {}) -> bool:
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	var spell: Dictionary = opts.get("spell", {})
	if weapon.get("never_follow", false):
		return false
	if weapon.get("always_follow", false):
		return true
	if not spell.is_empty() and bool(spell.get("follow_up", false)):
		return true
	if opts.get("retaliate", false):
		return weapon.get("follow_on_retaliate", false)
	if attacker["name"] == "Karl" and int(attacker["agi"]) > int(defender["agi"]):
		return true
	if attacker.get("double_follow", false):
		return true
	# Follow-up needs the attacker to be faster. Equal or lower AGI cannot follow up.
	if int(attacker["agi"]) <= int(defender["agi"]):
		return false
	# STUB: notes lock a follow-up band, but not the chance. A faster initiator can still follow up.
	return true


func forecast_side(attacker: Dictionary, defender: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var spell: Dictionary = opts.get("spell", {})
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	var hit_src := skill_hit_src(attacker, spell)
	var follow := follow_up_possible(attacker, defender, opts)
	var attack := calculated_attack(attacker, defender, opts)
	return {
		"name": attacker["name"],
		"hp": int(attacker["hp"]),
		"attack": attack,
		"attack_text": ("%d*" % attack) if follow else str(attack),
		"hit": hit_chance(attacker, defender, hit_src),
		"crit": crit_chance(attacker),
		"follow_up": follow,
		"magic": is_magic_attack(attacker, spell),
	}


func forecast_text(side: Dictionary) -> String:
	return "%s\nHP %d\nAttack %s\nHit %d%%\nCrit %d%%" % [
		side["name"], side["hp"], side["attack_text"], side["hit"], side["crit"]
	]


func hover_forecast(actor: Dictionary, enemy: Dictionary, actor_opts: Dictionary, enemy_opts: Dictionary, enemy_can_attack: bool) -> String:
	var left := forecast_side(actor, enemy, actor_opts)
	var text := forecast_text(left)
	if enemy_can_attack:
		var right := forecast_side(enemy, actor, enemy_opts)
		text += "\n\n" + forecast_text(right)
	else:
		text += "\n\n%s\nHP %d\nAttack —\nHit —\nCrit —" % [enemy["name"], int(enemy["hp"])]
	return text


func preview(attacker: Dictionary, defender: Dictionary, spell: Dictionary = {}) -> Dictionary:
	var opts := {"spell": spell}
	var side := forecast_side(attacker, defender, opts)
	return {
		"hit": side["hit"],
		"damage": side["attack"],
		"crit": side["crit"],
		"magic": side["magic"],
		"follow_up": side["follow_up"],
		"stub": true,
	}


func resolve_attack(attacker: Dictionary, defender: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var spell: Dictionary = opts.get("spell", {})
	var retaliate: bool = opts.get("retaliate", false)
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	var preview_data := preview(attacker, defender, spell)
	preview_data["damage"] = calculated_attack(attacker, defender, opts)
	preview_data["follow_up"] = follow_up_possible(attacker, defender, opts)
	var result := {
		"attacker": attacker["name"],
		"defender": defender["name"],
		"hit": false,
		"dodge": false,
		"crit": false,
		"damage": 0,
		"follow_up": false,
		"follow_damage": 0,
		"healed": 0,
		"hp_after_hit": int(defender["hp"]),
		"attacker_hp_after_hit": int(attacker["hp"]),
		"hp_after": int(defender["hp"]),
		"log": "",
		"killed": false,
		"retreated": false,
		"nullified": false,
		"summary": "",
		"hit_chance": 0,
		"crit_chance": 0,
	}
	result["hit_chance"] = int(preview_data["hit"])
	result["crit_chance"] = int(preview_data["crit"])
	var roll := randi() % 100
	var shown_hit := int(preview_data["hit"])
	var connected := shown_hit >= 100 or roll < shown_hit
	var fading: bool = weapon.get("fading_echo", false) and spell.is_empty()
	var dark_glance: bool = (not spell.is_empty() and spell.get("school", "") == "Dark" and not connected)
	if not connected and not fading and not dark_glance:
		result["dodge"] = true
		result["hp_after_hit"] = int(defender["hp"])
		result["attacker_hp_after_hit"] = int(attacker["hp"])
		result["hp_after"] = int(defender["hp"])
		result["summary"] = "%s attacked %s.\nDodge\n%s HP %d" % [
			attacker["name"], defender["name"], defender["name"], defender["hp"]
		]
		result["log"] = "%s missed %s. Dodge. Hit %d%%. %s HP %d." % [
			attacker["name"], defender["name"], preview_data["hit"], defender["name"], defender["hp"]
		]
		return result
	result["hit"] = connected or fading or dark_glance
	var dmg := int(preview_data["damage"])
	if fading and not connected:
		dmg = int(round(float(dmg) * float(preview_data["hit"]) / 100.0))
	if dark_glance:
		dmg = int(round(float(dmg) * 0.7))
	if attacker["name"] == "Loreina":
		var key: String = defender["id"]
		var prior := int(attacker.get("expose_hits", {}).get(key, 0))
		attacker["expose_hits"][key] = prior + 1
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
	if int(defender.get("shield", 0)) > 0:
		var absorbed := mini(int(defender["shield"]), dmg)
		defender["shield"] = int(defender["shield"]) - absorbed
		dmg -= absorbed
	if defender.get("guard_next", false):
		defender["guard_next"] = false
	result["damage"] = dmg
	result["nullified"] = dmg <= 0
	defender["hp"] = int(defender["hp"]) - dmg
	if attacker["class"] == "magic_tank" and weapon["kind"] == "mace":
		var drain := int(round(dmg * mace_drain_ratio(attacker)))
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
	result["hp_after_hit"] = int(defender["hp"])
	result["attacker_hp_after_hit"] = int(attacker["hp"])
	# Follow-up: Karl guaranteed if AGI higher. Otherwise STUB 30% chance and 30% damage, inside the locked 20-40 band.
	var can_follow: bool = bool(preview_data["follow_up"]) and int(defender["hp"]) > 0
	if can_follow:
		var guaranteed: bool = attacker["name"] == "Karl" and int(attacker["agi"]) > int(defender["agi"])
		guaranteed = guaranteed or weapon.get("always_follow", false) or attacker.get("double_follow", false)
		if retaliate:
			guaranteed = weapon.get("follow_on_retaliate", false)
		var follow_roll := guaranteed or ((not retaliate) and (randi() % 100) < 30)
		if follow_roll:
			var fdmg := int(round(float(dmg) * 0.3))
			if "spark" in attacker.get("essence_equipped", []):
				fdmg += 1
			if attacker["name"] == "Loreina":
				fdmg += 1
				attacker["expose_hits"][defender["id"]] = int(attacker["expose_hits"].get(defender["id"], 0)) + 1
			result["follow_up"] = true
			result["follow_damage"] = fdmg
			defender["hp"] = int(defender["hp"]) - fdmg
	if int(defender["hp"]) <= 0:
		defender["hp"] = 0
		defender["alive"] = false
		result["killed"] = true
		if str(defender.get("side", "")) == "player":
			defender["retreated"] = true
			result["retreated"] = true
	result["hp_after"] = int(defender["hp"])
	var bits := "Damage %d" % result["damage"]
	if result["nullified"]:
		bits = "nullified"
	elif result["crit"]:
		bits = "Crit. Damage %d" % result["damage"]
	if result["follow_up"]:
		bits += "\nFollow-up %d" % result["follow_damage"]
	if fading and not connected:
		bits = "Fading echo. " + bits
	if dark_glance:
		bits = "Dark glance. " + bits
	result["summary"] = "%s attacked %s.\n%s\n%s HP %d" % [
		attacker["name"], defender["name"], bits, defender["name"], defender["hp"]
	]
	var log_bits := "%s hit %s. Damage %d" % [attacker["name"], defender["name"], result["damage"]]
	if result["nullified"]:
		log_bits = "%s hit %s. nullified" % [attacker["name"], defender["name"]]
	if result["crit"] and not result["nullified"]:
		log_bits += ". Crit"
	if result["follow_up"]:
		log_bits += ". Follow-up %d" % result["follow_damage"]
	log_bits += ". Hit %d%%. Crit %d%%. %s HP %d" % [
		preview_data["hit"], preview_data["crit"], defender["name"], defender["hp"]
	]
	if result.get("retreated", false):
		log_bits += ". %s has retreated" % defender["name"]
	elif result["killed"]:
		log_bits += ". %s fell" % defender["name"]
	result["log"] = log_bits + "."
	return result


func apply_end_action_bleed(unit: Dictionary) -> String:
	if int(unit.get("bleed", 0)) <= 0 or not unit.get("alive", true):
		return ""
	unit["hp"] = int(unit["hp"]) - 2
	unit["bleed"] = int(unit["bleed"]) - 1
	if int(unit["hp"]) <= 0:
		unit["hp"] = 0
		unit["alive"] = false
		if str(unit.get("side", "")) == "player":
			unit["retreated"] = true
			return "%s has retreated." % unit["name"]
		return "%s died from bleed." % unit["name"]
	return "%s bleeds for 2 HP." % unit["name"]


func _scaled_combat_exp(amount: int, chapter: int, floor_amount: int) -> int:
	amount = maxi(floor_amount, amount)
	if chapter == 6:
		amount = int(round(amount * 0.8))
	# Overall combat EXP is 10% lower.
	return maxi(1, int(round(float(amount) * 0.9)))


func exp_for_hit(attacker_level: int, enemy_level: int, chapter: int) -> int:
	var amount := 18
	if attacker_level > enemy_level:
		amount -= 3 * (attacker_level - enemy_level)
	return _scaled_combat_exp(amount, chapter, 5)


func exp_for_kill(attacker_level: int, enemy_level: int, chapter: int, boss: bool) -> int:
	var amount := 80 if boss else 36
	if attacker_level > enemy_level:
		# Level punishment is 3 EXP per level above the enemy.
		amount -= 3 * (attacker_level - enemy_level)
	return _scaled_combat_exp(amount, chapter, 10)


func exp_for_support(chapter: int) -> int:
	# Light Coat and similar support casts grant one normal-enemy hit of EXP.
	return exp_for_hit(1, 1, chapter)


func scaled_exp(unit: Dictionary, amount: int) -> int:
	if unit["name"] == "Hectarra":
		amount = int(round(amount * 1.3))
	if "learning" in unit.get("essence_equipped", []):
		amount = int(round(amount * 1.15))
	return amount


func grant_exp(unit: Dictionary, amount: int) -> Array:
	# EXP applies during the fight. Level-up happens as soon as EXP reaches 100.
	amount = scaled_exp(unit, amount)
	unit["fight_exp"] = int(unit.get("fight_exp", 0)) + amount
	unit["exp"] = int(unit.get("exp", 0)) + amount
	return ["%s +%d EXP." % [unit["name"], amount]]


func roll_level_gains(unit: Dictionary) -> Array:
	# Growth rates are locked. The notes do not say how a level-up spends them.
	# This demo rolls each stat against its growth rate. Each success is +1.
	var boosts: Array = []
	for i in Catalog.STAT_KEYS.size():
		var key: String = Catalog.STAT_KEYS[i]
		var rate := int(unit["growth"][i])
		while rate >= 100:
			boosts.append(key)
			rate -= 100
		if (randi() % 100) < rate:
			boosts.append(key)
	return boosts


func apply_stat_boost(unit: Dictionary, key: String) -> void:
	var idx: int = Catalog.STAT_KEYS.find(key)
	if unit.has("base_stats") and idx >= 0:
		unit["base_stats"][idx] = int(unit["base_stats"][idx]) + 1
	if key == "hp":
		unit["max_hp"] = int(unit["max_hp"]) + 1
		unit["hp"] = int(unit["hp"]) + 1
	else:
		unit[key] = int(unit[key]) + 1


func level_up(unit: Dictionary) -> Array:
	var notes: Array = ["STUB level-up: each stat rolls against its growth rate."]
	var gained: Array = []
	for key in roll_level_gains(unit):
		apply_stat_boost(unit, key)
		gained.append("%s+1" % str(key).to_upper())
	if gained.is_empty():
		notes.append("No stats rose.")
	else:
		notes.append("Gains: " + ", ".join(gained))
	return notes
