extends Node

const STAT_KEYS := ["hp", "str", "tal", "agi", "int", "def", "wil", "ins"]
# Rest-station notes: a sorcerer equips 3 spells at the start of a fight.
const SPELL_EQUIP_LIMIT := 3

var weapons := {}
var armor := {}
var essence := []
var spells := {}


func _ready() -> void:
	_build_weapons()
	_build_armor()
	_build_spells()
	_build_essence()


func _build_weapons() -> void:
	weapons = {
		"squire_sword": {"name": "Squire sword", "kind": "sword", "grade": "Squire", "power": 3, "hit": 70, "min_range": 1, "max_range": 1, "crit": 0, "magic": false},
		"adventurer_sword": {"name": "Adventurer sword", "kind": "sword", "grade": "Adventurer", "power": 5, "hit": 70, "min_range": 1, "max_range": 1, "crit": 0, "magic": false},
		"squire_axe": {"name": "Squire axe", "kind": "axe", "grade": "Squire", "power": 4, "hit": 65, "min_range": 1, "max_range": 1, "crit": 0, "magic": false},
		"squire_lance": {"name": "Squire lance", "kind": "lance", "grade": "Squire", "power": 5, "hit": 60, "min_range": 1, "max_range": 1, "crit": 0, "magic": false},
		"adventurer_lance": {"name": "Adventurer lance", "kind": "lance", "grade": "Adventurer", "power": 7, "hit": 60, "min_range": 1, "max_range": 1, "crit": 0, "magic": false},
		"squire_mace": {"name": "Squire mace", "kind": "mace", "grade": "Squire", "power": 4, "hit": 85, "min_range": 1, "max_range": 1, "crit": -20, "magic": false},
		"adventurer_mace": {"name": "Adventurer mace", "kind": "mace", "grade": "Adventurer", "power": 6, "hit": 85, "min_range": 1, "max_range": 1, "crit": -20, "magic": false},
		"squire_bow": {"name": "Squire bow", "kind": "bow", "grade": "Squire", "power": 2, "hit": 75, "min_range": 1, "max_range": 2, "crit": 0, "magic": false},
		"adventurer_bow": {"name": "Adventurer bow", "kind": "bow", "grade": "Adventurer", "power": 4, "hit": 75, "min_range": 1, "max_range": 2, "crit": 0, "magic": false},
		"squire_longbow": {"name": "Squire longbow", "kind": "longbow", "grade": "Squire", "power": 2, "hit": 70, "min_range": 2, "max_range": 3, "crit": 0, "magic": false},
		"adventurer_longbow": {"name": "Adventurer longbow", "kind": "longbow", "grade": "Adventurer", "power": 4, "hit": 70, "min_range": 2, "max_range": 3, "crit": 0, "magic": false},
		"squire_crossbow": {"name": "Squire crossbow", "kind": "crossbow", "grade": "Squire", "power": 4, "hit": 80, "min_range": 1, "max_range": 2, "crit": 0, "magic": false},
		"adventurer_crossbow": {"name": "Adventurer crossbow", "kind": "crossbow", "grade": "Adventurer", "power": 6, "hit": 80, "min_range": 1, "max_range": 2, "crit": 0, "magic": false},
		"adventurer_axe": {"name": "Adventurer axe", "kind": "axe", "grade": "Adventurer", "power": 6, "hit": 65, "min_range": 1, "max_range": 1, "crit": 0, "magic": false},
		"squire_spellbook": {"name": "Squire spellbook", "kind": "spellbook", "grade": "Squire", "power": 1, "hit": 70, "min_range": 1, "max_range": 2, "crit": 0, "magic": true},
		"adventurer_shop_spellbook": {"name": "Adventurer spellbook", "kind": "spellbook", "grade": "Adventurer", "power": 1, "hit": 75, "min_range": 1, "max_range": 2, "crit": 0, "magic": true},
		"adventurer_spellbook": {"name": "Fading echo", "kind": "spellbook", "grade": "Adventurer", "power": 1, "hit": 65, "min_range": 1, "max_range": 2, "crit": 0, "magic": true, "fading_echo": true},
		"adventurer_dagger": {"name": "Adventurer dagger", "kind": "dagger", "grade": "Adventurer", "power": 2, "hit": 70, "min_range": 1, "max_range": 1, "crit": 0, "magic": false, "bleed": true},
		"squire_dagger": {"name": "Squire dagger", "kind": "dagger", "grade": "Squire", "power": 1, "hit": 70, "min_range": 1, "max_range": 1, "crit": 0, "magic": false, "bleed": true},
	}


func _piece(name: String, slot: String, set_name: String, grade: String, dr: int, hp: int, extra: Dictionary) -> Dictionary:
	var d := {"name": name, "slot": slot, "set": set_name, "grade": grade, "dr": dr, "hp": hp}
	d.merge(extra)
	return d


func _build_armor() -> void:
	armor = {
		"squire_vest": _piece("Squire vest", "upper", "vest", "Squire", 0, 0, {"hit": 3, "avoid": 2}),
		"squire_pants": _piece("Squire pants", "lower", "vest", "Squire", 0, 1, {}),
		"squire_gloves": _piece("Squire gloves", "third", "vest", "Squire", 0, 0, {"ins": 1}),
		"squire_mail": _piece("Squire mail", "upper", "mail", "Squire", 0, 0, {"crit_dmg": -1}),
		"squire_pauldron": _piece("Squire pauldron", "lower", "mail", "Squire", 0, 1, {}),
		"squire_helmet": _piece("Squire helmet", "third", "mail", "Squire", 0, 0, {"def": 1}),
		"squire_robe": _piece("Squire robe", "upper", "robe", "Squire", 0, 0, {"int": 1}),
		"squire_sash": _piece("Squire sash", "lower", "robe", "Squire", 0, 0, {"wil": 1}),
		"squire_brooch": _piece("Squire brooch", "third", "robe", "Squire", 0, 0, {"ins": 1}),
		"special_squire_robe": _piece("Special Squire robe", "upper", "robe", "Special Squire", 0, 0, {"int": 1, "untradeable": true}),
		"special_squire_sash": _piece("Special Squire sash", "lower", "robe", "Special Squire", 0, 0, {"wil": 1, "untradeable": true}),
		"special_squire_brooch": _piece("Special Squire brooch", "third", "robe", "Special Squire", 0, 0, {"ins": 1, "untradeable": true}),
		"adventurer_vest": _piece("Adventurer vest", "upper", "vest", "Adventurer", 1, 1, {"hit": 6, "avoid": 4}),
		"adventurer_mail": _piece("Adventurer mail", "upper", "mail", "Adventurer", 1, 2, {"crit_dmg": -1}),
		"adventurer_pants": _piece("Adventurer pants", "lower", "vest", "Adventurer", 0, 1, {}),
		"adventurer_pauldron": _piece("Adventurer pauldron", "lower", "mail", "Adventurer", 0, 2, {}),
		"adventurer_robe": _piece("Adventurer robe", "upper", "robe", "Adventurer", 0, 1, {"int": 1}),
		"adventurer_sash": _piece("Adventurer sash", "lower", "robe", "Adventurer", 0, 1, {"wil": 1}),
		"adventurer_gloves": _piece("Adventurer gloves", "third", "vest", "Adventurer", 0, 0, {"tal": 1, "ins": 1}),
		"adventurer_helmet": _piece("Adventurer helmet", "third", "mail", "Adventurer", 0, 0, {"tal": 1, "def": 1}),
		"adventurer_brooch": _piece("Adventurer brooch", "third", "robe", "Adventurer", 0, 0, {"ins": 2}),
		"shield": _piece("Squire shield", "third", "shield", "Squire", 1, 2, {}),
	}


