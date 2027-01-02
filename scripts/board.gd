extends Control

signal tile_clicked(pos: Vector2i)
signal tile_right_clicked(pos: Vector2i)
signal tile_hovered(pos: Vector2i)

var map_data: Dictionary = {}
var units: Array = []
var reachable: Dictionary = {}
var attackable: Dictionary = {}
var threat: Dictionary = {}
var selected: Vector2i = Vector2i(-1, -1)
var hover: Vector2i = Vector2i(-1, -1)
var tile_size: int = 36
var origin: Vector2 = Vector2(8, 8)
var slot_marks: Dictionary = {}
var unit_draw: Dictionary = {}
var shown_hp: Dictionary = {}
var map_font: Font
var opened_tiles: Array = []
var cracks: Array = []
var shine_t := 0.0
const MAP_FONT_PATH := "res://fonts/Cinzel-SemiBold.ttf"


func _ready() -> void:
	if ResourceLoader.exists(MAP_FONT_PATH):
		map_font = load(MAP_FONT_PATH)
	set_process(true)


func _process(delta: float) -> void:
	shine_t += delta
	if map_data.is_empty():
		return
	queue_redraw()


func setup(data: Dictionary) -> void:
	map_data = data
	_apply_tile_size(40)
	queue_redraw()


func fit_to_area(area: Vector2) -> void:
	if map_data.is_empty():
		return
	var w: int = int(map_data["width"])
	var h: int = int(map_data["height"])
	if w <= 0 or h <= 0:
		return
	var max_w := int((area.x - 16.0) / float(w))
	var max_h := int((area.y - 16.0) / float(h))
	_apply_tile_size(clampi(mini(max_w, max_h), 28, 58))
	queue_redraw()


func _apply_tile_size(next_size: int) -> void:
	var w: int = int(map_data.get("width", 11))
	var h: int = int(map_data.get("height", 11))
	tile_size = next_size
	custom_minimum_size = Vector2(w * tile_size + 16, h * tile_size + 16)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		hover = _pos_at(event.position)
		tile_hovered.emit(hover)
		queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos := _pos_at(event.position)
		if pos.x >= 0:
			tile_clicked.emit(pos)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		var pos := _pos_at(event.position)
		tile_right_clicked.emit(pos)


func _pos_at(p: Vector2) -> Vector2i:
	if map_data.is_empty():
		return Vector2i(-1, -1)
	var x := int((p.x - origin.x) / tile_size)
	var y := int((p.y - origin.y) / tile_size)
	if x < 0 or y < 0 or x >= int(map_data["width"]) or y >= int(map_data["height"]):
		return Vector2i(-1, -1)
	return Vector2i(x, y)


