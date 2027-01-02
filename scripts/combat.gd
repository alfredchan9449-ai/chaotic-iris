extends Node

## Combat math.
## Locked by the play request:
## Physical attack = STR + weapon + gear + Essence bonus + other bonuses
##   - enemy DEF - enemy damage-received reduction.
## Magical attack uses INT instead of STR and WIL instead of DEF.
## A sorcerer normal attack still uses INT and WIL, then divides the result by 2, and is physical damage.
## Gear STR/INT/DEF/WIL already sit on the unit after Catalog applies pieces.
##
## Avoid = max(0, round(AGI * 1.2) + INS + avoid bonuses).
## Raw hit = max(0, weapon hit + round(TAL * 1.2) + INS + hit bonuses).
## Raw hit is not capped at 100. Final hit subtracts the defender's avoid.
##
## UNSET and stubbed so the demo can be played:
## - Crit chance combination and crit multiplier
## - Follow-up chance when it is not guaranteed
## - Follow-up damage percent inside the locked 20-40 band
## - Facing
## Crit and follow-up chance remain stubs. The battle log shows the combat values only.


func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


const INS_FACTOR := 0.8
const HIGH_HIT_BONUS := 5


func hp_ratio(unit: Dictionary) -> float:
	var max_hp := maxi(1, int(unit.get("max_hp", 1)))
	return float(unit.get("hp", 0)) / float(max_hp)


func berserk_bonus(unit: Dictionary) -> Dictionary:
	var bonus := {"str": 0, "agi": 0, "def": 0, "wil": 0, "avoid": 0}
	if str(unit.get("promoted", "")) != "juggernaut":
		return bonus
	var ratio := hp_ratio(unit)
	if ratio >= 1.0:
		bonus["str"] = 2
	elif ratio >= 0.7:
		bonus["str"] = 1
		bonus["agi"] = 1
	elif ratio >= 0.5:
		bonus["agi"] = 1
		bonus["avoid"] = 5
	elif ratio >= 0.3:
		bonus["def"] = 2
		bonus["wil"] = 2
	return bonus


func stat_of(unit: Dictionary, key: String) -> int:
	var value := int(unit.get(key, 0)) + int(berserk_bonus(unit).get(key, 0))
	if key == "str":
		value += int(unit.get("str_temp", 0))
		value += int(unit.get("violence_str", 0))
	if key == "tal" and bool(unit.get("dangerous_game", false)):
		value = int(round(float(value) * 1.5))
	if key == "def":
		value += int(unit.get("def_temp", 0))
		if bool(unit.get("dangerous_game", false)):
			value = int(round(float(value) * 0.8))
	if key == "wil":
		value += int(unit.get("wil_temp", 0))
		value += int(unit.get("spellflux_wil", 0)) if int(unit.get("spellflux_store_turns", 0)) > 0 else 0
		if bool(unit.get("dangerous_game", false)):
			value = int(round(float(value) * 0.8))
	return value


func raw_hit_rate(attacker: Dictionary, weapon_hit: int) -> int:
	# Weapon hit + TAL * 1.2 + INS + locked hit bonuses. Not capped at 100, so avoid can still pull it down.
	var tal_part := int(round(float(stat_of(attacker, "tal")) * 1.2))
	var ins_part := stat_of(attacker, "ins")
	return maxi(0, weapon_hit + tal_part + ins_part + Catalog.hit_bonus(attacker))


func hit_chance(attacker: Dictionary, defender: Dictionary, weapon_hit: int) -> int:
	# Final chance is raw hit minus the defender's avoid. Values above 100 stay above 100.
	# A final chance already above 75 gains 5, and the shown chance uses that same number.
	var hit := raw_hit_rate(attacker, weapon_hit) - avoid_rate(defender)
	hit = maxi(0, hit)
	if hit > 75:
		hit += HIGH_HIT_BONUS
	return hit


func crit_chance(attacker: Dictionary, spell: Dictionary = {}) -> int:
	# Crit uses INS at factor 0.8. Hit and avoid add INS at factor 1.
	var ins_part := int(round(float(attacker["ins"]) * INS_FACTOR))
	var chance := ins_part + Catalog.crit_bonus(attacker)
	if str(attacker.get("promoted", "")) == "spellbow":
		chance += (int(attacker["int"]) + stat_of(attacker, "tal")) * 2
	if not spell.is_empty():
		chance += int(spell.get("crit_bonus", 0))
	if bool(attacker.get("bloodtide_ready", false)) or (not spell.is_empty() and bool(spell.get("bloodtide", false))):
		chance += 5 * int(attacker.get("chapter_kills", 0))
	return clampi(chance, 0, 100)


func is_sorcerer_normal_attack(attacker: Dictionary, spell: Dictionary = {}) -> bool:
	return spell.is_empty() and str(attacker.get("class", "")) == "sorcerer"