func _build_spells() -> void:
	# Basic school powers other than Blind and Cauldron are unset. Stub power 3 / hit 70 is labeled in combat.
	spells = {
		"heal": {"name": "Heal", "kind": "heal", "range": 1, "power": 0, "hit": 100, "description": "Heal an ally or self. Amount follows INT."},
		"magic_spear": {"name": "Magic spear", "kind": "magic", "school": "", "range": 2, "power": 1, "hit": 70, "description": "Inborn magic attack."},
		"water_splash": {"name": "Water Splash", "kind": "magic", "school": "Water", "range": 2, "power": 3, "hit": 80, "cooldown": 1, "description": "Basic water school spell. Deals water damage to one enemy."},
		"flicker": {"name": "Flicker", "kind": "magic", "school": "Fire", "range": 2, "power": 3, "hit": 70, "cooldown": 1, "description": "Basic fire school spell. Deals fire damage to one enemy."},
		"gentle_gale": {"name": "Gentle Gale", "kind": "magic", "school": "Wind", "range": 2, "power": 3, "hit": 90, "cooldown": 1, "description": "Basic wind school spell. Deals wind damage to one enemy."},
		"stone_spear": {"name": "Stone Spear", "kind": "magic", "school": "Earth", "range": 2, "power": 3, "hit": 75, "cooldown": 1, "description": "Basic earth school spell. Deals earth damage to one enemy."},
		"light_coat": {"name": "Light Coat", "kind": "shield", "school": "Light", "range": 2, "min_range": 1, "power": 6, "hit": 100, "cooldown": 1, "description": "Buff spell. Places a 6 HP shield on an ally or self. Cannot be cast on an enemy."},
		"blind": {"name": "Blind", "kind": "magic", "school": "Light", "range": 2, "power": 3, "hit": 85, "cooldown": 1, "description": "Light damage spell. Hits one enemy."},
		"cauldron": {"name": "Cauldron", "kind": "magic", "school": "Dark", "range": 2, "power": 5, "hit": 55, "cooldown": 1, "drain": true, "move_down": 1, "description": "Dark damage spell. The caster restores HP equal to the damage dealt, and the enemy's movement drops by 1. A miss still deals 70% damage."},
		"tide": {"name": "Tide", "kind": "magic", "school": "Water", "power": 2, "hit": 75, "cooldown": 2, "area": "front_1x3", "description": "Water damage. Hits 1 horizontal by 3 vertical hexes in front. The first target takes full damage. Later targets take 50% damage."},
		"firework": {"name": "Firework", "kind": "magic", "school": "Fire", "range": 2, "min_range": 1, "power": 2, "hit": 65, "cooldown": 2, "follow_up": true, "follow_ratio": 0.4, "guaranteed_follow": true, "description": "Fire damage. Guaranteed follow-up damage of 40%."},
		"cold_front": {"name": "Cold Front", "kind": "magic", "school": "Wind", "range": 2, "min_range": 1, "power": 4, "hit": 80, "cooldown": 2, "kill_agi": 2, "kill_agi_turns": 2, "description": "Wind damage. Single target. If the enemy is killed, +2 AGI for 2 turns."},
		"tanglethorn": {"name": "Tanglethorn", "kind": "magic", "school": "Earth", "range": 2, "min_range": 1, "power": 1, "hit": 70, "cooldown": 1, "root_tal": 1.5, "root_turns": 2, "description": "Earth damage. Power 1. (TAL x 1.5)% chance to root the enemy for 2 turns."},
		"stonecrack": {"name": "Stonecrack", "kind": "terrain", "school": "Earth", "range": 1, "hit": 100, "cooldown": 5, "crack_turns": 3, "description": "Creates a 1x1 crack on an adjacent hex. The crack lasts 3 turns. Units cannot walk through it. Ranged attacks can pass through it. Allies adjacent to the crack have +5 avoid. Enemies adjacent to the crack have -5 avoid."},
		"wisp": {"name": "Wisp", "kind": "shield", "school": "Light", "hit": 80, "cooldown": 0, "no_cooldown": true, "shield_int": 0.3, "reactive": true, "always_trigger": true, "description": "Always triggers. When an enemy starts combat, shields self for 30% INT before damage. Shields do not stack. A new shield refreshes to the highest shield cast or left."},
		"tarnish": {"name": "Tarnish", "kind": "magic", "school": "Dark", "range": 2, "min_range": 1, "power": 5, "hit": 60, "cooldown": 2, "crit_bonus": 18, "description": "Dark damage. Power 5. Crit +18."},
		"wither": {"name": "Wither", "kind": "curse", "school": "Dark", "range": 2, "min_range": 1, "hit": 75, "cooldown": 4, "wither_str": 4, "wither_int": 4, "wither_agi": 2, "wither_turns": 2, "wither_hp": 0.2, "description": "Curse spell. Enemy STR -4, INT -4, AGI -2, and loses 20% HP at the end of each of 2 turns."},
		"aimed_shot": {"name": "Aimed shot", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "power_bonus": 3, "hit_bonus": 10, "cooldown": 2, "follow_up": true, "use_weapon_range": true, "arrow": true, "description": "+3 power and +10 hit. After promotion, stronger shooting skills can be learned."},
		"longshot": {"name": "Longshot", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 2, "use_weapon_range": true, "arrow": true, "description": "Bonus damage +2 at range 2 and +3 at range 3."},
		"piercing_shot": {"name": "Piercing shot", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 1, "use_weapon_range": true, "arrow": true, "no_follow": true, "pierce": true, "description": "Deal 80% damage to the unit 1 hex behind the target. Cannot follow up."},
		"evasive_shot": {"name": "Evasive shot", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 2, "use_weapon_range": true, "arrow": true, "description": "Shoot as if normally, then gain +30 avoid for 1 turn."},
		"pin_down": {"name": "Pin down", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 3, "use_weapon_range": true, "arrow": true, "description": "Shoot as if normally, then 2 extra arrows that deal only follow-up damage. The target is rooted and cannot move for 1 turn."},
		"falling_star": {"name": "Falling Star", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 2, "use_weapon_range": true, "arrow": true, "description": "Deal 50% of the arrow's damage to at most 2 targets adjacent to the target."},
		"fairy_shot": {"name": "Fairy Shot", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 1, "use_weapon_range": true, "arrow": true, "description": "Gain +2 WIL and +3 INS for 1 turn, then shoot."},
		"whisper": {"name": "Whisper", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 2, "use_weapon_range": true, "arrow": true, "pure_magic": true, "crit_bonus": 30, "wil_ignore": 0.25, "description": "The shot becomes purely magical. This shot has +30 crit and ignores 25% of the target's WIL."},
		"slash": {"name": "Slash", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 2, "use_weapon_range": true, "class_skill": true, "slash": true, "description": "CD 2. The next hit bleeds for 2 actions."},
		"dangerous_game": {"name": "Dangerous game", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 2, "use_weapon_range": true, "class_skill": true, "dangerous_game": true, "description": "CD 2. This combat has TAL*1.5, DEF*0.8, and WIL*0.8."},
		"body_crusher": {"name": "Body crusher", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 3, "use_weapon_range": true, "class_skill": true, "body_crusher": true, "description": "CD 3. This attack deals +1 damage, and for every 3 STR higher than the enemy, extra +1 bonus damage (max 4 total)."},
		"sturdy_fighter": {"name": "Sturdy fighter", "kind": "buff", "school": "", "range": 0, "cooldown": 2, "class_skill": true, "self_cast": true, "no_action": true, "description": "CD 2. A self buff that does not cost any actions. Gain +1 damage reduction and +3 HP regeneration at the start of the turn, for 2 turns."},
		"offensive_stance": {"name": "Offensive stance", "kind": "buff", "school": "", "range": 0, "cooldown": 2, "class_skill": true, "self_cast": true, "no_action": true, "description": "CD 2. A self buff that does not cost any actions. Gains +1 STR and +10 hit for 2 turns."},
		"restore": {"name": "Restore", "kind": "buff", "school": "", "range": 0, "cooldown": 4, "class_skill": true, "self_cast": true, "description": "CD 4. Restore (STR+TAL)*0.5 HP to self. The next damage received is reduced by 2."},
		"team_morale": {"name": "Team morale", "kind": "buff", "school": "", "range": 0, "cooldown": 3, "class_skill": true, "self_cast": true, "description": "CD 3. Gives allies within 2 hexes a shield of DEF*0.4 value that lasts for 1 turn."},
		"team_leader": {"name": "Team leader", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 1, "use_weapon_range": true, "class_skill": true, "team_leader": true, "description": "CD 1. If this enemy attacked last turn, this attack deals +2 damage to them."},
		"team_mentality": {"name": "Team mentality", "kind": "buff", "school": "", "range": 0, "cooldown": 3, "class_skill": true, "self_cast": true, "description": "CD 3. Gives allies within 2 hexes a shield of WIL*0.4 value that lasts for 1 turn."},
		"avenge": {"name": "Avenge", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 0, "use_weapon_range": true, "class_skill": true, "avenge": true, "description": "If this enemy attacks this character last turn, this attack always hits and follows up damage."},
		"energy": {"name": "Energy", "kind": "buff", "school": "", "range": 0, "cooldown": 3, "class_skill": true, "self_cast": true, "no_action": true, "description": "CD 3. A self buff that does not cost any actions. Gains +2 HP regeneration for 2 turns. For each instance of damage received, +1 HP regeneration."},
		"ultimate_violence": {"name": "Ultimate violence", "kind": "buff", "school": "", "range": 0, "cooldown": 3, "class_skill": true, "self_cast": true, "no_action": true, "description": "CD 3. A self buff that does not cost any actions. For every 5 HP missing, +1 STR for 2 turns."},
		"mystic_shield": {"name": "Mystic shield", "kind": "buff", "school": "", "range": 0, "cooldown": 4, "class_skill": true, "self_cast": true, "description": "CD 4. Gains deflect 40% damage for 2 attacks."},
		"spellflux": {"name": "Spellflux", "kind": "buff", "school": "", "range": 0, "cooldown": 5, "class_skill": true, "self_cast": true, "description": "CD 5. For 2 turns, for every instance of magic damage received, gains +1 WIL. After 2 turns, for every WIL gained this way, converts it into bonus damage dealt for 2 turns."},
		"double": {"name": "Double", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 1, "use_weapon_range": true, "class_skill": true, "guaranteed_follow": true, "description": "CD 1. Attack. Guarantees a follow-up on the mace hit."},
		"traction": {"name": "Traction", "kind": "physical", "school": "", "range": 2, "min_range": 2, "power": 0, "hit": 0, "cooldown": 2, "class_skill": true, "traction": true, "description": "CD 2. Pulls an enemy 1 hex closer from range 2 into melee, and deals magic damage. Magic damage is calculated as if the purifier attacks once. The pull cannot move an enemy into terrain or a hex already occupied by a character."},
		"trickster": {"name": "Trickster", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 1, "use_weapon_range": true, "class_skill": true, "trickster": true, "description": "CD 1. This attack throws 1 more dagger towards a random enemy in range. Cannot be retaliated."},
		"bloodtide": {"name": "Bloodtide", "kind": "physical", "school": "", "range": 0, "power": 0, "hit": 0, "cooldown": 1, "use_weapon_range": true, "class_skill": true, "bloodtide": true, "description": "CD 1. For every enemy killed this chapter, this attack has +5 crit. Whenever an attack crits, restore 15% max HP."},
		"battle_charge": {"name": "Battle charge", "kind": "buff", "school": "", "range": 0, "cooldown": 2, "class_skill": true, "self_cast": true, "no_action": true, "description": "CD 2. Gains +2 movement this turn. If also attacks, damage dealt +1."},
	}


func _build_essence() -> void:
	essence = [
		{"id": "spark", "name": "Essence of Spark", "cost": 750, "effect": "Follow-up damage +1 and crit chance +5.", "criterion": "Kill an enemy with follow-up damage 3 times."},
		{"id": "wisdom", "name": "Essence of Wisdom", "cost": 1500, "effect": "Magic damage dealt +2.", "criterion": "Level up 2 times in a chapter."},
		{"id": "trickster", "name": "Essence of Trickster", "cost": 1500, "effect": "Avoid +10.", "criterion": "Dodge 4 attacks in 1 level."},
		{"id": "phantom", "name": "Essence of Phantom", "cost": 2500, "effect": "STR +1, AGI +1, crit +5, avoid +5.", "criterion": "Kill from the back 4 times in 1 chapter."},
		{"id": "learning", "name": "Essence of Learning", "cost": 2000, "effect": "15% more EXP from every combat source, hit or kill.", "criterion": "Attack 10 times in a level."},
		{"id": "mercy", "name": "Essence of Mercy", "cost": 800, "effect": "Heal or heal received 20% more.", "criterion": "Heal the same ally 4 times in a level."},
		{"id": "intuition", "name": "Essence of Intuition", "cost": 1500, "effect": "INS +4.", "criterion": "In a chapter, kill, crit, dodge, and follow-up damage at least 1 time."},
		{"id": "resilience", "name": "Essence of Resilience", "cost": 2000, "effect": "Damage received -2.", "criterion": "Get initiated on 3 times in a turn and survive."},
		{"id": "precision", "name": "Essence of Precision", "cost": 1000, "effect": "Hit rate +10.", "criterion": "Attack 5 times in a chapter and hit all of them."},
		{"id": "death", "name": "Essence of Death", "cost": 1250, "effect": "Crit +10.", "criterion": "Crit 2 times in a chapter."},
		{"id": "life", "name": "Essence of Life", "cost": 1000, "effect": "Max HP +8.", "criterion": "Survive 8 instances of damage in a chapter."},
		{"id": "light", "name": "Essence of Light", "cost": 1000, "effect": "Shield value +4.", "criterion": "Shield this character casts blocks damage 5 times in a chapter."},
		{"id": "vengeance", "name": "Essence of Vengeance", "cost": 2500, "effect": "After dealing damage, restore 15% of this damage as HP.", "criterion": "With less than 30% max HP, get initiated on and kill the enemy."},
		{"id": "swiftness", "name": "Essence of Swiftness", "cost": 2000, "effect": "AGI +2.", "criterion": "Kill 2 enemies in 1 turn."},
	]


func recruit_round_choices(round: int) -> Array:
	# Empty ids are reserved slots. Fill them when those recruits are designed.
	if round == 1:
		return ["loreina", "rossven", "ignar"]
	if round == 2:
		return ["calipa", "pisto", "altride"]
	return []


