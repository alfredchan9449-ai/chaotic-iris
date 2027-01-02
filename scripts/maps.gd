extends Node

## Locked chapter maps. Tiles are stored with row 0 as the top of the printed grid.
## * tall obstacle: blocks move and sight
## # short barricade: blocks move, shots pass
## . open
## D spawn door, treated as open
## T treasure, V potion chest, J Chaotic Iris: open until used

func chapter(n: int) -> Dictionary:
	match n:
		1:
			return _ch1()
		2:
			return _ch2()
		3:
			return _ch3()
		4:
			return _ch4()
		5:
			return _ch5()
		6:
			return _ch6()
		_:
			return {}


func parse_tile_id(col_letter: String, row_number: int, height: int) -> Vector2i:
	var col := col_letter.unicode_at(0) - "A".unicode_at(0)
	var y := height - row_number
	return Vector2i(col, y)


func parse_coord(tile: String, height: int) -> Vector2i:
	var letters := ""
	var digits := ""
	for ch in tile:
		if ch >= "0" and ch <= "9":
			digits += ch
		else:
			letters += ch
	var col := 0
	for ch in letters:
		col = col * 26 + (ch.unicode_at(0) - "A".unicode_at(0) + 1)
	col -= 1
	return Vector2i(col, height - int(digits))


func tile_name(pos: Vector2i, height: int) -> String:
	var letter := char("A".unicode_at(0) + pos.x)
	var row := height - pos.y
	return "%s%d" % [letter, row]


func _grid(lines: Array) -> Array:
	var rows: Array = []
	for line in lines:
		rows.append(str(line).replace(" ", ""))
	return rows


func _ch1() -> Dictionary:
	return {
		"chapter": 1,
		"title": "Chapter 1 — Counting-house escape",
		"width": 11,
		"height": 11,
		"grid": _grid([
			"***......B.",
			"***....#..C",
			"**###.##...",
			"**#....#...",
			"**##.##....",
			"**...A.....",
			"***..******",
			"***..******",
			"....3......",
			"...1.2.....",
			"...........",
		]),
		"slots": {"1": "D2", "2": "F2", "3": "E3"},
		"party_size": 3,
		"free_place": false,
		"fixed": {},
		"enemies": [
			{"code": "A", "tile": "F6", "type": "axe", "level": 1, "spawn": 1, "boss": false, "name": "Rear axe fighter"},
			{"code": "B", "tile": "J11", "type": "spear", "level": 1, "spawn": 1, "boss": false, "name": "Spawn spear fighter"},
			{"code": "C", "tile": "K10", "type": "sword_boss", "level": 1, "spawn": 1, "boss": true, "name": "Sword boss"},
		],
		"treasures": [],
		"objective": "Kill all enemies",
		"finish": "kill_all",
		"note": "Chapter 1 enemy levels are not listed on the locked board. Level 1 is a stub so EXP penalties have a number.",
	}


func _ch2() -> Dictionary:
	return {
		"chapter": 2,
		"title": "Chapter 2 — Sprantence street",
		"width": 11,
		"height": 11,
		"grid": _grid([
			"........G**",
			"*.F.T..H..*",
			"**..#.#..**",
			"*...#.#...*",
			"*E##...##.*",
			".....C..D..",
			"*.##B..##.*",
			"*...#A#...*",
			"**.......**",
			"*.....5...*",
			"...1.2.3.4.",
		]),
		"slots": {"1": "D1", "2": "F1", "3": "H1", "4": "J1", "5": "G2"},
		"party_size": 5,
		"free_place": false,
		"fixed": {"Bryon": "G2"},
		"enemies": [
			{"code": "A", "tile": "F4", "type": "sword", "level": 2, "spawn": 1, "boss": false, "name": "Sword fighter"},
			{"code": "B", "tile": "E5", "type": "sword", "level": 2, "spawn": 1, "boss": false, "name": "Sword fighter"},
			{"code": "C", "tile": "F6", "type": "mace_tank", "level": 2, "spawn": 1, "boss": false, "name": "Mace tank"},
			{"code": "D", "tile": "I6", "type": "archer", "level": 2, "spawn": 1, "boss": false, "name": "Archer"},
			{"code": "E", "tile": "B7", "type": "fire_sorcerer", "level": 2, "spawn": 1, "boss": false, "name": "Fire sorcerer"},
			{"code": "F", "tile": "C10", "type": "wind_sorcerer", "level": 3, "spawn": 2, "boss": true, "name": "Wind sorcerer boss"},
			{"code": "G", "tile": "I11", "type": "spear", "level": 2, "spawn": 3, "boss": false, "name": "Spear fighter"},
			{"code": "H", "tile": "H10", "type": "archer", "level": 2, "spawn": 3, "boss": false, "name": "Archer"},
		],
		"treasures": [
			{"tile": "E10", "kind": "T", "id": "elixir_of_power", "name": "Elixir of Power"},
		],
		"escape": "A11",
		"objective": "Resa escapes",
		"finish": "escape",
	}


