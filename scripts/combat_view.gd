extends Control

## Two-window attack view. Names sit in the center with room left for later art.
## The attacker frame crashes toward the other frame, then returns.

signal phase_changed(phase: String)

const FONT_BOLD := "res://fonts/Cinzel-Bold.ttf"
const FONT_SEMIBOLD := "res://fonts/Cinzel-SemiBold.ttf"
const FRAME_SIZE := Vector2(280, 340)
const CRASH_SHIFT := 58.0

var phase := "idle"
var skip_anim := false

var dim: ColorRect
var row: HBoxContainer
var player_slot: Control
var enemy_slot: Control
var player_frame: PanelContainer
var enemy_frame: PanelContainer
var player_name: Label
var enemy_name: Label
var player_hp_label: Label
var enemy_hp_label: Label
var player_hp_bar: ProgressBar
var enemy_hp_bar: ProgressBar
var player_attack_label: Label
var enemy_attack_label: Label
var player_avoid_label: Label
var enemy_avoid_label: Label
var player_outcome: Label
var enemy_outcome: Label
var player_shown_hp := 0
var enemy_shown_hp := 0
var player_max_hp := 1
var enemy_max_hp := 1


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 18
	visible = false
	_build()


func _build() -> void:
	dim = ColorRect.new()
	dim.color = Color(0.04, 0.05, 0.07, 0.72)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 72)
	center.add_child(row)
	player_slot = _make_slot()
	enemy_slot = _make_slot()
	row.add_child(player_slot)
	row.add_child(enemy_slot)
	player_frame = _make_frame(Color(0.16, 0.28, 0.46), Color(0.45, 0.72, 1.0))
	enemy_frame = _make_frame(Color(0.38, 0.16, 0.16), Color(0.95, 0.42, 0.36))
	player_slot.add_child(player_frame)
	enemy_slot.add_child(enemy_frame)
	_reset_frames()
	var player_bits := _fill_frame(player_frame)
	var enemy_bits := _fill_frame(enemy_frame)
	player_name = player_bits["name"]
	player_hp_label = player_bits["hp_label"]
	player_hp_bar = player_bits["hp_bar"]
	player_attack_label = player_bits["attack"]
	player_avoid_label = player_bits["avoid"]
	player_outcome = player_bits["outcome"]
	enemy_name = enemy_bits["name"]
	enemy_hp_label = enemy_bits["hp_label"]
	enemy_hp_bar = enemy_bits["hp_bar"]
	enemy_attack_label = enemy_bits["attack"]
	enemy_avoid_label = enemy_bits["avoid"]
	enemy_outcome = enemy_bits["outcome"]


func _make_slot() -> Control:
	var slot := Control.new()
	slot.custom_minimum_size = FRAME_SIZE + Vector2(CRASH_SHIFT, 0)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return slot


func _make_frame(bg: Color, border: Color) -> PanelContainer:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = FRAME_SIZE
	frame.size = FRAME_SIZE
	frame.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(3)
	style.set_content_margin_all(14)
	frame.add_theme_stylebox_override("panel", style)
	return frame


func _fill_frame(frame: PanelContainer) -> Dictionary:
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 8)
	frame.add_child(stack)
	var art := ColorRect.new()
	art.color = Color(0.08, 0.09, 0.12, 0.55)
	art.custom_minimum_size = Vector2(0, 118)
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_child(art)
	var name_label := Label.new()
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 26)
	_apply_font(name_label, FONT_BOLD)
	stack.add_child(name_label)
	var hp_label := Label.new()
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.add_theme_font_size_override("font_size", 16)
	_apply_font(hp_label, FONT_SEMIBOLD)
	stack.add_child(hp_label)
	var hp_bar := ProgressBar.new()
	hp_bar.min_value = 0
	hp_bar.max_value = 1
	hp_bar.value = 1
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(220, 18)
	hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_hp_bar(hp_bar)
	stack.add_child(hp_bar)
	var attack := Label.new()
	attack.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	attack.add_theme_font_size_override("font_size", 16)
	_apply_font(attack, FONT_SEMIBOLD)
	stack.add_child(attack)
	var avoid := Label.new()
	avoid.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avoid.add_theme_font_size_override("font_size", 16)
	_apply_font(avoid, FONT_SEMIBOLD)
	stack.add_child(avoid)
	var outcome := Label.new()
	outcome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outcome.add_theme_font_size_override("font_size", 22)
	outcome.custom_minimum_size = Vector2(0, 28)
	_apply_font(outcome, FONT_BOLD)
	stack.add_child(outcome)
	return {
		"name": name_label,
		"hp_label": hp_label,
		"hp_bar": hp_bar,
		"attack": attack,
		"avoid": avoid,
		"outcome": outcome,
	}