func character_template(id: String) -> Dictionary:
	var all := {
		"karl": {
			"id": "karl", "name": "Karl", "class": "fighter", "level": 1,
			"stats": [14, 7, 6, 5, 2, 4, 1, 3],
			"growth": [80, 60, 75, 70, 35, 50, 30, 50],
			"move": 4, "weapon": "squire_sword", "gear": ["squire_vest", "", ""],
			"known_spells": [], "school": "",
		},
		"resa": {
			"id": "resa", "name": "Resa", "class": "sorcerer", "level": 1,
			"stats": [13, 1, 6, 4, 6, 1, 5, 5],
			"growth": [55, 15, 85, 50, 90, 35, 65, 80],
			"move": 4, "weapon": "squire_spellbook", "gear": ["squire_robe", "", ""],
			"known_spells": ["heal", "magic_spear"], "school": "",
		},
		"hectarra": {
			"id": "hectarra", "name": "Hectarra", "class": "tank", "level": 1,
			"stats": [17, 5, 5, 3, 2, 5, 4, 3],
			"growth": [80, 65, 70, 30, 20, 85, 65, 50],
			"move": 4, "weapon": "squire_mace", "gear": ["squire_mail", "", ""],
			"known_spells": [], "school": "",
		},
		"feil": {
			"id": "feil", "name": "Feil", "class": "archer", "level": 1,
			"stats": [12, 6, 8, 5, 3, 3, 2, 3],
			"growth": [80, 65, 85, 60, 65, 45, 20, 40],
			"move": 4, "weapon": "squire_bow", "gear": ["squire_vest", "", ""],
			"known_spells": ["aimed_shot"], "school": "",
		},
		"bryon": {
			"id": "bryon", "name": "Bryon", "class": "magic_tank", "level": 2,
			"stats": [15, 3, 7, 3, 6, 3, 5, 2],
			"growth": [65, 30, 80, 35, 80, 55, 75, 40],
			"move": 4, "weapon": "adventurer_mace", "gear": ["squire_mail", "", ""],
			"known_spells": [], "school": "",
		},
		"taplen": {
			"id": "taplen", "name": "Taplen", "class": "sorcerer", "level": 3,
			"stats": [15, 2, 6, 6, 7, 2, 3, 7],
			"growth": [55, 20, 60, 75, 65, 40, 50, 60],
			"move": 4, "weapon": "squire_spellbook",
			"gear": ["special_squire_robe", "special_squire_sash", "special_squire_brooch"],
			"known_spells": ["heal", "magic_spear", "cauldron"], "school": "Dark",
		},
		"loreina": {
			"id": "loreina", "name": "Loreina", "class": "rogue", "level": 2,
			"stats": [15, 6, 9, 9, 2, 2, 4, 5],
			"growth": [65, 45, 90, 90, 10, 20, 50, 65],
			"move": 5, "weapon": "adventurer_dagger",
			"gear": ["squire_vest", "squire_pants", ""],
			"known_spells": [], "school": "",
		},
		"rossven": {
			"id": "rossven", "name": "Rossven", "class": "jockey", "level": 3,
			"stats": [19, 7, 6, 4, 2, 6, 4, 3],
			"growth": [80, 75, 45, 40, 30, 70, 55, 40],
			"move": 5, "weapon": "adventurer_lance",
			"gear": ["squire_mail", "", "squire_helmet"],
			"known_spells": [], "school": "",
		},
		"ignar": {
			"id": "ignar", "name": "Ignar", "class": "archer", "level": 3,
			"stats": [14, 7, 10, 7, 2, 4, 3, 4],
			"growth": [80, 65, 75, 70, 45, 45, 35, 60],
			"move": 4, "weapon": "squire_bow",
			"gear": ["squire_vest", "squire_pants", ""],
			"known_spells": ["aimed_shot"], "school": "",
		},
		"norton": {
			"id": "norton", "name": "Norton", "class": "sorcerer", "level": 4,
			"stats": [16, 3, 6, 6, 7, 3, 6, 10],
			"growth": [65, 20, 60, 60, 60, 55, 60, 85],
			"move": 4, "weapon": "squire_spellbook",
			"gear": ["squire_robe", "", ""],
			"known_spells": ["heal", "magic_spear", "flicker"], "school": "Fire",
		},
		"calipa": {
			"id": "calipa", "name": "Calipa", "class": "fighter", "level": 4,
			"gender": "female",
			"stats": [16, 7, 9, 8, 1, 2, 4, 7],
			"growth": [65, 50, 85, 80, 20, 30, 30, 70],
			"move": 4, "weapon": "squire_axe",
			"gear": ["squire_vest", "squire_pants", "squire_gloves"],
			"known_spells": [], "school": "",
		},
		"pisto": {
			"id": "pisto", "name": "Pisto", "class": "fighter", "level": 2,
			"gender": "male",
			"stats": [16, 5, 5, 3, 3, 4, 3, 3],
			"growth": [80, 55, 45, 35, 45, 70, 60, 65],
			"move": 4, "weapon": "adventurer_lance",
			"gear": ["squire_vest", "", "squire_gloves"],
			"known_spells": [], "school": "",
		},
		"altride": {
			"id": "altride", "name": "Altride", "class": "archer", "level": 4,
			"gender": "male",
			"stats": [15, 5, 6, 7, 8, 3, 4, 8],
			"growth": [65, 50, 70, 75, 75, 30, 50, 90],
			"move": 4, "weapon": "squire_bow",
			"gear": ["squire_vest", "", "squire_gloves"],
			"known_spells": ["aimed_shot"], "school": "",
		},
		"yaleo": {
			"id": "yaleo", "name": "Yaleo", "class": "enchanter", "level": 4,
			"gender": "female",
			"stats": [18, 1, 6, 5, 7, 3, 10, 6],
			"growth": [80, 15, 55, 40, 55, 40, 90, 70],
			"move": 4, "weapon": "adventurer_shop_spellbook",
			"gear": ["squire_robe", "", ""],
			"known_spells": ["heal", "magic_spear", "light_coat"], "school": "",
		},
	}
	var data: Dictionary = all[id].duplicate(true)
	data["carried_potions"] = int(data.get("carried_potions", 0))
	ensure_spell_loadout(data)
	return data


func enemy_line(chapter: int, type: String, promoted: bool = false) -> Array:
	var table := {
		1: {
			"axe": [14, 5, 5, 3, 1, 3, 2, 2],
			"spear": [13, 7, 7, 2, 1, 2, 2, 2],
			"sword_boss": [20, 8, 9, 3, 1, 3, 3, 3],
		},
		2: {
			"sword": [15, 5, 6, 4, 1, 2, 2, 2],
			"mace_tank": [18, 6, 4, 1, 1, 6, 3, 1],
			"archer": [13, 5, 7, 5, 3, 3, 2, 3],
			"fire_sorcerer": [12, 1, 5, 3, 7, 1, 5, 4],
			"wind_sorcerer": [14, 1, 5, 4, 7, 1, 5, 5],
			"spear": [15, 8, 8, 2, 1, 2, 2, 2],
		},
		3: {
			"sword": [16, 5, 6, 5, 1, 3, 3, 2],
			"axe": [17, 6, 6, 4, 1, 4, 3, 2],
			"lance": [16, 9, 9, 3, 1, 2, 2, 2],
			"mace_tank": [20, 6, 5, 1, 1, 6, 4, 1],
			"axe_boss": [26, 11, 8, 4, 1, 5, 4, 4],
		},
		4: {
			"archer": [13, 6, 10, 6, 3, 4, 2, 4],
			"sword": [15, 8, 7, 6, 2, 4, 2, 3],
			"axe": [15, 8, 7, 6, 2, 4, 2, 3],
			"dark_sorcerer": [14, 1, 6, 5, 8, 1, 6, 5],
			"lance": [15, 8, 8, 6, 2, 4, 2, 3],
			"mace_tank": [18, 6, 6, 4, 2, 5, 5, 4],
			"knight": [20, 9, 8, 8, 5, 7, 5, 3],
		},
		5: {
			# Chapter 5 lines no longer take the across-the-board 1 point cut. Floor 2 still applies.
			"archer": [13, 6, 10, 6, 2, 3, 2, 3],
			"light_sorcerer": [13, 2, 6, 4, 8, 2, 6, 5],
			"dark_sorcerer": [14, 2, 5, 4, 8, 2, 6, 5],
			"spear": [15, 8, 8, 6, 2, 3, 2, 2],
			"axe": [15, 9, 6, 6, 2, 4, 2, 2],
			"earth_sorcerer": [16, 2, 7, 6, 10, 3, 8, 6],
			"horserider": [23, 8, 5, 2, 2, 5, 4, 3],
		},
		6: {
			"sword": [19, 6, 7, 6, 2, 3, 3, 3],
			"axe": [21, 7, 7, 4, 2, 4, 3, 3],
			"archer": [17, 6, 9, 6, 4, 4, 3, 4],
			"lance": [19, 10, 10, 3, 2, 3, 3, 3],
			"fire_sorcerer": [16, 2, 6, 4, 9, 2, 6, 6],
			"wind_sorcerer": [16, 2, 6, 4, 9, 2, 6, 6],
			"dark_sorcerer": [16, 2, 6, 4, 9, 2, 6, 6],
			"tank": [23, 7, 6, 2, 2, 7, 4, 2],
			"priest": [21, 3, 8, 6, 11, 3, 8, 8],
			"conjurer": [21, 3, 8, 6, 11, 3, 8, 8],
			"purifier": [28, 6, 8, 5, 8, 8, 8, 3],
			"sword_spawn": [23, 8, 9, 7, 3, 4, 4, 4],
			"axe_spawn": [24, 9, 9, 6, 3, 6, 4, 4],
			"lance_spawn": [22, 12, 12, 4, 3, 4, 4, 4],
		},
	}
	if promoted and chapter == 6:
		if type == "sword":
			return table[6]["sword_spawn"]
		if type == "axe":
			return table[6]["axe_spawn"]
		if type == "lance":
			return table[6]["lance_spawn"]
	return table[chapter][type]


func enemy_weapon_id(chapter: int, type: String, boss: bool) -> String:
	if chapter == 4 and boss:
		return "adventurer_lance"
	if chapter == 5 and boss:
		return "adventurer_spellbook"
	if chapter == 6 and boss:
		return "adventurer_mace"
	match type:
		"axe", "axe_boss":
			return "squire_axe"
		"spear", "lance", "knight", "horserider":
			return "squire_lance" if type != "knight" or chapter != 4 else "adventurer_lance"
		"sword", "sword_boss":
			return "squire_sword"
		"mace_tank", "tank", "purifier":
			return "squire_mace" if not (chapter == 6 and boss) else "adventurer_mace"
		"archer":
			return "squire_bow"
		_:
			return "squire_spellbook"


func enemy_gear(chapter: int, type: String, boss: bool) -> Array:
	var set_name := "vest"
	if type in ["mace_tank", "tank", "knight", "horserider", "purifier"]:
		set_name = "mail"
	elif type.ends_with("sorcerer") or type in ["priest", "conjurer"]:
		set_name = "robe"
	var pieces := {
		"vest": ["squire_vest", "squire_pants", "squire_gloves"],
		"mail": ["squire_mail", "squire_pauldron", "squire_helmet"],
		"robe": ["squire_robe", "squire_sash", "squire_brooch"],
	}
	var full: bool = chapter >= 4
	if chapter == 6 and boss:
		return ["adventurer_mail", "adventurer_pauldron", ""]
	if full:
		return pieces[set_name]
	return [pieces[set_name][0], pieces[set_name][1], ""]


func enemy_class(type: String) -> String:
	if type in ["archer"]:
		return "archer"
	if type.ends_with("sorcerer") or type in ["priest", "conjurer"]:
		return "sorcerer"
	if type in ["mace_tank", "tank"]:
		return "tank"
	if type in ["knight", "horserider"]:
		return "jockey"
	if type == "purifier":
		return "magic_tank"
	return "fighter"


func enemy_move(type: String, promoted: bool) -> int:
	# Enemy base movement is unset. Regular classes move 4; rogue and jockey move 5.
	# Promoted chapter 6 enemies get +1 movement on top of that stub base.
	var base := 5 if type in ["knight", "horserider"] else 4
	if promoted:
		return base + 1
	return base


func make_unit_from_character(data: Dictionary) -> Dictionary:
	var stats: Array = data["stats"]
	var unit := {
		"id": data["id"],
		"name": data["name"],
		"class": data["class"],
		"promoted": data.get("promoted", ""),
		"level": data["level"],
		"exp": data.get("exp", 0),
		"fight_exp": 0,
		"hp": stats[0],
		"max_hp": stats[0],
		"str": stats[1],
		"tal": stats[2],
		"agi": stats[3],
		"int": stats[4],
		"def": stats[5],
		"wil": stats[6],
		"ins": stats[7],
		"growth": data["growth"],
		"base_stats": stats.duplicate(),
		"move": data["move"],
		"weapon": data["weapon"],
		"gear": data["gear"].duplicate(),
		"known_spells": data.get("known_spells", []).duplicate(),
		"equipped_spells": data.get("equipped_spells", []).duplicate(),
		"spell_levels": data.get("spell_levels", {}).duplicate(),
		"school": data.get("school", ""),
		"shelter_used": bool(data.get("shelter_used", false)),
		"warden_energy": int(data.get("warden_energy", 0)),
		"class_passive": str(data.get("class_passive", "")),
		"class_active": str(data.get("class_active", "")),
		"chapter_kills": int(data.get("chapter_kills", 0)),
		"hexes_moved": int(data.get("hexes_moved", 0)),
		"equestrian_charges": int(data.get("equestrian_charges", 0)),
		"equestrian_cd": int(data.get("equestrian_cd", 0)),
		"spellflux_wil": int(data.get("spellflux_wil", 0)),
		"side": "player",
		"boss": false,
		"alive": true,
		"acted": false,
		"moved": false,
		"defending": false,
		"facing": Vector2i(0, -1),
		"bleed": 0,
		"shield": 0,
		"shield_turns": 0,
		"guard_next": false,
		"expose_hits": {},
		"essence_ready": data.get("essence_ready", []).duplicate(),
		"essence_owned": data.get("essence_owned", []).duplicate(),
		"essence_equipped": data.get("essence_equipped", []).duplicate(),
		"essence_progress": data.get("essence_progress", {}).duplicate(true),
		"promotions": data.get("promotions", 0),
		"skill_cooldowns": data.get("skill_cooldowns", {}).duplicate(),
		"chapter_flags": {},
	}
	ensure_spell_loadout(unit)
	_apply_inborn_and_gear(unit)
	unit["hp"] = unit["max_hp"]
	unit["retreated"] = bool(data.get("retreated", false))
	if unit["retreated"]:
		unit["hp"] = 0
		unit["alive"] = false
	return unit