func _ch3() -> Dictionary:
	return {
		"chapter": 3,
		"title": "Chapter 3 — Tavern",
		"width": 13,
		"height": 13,
		"grid": _grid([
			".....***.....",
			"...1.***.2...",
			"....3***4....",
			".....5.6.....",
			".............",
			"..#..........",
			".......#..#..",
			"...N.#.......",
			".#...........",
			"....C...D..#.",
			"..A...E...B..",
			".....F.......",
			".............",
		]),
		"slots": {"1": "D12", "2": "J12", "3": "E11", "4": "I11", "5": "F10", "6": "H10"},
		"party_size": 4,
		"free_place": true,
		"fixed": {},
		"enemies": [
			{"code": "A", "tile": "C3", "type": "sword", "level": 3, "spawn": 1, "boss": false, "name": "Sword fighter"},
			{"code": "B", "tile": "K3", "type": "sword", "level": 3, "spawn": 1, "boss": false, "name": "Sword fighter"},
			{"code": "C", "tile": "E4", "type": "axe", "level": 3, "spawn": 1, "boss": false, "name": "Axe fighter"},
			{"code": "D", "tile": "I4", "type": "lance", "level": 3, "spawn": 1, "boss": false, "name": "Lance fighter"},
			{"code": "E", "tile": "G3", "type": "mace_tank", "level": 3, "spawn": 1, "boss": false, "name": "Mace tank"},
			{"code": "F", "tile": "F2", "type": "axe_boss", "level": 4, "spawn": 3, "boss": true, "name": "Axe fighter boss"},
		],
		"join": {"name": "Taplen", "tile": "D6", "spawn": 3},
		"treasures": [],
		"objective": "Kill all enemies",
		"finish": "kill_all",
	}


func _ch4() -> Dictionary:
	return {
		"chapter": 4,
		"title": "Chapter 4 — Bridge",
		"width": 15,
		"height": 15,
		"grid": _grid([
			"AB.....#...1.2G",
			"..C.........3.4",
			".............5H",
			".......#.....I.",
			"***********....",
			"***********....",
			"***********....",
			"***********##..",
			"***********....",
			"***********....",
			"***********....",
			"***********....",
			"***********....",
			"***********...F",
			"***********..ED",
		]),
		"slots": {"1": "L15", "2": "N15", "3": "M14", "4": "O14", "5": "N13"},
		"party_size": 5,
		"free_place": true,
		"fixed": {},
		"enemies": [
			{"code": "A", "tile": "A15", "type": "archer", "level": 3, "spawn": 1, "boss": false, "name": "Archer"},
			{"code": "B", "tile": "B15", "type": "sword", "level": 3, "spawn": 1, "boss": false, "name": "Sword fighter"},
			{"code": "C", "tile": "C14", "type": "axe", "level": 3, "spawn": 1, "boss": false, "name": "Axe fighter"},
			{"code": "D", "tile": "O1", "type": "dark_sorcerer", "level": 3, "spawn": 1, "boss": false, "name": "Dark sorcerer"},
			{"code": "E", "tile": "N1", "type": "lance", "level": 3, "spawn": 1, "boss": false, "name": "Lance fighter"},
			{"code": "F", "tile": "O2", "type": "mace_tank", "level": 3, "spawn": 1, "boss": false, "name": "Mace tank"},
			{"code": "G", "tile": "O15", "type": "knight", "level": 6, "spawn": 3, "boss": true, "name": "Knight boss"},
			{"code": "H", "tile": "O13", "type": "sword", "level": 3, "spawn": 3, "boss": false, "name": "Sword fighter"},
			{"code": "I", "tile": "N12", "type": "lance", "level": 3, "spawn": 3, "boss": false, "name": "Lance fighter"},
		],
		"treasures": [],
		"objective": "Kill the enemy boss",
		"finish": "kill_boss",
		"note": "Turn-3 melee levels were not named. Level 3 is the recorded draft match to the starting enemies.",
	}