func uses_magic_stats(attacker: Dictionary, spell: Dictionary = {}) -> bool:
	if not spell.is_empty() and bool(spell.get("pure_magic", false)):
		return true
	if not spell.is_empty() and bool(spell.get("traction", false)):
		return true
	if not spell.is_empty():
		return spell.get("kind", "") == "magic"
	if is_sorcerer_normal_attack(attacker, spell):
		return true
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	return weapon.get("magic", false) or attacker["class"] == "magic_tank"


func is_magic_shot(attacker: Dictionary, spell: Dictionary = {}) -> bool:
	if str(attacker.get("promoted", "")) != "spellbow":
		return false
	if not spell.is_empty() and bool(spell.get("pure_magic", false)):
		return false
	if not spell.is_empty() and str(spell.get("kind", "")) == "magic":
		return false
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	return str(weapon.get("kind", "")) in ["bow", "longbow", "crossbow"] or bool(spell.get("arrow", false))


func is_magic_attack(attacker: Dictionary, spell: Dictionary = {}) -> bool:
	if is_sorcerer_normal_attack(attacker, spell):
		return false
	if is_magic_shot(attacker, spell):
		return true
	return uses_magic_stats(attacker, spell)


func shows_magic_attack(attacker: Dictionary, spell: Dictionary = {}) -> bool:
	# Label only. Damage still uses is_magic_attack and the locked formulas.
	if is_magic_attack(attacker, spell):
		return true
	var klass := str(attacker.get("class", ""))
	if klass == "sorcerer" or klass == "enchanter" or klass == "magic_tank":
		return true
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	return bool(weapon.get("magic", false))


func attack_stat_label(attacker: Dictionary, spell: Dictionary = {}) -> String:
	return "Magic attack" if shows_magic_attack(attacker, spell) else "Attack"


func skill_uses_weapon(spell: Dictionary) -> bool:
	return not spell.is_empty() and bool(spell.get("use_weapon_range", false) or spell.get("kind", "") == "physical")


func defense_value(defender: Dictionary, magic: bool, spell: Dictionary = {}) -> int:
	var defense := stat_of(defender, "wil" if magic else "def")
	if magic and not spell.is_empty() and float(spell.get("wil_ignore", 0.0)) > 0.0:
		defense = int(round(float(defense) * (1.0 - float(spell["wil_ignore"]))))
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
		bonus += 2 + int(attacker.get("promotions", 0))
	if attacker["name"] == "Loreina":
		var key: String = defender["id"]
		if int(attacker.get("expose_hits", {}).get(key, 0)) > 0:
			bonus += 1
	if attacker["name"] == "Norton" and not spell.is_empty() and spell.get("school", "") == "Fire":
		bonus += 1
	if attacker.get("promoted", "") == "purifier" or attacker.get("type", "") == "purifier":
		if Catalog.weapon_of(attacker)["kind"] == "mace":
			bonus += 2
	if attacker.get("promoted", "") == "sentinel":
		if uses_magic_stats(attacker, spell):
			bonus += 1
	if bool(opts.get("piercing", false)):
		bonus += 2
		if str(defender.get("class", "")) == "tank":
			bonus += 2
	if bool(opts.get("body_crusher", false)) or (not spell.is_empty() and bool(spell.get("body_crusher", false))):
		var crusher := 1
		var gap := stat_of(attacker, "str") - stat_of(defender, "str")
		if gap >= 3:
			crusher += int(gap / 3)
		bonus += mini(4, crusher)
	if bool(opts.get("team_leader", false)) or (not spell.is_empty() and bool(spell.get("team_leader", false))):
		if bool(defender.get("attacked_last_turn", false)):
			bonus += 2
	if bool(attacker.get("battle_charge", false)) and not retaliate:
		bonus += 1
	if int(attacker.get("spellflux_bonus", 0)) > 0:
		bonus += int(attacker.get("spellflux_bonus", 0))
	if attacker.get("promoted", "") == "knight" and int(opts.get("adjacent_allies", 0)) > 0:
		bonus += 2
	if attacker.get("promoted", "") == "hussar" and not retaliate:
		bonus += 1
	if attacker.get("promoted", "") == "juggler" and int(opts.get("range", 0)) == 2:
		bonus += 2
	if str(attacker.get("promoted", "")) == "warden":
		bonus += int(attacker.get("warden_energy", 0))
	if str(attacker.get("promoted", "")) == "longbowman":
		bonus += int(round(float(attacker["tal"]) * 0.5))
	if not spell.is_empty() and str(spell.get("name", "")) == "Longshot":
		var dist := int(opts.get("range", 0))
		if dist == 2:
			bonus += 2
		elif dist >= 3:
			bonus += 3
	return bonus