func make_enemy(chapter: int, spec: Dictionary) -> Dictionary:
	var promoted: bool = spec.get("promoted", false)
	var line: Array = enemy_line(chapter, spec["type"], promoted)
	var unit := {
		"id": "e_%s_%s" % [chapter, spec["code"]],
		"name": spec["name"],
		"code": spec["code"],
		"class": enemy_class(spec["type"]),
		"type": spec["type"],
		"promoted": "promoted" if promoted else "",
		"level": spec["level"],
		"exp": 0,
		"hp": line[0],
		"max_hp": line[0],
		"str": line[1],
		"tal": line[2],
		"agi": line[3],
		"int": line[4],
		"def": line[5],
		"wil": line[6],
		"ins": line[7],
		"growth": [0, 0, 0, 0, 0, 0, 0, 0],
		"move": enemy_move(spec["type"], promoted),
		"weapon": enemy_weapon_id(chapter, spec["type"], spec.get("boss", false)),
		"gear": enemy_gear(chapter, spec["type"], spec.get("boss", false)),
		"known_spells": [],
		"equipped_spells": [],
		"school": "",
		"side": "enemy",
		"boss": spec.get("boss", false),
		"alive": true,
		"acted": false,
		"moved": false,
		"facing": Vector2i(0, 1),
		"bleed": 0,
		"shield": 0,
		"shield_turns": 0,
		"guard_next": false,
		"expose_hits": {},
		"essence_ready": [],
		"essence_owned": [],
		"essence_equipped": [],
		"promotions": 1 if promoted else 0,
		"skill_cooldowns": {},
		"chapter_flags": {},
		"spawn": spec.get("spawn", 1),
		"spell_levels": {},
	}
	if unit["class"] == "sorcerer":
		unit["school"] = _enemy_school(spec["type"])
		_assign_enemy_sorcerer_spells(unit)
	ensure_spell_loadout(unit)
	_apply_inborn_and_gear(unit)
	_apply_enemy_balance(unit, chapter, spec)
	unit["hp"] = unit["max_hp"]
	return unit


func _enemy_school(type: String) -> String:
	if type.begins_with("fire"):
		return "Fire"
	if type.begins_with("wind"):
		return "Wind"
	if type.begins_with("earth"):
		return "Earth"
	if type.begins_with("light") or type == "priest":
		return "Light"
	if type.begins_with("dark") or type == "conjurer":
		return "Dark"
	if type.begins_with("water"):
		return "Water"
	return ""


func school_basic_damage_spell_id(school: String) -> String:
	match school:
		"Water":
			return "water_splash"
		"Fire":
			return "flicker"
		"Wind":
			return "gentle_gale"
		"Earth":
			return "stone_spear"
		"Light":
			return "blind"
		"Dark":
			return "cauldron"
		_:
			return ""


func school_new_damage_spell_ids(school: String) -> Array:
	# New level 2 damage spells. Terrain, shield, and curse spells are not default attacks.
	match school:
		"Water":
			return ["tide"]
		"Fire":
			return ["firework"]
		"Wind":
			return ["cold_front"]
		"Earth":
			return ["tanglethorn"]
		"Dark":
			return ["tarnish"]
		_:
			return []


func spell_expected_value(spell: Dictionary) -> float:
	# Damage times hit rate, using the stored spell power and hit.
	return float(spell.get("power", 0)) * float(spell.get("hit", 0))


func enemy_default_spell(unit: Dictionary) -> Dictionary:
	if str(unit.get("class", "")) != "sorcerer":
		return {}
	for sid in unit.get("equipped_spells", []):
		var spell_id := str(sid)
		if spells.has(spell_id) and str(spells[spell_id].get("kind", "")) == "magic":
			return spell_for(unit, spell_id)
	if spells.has("magic_spear"):
		return spells["magic_spear"]
	return {}


func _assign_enemy_sorcerer_spells(unit: Dictionary) -> void:
	var school := str(unit.get("school", ""))
	var basic_id := school_basic_damage_spell_id(school)
	if basic_id == "":
		unit["known_spells"] = ["magic_spear"]
		unit["equipped_spells"] = ["magic_spear"]
		return
	var known: Array = [basic_id]
	var chosen := basic_id
	if int(unit.get("level", 1)) >= 6:
		if not unit.has("spell_levels") or typeof(unit["spell_levels"]) != TYPE_DICTIONARY:
			unit["spell_levels"] = {}
		unit["spell_levels"][basic_id] = 2
		var best_ev := spell_expected_value(spell_for(unit, basic_id))
		for sid in school_new_damage_spell_ids(school):
			var spell_id := str(sid)
			known.append(spell_id)
			var ev := spell_expected_value(spell_for(unit, spell_id))
			if ev > best_ev:
				best_ev = ev
				chosen = spell_id
	unit["known_spells"] = known
	unit["equipped_spells"] = [chosen]


func enemy_stat_floor(chapter: int) -> int:
	return 2 if chapter >= 5 else 1


func _apply_enemy_balance(unit: Dictionary, chapter: int, spec: Dictionary) -> void:
	# HP: +20% for every enemy, then boss grade gets another +20% on that raised HP.
	# Chapter 1 boss lands at 30 HP. Later bosses use the same projection.
	var raised_hp := int(round(float(unit["max_hp"]) * 1.2))
	if bool(spec.get("boss", false)):
		raised_hp = int(round(float(raised_hp) * 1.2))
	unit["max_hp"] = maxi(1, raised_hp)
	unit["hp"] = unit["max_hp"]
	var floor_stat := enemy_stat_floor(chapter)
	var level := int(spec.get("level", 1))
	# TAL flat cut after projection. Levels past 6 keep the level-6 cut of 2.
	var tal_cut := 1 if level <= 5 else 2
	unit["tal"] = maxi(floor_stat, int(unit["tal"]) - tal_cut)
	# Lower INS growth along projection: -1 from level 3, -2 from level 6.
	var ins_cut := 0
	if level >= 6:
		ins_cut = 2
	elif level >= 3:
		ins_cut = 1
	if ins_cut > 0:
		unit["ins"] = maxi(floor_stat, int(unit["ins"]) - ins_cut)
	# Non-boss sorcerers: INT -1 at levels 1-3, INT -2 at level 4 and above.
	if str(unit.get("class", "")) == "sorcerer" and not bool(spec.get("boss", false)):
		var int_cut := 1 if level <= 3 else 2
		unit["int"] = maxi(floor_stat, int(unit["int"]) - int_cut)
	# Chapter 1 boss AGI is dropped by 1 so that boss stays a little easier to hit.
	if chapter == 1 and bool(spec.get("boss", false)):
		unit["agi"] = maxi(floor_stat, int(unit["agi"]) - 1)


func _apply_inborn_and_gear(unit: Dictionary) -> void:
	var promotions := int(unit.get("promotions", 0))
	if unit["name"] == "Feil":
		unit["tal"] += 2 + 2 * promotions
	if unit["name"] == "Altride":
		unit["ins"] += 4 + 4 * promotions
	if unit["name"] in ["Bryon", "Rossven"]:
		var bravery := 3 + 3 * promotions
		unit["max_hp"] += bravery
		unit["hp"] += bravery
	if unit["class"] == "sorcerer":
		unit["int"] += 1 + promotions
	if str(unit.get("promoted", "")) == "guardian":
		unit["def"] += 1
	if str(unit.get("promoted", "")) == "warden":
		unit["wil"] += 1
	if str(unit.get("class_passive", "")) == "heavy_armory" and _heavy_armor_count(unit) >= 2:
		unit["str"] += 1
	for slot in unit["gear"]:
		if slot == "" or not armor.has(slot):
			continue
		var piece: Dictionary = armor[slot]
		unit["max_hp"] += int(piece.get("hp", 0))
		for key in ["str", "tal", "agi", "int", "def", "wil", "ins"]:
			if piece.has(key):
				unit[key] += int(piece[key])
	_apply_set_bonus(unit)
	for eid in unit.get("essence_equipped", []):
		_apply_essence(unit, eid)


func _apply_set_bonus(unit: Dictionary) -> void:
	var sets := {}
	for slot in unit["gear"]:
		if slot == "" or not armor.has(slot):
			continue
		var s: String = armor[slot]["set"]
		sets[s] = int(sets.get(s, 0)) + 1
	if int(sets.get("vest", 0)) >= 2:
		unit["tal"] += 1
		unit["def"] += 1
	if int(sets.get("vest", 0)) >= 3:
		unit["agi"] += 1
	if int(sets.get("mail", 0)) >= 3:
		unit["max_hp"] += 2
		unit["wil"] += 1
	if int(sets.get("robe", 0)) >= 2:
		pass
	if int(sets.get("robe", 0)) >= 3:
		unit["ins"] += 1


func _apply_essence(unit: Dictionary, eid: String) -> void:
	match eid:
		"phantom":
			unit["str"] += 1
			unit["agi"] += 1
		"intuition":
			unit["ins"] += 4
		"life":
			unit["max_hp"] += 8
		"swiftness":
			unit["agi"] += 2


func weapon_of(unit: Dictionary) -> Dictionary:
	var wid := str(unit.get("weapon", ""))
	var weapon: Dictionary
	if wid != "" and weapons.has(wid):
		weapon = weapons[wid].duplicate(true)
	else:
		var magic: bool = str(unit.get("class", "")) in ["sorcerer", "enchanter", "magic_tank"]
		weapon = {"name": "None", "kind": "none", "grade": "", "power": 0, "hit": 50, "min_range": 1, "max_range": 1, "crit": 0, "magic": magic}
	if str(unit.get("promoted", "")) == "juggler" and str(weapon.get("kind", "")) == "dagger":
		weapon["max_range"] = 2
	return weapon


func weapon_classes(weapon_id: String) -> Array:
	if not weapons.has(weapon_id):
		return []
	match str(weapons[weapon_id].get("kind", "")):
		"sword", "axe":
			return ["fighter"]
		"lance":
			return ["fighter", "jockey"]
		"mace":
			return ["fighter", "tank", "magic_tank"]
		"bow", "longbow", "crossbow":
			return ["archer"]
		"dagger":
			return ["rogue"]
		"spellbook":
			return ["sorcerer", "enchanter"]
		_:
			return []


func can_equip_weapon(unit: Dictionary, weapon_id: String) -> bool:
	if not weapons.has(weapon_id):
		return false
	var kind := str(weapons[weapon_id].get("kind", ""))
	var class_id := str(unit.get("class", ""))
	var promoted := str(unit.get("promoted", ""))
	var promotions := int(unit.get("promotions", 0))
	if class_id == "tank" and promotions >= 1:
		return kind in ["lance", "axe", "mace"]
	if promoted == "hussar":
		return kind in ["lance", "sword"]
	return class_id in weapon_classes(weapon_id)