func _draw() -> void:
	if map_data.is_empty():
		return
	var grid: Array = map_data["grid"]
	var w: int = map_data["width"]
	var h: int = map_data["height"]
	for y in h:
		for x in w:
			var rect := Rect2(origin + Vector2(x * tile_size, y * tile_size), Vector2(tile_size - 1, tile_size - 1))
			var ch := str(grid[y]).substr(x, 1)
			var tile_id := _tile_id(Vector2i(x, y))
			var treasure_open := tile_id != "" and tile_id in opened_tiles
			draw_rect(rect, _tile_color(ch if not treasure_open else "."))
			if ch in ["T", "V"] and not treasure_open:
				var pulse := 0.45 + 0.35 * (0.5 + 0.5 * sin(shine_t * 4.0))
				draw_rect(rect, Color(1.0, 0.92, 0.35, pulse))
				draw_rect(rect, Color(1.0, 0.98, 0.7, 0.95), false, 2.0)
			if tile_id != "" and tile_id == str(map_data.get("escape", "")):
				var escape_pulse := 0.4 + 0.4 * (0.5 + 0.5 * sin(shine_t * 5.2))
				draw_rect(rect, Color(0.28, 0.82, 1.0, escape_pulse))
				draw_rect(rect, Color(0.78, 0.96, 1.0, 0.95), false, 2.0)
			if Vector2i(x, y) in cracks:
				draw_rect(rect, Color(0.42, 0.32, 0.22, 0.72))
				draw_rect(rect, Color(0.78, 0.62, 0.38, 0.95), false, 2.0)
			if reachable.has(Vector2i(x, y)):
				draw_rect(rect, Color(0.3, 0.55, 0.95, 0.35))
			if attackable.has(Vector2i(x, y)):
				draw_rect(rect, Color(0.9, 0.25, 0.2, 0.35))
			if threat.has(Vector2i(x, y)):
				draw_rect(rect, Color(0.95, 0.55, 0.18, 0.38))
			if selected == Vector2i(x, y):
				draw_rect(rect, Color(1, 1, 0.4, 0.35))
			if hover == Vector2i(x, y):
				draw_rect(rect, Color(1, 1, 1, 0.12))
			if ch in ["T", "V", "J"] and not treasure_open:
				draw_string(_map_font(), rect.position + Vector2(4, 14), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 0.95, 0.6))
			if slot_marks.has(Vector2i(x, y)):
				draw_rect(rect, Color(0.95, 0.85, 0.25, 0.28))
				draw_string(_map_font(), rect.position + Vector2(4, tile_size - 10), str(slot_marks[Vector2i(x, y)]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 0.95, 0.4))
	_draw_barricade_frames(grid, w, h)
	for unit in units:
		if not _unit_drawn(unit):
			continue
		var tile_pos := _unit_tile_pos(unit)
		var center := origin + Vector2(tile_pos.x * tile_size + tile_size * 0.5, tile_pos.y * tile_size + tile_size * 0.5)
		var spent: bool = unit["side"] == "player" and (unit.get("acted", false) or unit.get("moved", false))
		var col := Color(0.35, 0.7, 1.0) if unit["side"] == "player" else Color(0.9, 0.35, 0.3)
		if unit.get("boss", false):
			col = Color(0.85, 0.2, 0.55)
			var frame := Rect2(origin + Vector2(tile_pos.x * tile_size, tile_pos.y * tile_size), Vector2(tile_size - 1, tile_size - 1))
			draw_rect(frame, Color(0.95, 0.78, 0.18), false, 3.0)
			draw_string(_map_font(), frame.position + Vector2(2, 11), "BOSS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.86, 0.28))
		if spent:
			var tile_rect := Rect2(origin + Vector2(tile_pos.x * tile_size, tile_pos.y * tile_size), Vector2(tile_size - 1, tile_size - 1))
			draw_rect(tile_rect, Color(0.12, 0.13, 0.16, 0.45))
			col = Color(0.48, 0.5, 0.54)
		draw_circle(center, tile_size * 0.32, col)
		var label := str(unit["name"]).substr(0, 1) if unit["side"] == "player" else str(unit.get("code", "?"))
		var label_col := Color(0.78, 0.8, 0.84) if spent else Color.WHITE
		var font := _map_font()
		var font_size := 16 if tile_size >= 48 else 12
		var label_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		draw_string(font, center + Vector2(-label_size.x * 0.5, 5), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, label_col)
		var hp_w := tile_size - 8
		var max_hp := float(maxi(1, unit["max_hp"]))
		var hp_now := int(unit["hp"])
		var uid_hp := str(unit.get("id", ""))
		if uid_hp != "" and shown_hp.has(uid_hp):
			hp_now = int(shown_hp[uid_hp])
		var ratio := float(hp_now) / max_hp
		var bar_pos := origin + Vector2(tile_pos.x * tile_size + 4, tile_pos.y * tile_size + tile_size - 7)
		draw_rect(Rect2(bar_pos, Vector2(hp_w, 4)), Color(0.1, 0.1, 0.1))
		draw_rect(Rect2(bar_pos, Vector2(hp_w * ratio, 4)), Color(0.3, 0.85, 0.4))
		var shield := int(unit.get("shield", 0))
		if shield > 0:
			var shield_ratio := clampf(float(shield) / max_hp, 0.0, 1.0)
			var shield_w := hp_w * shield_ratio
			var shield_x := bar_pos.x + hp_w * ratio - shield_w
			if shield_x < bar_pos.x:
				shield_x = bar_pos.x
			draw_rect(Rect2(Vector2(shield_x, bar_pos.y), Vector2(shield_w, 4)), Color(0.95, 0.96, 0.98, 0.95))


func _draw_barricade_frames(grid: Array, w: int, h: int) -> void:
	var frame_w := 3.0
	var frame_col := Color(0.9, 0.84, 0.62)
	for y in h:
		for x in w:
			var ch := str(grid[y]).substr(x, 1)
			if ch != "*" and ch != "#":
				continue
			var left := origin.x + float(x * tile_size)
			var top := origin.y + float(y * tile_size)
			var span := float(tile_size - 1)
			if not _barricade_joins(grid, w, h, x, y - 1, ch):
				draw_rect(Rect2(left, top, span, frame_w), frame_col)
			if not _barricade_joins(grid, w, h, x, y + 1, ch):
				draw_rect(Rect2(left, top + span - frame_w, span, frame_w), frame_col)
			if not _barricade_joins(grid, w, h, x - 1, y, ch):
				draw_rect(Rect2(left, top, frame_w, span), frame_col)
			if not _barricade_joins(grid, w, h, x + 1, y, ch):
				draw_rect(Rect2(left + span - frame_w, top, frame_w, span), frame_col)


func _barricade_joins(grid: Array, w: int, h: int, x: int, y: int, ch: String) -> bool:
	if x < 0 or y < 0 or x >= w or y >= h:
		return false
	return str(grid[y]).substr(x, 1) == ch


func _unit_drawn(unit: Dictionary) -> bool:
	if unit.get("alive", true):
		return true
	var uid := str(unit.get("id", ""))
	return uid != "" and shown_hp.has(uid) and int(shown_hp[uid]) > 0


func _unit_tile_pos(unit: Dictionary) -> Vector2:
	var uid := str(unit.get("id", ""))
	if uid != "" and unit_draw.has(uid):
		return unit_draw[uid]
	var p: Vector2i = unit["pos"]
	return Vector2(p.x, p.y)


func _tile_id(pos: Vector2i) -> String:
	if map_data.is_empty():
		return ""
	var height := int(map_data.get("height", 0))
	if height <= 0:
		return ""
	var letter := char("A".unicode_at(0) + pos.x)
	var row := height - pos.y
	return "%s%d" % [letter, row]


func _map_font() -> Font:
	if map_font:
		return map_font
	return ThemeDB.fallback_font


func _tile_color(ch: String) -> Color:
	match ch:
		"*":
			return Color(0.18, 0.2, 0.24)
		"#":
			return Color(0.42, 0.34, 0.22)
		"T", "V":
			return Color(0.45, 0.38, 0.18)
		"J":
			return Color(0.45, 0.22, 0.5)
		_:
			return Color(0.27, 0.4, 0.32)