func _ch5() -> Dictionary:
	return {
		"chapter": 5,
		"title": "Chapter 5 — Leaving carriage",
		"width": 5,
		"height": 13,
		"grid": _grid([
			"A.H.B",
			".C.D.",
			"E.G.F",
			".....",
			".....",
			".....",
			"...#.",
			".#...",
			".....",
			".....",
			".....",
			".2.4.",
			"1.3.5",
		]),
		"slots": {"1": "A1", "2": "B2", "3": "C1", "4": "D2", "5": "E1"},
		"party_size": 5,
		"free_place": true,
		"fixed": {},
		"enemies": [
			{"code": "A", "tile": "A13", "type": "archer", "level": 4, "spawn": 1, "boss": false, "name": "Archer"},
			{"code": "B", "tile": "E13", "type": "archer", "level": 4, "spawn": 1, "boss": false, "name": "Archer"},
			{"code": "C", "tile": "B12", "type": "light_sorcerer", "level": 4, "spawn": 1, "boss": false, "name": "Light sorcerer"},
			{"code": "D", "tile": "D12", "type": "dark_sorcerer", "level": 4, "spawn": 1, "boss": false, "name": "Dark sorcerer"},
			{"code": "E", "tile": "A11", "type": "spear", "level": 4, "spawn": 1, "boss": false, "name": "Spear fighter"},
			{"code": "F", "tile": "E11", "type": "spear", "level": 4, "spawn": 1, "boss": false, "name": "Spear fighter"},
			{"code": "G", "tile": "C11", "type": "axe", "level": 4, "spawn": 1, "boss": false, "name": "Axe fighter"},
			{"code": "H", "tile": "C13", "type": "earth_sorcerer", "level": 6, "spawn": 1, "boss": true, "name": "Earth sorcerer boss"},
		],
		"conditional_waves": [
			{"code": "I", "tile": "A10", "type": "horserider", "level": 4, "spawn": 6, "boss": false, "name": "Spear horserider"},
			{"code": "J", "tile": "E10", "type": "horserider", "level": 4, "spawn": 6, "boss": false, "name": "Spear horserider"},
			{"code": "K", "tile": "A10", "type": "horserider", "level": 4, "spawn": 8, "boss": false, "name": "Spear horserider"},
			{"code": "L", "tile": "E10", "type": "horserider", "level": 4, "spawn": 8, "boss": false, "name": "Spear horserider"},
		],
		"treasures": [],
		"side_objective_turns": 5,
		"objective": "Kill the enemy boss",
		"finish": "kill_boss",
	}