func hit_bonus(unit: Dictionary) -> int:
	var bonus := 0
	if unit["class"] in ["fighter", "archer"]:
		bonus += 5 + 5 * int(unit.get("promotions", 0))
	for slot in unit["gear"]:
		if slot != "" and armor.has(slot):
			bonus += int(armor[slot].get("hit", 0))
	if int(unit.get("gear", []).count("squire_robe")) + int(unit.get("gear", []).count("special_squire_robe")) >= 1:
		var robe_count := 0
		for slot in unit["gear"]:
			if slot != "" and armor.has(slot) and armor[slot]["set"] == "robe":
				robe_count += 1
		if robe_count >= 2:
			bonus += 5
		if robe_count >= 3:
			bonus += 5
	if "precision" in unit.get("essence_equipped", []):
		bonus += 10
	bonus += int(unit.get("hit_temp", 0))
	return bonus


func avoid_bonus(unit: Dictionary) -> int:
	var bonus := 0
	if unit["class"] == "rogue":
		bonus += 10 + 5 * int(unit.get("promotions", 0))
	for slot in unit["gear"]:
		if slot != "" and armor.has(slot):
			bonus += int(armor[slot].get("avoid", 0))
	if "trickster" in unit.get("essence_equipped", []):
		bonus += 10
	if "phantom" in unit.get("essence_equipped", []):
		bonus += 5
	bonus += int(unit.get("avoid_temp", 0))
	bonus += int(unit.get("crack_avoid", 0))
	if str(unit.get("id", "")) == "calipa" or str(unit.get("name", "")) == "Calipa":
		var max_hp := maxi(1, int(unit.get("max_hp", 1)))
		if float(unit.get("hp", 0)) / float(max_hp) < 0.9:
			bonus += 15
	return bonus


func crit_bonus(unit: Dictionary) -> int:
	var bonus := int(weapon_of(unit).get("crit", 0))
	if unit["class"] == "rogue":
		bonus += 10 + 5 * int(unit.get("promotions", 0))
	if "spark" in unit.get("essence_equipped", []):
		bonus += 5
	if "phantom" in unit.get("essence_equipped", []):
		bonus += 5
	if "death" in unit.get("essence_equipped", []):
		bonus += 10
	if str(unit.get("promoted", "")) == "assassin":
		bonus += 5
	return bonus


func gear_classes(piece_id: String) -> Array:
	if piece_id == "shield":
		return ["tank"]
	if not armor.has(piece_id):
		return []
	match str(armor[piece_id].get("set", "")):
		"vest":
			return ["fighter", "archer", "rogue"]
		"mail":
			return ["tank", "magic_tank", "jockey"]
		"robe":
			return ["sorcerer", "enchanter"]
		"shield":
			return ["tank"]
		_:
			return []


func class_label(class_id: String) -> String:
	if class_id == "magic_tank":
		return "magic tank"
	return class_id


func is_spellcaster(data: Dictionary) -> bool:
	return str(data.get("class", "")) in ["sorcerer", "enchanter"]


func _heavy_armor_count(unit: Dictionary) -> int:
	var n := 0
	for slot in unit.get("gear", []):
		if str(slot) != "" and armor.has(slot) and str(armor[slot].get("set", "")) == "mail":
			n += 1
	return n


func can_equip_piece(unit: Dictionary, piece_id: String) -> bool:
	if str(unit.get("class_passive", "")) == "heavy_armory" and piece_id != "" and armor.has(piece_id) and str(armor[piece_id].get("set", "")) == "mail":
		return true
	return str(unit.get("class", "")) in gear_classes(piece_id)


func damage_reduction(unit: Dictionary) -> int:
	var dr := 0
	var mail_pieces := 0
	var mail_grade := ""
	for slot in unit["gear"]:
		if slot != "" and armor.has(slot):
			dr += int(armor[slot].get("dr", 0))
			if armor[slot]["set"] == "mail":
				mail_pieces += 1
				mail_grade = str(armor[slot].get("grade", mail_grade))
	if mail_pieces >= 3 and mail_grade in ["Adventurer", "Well-made", "Craftman's"]:
		dr += 1
	elif mail_pieces >= 2 and mail_grade in ["Well-made", "Craftman's"]:
		dr += 1
	if str(unit.get("class_passive", "")) == "heavy_armory" and mail_pieces >= 2:
		dr += 1
	dr += int(unit.get("dr_temp", 0))
	return dr


func set_piece_count(gear: Array, set_name: String) -> int:
	var n := 0
	for slot in gear:
		if str(slot) != "" and armor.has(slot) and str(armor[slot]["set"]) == set_name:
			n += 1
	return n


func set_bonus_text(set_name: String) -> Dictionary:
	match set_name:
		"vest":
			return {"two": "TAL +1, DEF +1", "three": "AGI +1"}
		"mail":
			return {"two": "Received crit damage −15%", "three": "HP +2, WIL +1"}
		"robe":
			return {"two": "Hit +5", "three": "Hit +5, INS +1"}
		_:
			return {"two": "", "three": ""}


func weapon_extra_text(weapon: Dictionary) -> String:
	var parts: PackedStringArray = []
	var crit := int(weapon.get("crit", 0))
	if crit != 0:
		parts.append("Crit %+d" % crit)
	if bool(weapon.get("bleed", false)):
		parts.append("Bleed")
	if bool(weapon.get("fading_echo", false)):
		parts.append("Fading echo")
	if bool(weapon.get("magic", false)):
		parts.append("Magic")
	var min_range := int(weapon.get("min_range", 1))
	var max_range := int(weapon.get("max_range", 1))
	if min_range != 1 or max_range != 1:
		if min_range == max_range:
			parts.append("Range %d" % min_range)
		else:
			parts.append("Range %d-%d" % [min_range, max_range])
	return ", ".join(parts)


const STARTING_GAEL := 1000
const POTION_PRICE := 300
const BOSS_KILL_GAEL := 1000
const POTION_HEAL := 10
const STARTING_SEEDS := 2
const TREAT_GAEL := 1000
const TREAT_SEEDS := 1

const SQUIRE_WEAPON_PRICES := {
	"squire_sword": 1200,
	"squire_axe": 1200,
	"squire_lance": 1200,
	"squire_mace": 1000,
	"squire_bow": 800,
	"squire_longbow": 1000,
	"squire_crossbow": 1200,
	"squire_dagger": 1500,
	"squire_spellbook": 600,
}

const SQUIRE_GEAR_PRICES := {
	"squire_vest": 800,
	"squire_mail": 800,
	"squire_robe": 800,
	"squire_pants": 600,
	"squire_pauldron": 600,
	"squire_sash": 600,
	"squire_gloves": 1000,
	"squire_helmet": 1000,
	"squire_brooch": 1000,
}

const ADVENTURER_WEAPON_IDS := {
	"squire_sword": "adventurer_sword",
	"squire_axe": "adventurer_axe",
	"squire_lance": "adventurer_lance",
	"squire_mace": "adventurer_mace",
	"squire_bow": "adventurer_bow",
	"squire_longbow": "adventurer_longbow",
	"squire_crossbow": "adventurer_crossbow",
	"squire_dagger": "adventurer_dagger",
	"squire_spellbook": "adventurer_shop_spellbook",
}

const ADVENTURER_GEAR_IDS := {
	"squire_vest": "adventurer_vest",
	"squire_mail": "adventurer_mail",
	"squire_robe": "adventurer_robe",
	"squire_pants": "adventurer_pants",
	"squire_pauldron": "adventurer_pauldron",
	"squire_sash": "adventurer_sash",
	"squire_gloves": "adventurer_gloves",
	"squire_helmet": "adventurer_helmet",
	"squire_brooch": "adventurer_brooch",
}


func round_price_to_10(amount: float) -> int:
	return int(round(amount / 10.0) * 10.0)


func adventurer_price(squire_price: int) -> int:
	return round_price_to_10(float(squire_price) * 1.6)


func item_price(item_id: String) -> int:
	if item_id == "potion":
		return POTION_PRICE
	if SQUIRE_WEAPON_PRICES.has(item_id):
		return int(SQUIRE_WEAPON_PRICES[item_id])
	if SQUIRE_GEAR_PRICES.has(item_id):
		return int(SQUIRE_GEAR_PRICES[item_id])
	for squire_id in ADVENTURER_WEAPON_IDS:
		if str(ADVENTURER_WEAPON_IDS[squire_id]) == item_id:
			return adventurer_price(int(SQUIRE_WEAPON_PRICES[squire_id]))
	for squire_id in ADVENTURER_GEAR_IDS:
		if str(ADVENTURER_GEAR_IDS[squire_id]) == item_id:
			return adventurer_price(int(SQUIRE_GEAR_PRICES[squire_id]))
	return -1


func shop_stock(chapter: int) -> Array:
	var stock: Array = ["potion"]
	if chapter >= 3:
		for item_id in SQUIRE_WEAPON_PRICES:
			stock.append(item_id)
		for item_id in SQUIRE_GEAR_PRICES:
			stock.append(item_id)
	if chapter >= 6:
		for squire_id in ADVENTURER_WEAPON_IDS:
			stock.append(ADVENTURER_WEAPON_IDS[squire_id])
		for squire_id in ADVENTURER_GEAR_IDS:
			stock.append(ADVENTURER_GEAR_IDS[squire_id])
	return stock


func gear_stat_lines(piece_id: String) -> PackedStringArray:
	var lines: PackedStringArray = []
	if not armor.has(piece_id):
		return lines
	var piece: Dictionary = armor[piece_id]
	lines.append(str(piece["name"]))
	lines.append("Damage reduction %d" % int(piece.get("dr", 0)))
	lines.append("HP %+d" % int(piece.get("hp", 0)))
	for key in ["str", "tal", "agi", "int", "def", "wil", "ins"]:
		if piece.has(key):
			lines.append("%s %+d" % [str(key).to_upper(), int(piece[key])])
	if piece.has("hit"):
		lines.append("Hit %+d" % int(piece["hit"]))
	if piece.has("avoid"):
		lines.append("Avoid %+d" % int(piece["avoid"]))
	if piece.has("crit_dmg"):
		lines.append("Received crit damage %+d" % int(piece["crit_dmg"]))
	return lines


const ARCHER_SKILL_IDS := [
	"aimed_shot", "longshot", "piercing_shot", "evasive_shot", "pin_down",
	"falling_star", "fairy_shot", "whisper",
]

const CLASS_SKILL_IDS := [
	"slash", "dangerous_game", "body_crusher", "sturdy_fighter", "offensive_stance", "restore",
	"team_morale", "team_leader", "team_mentality", "avenge", "energy", "ultimate_violence",
	"mystic_shield", "spellflux", "double", "traction", "trickster", "bloodtide", "battle_charge",
]


func is_archer_skill(spell_id: String) -> bool:
	return spell_id in ARCHER_SKILL_IDS


func is_class_skill(spell_id: String) -> bool:
	return spell_id in CLASS_SKILL_IDS


func is_managed_spell(spell_id: String) -> bool:
	return spells.has(spell_id) and not is_archer_skill(spell_id) and not is_class_skill(spell_id)


func archer_school_skills(promoted: String) -> Array:
	match promoted:
		"longbowman":
			return ["longshot", "piercing_shot"]
		"crossbowman":
			return ["evasive_shot", "pin_down"]
		"spellbow":
			return ["falling_star", "fairy_shot", "whisper"]
		_:
			return []


func learned_archer_school_skill(data: Dictionary) -> String:
	for sid in data.get("known_spells", []):
		var spell_id := str(sid)
		if spell_id != "aimed_shot" and is_archer_skill(spell_id):
			return spell_id
	return ""


func _ensure_sorcerer_inborn(data: Dictionary) -> void:
	if str(data.get("class", "")) != "sorcerer":
		return
	if str(data.get("side", "player")) == "enemy":
		return
	if str(data.get("weapon", "")) == "magic_spear" or str(data.get("weapon", "")) == "":
		data["weapon"] = "squire_spellbook"
	if not data.has("known_spells") or typeof(data["known_spells"]) != TYPE_ARRAY:
		data["known_spells"] = []
	if "heal" not in data["known_spells"]:
		data["known_spells"].append("heal")
	if "magic_spear" not in data["known_spells"]:
		data["known_spells"].append("magic_spear")