func damage_received_reduction(defender: Dictionary, opts: Dictionary = {}) -> int:
	var reduction := Catalog.damage_reduction(defender)
	if defender.get("guard_next", false):
		reduction += 2
	if defender.get("restore_guard", false):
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
	if is_magic_shot(unit, spell):
		var power := skill_power(unit, spell)
		var phys := int(round(float(int(unit["str"]) + power + essence_attack_bonus(unit, false)) * 0.3))
		var mag := int(round(float(int(unit["int"]) + power + essence_attack_bonus(unit, true)) * 0.7))
		var mixed := phys + mag
		if str(unit.get("promoted", "")) == "longbowman":
			mixed += int(round(float(unit["tal"]) * 0.5))
		return maxi(0, mixed)
	var magic := uses_magic_stats(unit, spell)
	var offense := stat_of(unit, "int" if magic else "str")
	var attack := offense + skill_power(unit, spell) + essence_attack_bonus(unit, magic)
	if str(unit.get("promoted", "")) == "warden":
		attack += int(unit.get("warden_energy", 0))
	var weapon: Dictionary = Catalog.weapon_of(unit)
	if unit.get("promoted", "") == "purifier" or unit.get("type", "") == "purifier":
		if weapon["kind"] == "mace":
			attack += 2
	if unit.get("promoted", "") == "sentinel":
		if magic:
			attack += 1
	if int(unit.get("spellflux_bonus", 0)) > 0:
		attack += int(unit.get("spellflux_bonus", 0))
	if unit.get("promoted", "") == "hussar":
		attack += 1
	if str(unit.get("promoted", "")) == "longbowman":
		attack += int(round(float(unit["tal"]) * 0.5))
	attack = maxi(0, attack)
	if is_sorcerer_normal_attack(unit, spell):
		attack /= 2
	if str(unit.get("promoted", "")) == "crossbowman":
		attack = int(round(float(attack) * 0.7))
	return attack


func own_hit_rate(unit: Dictionary, spell: Dictionary = {}) -> int:
	return raw_hit_rate(unit, skill_hit_src(unit, spell))


func avoid_rate(unit: Dictionary) -> int:
	# AGI * 1.2 + INS + avoid bonuses. Avoid cannot go below 0.
	var agi_part := int(round(float(stat_of(unit, "agi")) * 1.2))
	var ins_part := stat_of(unit, "ins")
	return maxi(0, agi_part + ins_part + Catalog.avoid_bonus(unit) + int(berserk_bonus(unit).get("avoid", 0)))


func calculated_attack(attacker: Dictionary, defender: Dictionary, opts: Dictionary = {}) -> int:
	var spell: Dictionary = opts.get("spell", {})
	if is_magic_shot(attacker, spell):
		return _magic_shot_damage(attacker, defender, opts)
	var magic := uses_magic_stats(attacker, spell)
	var power := skill_power(attacker, spell)
	var offense := stat_of(attacker, "int" if magic else "str")
	var gear := 0
	var attack := offense + power + gear + essence_attack_bonus(attacker, magic)
	attack += other_attack_bonus(attacker, defender, opts)
	attack -= defense_value(defender, magic, spell)
	attack -= damage_received_reduction(defender, opts)
	attack = maxi(0, attack)
	if is_sorcerer_normal_attack(attacker, spell):
		attack /= 2
	if str(attacker.get("promoted", "")) == "crossbowman" and not bool(opts.get("retaliate", false)):
		attack = int(round(float(attack) * 0.7))
	if opts.has("damage_ratio"):
		attack = int(round(float(attack) * float(opts["damage_ratio"])))
	return attack


func _magic_shot_damage(attacker: Dictionary, defender: Dictionary, opts: Dictionary) -> int:
	var spell: Dictionary = opts.get("spell", {})
	var power := skill_power(attacker, spell)
	var bonus := other_attack_bonus(attacker, defender, opts)
	var reduction := damage_received_reduction(defender, opts)
	var phys_raw := stat_of(attacker, "str") + power + essence_attack_bonus(attacker, false) + bonus
	var mag_raw := stat_of(attacker, "int") + power + essence_attack_bonus(attacker, true) + bonus
	var phys := int(round(float(phys_raw) * 0.3)) - defense_value(defender, false, spell) - reduction
	var mag := int(round(float(mag_raw) * 0.7)) - defense_value(defender, true, spell) - reduction
	return maxi(0, phys) + maxi(0, mag)


func heal_amount(healer: Dictionary) -> int:
	var amount := int(healer["int"])
	if Catalog.spell_level(healer, "heal") >= 2:
		amount = int(round(float(amount) * 1.3))
	if healer["name"] == "Resa":
		amount = int(round(amount * 1.2))
	if "mercy" in healer.get("essence_equipped", []):
		amount = int(round(amount * 1.2))
	return amount


func fair_fight_blocks(unit: Dictionary) -> bool:
	return str(unit.get("id", "")) == "pisto" or str(unit.get("name", "")) == "Pisto"