func _ch6() -> Dictionary:
	return {
		"chapter": 6,
		"title": "Chapter 6 — Mansion",
		"width": 16,
		"height": 16,
		"grid": _grid([
			"#######D########",
			"#123.#..B.#....#",
			"D4.5...A.......D",
			"#....#..C.#.E..#",
			"#######..###.G##",
			"#.TT.##..##.F..#",
			"#....##........#",
			"#....##..##....#",
			"##OP###..###HI##",
			"#...V##L.##....#",
			"#.....M.N##.TT.#",
			"#....##K.#######",
			"##..#######.S..#",
			"#.....Q......WX#",
			"#......R....U.J#",
			"################",
		]),
		"slots": {"1": "B15", "2": "C15", "3": "D15", "4": "B14", "5": "D14"},
		"party_size": 5,
		"free_place": true,
		"fixed": {},
		"enemies": [
			{"code": "A", "tile": "H14", "type": "sword", "level": 5, "spawn": 1, "boss": false, "name": "Sword fighter"},
			{"code": "B", "tile": "I15", "type": "axe", "level": 5, "spawn": 1, "boss": false, "name": "Axe fighter"},
			{"code": "C", "tile": "I13", "type": "archer", "level": 5, "spawn": 1, "boss": false, "name": "Archer"},
			{"code": "E", "tile": "M13", "type": "lance", "level": 5, "spawn": 1, "boss": false, "name": "Lance fighter"},
			{"code": "F", "tile": "M11", "type": "fire_sorcerer", "level": 5, "spawn": 1, "boss": false, "name": "Fire sorcerer"},
			{"code": "G", "tile": "N12", "type": "archer", "level": 5, "spawn": 1, "boss": false, "name": "Archer"},
			{"code": "H", "tile": "M8", "type": "lance", "level": 5, "spawn": 1, "boss": false, "name": "Lance fighter"},
			{"code": "I", "tile": "N8", "type": "lance", "level": 5, "spawn": 1, "boss": false, "name": "Lance fighter"},
			{"code": "K", "tile": "H5", "type": "tank", "level": 5, "spawn": 1, "boss": false, "name": "Tank"},
			{"code": "L", "tile": "H7", "type": "sword", "level": 5, "spawn": 1, "boss": false, "name": "Sword fighter"},
			{"code": "M", "tile": "G6", "type": "wind_sorcerer", "level": 5, "spawn": 1, "boss": false, "name": "Wind sorcerer"},
			{"code": "N", "tile": "I6", "type": "archer", "level": 5, "spawn": 1, "boss": false, "name": "Archer"},
			{"code": "O", "tile": "C8", "type": "axe", "level": 5, "spawn": 1, "boss": false, "name": "Axe fighter"},
			{"code": "P", "tile": "D8", "type": "axe", "level": 5, "spawn": 1, "boss": false, "name": "Axe fighter"},
			{"code": "Q", "tile": "G3", "type": "priest", "level": 7, "spawn": 1, "boss": false, "name": "Priest", "promoted": true},
			{"code": "R", "tile": "H2", "type": "conjurer", "level": 7, "spawn": 1, "boss": false, "name": "Conjurer", "promoted": true},
			{"code": "S", "tile": "M4", "type": "tank", "level": 5, "spawn": 1, "boss": false, "name": "Tank"},
			{"code": "U", "tile": "M2", "type": "archer", "level": 5, "spawn": 1, "boss": false, "name": "Archer"},
			{"code": "W", "tile": "N3", "type": "dark_sorcerer", "level": 5, "spawn": 1, "boss": false, "name": "Dark sorcerer"},
			{"code": "X", "tile": "O3", "type": "purifier", "level": 8, "spawn": 1, "boss": true, "name": "Purifier boss", "promoted": true},
		],
		"spawn_waves": [9, 12, 15, 18, 21],
		"spawn_tiles": ["A14", "H14", "P14"],
		"treasures": [
			{"tile": "M6", "kind": "T", "id": "elixir_of_stamina", "name": "Elixir of stamina"},
			{"tile": "N6", "kind": "T", "id": "fading_echo", "name": "Fading echo"},
			{"tile": "C11", "kind": "T", "id": "resilient_stone", "name": "Resilient stone"},
			{"tile": "D11", "kind": "T", "id": "martial_manual", "name": "Martial manual"},
			{"tile": "E7", "kind": "V", "id": "potion_chest", "name": "Potion chest"},
			{"tile": "O2", "kind": "J", "id": "chaotic_iris", "name": "Chaotic Iris"},
		],
		"objective": "Kill the enemy boss",
		"finish": "kill_boss",
		"note": "Unspecified starting types use the confirmed draft mix. Spawn melee type is randomized among sword, axe, and lance.",
	}