func _ensure_enchanter_inborn(data: Dictionary) -> void:
	if str(data.get("class", "")) != "enchanter":
		return
	if str(data.get("side", "player")) == "enemy":
		return
	if str(data.get("weapon", "")) == "":
		data["weapon"] = "adventurer_shop_spellbook"
	if not data.has("known_spells") or typeof(data["known_spells"]) != TYPE_ARRAY:
		data["known_spells"] = []
	if "heal" not in data["known_spells"]:
		data["known_spells"].append("heal")
	if "magic_spear" not in data["known_spells"]:
		data["known_spells"].append("magic_spear")
	if "light_coat" not in data["known_spells"]:
		data["known_spells"].append("light_coat")


func ensure_spell_loadout(data: Dictionary) -> void:
	_ensure_sorcerer_inborn(data)
	_ensure_enchanter_inborn(data)
	if not data.has("known_spells") or typeof(data["known_spells"]) != TYPE_ARRAY:
		data["known_spells"] = []
	var cleaned_known: Array = []
	for sid in data["known_spells"]:
		var known_id := str(sid)
		if is_managed_spell(known_id) and known_id not in cleaned_known:
			cleaned_known.append(known_id)
		elif str(data.get("class", "")) == "archer" and is_archer_skill(known_id) and known_id not in cleaned_known:
			cleaned_known.append(known_id)
		elif is_class_skill(known_id) and known_id not in cleaned_known:
			cleaned_known.append(known_id)
	if str(data.get("class", "")) == "archer" and "aimed_shot" not in cleaned_known:
		cleaned_known.append("aimed_shot")
	data["known_spells"] = cleaned_known
	ensure_class_skills(data)
	if not data.has("equipped_spells") or typeof(data["equipped_spells"]) != TYPE_ARRAY:
		data["equipped_spells"] = data["known_spells"].duplicate()
	var known: Array = data["known_spells"]
	var equipped: Array = []
	for sid in data["equipped_spells"]:
		var spell_id := str(sid)
		if spell_id in known and is_managed_spell(spell_id) and spell_id not in equipped:
			equipped.append(spell_id)
	if is_spellcaster(data):
		while equipped.size() > SPELL_EQUIP_LIMIT:
			equipped.pop_back()
	data["equipped_spells"] = equipped


func try_equip_spell(data: Dictionary, spell_id: String) -> bool:
	ensure_spell_loadout(data)
	if not is_managed_spell(spell_id) or spell_id not in data["known_spells"]:
		return false
	if spell_id in data["equipped_spells"]:
		return true
	if is_spellcaster(data) and data["equipped_spells"].size() >= SPELL_EQUIP_LIMIT:
		return false
	data["equipped_spells"].append(spell_id)
	return true


func unequip_spell(data: Dictionary, spell_id: String) -> void:
	ensure_spell_loadout(data)
	data["equipped_spells"].erase(spell_id)


func learn_spell(data: Dictionary, spell_id: String) -> void:
	ensure_spell_loadout(data)
	if spell_id not in data["known_spells"]:
		data["known_spells"].append(spell_id)
	if is_class_skill(spell_id):
		data["class_active"] = spell_id
		return
	try_equip_spell(data, spell_id)


func usable_skill_ids(unit: Dictionary) -> Array:
	ensure_spell_loadout(unit)
	if is_spellcaster(unit):
		return unit.get("equipped_spells", []).duplicate()
	var ids: Array = []
	if str(unit.get("class", "")) == "archer":
		ids.append("aimed_shot")
	for sid in unit.get("known_spells", []):
		var spell_id := str(sid)
		if spell_id not in ids:
			ids.append(spell_id)
	var active := str(unit.get("class_active", ""))
	if is_class_skill(active) and active not in ids:
		ids.append(active)
	return ids


func spell_level(data: Dictionary, spell_id: String) -> int:
	return int(data.get("spell_levels", {}).get(spell_id, 1))


func spell_for(data: Dictionary, spell_id: String) -> Dictionary:
	if not spells.has(spell_id):
		return {}
	var spell: Dictionary = spells[spell_id].duplicate(true)
	if spell_level(data, spell_id) < 2:
		return spell
	spell["name"] = "%s lv2" % str(spell["name"])
	spell["level"] = 2
	match spell_id:
		"water_splash", "flicker":
			spell["power"] = int(spell.get("power", 0)) + 1
			spell["hit"] = int(spell.get("hit", 0)) + 5
			spell["description"] = "%s Power +1. Hit +5." % str(spells[spell_id].get("description", ""))
		"gentle_gale":
			spell["hit"] = int(spell.get("hit", 0)) + 8
			spell["gale_heal"] = true
			spell["description"] = "Wind damage. Hit +8. Heals self and adjacent allies for 30% of damage dealt."
		"stone_spear":
			spell["power"] = int(spell.get("power", 0)) + 1
			spell["hit"] = int(spell.get("hit", 0)) + 3
			spell["description"] = "Earth damage. Power +1. Hit +3."
		"light_coat":
			spell["shield_int"] = 0.15
			spell["self_shield_ratio"] = 0.5
			spell["description"] = "Shield equals 6 HP plus 15% INT. Also shields the caster for 50% of that shield."
		"blind":
			spell["power"] = int(spell.get("power", 0)) + 1
			spell["hit"] = int(spell.get("hit", 0)) + 10
			spell["description"] = "Light damage. Power +1. Hit +10."
		"cauldron":
			spell["power"] = int(spell.get("power", 0)) + 1
			spell["move_down_turns"] = 2
			spell["description"] = "Dark damage. Power +1. Drain HP. Enemy movement -1 for 2 turns."
		"heal":
			spell["heal_ratio"] = 1.3
			spell["description"] = "Heal an ally or self. Amount is 130% INT."
	return spell


func upgrade_learned_spells(data: Dictionary) -> Array:
	if str(data.get("class", "")) != "sorcerer":
		return []
	if not data.has("spell_levels") or typeof(data["spell_levels"]) != TYPE_DICTIONARY:
		data["spell_levels"] = {}
	var upgraded: Array = []
	for sid in data.get("known_spells", []):
		var spell_id := str(sid)
		if spell_id in ["water_splash", "flicker", "gentle_gale", "stone_spear", "light_coat", "blind", "cauldron", "heal"]:
			if int(data["spell_levels"].get(spell_id, 1)) < 2:
				data["spell_levels"][spell_id] = 2
				upgraded.append(spell_id)
	return upgraded


func upgrade_taplen_gear(data: Dictionary) -> void:
	if str(data.get("name", "")) != "Taplen":
		return
	var gear: Array = data.get("gear", [])
	var mapping := {
		"special_squire_robe": "adventurer_robe",
		"special_squire_sash": "adventurer_sash",
		"special_squire_brooch": "adventurer_brooch",
		"squire_robe": "adventurer_robe",
		"squire_sash": "adventurer_sash",
		"squire_brooch": "adventurer_brooch",
	}
	for i in gear.size():
		var piece := str(gear[i])
		if mapping.has(piece):
			gear[i] = mapping[piece]
	data["gear"] = gear


func spell_stat_lines(spell_id: String, data: Dictionary = {}) -> PackedStringArray:
	var lines: PackedStringArray = []
	if not spells.has(spell_id):
		return lines
	var spell: Dictionary = spell_for(data, spell_id) if not data.is_empty() else spells[spell_id]
	lines.append(str(spell["name"]))
	var kind := str(spell.get("kind", ""))
	if kind == "buff" and bool(spell.get("class_skill", false)):
		if bool(spell.get("no_action", false)):
			lines.append("Self buff. Does not cost an action.")
		elif bool(spell.get("self_cast", false)):
			lines.append("Self buff.")
	if kind == "heal":
		if float(spell.get("heal_ratio", 1.0)) > 1.0:
			lines.append("Heal 130% INT")
		else:
			lines.append("Heal follows INT")
		lines.append("Range %d" % int(spell.get("range", 1)))
		lines.append("Hit %d" % int(spell.get("hit", 100)))
	elif kind == "shield":
		if bool(spell.get("reactive", false)):
			lines.append("Shield 30% INT on self")
			lines.append("Always triggers when an enemy starts combat")
			lines.append("Shields before damage")
			lines.append("Hit %d" % int(spell.get("hit", 0)))
			lines.append("No cooldown")
		elif spell.has("shield_int"):
			lines.append("Shield %d HP + 15%% INT" % int(spell.get("power", 0)))
			lines.append("Caster also gains 50% of the shield")
			var min_range := int(spell.get("min_range", 1))
			var max_range := int(spell.get("range", 1))
			if min_range != max_range:
				lines.append("Range %d-%d" % [min_range, max_range])
			else:
				lines.append("Range %d" % max_range)
			lines.append("Ally or self")
		else:
			lines.append("Shield %d HP" % int(spell.get("power", 0)))
			var min_range := int(spell.get("min_range", 1))
			var max_range := int(spell.get("range", 1))
			if min_range != max_range:
				lines.append("Range %d-%d" % [min_range, max_range])
			else:
				lines.append("Range %d" % max_range)
			lines.append("Ally or self")
	elif kind == "physical":
		if spell.has("power_bonus"):
			lines.append("Power %+d" % int(spell["power_bonus"]))
		if spell.has("hit_bonus"):
			lines.append("Hit %+d" % int(spell["hit_bonus"]))
		if bool(spell.get("follow_up", false)):
			lines.append("Follow-up possible")
		if bool(spell.get("use_weapon_range", false)):
			lines.append("Uses weapon range")
	elif kind == "terrain":
		lines.append("Hit %d" % int(spell.get("hit", 0)))
		lines.append("Range %d" % int(spell.get("range", 1)))
		lines.append("Adjacent hex")
		lines.append("Lasts %d turns" % int(spell.get("crack_turns", 3)))
	elif kind == "curse":
		lines.append("Hit %d" % int(spell.get("hit", 0)))
		var curse_min := int(spell.get("min_range", 1))
		var curse_max := int(spell.get("range", 1))
		if curse_min != curse_max:
			lines.append("Range %d-%d" % [curse_min, curse_max])
		else:
			lines.append("Range %d" % curse_max)
	else:
		if spell.has("power"):
			lines.append("Power %d" % int(spell.get("power", 0)))
		else:
			lines.append("Power unset")
		lines.append("Hit %d" % int(spell.get("hit", 0)))
		if str(spell.get("area", "")) == "front_1x3":
			lines.append("Area 1 horizontal by 3 vertical hexes in front")
		elif spell.has("range"):
			var min_range := int(spell.get("min_range", 1))
			var max_range := int(spell.get("range", 1))
			if min_range != max_range:
				lines.append("Range %d-%d" % [min_range, max_range])
			else:
				lines.append("Range %d" % max_range)
		else:
			lines.append("Range unset")
	if str(spell.get("school", "")) != "":
		lines.append("School %s" % str(spell["school"]))
	if bool(spell.get("no_cooldown", false)):
		if "No cooldown" not in lines:
			lines.append("No cooldown")
	elif int(spell.get("cooldown", 0)) > 0:
		var turns := int(spell["cooldown"])
		if turns == 1:
			lines.append("Cooldown 1 turn")
		else:
			lines.append("Cooldown %d turns" % turns)
	elif not spell.has("cooldown") and str(spell.get("school", "")) != "":
		lines.append("Cooldown unset")
	if bool(spell.get("drain", false)):
		lines.append("Drains HP")
	if int(spell.get("move_down", 0)) > 0:
		if int(spell.get("move_down_turns", 0)) > 0:
			lines.append("Enemy movement -%d for %d turns" % [int(spell["move_down"]), int(spell["move_down_turns"])])
		else:
			lines.append("Enemy movement -%d" % int(spell["move_down"]))
	if bool(spell.get("gale_heal", false)):
		lines.append("Heals self and adjacent allies 30% of damage")
	return lines