func follow_up_possible(attacker: Dictionary, defender: Dictionary, opts: Dictionary = {}) -> bool:
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	var spell: Dictionary = opts.get("spell", {})
	if fair_fight_blocks(attacker) or fair_fight_blocks(defender):
		return false
	if str(attacker.get("promoted", "")) == "longbowman":
		return false
	if not spell.is_empty() and bool(spell.get("no_follow", false)):
		return false
	if weapon.get("never_follow", false):
		return false
	if str(attacker.get("promoted", "")) == "crossbowman" and not bool(opts.get("retaliate", false)):
		return int(attacker["tal"]) * 2 > 0
	if weapon.get("always_follow", false):
		return true
	if not spell.is_empty() and bool(spell.get("follow_up", false)):
		return true
	if not spell.is_empty() and bool(spell.get("guaranteed_follow", false)):
		return true
	if bool(opts.get("avenge", false)) or (not spell.is_empty() and bool(spell.get("avenge", false))):
		return true
	if opts.get("retaliate", false):
		return weapon.get("follow_on_retaliate", false)
	if attacker["name"] == "Karl" and int(attacker["agi"]) > int(defender["agi"]):
		return true
	if attacker.get("double_follow", false):
		return true
	# Follow-up needs the attacker to be faster. Equal or lower AGI cannot follow up.
	if stat_of(attacker, "agi") <= stat_of(defender, "agi"):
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
		"crit": crit_chance(attacker, spell),
		"follow_up": follow,
		"magic": is_magic_attack(attacker, spell),
		"magic_label": shows_magic_attack(attacker, spell),
	}


func forecast_text(side: Dictionary) -> String:
	var attack_name := "Magic attack" if bool(side.get("magic_label", side.get("magic", false))) else "Attack"
	return "%s\nHP %d\n%s %s\nHit %d%%\nCrit %d%%" % [
		side["name"], side["hp"], attack_name, side["attack_text"], side["hit"], side["crit"]
	]


func hover_forecast(actor: Dictionary, enemy: Dictionary, actor_opts: Dictionary, enemy_opts: Dictionary, enemy_can_attack: bool) -> String:
	var left := forecast_side(actor, enemy, actor_opts)
	var text := forecast_text(left)
	if enemy_can_attack:
		var right := forecast_side(enemy, actor, enemy_opts)
		text += "\n\n" + forecast_text(right)
	else:
		text += "\n\n%s\nHP %d\n%s —\nHit —\nCrit —" % [enemy["name"], int(enemy["hp"]), attack_stat_label(enemy)]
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


func follow_up_ratio(attacker: Dictionary, spell: Dictionary = {}) -> float:
	if not spell.is_empty() and spell.has("follow_ratio"):
		return float(spell["follow_ratio"])
	if str(attacker.get("promoted", "")) == "assassin":
		return 0.5
	if str(attacker.get("promoted", "")) == "juggler":
		return 0.4
	return 0.3


func follow_up_damage_amount(attacker: Dictionary, defender: Dictionary, dmg: int, spell: Dictionary = {}) -> int:
	var fdmg := int(round(float(dmg) * follow_up_ratio(attacker, spell)))
	if "spark" in attacker.get("essence_equipped", []):
		fdmg += 1
	if attacker["name"] == "Loreina":
		fdmg += 1
		attacker["expose_hits"][defender["id"]] = int(attacker["expose_hits"].get(defender["id"], 0)) + 1
	return fdmg


func _crit_multiplier(attacker: Dictionary, spell: Dictionary) -> float:
	if str(attacker.get("promoted", "")) == "spellbow":
		return 1.3
	return 2.0