func _style_hp_bar(bar: ProgressBar) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.13, 0.16)
	bg.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.32, 0.82, 0.42)
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)


func _apply_font(control: Control, path: String) -> void:
	if control == null or not ResourceLoader.exists(path):
		return
	var font = load(path)
	if font is Font:
		control.add_theme_font_override("font", font)


func _set_phase(next: String) -> void:
	phase = next
	phase_changed.emit(phase)


func set_blocking(blocking: bool) -> void:
	var filter := Control.MOUSE_FILTER_STOP if blocking else Control.MOUSE_FILTER_IGNORE
	mouse_filter = filter
	if dim:
		dim.mouse_filter = filter
	if player_frame:
		player_frame.mouse_filter = filter
	if enemy_frame:
		enemy_frame.mouse_filter = filter


func hide_view() -> void:
	visible = false
	set_blocking(true)
	_reset_frames()
	_set_phase("idle")


func show_fighters(player: Dictionary, enemy: Dictionary, player_attack: String, enemy_attack: String, player_hp: int, enemy_hp: int) -> void:
	player_name.text = str(player.get("name", ""))
	enemy_name.text = str(enemy.get("name", ""))
	player_attack_label.text = "Attack %s" % player_attack
	enemy_attack_label.text = "Attack %s" % enemy_attack
	player_avoid_label.text = "Avoid %d" % Combat.avoid_rate(player)
	enemy_avoid_label.text = "Avoid %d" % Combat.avoid_rate(enemy)
	player_max_hp = maxi(1, int(player.get("max_hp", 1)))
	enemy_max_hp = maxi(1, int(enemy.get("max_hp", 1)))
	_set_hp(true, player_hp, false)
	_set_hp(false, enemy_hp, false)
	player_outcome.text = ""
	enemy_outcome.text = ""
	_reset_frames()
	set_blocking(true)
	visible = true
	_set_phase("windows")


func play_crash(attacker_is_player: bool) -> void:
	_set_phase("crash")
	var frame := player_frame if attacker_is_player else enemy_frame
	var home := _home_of(attacker_is_player)
	var shift := Vector2(CRASH_SHIFT, 0) if attacker_is_player else Vector2(-CRASH_SHIFT, 0)
	frame.position = home
	if skip_anim:
		frame.position = home
		return
	var tween := create_tween()
	tween.tween_property(frame, "position", home + shift, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.1)
	tween.tween_property(frame, "position", home, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished
	frame.position = home


func show_outcome(hit: bool, target_is_player: bool) -> void:
	_set_phase("outcome")
	var text := "Hit" if hit else "Miss"
	if target_is_player:
		player_outcome.text = text
		enemy_outcome.text = ""
	else:
		enemy_outcome.text = text
		player_outcome.text = ""


func set_hp_values(player_hp: int, enemy_hp: int, animate: bool) -> void:
	if animate:
		_set_phase("hp")
	var player_changed := player_hp != player_shown_hp
	var enemy_changed := enemy_hp != enemy_shown_hp
	if not animate or skip_anim or (not player_changed and not enemy_changed):
		_set_hp(true, player_hp, false)
		_set_hp(false, enemy_hp, false)
		return
	var tween := create_tween()
	tween.set_parallel(true)
	if player_changed:
		tween.tween_method(_tween_player_hp, float(player_shown_hp), float(player_hp), 0.4)
	if enemy_changed:
		tween.tween_method(_tween_enemy_hp, float(enemy_shown_hp), float(enemy_hp), 0.4)
	await tween.finished
	_set_hp(true, player_hp, false)
	_set_hp(false, enemy_hp, false)


func _tween_player_hp(value: float) -> void:
	_set_hp(true, int(round(value)), false)


func _tween_enemy_hp(value: float) -> void:
	_set_hp(false, int(round(value)), false)


func _set_hp(is_player: bool, hp: int, _unused: bool) -> void:
	var max_hp := player_max_hp if is_player else enemy_max_hp
	var shown := clampi(hp, 0, max_hp)
	var bar := player_hp_bar if is_player else enemy_hp_bar
	var label := player_hp_label if is_player else enemy_hp_label
	bar.max_value = max_hp
	bar.value = shown
	label.text = "HP %d/%d" % [shown, max_hp]
	if is_player:
		player_shown_hp = shown
	else:
		enemy_shown_hp = shown


func _home_of(is_player: bool) -> Vector2:
	return Vector2.ZERO if is_player else Vector2(CRASH_SHIFT, 0)


func _reset_frames() -> void:
	if player_frame:
		player_frame.position = _home_of(true)
	if enemy_frame:
		enemy_frame.position = _home_of(false)