func character_skills(data: Dictionary) -> Array:
	ensure_spell_loadout(data)
	var skills: Array = []
	for sid in data.get("known_spells", []):
		var spell_id := str(sid)
		if not spells.has(spell_id):
			continue
		if not is_archer_skill(spell_id) and not is_managed_spell(spell_id) and not is_class_skill(spell_id):
			continue
		var spell: Dictionary = spell_for(data, spell_id)
		skills.append({
			"id": spell_id,
			"name": str(spell["name"]),
			"kind": "active",
			"description": str(spell.get("description", "")),
		})
	for passive in _passive_skills(data):
		skills.append(passive)
	return skills


func _passive_skills(data: Dictionary) -> Array:
	var out: Array = []
	var class_id := str(data.get("class", ""))
	var name := str(data.get("name", ""))
	match class_id:
		"fighter":
			out.append(_passive("precision", "Precision", "Hit +5. Extra +5 for each promotion."))
			match str(data.get("promoted", "")):
				"swordsman":
					out.append(_passive("perfect_timing", "Perfect timing", "During combat, has a (TAL*1.2)% chance of blocking the physical retaliate damage."))
				"axeman":
					out.append(_passive("pit_fighting", "Pit fighting", "When receiving ranged damage, has a (TAL*1.5)% chance of deflecting 50% of the damage received. Deflect means the axeman receives only part of the damage and returns the other part."))
				"lancer":
					match str(data.get("class_passive", "")):
						"heavy_armory":
							out.append(_passive("heavy_armory", "Heavy armory", "Can equip heavy armor gear. When equipping at least 2 pieces of heavy armor gear, gains +1 STR and +1 damage reduction."))
						"piercing":
							out.append(_passive("piercing", "Piercing", "When actively attacking, has a (TAL+STR)% chance of dealing +2 damage, and extra +2 against tanks."))
						_:
							out.append(_passive("piercing", "Piercing", "When actively attacking, has a (TAL+STR)% chance of dealing +2 damage, and extra +2 against tanks."))
							out.append(_passive("heavy_armory", "Heavy armory", "Can equip heavy armor gear. When equipping at least 2 pieces of heavy armor gear, gains +1 STR and +1 damage reduction."))
		"sorcerer":
			out.append(_passive("wisdom", "Wisdom", "INT +1. Extra +1 for each promotion."))
		"enchanter":
			out.append(_passive("enchantment", "Enchantment", "Whenever you buff a friendly character, they gain a shield (value = INT * 0.2) for 1 turn."))
		"archer":
			out.append(_passive("precision", "Precision", "Hit +5. Extra +5 for each promotion."))
			match str(data.get("promoted", "")):
				"longbowman":
					out.append(_passive("patience", "Patience", "No follow-up. The shot gains bonus damage equal to 50% TAL."))
				"crossbowman":
					out.append(_passive("multishot", "Multishot", "Two shots at 70% damage. Each shot has a (TAL times 2)% follow-up chance."))
				"spellbow":
					out.append(_passive("magic_shot", "Magic Shot", "30% of the shot is physical and 70% is magic. DEF reduces only the physical 30%. WIL reduces only the magic 70%. The magic part gains ((INT + TAL) times 2) bonus crit chance. A crit deals 1.3 times damage."))
		"tank":
			out.append(_passive("resistance", "Resistance", "Whichever of DEF or WIL is lower gets +1 in damage calculation. Extra +1 for each promotion."))
			match str(data.get("promoted", "")):
				"guardian":
					out.append(_passive("shelter", "Shelter", "+1 DEF. Once per map, can take damage that would kill an adjacent ally."))
				"warden":
					out.append(_passive("strong_willed", "Strong-willed", "+1 WIL. Stores 20% of magic damage received as energy, and spends it as bonus magic damage on the next attack."))
				"juggernaut":
					out.append(_passive("berserk", "Berserk", "At 100% HP, STR +2. From 70% to 99%, STR +1 and AGI +1. From 50% to 69%, AGI +1 and avoid +5. From 30% to 49%, DEF +2 and WIL +2. Below 30%, the next attack restores 80% of that damage as HP."))
		"magic_tank":
			var drain_level := 1 + int(data.get("promotions", 0))
			var drain_pct := 20
			if drain_level >= 3:
				drain_pct = 30
			elif drain_level == 2:
				drain_pct = 25
			out.append(_passive("mace_drain", "Mace drain", "A mace hit deals purely magical damage. Level %d restores %d%% of that damage as HP." % [mini(drain_level, 3), drain_pct]))
			match str(data.get("promoted", "")):
				"sentinel":
					out.append(_passive("cleanse", "Cleanse", "Magic damage +1. Debuffs received last 1 less turn."))
				"purifier":
					out.append(_passive("soul_crushing", "Soul crushing", "Mace hit deals +2 damage. Enemy STR -2 and WIL -2 for 2 turns."))
		"rogue":
			out.append(_passive("dexterity", "Dexterity", "Crit +10, avoid +10. Both rise by 5 after each promotion."))
			out.append(_passive("backstab", "Backstab", "Hitting from behind deals +2 damage."))
			match str(data.get("promoted", "")):
				"juggler":
					out.append(_passive("throw", "Throw", "Daggers can be thrown. Range 1 is melee. Range 2 is a throw and deals +2 damage. Follow-up damage 30% to 50%."))
				"assassin":
					out.append(_passive("cutthroat", "Cutthroat", "Crit +5. Damage +2 from behind. Follow-up damage 40% to 60%."))
		"jockey":
			out.append(_passive("jockey_guard", "Guard", "If an attack hits, the next damage received is reduced by 2."))
			match str(data.get("promoted", "")):
				"knight":
					out.append(_passive("protect_and_fight", "Protect and fight", "Damage dealt +2 if an ally is adjacent. Damage received -2 if at least 2 enemies are adjacent. Knight is a jockey promotion, not a tank."))
				"hussar":
					out.append(_passive("hit_and_run", "Hit and run", "Active attack damage +1. After an active attack, can move at most 2 hexes."))
					out.append(_passive("equestrian_mastery", "Equestrian mastery", "CD 2. CD counts after the charge is consumed. For every 10 hexes moved, a charge is stored. The next attack consumes the charge, dealing 50% bonus damage and restore 80% of this bonus damage as HP."))
	match name:
		"Karl":
			out.append(_passive("karl_follow_up", "Follow-up", "If AGI is higher than the enemy, follow-up is guaranteed."))
		"Resa":
			out.append(_passive("mercy", "Mercy", "Heal +20%. Heal EXP +20%."))
		"Hectarra":
			out.append(_passive("fast_learner", "Fast learner", "Combat EXP +30%."))
		"Feil":
			out.append(_passive("snipers_wrist", "Sniper's Wrist", "TAL +2. Extra +2 after each promotion."))
		"Bryon":
			out.append(_passive("bravery", "Bravery", "HP +3. Extra +3 for each promotion."))
		"Taplen":
			out.append(_passive("familys_heirloom", "Family's heirloom", "Gear rises one grade on each promotion."))
		"Norton":
			out.append(_passive("ignition", "Ignition", "Fire spells deal +1 damage and bleed."))
		"Ignar":
			out.append(_passive("veteran", "Veteran", "If STR is higher than the enemy, damage +2. Extra +1 for each promotion."))
		"Calipa":
			out.append(_passive("lightning_reflexes", "Lightning reflexes", "If HP is lower than 90%, avoid +15."))
		"Pisto":
			out.append(_passive("fair_fight", "Fair fight", "Neither Pisto nor the opponent can have follow-up damage."))
		"Altride":
			out.append(_passive("clear_mind", "Clear mind", "INS +4. Extra +4 after each promotion."))
		"Yaleo":
			out.append(_passive("speedcast", "Speedcast", "Casting the first buff allows you to cast another spell."))
	return out


func _passive(id: String, name: String, description: String) -> Dictionary:
	return {"id": id, "name": name, "kind": "passive", "description": description}


func promotion_active_ids(route_id: String) -> Array:
	match route_id:
		"swordsman":
			return ["slash", "dangerous_game"]
		"axeman":
			return ["body_crusher", "sturdy_fighter"]
		"lancer":
			return ["offensive_stance", "restore"]
		"guardian":
			return ["team_morale", "team_leader"]
		"warden":
			return ["team_mentality", "avenge"]
		"juggernaut":
			return ["energy", "ultimate_violence"]
		"sentinel":
			return ["mystic_shield", "spellflux"]
		"juggler":
			return ["trickster"]
		"assassin":
			return ["bloodtide"]
		"knight":
			return ["battle_charge"]
		_:
			return []


func promotion_passive_ids(route_id: String) -> Array:
	if route_id == "lancer":
		return ["piercing", "heavy_armory"]
	return []


func purifier_level6_skills() -> Array:
	return ["double", "traction"]


func learned_purifier_skill(data: Dictionary) -> String:
	for sid in data.get("known_spells", []):
		var spell_id := str(sid)
		if spell_id in purifier_level6_skills():
			return spell_id
	var active := str(data.get("class_active", ""))
	if active in purifier_level6_skills():
		return active
	return ""


func grant_class_skill(data: Dictionary, spell_id: String) -> void:
	if not is_class_skill(spell_id):
		return
	if not data.has("known_spells") or typeof(data["known_spells"]) != TYPE_ARRAY:
		data["known_spells"] = []
	if spell_id not in data["known_spells"]:
		data["known_spells"].append(spell_id)
	data["class_active"] = spell_id


func grant_promotion_skills(data: Dictionary) -> void:
	var route_id := str(data.get("promoted", ""))
	if route_id == "":
		return
	var passives := promotion_passive_ids(route_id)
	if passives.size() == 1:
		data["class_passive"] = str(passives[0])
	elif passives.size() > 1 and str(data.get("class_passive", "")) == "":
		pass
	var actives := promotion_active_ids(route_id)
	if actives.size() == 1:
		grant_class_skill(data, str(actives[0]))
	elif actives.size() > 1 and str(data.get("class_active", "")) != "":
		grant_class_skill(data, str(data.get("class_active", "")))


func ensure_class_skills(data: Dictionary) -> void:
	if int(data.get("promotions", 0)) < 1:
		return
	grant_promotion_skills(data)
	var active := str(data.get("class_active", ""))
	if is_class_skill(active):
		if not data.has("known_spells") or typeof(data["known_spells"]) != TYPE_ARRAY:
			data["known_spells"] = []
		if active not in data["known_spells"]:
			data["known_spells"].append(active)


func ensure_essence_state(data: Dictionary) -> void:
	if not data.has("essence_ready") or typeof(data["essence_ready"]) != TYPE_ARRAY:
		data["essence_ready"] = []
	if not data.has("essence_owned") or typeof(data["essence_owned"]) != TYPE_ARRAY:
		data["essence_owned"] = []
	if not data.has("essence_equipped") or typeof(data["essence_equipped"]) != TYPE_ARRAY:
		data["essence_equipped"] = []
	if not data.has("essence_progress") or typeof(data["essence_progress"]) != TYPE_DICTIONARY:
		data["essence_progress"] = {}


func essence_by_id(eid: String) -> Dictionary:
	for ess in essence:
		if str(ess.get("id", "")) == eid:
			return ess
	return {}


func mark_essence_ready(data: Dictionary, eid: String) -> void:
	ensure_essence_state(data)
	if eid != "" and eid not in data["essence_ready"]:
		data["essence_ready"].append(eid)


func essence_condition_met(data: Dictionary, eid: String) -> bool:
	ensure_essence_state(data)
	return eid in data["essence_ready"]


func essence_can_buy(data: Dictionary, eid: String) -> bool:
	ensure_essence_state(data)
	if int(data.get("promotions", 0)) < 1:
		return false
	if eid in data["essence_owned"]:
		return false
	return essence_condition_met(data, eid)


func essence_menu_open(roster: Dictionary) -> bool:
	for cid in roster:
		var data: Dictionary = roster[cid]
		ensure_essence_state(data)
		if int(data.get("promotions", 0)) < 1:
			continue
		if data["essence_owned"].size() > 0:
			return true
		for eid in data["essence_ready"]:
			if str(eid) not in data["essence_owned"]:
				return true
	return false