func resolve_attack(attacker: Dictionary, defender: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var spell: Dictionary = opts.get("spell", {})
	var retaliate: bool = opts.get("retaliate", false)
	var shot_count := 1
	if str(attacker.get("promoted", "")) == "crossbowman" and not retaliate:
		shot_count = 2
	var shots: Array = []
	var combined := _empty_attack_result(attacker, defender)
	for shot_i in shot_count:
		if not defender.get("alive", true) or int(defender.get("hp", 0)) <= 0:
			break
		var shot := _resolve_one_shot(attacker, defender, opts)
		shots.append(shot)
		combined["hit"] = bool(combined["hit"]) or bool(shot.get("hit", false))
		combined["dodge"] = bool(combined["dodge"]) or bool(shot.get("dodge", false))
		combined["crit"] = bool(combined["crit"]) or bool(shot.get("crit", false))
		combined["damage"] = int(combined["damage"]) + int(shot.get("damage", 0))
		combined["follow_up"] = bool(combined["follow_up"]) or bool(shot.get("follow_up", false))
		combined["follow_damage"] = int(combined["follow_damage"]) + int(shot.get("follow_damage", 0))
		combined["healed"] = int(combined["healed"]) + int(shot.get("healed", 0))
		combined["shield_absorbed"] = int(combined.get("shield_absorbed", 0)) + int(shot.get("shield_absorbed", 0))
		if str(shot.get("shield_caster", "")) != "":
			combined["shield_caster"] = str(shot.get("shield_caster", ""))
		combined["nullified"] = bool(shot.get("nullified", false)) and int(combined["damage"]) <= 0
		combined["hit_chance"] = int(shot.get("hit_chance", 0))
		combined["crit_chance"] = int(shot.get("crit_chance", 0))
		if shot_i == 0:
			combined["hp_after_hit"] = int(shot.get("hp_after_hit", defender["hp"]))
			combined["attacker_hp_after_hit"] = int(shot.get("attacker_hp_after_hit", attacker["hp"]))
	combined["shots"] = shots
	combined["hp_after"] = int(defender["hp"])
	combined["killed"] = not defender.get("alive", true) or int(defender["hp"]) <= 0
	combined["retreated"] = bool(defender.get("retreated", false))
	if shots.is_empty():
		return combined
	if shots.size() == 1:
		combined["summary"] = str(shots[0].get("summary", ""))
		combined["log"] = str(shots[0].get("log", ""))
		combined["dodge"] = bool(shots[0].get("dodge", false))
		combined["hit"] = bool(shots[0].get("hit", false))
		return combined
	var bits: PackedStringArray = []
	for shot in shots:
		if bool(shot.get("dodge", false)):
			bits.append("Dodge")
		elif bool(shot.get("crit", false)):
			bits.append("Crit. Damage %d" % int(shot.get("damage", 0)))
		else:
			bits.append("Damage %d" % int(shot.get("damage", 0)))
		if bool(shot.get("follow_up", false)):
			bits.append("Follow-up %d" % int(shot.get("follow_damage", 0)))
	combined["summary"] = "%s attacked %s.\n%s\n%s HP %d" % [
		attacker["name"], defender["name"], "\n".join(bits), defender["name"], defender["hp"]
	]
	combined["log"] = "%s hit %s. Multishot damage %d. %s HP %d." % [
		attacker["name"], defender["name"], combined["damage"], defender["name"], defender["hp"]
	]
	if combined["killed"]:
		if combined["retreated"]:
			combined["log"] = combined["log"].trim_suffix(".") + ". %s has retreated." % defender["name"]
		else:
			combined["log"] = combined["log"].trim_suffix(".") + ". %s fell." % defender["name"]
	return combined


func _empty_attack_result(attacker: Dictionary, defender: Dictionary) -> Dictionary:
	return {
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
		"shots": [],
	}


func _resolve_one_shot(attacker: Dictionary, defender: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var spell: Dictionary = opts.get("spell", {})
	var retaliate: bool = opts.get("retaliate", false)
	var weapon: Dictionary = Catalog.weapon_of(attacker)
	var preview_data := preview(attacker, defender, spell)
	preview_data["hit"] = hit_chance(attacker, defender, skill_hit_src(attacker, spell))
	preview_data["crit"] = crit_chance(attacker, spell)
	preview_data["damage"] = calculated_attack(attacker, defender, opts)
	preview_data["follow_up"] = follow_up_possible(attacker, defender, opts)
	var result := _empty_attack_result(attacker, defender)
	result["hit_chance"] = int(preview_data["hit"])
	result["crit_chance"] = int(preview_data["crit"])
	if str(attacker.get("promoted", "")) == "juggernaut" and hp_ratio(attacker) < 0.3:
		opts["berserk_drain"] = true
	var roll := randi() % 100
	var shown_hit := int(preview_data["hit"])
	var avenge_ready: bool = bool(opts.get("avenge", false)) or (not spell.is_empty() and bool(spell.get("avenge", false)))
	if avenge_ready and str(defender.get("id", "")) == str(attacker.get("last_hit_by_last_turn", attacker.get("last_hit_by", ""))):
		shown_hit = 100
		preview_data["hit"] = 100
		preview_data["follow_up"] = true
	elif avenge_ready:
		avenge_ready = false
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
	if not retaliate and str(attacker.get("class_passive", "")) == "piercing":
		var pierce_chance := stat_of(attacker, "tal") + stat_of(attacker, "str")
		if (randi() % 100) < pierce_chance:
			var pierce := 2
			if str(defender.get("class", "")) == "tank":
				pierce += 2
			dmg += pierce
			result["piercing"] = pierce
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
		dmg = int(round(float(dmg) * _crit_multiplier(attacker, spell)))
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
		defender["enchantment_shield"] = mini(int(defender.get("enchantment_shield", 0)), int(defender["shield"]))
		if int(defender.get("enchantment_shield", 0)) <= 0:
			defender["enchantment_turns"] = 0
		dmg -= absorbed
		result["shield_absorbed"] = absorbed
		result["shield_caster"] = str(defender.get("shield_caster", ""))
	if defender.get("guard_next", false):
		defender["guard_next"] = false
	if defender.get("restore_guard", false):
		defender["restore_guard"] = false
	if retaliate and not uses_magic_stats(attacker, spell) and str(defender.get("promoted", "")) == "swordsman":
		var block_chance := int(round(float(stat_of(defender, "tal")) * 1.2))
		if (randi() % 100) < block_chance:
			dmg = 0
			result["blocked"] = true
	if int(opts.get("range", 0)) > 1 and str(defender.get("promoted", "")) == "axeman" and dmg > 0:
		var deflect_chance := int(round(float(stat_of(defender, "tal")) * 1.5))
		if (randi() % 100) < deflect_chance:
			var returned := int(round(float(dmg) * 0.5))
			dmg -= returned
			attacker["hp"] = int(attacker["hp"]) - returned
			result["deflected"] = returned
			if int(attacker["hp"]) <= 0:
				attacker["hp"] = 0
				attacker["alive"] = false
				if str(attacker.get("side", "")) == "player":
					attacker["retreated"] = true
	if int(defender.get("mystic_shield_hits", 0)) > 0 and dmg > 0:
		var mystic_back := int(round(float(dmg) * 0.4))
		dmg -= mystic_back
		defender["mystic_shield_hits"] = int(defender["mystic_shield_hits"]) - 1
		attacker["hp"] = int(attacker["hp"]) - mystic_back
		result["deflected"] = int(result.get("deflected", 0)) + mystic_back
		if int(attacker["hp"]) <= 0:
			attacker["hp"] = 0
			attacker["alive"] = false
			if str(attacker.get("side", "")) == "player":
				attacker["retreated"] = true
	result["damage"] = dmg
	result["nullified"] = dmg <= 0
	var shelter := _shelter_guardian(defender, dmg, opts)
	if not shelter.is_empty():
		shelter["hp"] = int(shelter["hp"]) - dmg
		shelter["shelter_used"] = true
		result["sheltered"] = true
		result["shelter_name"] = shelter["name"]
		if int(shelter["hp"]) <= 0:
			shelter["hp"] = 0
			shelter["alive"] = false
			if str(shelter.get("side", "")) == "player":
				shelter["retreated"] = true
		result["hp_after_hit"] = int(defender["hp"])
		result["attacker_hp_after_hit"] = int(attacker["hp"])
		result["hp_after"] = int(defender["hp"])
		result["summary"] = "%s attacked %s.\nShelter %s took %d.\n%s HP %d" % [
			attacker["name"], defender["name"], shelter["name"], dmg, defender["name"], defender["hp"]
		]
		result["log"] = "%s hit %s. Shelter: %s took %d." % [attacker["name"], defender["name"], shelter["name"], dmg]
		return result
	defender["hp"] = int(defender["hp"]) - dmg
	if str(defender.get("promoted", "")) == "warden" and is_magic_attack(attacker, spell) and dmg > 0:
		defender["warden_energy"] = int(defender.get("warden_energy", 0)) + int(round(float(dmg) * 0.2))
	if int(defender.get("spellflux_store_turns", 0)) > 0 and is_magic_attack(attacker, spell) and dmg > 0:
		defender["spellflux_wil"] = int(defender.get("spellflux_wil", 0)) + 1
	if dmg > 0:
		defender["last_hit_by"] = str(attacker.get("id", ""))
		attacker["attacked_this_turn"] = true
		if int(defender.get("energy_turns", 0)) > 0:
			defender["energy_regen"] = int(defender.get("energy_regen", 2)) + 1
	if attacker["class"] == "magic_tank" and weapon["kind"] == "mace":
		var drain := int(round(dmg * mace_drain_ratio(attacker)))
		attacker["hp"] = mini(int(attacker["max_hp"]), int(attacker["hp"]) + drain)
		result["healed"] = drain
	if attacker["class"] == "jockey" and result["hit"]:
		attacker["guard_next"] = true
	if weapon.get("bleed", false) or (attacker["name"] == "Norton" and not spell.is_empty() and spell.get("school", "") == "Fire"):
		defender["bleed"] = _debuff_turns(defender, 2)
	if (attacker.get("promoted", "") == "purifier" or attacker.get("type", "") == "purifier") and weapon["kind"] == "mace" and result["hit"]:
		_apply_stat_drop(defender, 2, _debuff_turns(defender, 2))
	if (bool(opts.get("slash", false)) or bool(attacker.get("slash_ready", false)) or (not spell.is_empty() and bool(spell.get("slash", false)))) and result["hit"]:
		defender["bleed"] = _debuff_turns(defender, 2)
		attacker["slash_ready"] = false
	if not spell.is_empty() and spell.get("drain", false):
		attacker["hp"] = mini(int(attacker["max_hp"]), int(attacker["hp"]) + dmg)
	if not spell.is_empty() and float(spell.get("root_tal", 0.0)) > 0.0 and result["hit"]:
		var root_chance := int(round(float(attacker.get("tal", 0)) * float(spell["root_tal"])))
		if (randi() % 100) < root_chance:
			defender["rooted_turns"] = _debuff_turns(defender, int(spell.get("root_turns", 2)))
	if not spell.is_empty() and int(spell.get("move_down", 0)) > 0:
		if not defender.has("base_move"):
			defender["base_move"] = int(defender["move"])
		defender["move"] = maxi(1, int(defender["move"]) - int(spell["move_down"]))
		if int(spell.get("move_down_turns", 0)) > 0:
			defender["move_down_turns"] = int(spell["move_down_turns"])
	if str(attacker.get("promoted", "")) == "warden" and int(attacker.get("warden_energy", 0)) > 0:
		attacker["warden_energy"] = 0
	if str(attacker.get("promoted", "")) == "hussar" and int(attacker.get("equestrian_charges", 0)) > 0 and int(attacker.get("equestrian_cd", 0)) <= 0 and dmg > 0 and not retaliate:
		var bonus_dmg := int(round(float(dmg) * 0.5))
		defender["hp"] = int(defender["hp"]) - bonus_dmg
		result["damage"] = int(result["damage"]) + bonus_dmg
		var restore := int(round(float(bonus_dmg) * 0.8))
		attacker["hp"] = mini(int(attacker["max_hp"]), int(attacker["hp"]) + restore)
		result["healed"] = int(result.get("healed", 0)) + restore
		attacker["equestrian_charges"] = int(attacker["equestrian_charges"]) - 1
		attacker["equestrian_cd"] = 2
		result["equestrian"] = bonus_dmg
	var knows_bloodtide: bool = str(attacker.get("class_active", "")) == "bloodtide" or "bloodtide" in attacker.get("known_spells", [])
	if knows_bloodtide and bool(result.get("crit", false)):
		var tide := int(round(float(attacker.get("max_hp", 1)) * 0.15))
		attacker["hp"] = mini(int(attacker["max_hp"]), int(attacker["hp"]) + tide)
		result["healed"] = int(result.get("healed", 0)) + tide
	attacker["bloodtide_ready"] = false
	if bool(opts.get("berserk_drain", false)) and dmg > 0:
		var restore := int(round(float(dmg) * 0.8))
		attacker["hp"] = mini(int(attacker["max_hp"]), int(attacker["hp"]) + restore)
		result["healed"] = int(result.get("healed", 0)) + restore
	if "vengeance" in attacker.get("essence_equipped", []) and dmg > 0:
		attacker["hp"] = mini(int(attacker["max_hp"]), int(attacker["hp"]) + int(round(dmg * 0.15)))
	result["hp_after_hit"] = int(defender["hp"])
	result["attacker_hp_after_hit"] = int(attacker["hp"])
	# Follow-up: Karl guaranteed if AGI higher. Otherwise STUB 30% chance and 30% damage, inside the locked 20-40 band.
	var can_follow: bool = bool(preview_data["follow_up"]) and int(defender["hp"]) > 0
	if can_follow:
		var guaranteed: bool = attacker["name"] == "Karl" and int(attacker["agi"]) > int(defender["agi"])
		guaranteed = guaranteed or weapon.get("always_follow", false) or attacker.get("double_follow", false)
		guaranteed = guaranteed or bool(spell.get("guaranteed_follow", false))
		guaranteed = guaranteed or avenge_ready
		if retaliate:
			guaranteed = weapon.get("follow_on_retaliate", false)
		var follow_chance := 30
		if str(attacker.get("promoted", "")) == "crossbowman" and not retaliate:
			follow_chance = int(attacker["tal"]) * 2
		var follow_roll := guaranteed or ((not retaliate) and (randi() % 100) < follow_chance)
		if follow_roll:
			var fdmg := follow_up_damage_amount(attacker, defender, dmg, spell)
			result["follow_up"] = true
			result["follow_damage"] = fdmg
			defender["hp"] = int(defender["hp"]) - fdmg
	if int(defender["hp"]) <= 0:
		defender["hp"] = 0
		defender["alive"] = false
		result["killed"] = true
		if str(defender.get("side", "")) == "enemy":
			attacker["chapter_kills"] = int(attacker.get("chapter_kills", 0)) + 1
		if str(defender.get("side", "")) == "player":
			defender["retreated"] = true
			result["retreated"] = true
	result["hp_after"] = int(defender["hp"])
	var bits := "Damage %d" % result["damage"]
	if result["nullified"]:
		bits = "nullified"
	elif result["crit"]:
		bits = "Crit. Damage %d" % result["damage"]
	if result.get("blocked", false):
		bits = "Perfect timing"
	if int(result.get("deflected", 0)) > 0:
		bits += "\nDeflected %d" % int(result.get("deflected", 0))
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


func _debuff_turns(unit: Dictionary, turns: int) -> int:
	if str(unit.get("promoted", "")) == "sentinel":
		return maxi(1, turns - 1)
	return turns


func _apply_stat_drop(unit: Dictionary, amount: int, turns: int) -> void:
	if int(unit.get("stat_drop_turns", 0)) <= 0:
		unit["str"] = int(unit["str"]) - amount
		unit["wil"] = int(unit["wil"]) - amount
	unit["stat_drop"] = amount
	unit["stat_drop_turns"] = turns


func tick_stat_drop(unit: Dictionary) -> void:
	if int(unit.get("stat_drop_turns", 0)) <= 0:
		return
	unit["stat_drop_turns"] = int(unit["stat_drop_turns"]) - 1
	if int(unit["stat_drop_turns"]) <= 0:
		var amount := int(unit.get("stat_drop", 0))
		unit["str"] = int(unit["str"]) + amount
		unit["wil"] = int(unit["wil"]) + amount
		unit["stat_drop"] = 0


func apply_wither(target: Dictionary, spell: Dictionary) -> void:
	var turns := _debuff_turns(target, int(spell.get("wither_turns", 2)))
	if int(target.get("wither_turns", 0)) <= 0:
		target["str"] = int(target["str"]) - int(spell.get("wither_str", 4))
		target["int"] = int(target["int"]) - int(spell.get("wither_int", 4))
		target["agi"] = int(target["agi"]) - int(spell.get("wither_agi", 2))
	target["wither_str"] = int(spell.get("wither_str", 4))
	target["wither_int"] = int(spell.get("wither_int", 4))
	target["wither_agi"] = int(spell.get("wither_agi", 2))
	target["wither_hp"] = float(spell.get("wither_hp", 0.2))
	target["wither_turns"] = turns


func apply_end_turn_wither(unit: Dictionary) -> String:
	if int(unit.get("wither_turns", 0)) <= 0 or not unit.get("alive", true):
		return ""
	var loss := maxi(1, int(round(float(unit.get("max_hp", 1)) * float(unit.get("wither_hp", 0.2)))))
	unit["hp"] = int(unit["hp"]) - loss
	unit["wither_turns"] = int(unit["wither_turns"]) - 1
	var text := "%s loses %d HP from Wither." % [unit["name"], loss]
	if int(unit["wither_turns"]) <= 0:
		unit["str"] = int(unit["str"]) + int(unit.get("wither_str", 0))
		unit["int"] = int(unit["int"]) + int(unit.get("wither_int", 0))
		unit["agi"] = int(unit["agi"]) + int(unit.get("wither_agi", 0))
		unit["wither_str"] = 0
		unit["wither_int"] = 0
		unit["wither_agi"] = 0
	if int(unit["hp"]) <= 0:
		unit["hp"] = 0
		unit["alive"] = false
		if str(unit.get("side", "")) == "player":
			unit["retreated"] = true
			return text + " %s has retreated." % unit["name"]
		return text + " %s fell." % unit["name"]
	return text


func tick_cold_front(unit: Dictionary) -> void:
	if int(unit.get("cold_front_turns", 0)) <= 0:
		return
	unit["cold_front_turns"] = int(unit["cold_front_turns"]) - 1
	if int(unit["cold_front_turns"]) <= 0:
		unit["agi"] = int(unit["agi"]) - int(unit.get("cold_front_agi", 0))
		unit["cold_front_agi"] = 0


func tick_move_down(unit: Dictionary) -> void:
	if int(unit.get("move_down_turns", 0)) <= 0:
		return
	unit["move_down_turns"] = int(unit["move_down_turns"]) - 1
	if int(unit["move_down_turns"]) <= 0 and unit.has("base_move"):
		unit["move"] = int(unit["base_move"])


func _shelter_guardian(defender: Dictionary, dmg: int, opts: Dictionary) -> Dictionary:
	if dmg <= 0 or int(defender.get("hp", 0)) - dmg > 0:
		return {}
	if str(defender.get("side", "")) != "player":
		return {}
	for other in opts.get("allies", []):
		if str(other.get("promoted", "")) != "guardian":
			continue
		if bool(other.get("shelter_used", false)) or not other.get("alive", true):
			continue
		if str(other.get("id", "")) == str(defender.get("id", "")):
			continue
		if manhattan(other["pos"], defender["pos"]) == 1:
			return other
	return {}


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


func exp_for_heal(healer: Dictionary, chapter: int) -> int:
	# Healing base EXP is 80% of a same-level attack hit.
	var amount := int(round(float(exp_for_hit(1, 1, chapter)) * 0.8))
	# Resa's inborn Mercy: Heal EXP +20%.
	if str(healer.get("name", "")) == "Resa":
		amount = int(round(float(amount) * 1.2))
	return maxi(1, amount)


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


func stored_values(unit: Dictionary) -> Array:
	var rows: Array = []
	if str(unit.get("promoted", "")) == "warden":
		rows.append({"id": "warden_energy", "name": "Energy", "value": int(unit.get("warden_energy", 0))})
	if str(unit.get("class_active", "")) == "spellflux" or "spellflux" in unit.get("known_spells", []):
		var flux := int(unit.get("spellflux_wil", 0))
		if int(unit.get("spellflux_bonus", 0)) > 0:
			flux = int(unit.get("spellflux_bonus", 0))
		rows.append({"id": "spellflux", "name": "Spellflux", "value": flux})
	if str(unit.get("promoted", "")) == "hussar":
		rows.append({"id": "equestrian", "name": "Equestrian mastery", "value": int(unit.get("equestrian_charges", 0))})
	return rows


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