func essence_equip_limit(data: Dictionary) -> int:
	return 1 if int(data.get("promotions", 0)) >= 1 else 0


func spell_role_label(spell_id: String) -> String:
	if not spells.has(spell_id):
		return ""
	var kind := str(spells[spell_id].get("kind", ""))
	match kind:
		"heal":
			return "heal spell"
		"shield":
			return "buff spell"
		"magic", "physical":
			return "damage spell"
		"curse":
			return "curse spell"
		"terrain":
			return "terrain spell"
		_:
			return "buff spell"


func school_spell_ids(school: String) -> Array:
	match school:
		"Water":
			return ["water_splash"]
		"Fire":
			return ["flicker"]
		"Wind":
			return ["gentle_gale"]
		"Earth":
			return ["stone_spear"]
		"Light":
			return ["light_coat", "blind"]
		"Dark":
			return ["cauldron"]
		_:
			return []


func school_lv2_spell_ids(school: String) -> Array:
	match school:
		"Water":
			return ["tide"]
		"Fire":
			return ["firework"]
		"Wind":
			return ["cold_front"]
		"Earth":
			return ["tanglethorn", "stonecrack"]
		"Light":
			return ["wisp"]
		"Dark":
			return ["tarnish", "wither"]
		_:
			return []


func spell_unlocks_at_level_6(spell_id: String) -> bool:
	for school in ["Water", "Fire", "Wind", "Earth", "Light", "Dark"]:
		if spell_id in school_lv2_spell_ids(school):
			return true
	if is_archer_skill(spell_id) and spell_id != "aimed_shot":
		return true
	return spell_id in purifier_level6_skills()


func spell_has_range(spell: Dictionary) -> bool:
	return spell.has("range") or bool(spell.get("use_weapon_range", false)) or str(spell.get("area", "")) != "" or bool(spell.get("reactive", false)) or bool(spell.get("self_cast", false))


func elixir_effect(item_id: String) -> String:
	match item_id:
		"Elixir of Power", "elixir_of_power":
			return "STR +1 or INT +1."
		"Elixir of stamina", "elixir_of_stamina":
			return "Max HP +3."
		_:
			return ""


func is_elixir_item(item_id: String) -> bool:
	return elixir_effect(item_id) != ""


func promotion_unlock_level(data: Dictionary) -> int:
	if str(data.get("class", "")) == "sorcerer" and str(data.get("school", "")) == "Light":
		return 10
	return 6


func promotion_routes(data: Dictionary) -> Array:
	var class_id := str(data.get("class", ""))
	match class_id:
		"fighter":
			return [
				{"id": "swordsman", "name": "Swordsman", "boosts": [2, 2, 2, 2, 1, 2, 1, 1, 1], "uses": "sword"},
				{"id": "axeman", "name": "Axeman", "boosts": [2, 2, 1, 1, 1, 2, 2, 2, 1], "uses": "axe"},
				{"id": "lancer", "name": "Lancer", "boosts": [3, 2, 1, 1, 2, 2, 2, 1, 1], "uses": "lance"},
			]
		"sorcerer":
			return [
				{"id": "spell_caster_water", "name": "Spell caster (water)", "boosts": [1, 1, 2, 1, 2, 1, 1, 2, 1], "school": "Water", "need": ["water_splash"]},
				{"id": "spell_caster_fire", "name": "Spell caster (fire)", "boosts": [1, 1, 2, 2, 2, 0, 1, 2, 1], "school": "Fire", "need": ["flicker"]},
				{"id": "spell_caster_wind", "name": "Spell caster (wind)", "boosts": [0, 1, 2, 2, 2, 2, 1, 1, 1], "school": "Wind", "need": ["gentle_gale"]},
				{"id": "spell_caster_earth", "name": "Spell caster (earth)", "boosts": [2, 0, 2, 1, 2, 2, 1, 1, 1], "school": "Earth", "need": ["stone_spear"]},
				{"id": "priest", "name": "Priest (light)", "boosts": [1, 1, 2, 2, 1, 1, 2, 1, 1], "school": "Light", "need": ["light_coat", "blind", "heal"]},
				{"id": "conjurer", "name": "Conjurer (dark)", "boosts": [1, 1, 2, 1, 3, 1, 1, 1, 1], "school": "Dark", "need": ["cauldron"]},
			]
		"archer":
			return [
				{"id": "longbowman", "name": "Longbowman", "boosts": [2, 2, 2, 2, 1, 1, 1, 2, 1], "uses": "longbow"},
				{"id": "crossbowman", "name": "Crossbowman", "boosts": [2, 2, 1, 2, 1, 2, 1, 1, 1], "uses": "crossbow"},
				{"id": "spellbow", "name": "Spellbow", "boosts": [2, 1, 2, 2, 2, 1, 2, 2, 1], "uses": "bow"},
			]
		"tank":
			return [
				{"id": "guardian", "name": "Guardian", "boosts": [3, 1, 1, 1, 1, 3, 2, 2, 1], "uses": "lance, axe, or mace"},
				{"id": "warden", "name": "Warden", "boosts": [3, 1, 1, 1, 1, 2, 3, 2, 1], "uses": "lance, axe, or mace"},
				{"id": "juggernaut", "name": "Juggernaut", "boosts": [6, 2, 1, 1, 1, 2, 2, 1, 1], "uses": "lance, axe, or mace"},
			]
		"magic_tank":
			return [
				{"id": "sentinel", "name": "Sentinel", "boosts": [3, 1, 1, 1, 1, 1, 2, 2, 1], "uses": "mace"},
				{"id": "purifier", "name": "Purifier", "boosts": [3, 0, 1, 1, 2, 1, 1, 2, 1], "uses": "mace"},
			]
		"rogue":
			return [
				{"id": "juggler", "name": "Juggler", "boosts": [2, 1, 2, 2, 0, 1, 1, 2, 1]},
				{"id": "assassin", "name": "Assassin", "boosts": [2, 1, 2, 2, 0, 1, 1, 2, 1]},
			]
		"jockey":
			return [
				{"id": "knight", "name": "Knight", "boosts": [3, 2, 1, 1, 0, 2, 1, 1, 1], "uses": "lance"},
				{"id": "hussar", "name": "Hussar", "boosts": [3, 2, 1, 2, 0, 2, 1, 1, 1], "uses": "lance or sword"},
			]
		_:
			return []


func promotion_route_ready(data: Dictionary, route: Dictionary) -> bool:
	if int(data.get("level", 1)) < promotion_unlock_level(data):
		return false
	if int(data.get("promotions", 0)) > 0:
		return false
	if str(route.get("id", "")) == "spellbow" and str(data.get("id", "")) != "altride" and str(data.get("name", "")) != "Altride":
		return false
	if route.has("school") and str(data.get("school", "")) != str(route["school"]):
		return false
	var known: Array = data.get("known_spells", [])
	for spell_id in route.get("need", []):
		if str(spell_id) not in known:
			return false
	return true


func promotion_weapon_text(route: Dictionary) -> String:
	var uses := str(route.get("uses", ""))
	if uses != "":
		return uses.capitalize()
	var school := str(route.get("school", ""))
	if school != "":
		return "Spellbook, %s school" % school
	return "Current class weapon"


func promotion_passive_hover_lines(route_id: String) -> PackedStringArray:
	var lines: PackedStringArray = []
	if route_id == "lancer":
		lines.append("Choose one")
		lines.append("1. Piercing")
		lines.append("When actively attacking, has a (TAL+STR)% chance of dealing +2 damage, and extra +2 against tanks.")
		lines.append("2. Heavy armory")
		lines.append("Can equip heavy armor gear. When equipping at least 2 pieces of heavy armor gear, gains +1 STR and +1 damage reduction.")
		return lines
	lines.append("New class passive:")
	match route_id:
		"swordsman":
			lines.append("Perfect timing")
			lines.append("During combat, a (TAL*1.2)% chance of blocking physical retaliate damage.")
		"axeman":
			lines.append("Pit fighting")
			lines.append("When receiving ranged damage, has a (TAL*1.5)% chance of deflecting 50% of the damage received. Deflect means the axeman receives only part of the damage and returns the other part.")
		"spell_caster_water", "spell_caster_fire", "spell_caster_wind", "spell_caster_earth", "priest", "conjurer":
			lines.append("Wisdom")
			lines.append("INT +1. Extra +1 for each promotion.")
		"longbowman":
			lines.append("Patience")
			lines.append("No follow-up. The shot gains bonus damage equal to 50% TAL.")
		"crossbowman":
			lines.append("Multishot")
			lines.append("Two shots at 70% damage. Each shot has a (TAL times 2)% follow-up chance.")
		"spellbow":
			lines.append("Magic Shot")
			lines.append("30% of the shot is physical and 70% is magic. DEF reduces only the physical 30%. WIL reduces only the magic 70%. The magic part gains ((INT + TAL) times 2) bonus crit chance. A crit deals 1.3 times damage.")
		"guardian":
			lines.append("Shelter")
			lines.append("+1 DEF. Once per map, can take damage that would kill an adjacent ally.")
		"warden":
			lines.append("Strong-willed")
			lines.append("+1 WIL. Stores 20% of magic damage received as energy, and spends it as bonus magic damage on the next attack.")
		"juggernaut":
			lines.append("Berserk")
			lines.append("At 100% HP, STR +2. From 70% to 99%, STR +1 and AGI +1. From 50% to 69%, AGI +1 and avoid +5. From 30% to 49%, DEF +2 and WIL +2. Below 30%, the next attack restores 80% of that damage as HP.")
		"sentinel":
			lines.append("Cleanse")
			lines.append("Magic damage +1. Debuffs received last 1 less turn.")
		"purifier":
			lines.append("Soul crushing")
			lines.append("Mace hit deals +2 damage. Enemy STR -2 and WIL -2 for 2 turns.")
		"juggler":
			lines.append("Throw")
			lines.append("Daggers can be thrown. Range 1 is melee. Range 2 is a throw and deals +2 damage. Follow-up damage 30% to 50%.")
		"assassin":
			lines.append("Cutthroat")
			lines.append("Crit +5. Damage +2 from behind. Follow-up damage 40% to 60%.")
		"knight":
			lines.append("Protect and fight")
			lines.append("Damage dealt +2 if an ally is adjacent. Damage received -2 if at least 2 enemies are adjacent.")
		"hussar":
			lines.append("Hit and run")
			lines.append("Active attack damage +1. After an active attack, can move at most 2 hexes.")
			lines.append("Equestrian mastery")
			lines.append("CD 2. CD counts after the charge is consumed. For every 10 hexes moved, a charge is stored. The next attack consumes the charge, dealing 50% bonus damage and restore 80% of this bonus damage as HP.")
		_:
			lines.append("Class passive follows the new class.")
	return lines


func promotion_passive_text(route_id: String) -> String:
	return "\n".join(promotion_passive_hover_lines(route_id))


func promotion_display_name(promoted: String) -> String:
	match promoted:
		"swordsman":
			return "Swordsman"
		"axeman":
			return "Axeman"
		"lancer":
			return "Lancer"
		"spell_caster_water":
			return "Spell caster (water)"
		"spell_caster_fire":
			return "Spell caster (fire)"
		"spell_caster_wind":
			return "Spell caster (wind)"
		"spell_caster_earth":
			return "Spell caster (earth)"
		"priest":
			return "Priest"
		"conjurer":
			return "Conjurer"
		"longbowman":
			return "Longbowman"
		"crossbowman":
			return "Crossbowman"
		"spellbow":
			return "Spellbow"
		"guardian":
			return "Guardian"
		"warden":
			return "Warden"
		"juggernaut":
			return "Juggernaut"
		"sentinel":
			return "Sentinel"
		"purifier":
			return "Purifier"
		"juggler":
			return "Juggler"
		"assassin":
			return "Assassin"
		"knight":
			return "Knight"
		"hussar":
			return "Hussar"
		_:
			return promoted.capitalize()
