extends Control

## Two-window attack view. Names sit in the center with room left for later art.
## The attacker frame crashes toward the other frame, then returns.

signal phase_changed(phase: String)
signal continue_requested
signal hp_shown(player_hp: int, enemy_hp: int)

const FONT_BOLD := "res://fonts/Cinzel-Bold.ttf"
const FONT_SEMIBOLD := "res://fonts/Cinzel-SemiBold.ttf"
const FRAME_SIZE := Vector2(300, 430)
const REST_GAP := 200.0
const IMPACT_GAP := 16.0
const ALLY_BG := Color(0.16, 0.28, 0.46)
const ALLY_BORDER := Color(0.45, 0.72, 1.0)
const ENEMY_BG := Color(0.38, 0.16, 0.16)
const ENEMY_BORDER := Color(0.95, 0.42, 0.36)

var phase := "idle"
var skip_anim := false
var awaiting_continue := false

var dim: ColorRect
var row: Control
var player_frame: PanelContainer
var enemy_frame: PanelContainer
var player_name: Label
var enemy_name: Label
var player_level_label: Label
var enemy_level_label: Label
var player_hp_label: Label
var enemy_hp_label: Label
var player_hp_bar: ProgressBar
var enemy_hp_bar: ProgressBar
var player_shield_mark: ColorRect
var enemy_shield_mark: ColorRect
var player_shield := 0
var enemy_shield := 0
var player_exp_label: Label
var player_exp_bar: ProgressBar
var player_weapon_label: Label
var enemy_weapon_label: Label
var player_attack_label: Label
var enemy_attack_label: Label
var player_hit_label: Label
var enemy_hit_label: Label
var player_crit_label: Label
var enemy_crit_label: Label
var outcome_center: CenterContainer
var outcome_label: Label
var player_shown_hp := 0
var enemy_shown_hp := 0
var player_unit_id := ""
var enemy_unit_id := ""
var player_max_hp := 1
var enemy_max_hp := 1
var dodge_tween: Tween
var solo_window := false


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
	dim.gui_input.connect(_on_dim_gui_input)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	row = Control.new()
	row.custom_minimum_size = Vector2(FRAME_SIZE.x * 2.0 + REST_GAP, FRAME_SIZE.y)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(row)
	player_frame = _make_frame(ALLY_BG, ALLY_BORDER)
	enemy_frame = _make_frame(ENEMY_BG, ENEMY_BORDER)
	row.add_child(player_frame)
	row.add_child(enemy_frame)
	_reset_frames()
	var player_bits := _fill_frame(player_frame)
	var enemy_bits := _fill_frame(enemy_frame)
	player_name = player_bits["name"]
	player_level_label = player_bits["level"]
	player_hp_label = player_bits["hp_label"]
	player_hp_bar = player_bits["hp_bar"]
	player_shield_mark = player_bits["shield_mark"]
	player_exp_label = player_bits["exp_label"]
	player_exp_bar = player_bits["exp_bar"]
	player_weapon_label = player_bits["weapon"]
	player_attack_label = player_bits["attack"]
	player_hit_label = player_bits["hit"]
	player_crit_label = player_bits["crit"]
	enemy_name = enemy_bits["name"]
	enemy_level_label = enemy_bits["level"]
	enemy_hp_label = enemy_bits["hp_label"]
	enemy_hp_bar = enemy_bits["hp_bar"]
	enemy_shield_mark = enemy_bits["shield_mark"]
	enemy_bits["exp_label"].visible = false
	enemy_bits["exp_bar"].visible = false
	enemy_weapon_label = enemy_bits["weapon"]
	enemy_attack_label = enemy_bits["attack"]
	enemy_hit_label = enemy_bits["hit"]
	enemy_crit_label = enemy_bits["crit"]
	outcome_center = CenterContainer.new()
	outcome_center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	outcome_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Frames rise to z_index 1 or 2 during the crash, so the outcome word
	# must sit above them. Dodged is wider than the gap between the windows.
	outcome_center.z_index = 4
	add_child(outcome_center)
	outcome_label = Label.new()
	outcome_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outcome_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	outcome_label.add_theme_font_size_override("font_size", 48)
	outcome_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_font(outcome_label, FONT_BOLD)
	outcome_center.add_child(outcome_label)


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
	stack.add_theme_constant_override("separation", 4)
	frame.add_child(stack)
	var art := ColorRect.new()
	art.color = Color(0.08, 0.09, 0.12, 0.55)
	art.custom_minimum_size = Vector2(0, 96)
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_child(art)
	var name_label := Label.new()
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 26)
	_apply_font(name_label, FONT_BOLD)
	stack.add_child(name_label)
	var level_label := Label.new()
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.add_theme_font_size_override("font_size", 15)
	_apply_font(level_label, FONT_SEMIBOLD)
	stack.add_child(level_label)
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
	var shield_mark := ColorRect.new()
	shield_mark.color = Color(0.96, 0.97, 0.99, 0.95)
	shield_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shield_mark.visible = false
	hp_bar.add_child(shield_mark)
	var exp_label := Label.new()
	exp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	exp_label.add_theme_font_size_override("font_size", 14)
	exp_label.visible = false
	_apply_font(exp_label, FONT_SEMIBOLD)
	stack.add_child(exp_label)
	var exp_bar := ProgressBar.new()
	exp_bar.min_value = 0
	exp_bar.max_value = 100
	exp_bar.value = 0
	exp_bar.show_percentage = false
	exp_bar.custom_minimum_size = Vector2(220, 14)
	exp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exp_bar.visible = false
	_style_exp_bar(exp_bar)
	stack.add_child(exp_bar)
	var weapon := _stat_label()
	stack.add_child(weapon)
	var attack := _stat_label()
	stack.add_child(attack)
	var hit := _stat_label()
	stack.add_child(hit)
	var crit := _stat_label()
	stack.add_child(crit)
	return {
		"name": name_label,
		"level": level_label,
		"hp_label": hp_label,
		"hp_bar": hp_bar,
		"shield_mark": shield_mark,
		"exp_label": exp_label,
		"exp_bar": exp_bar,
		"weapon": weapon,
		"attack": attack,
		"hit": hit,
		"crit": crit,
	}


func _stat_label() -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 15)
	_apply_font(label, FONT_SEMIBOLD)
	return label


func _style_hp_bar(bar: ProgressBar) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.13, 0.16)
	bg.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.32, 0.82, 0.42)
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)


func _style_exp_bar(bar: ProgressBar) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.13, 0.16)
	bg.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.42, 0.68, 0.95)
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


func set_awaiting_continue(waiting: bool) -> void:
	awaiting_continue = waiting and visible
	if awaiting_continue:
		# Keep the overlay catching clicks. Frames stay solid so a click
		# inside a window does not dismiss. The dimmed side area does.
		set_blocking(true)
		return
	if visible:
		set_blocking(true)


func hide_view() -> void:
	visible = false
	awaiting_continue = false
	set_blocking(true)
	_clear_outcomes()
	_set_pair_layout(false, false)
	_reset_frames()
	if player_exp_bar:
		player_exp_bar.visible = false
		player_exp_bar.value = 0
	if player_exp_label:
		player_exp_label.visible = false
		player_exp_label.text = ""
	_set_phase("idle")


func _on_dim_gui_input(event: InputEvent) -> void:
	if not awaiting_continue:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		continue_requested.emit()
		accept_event()


func show_fighters(player: Dictionary, enemy: Dictionary, player_side: Dictionary, enemy_side: Dictionary, player_hp: int, enemy_hp: int) -> void:
	_set_pair_layout(false, false)
	player_unit_id = str(player.get("id", ""))
	enemy_unit_id = str(enemy.get("id", ""))
	player_name.text = str(player.get("name", ""))
	enemy_name.text = str(enemy.get("name", ""))
	player_level_label.text = "Lv %d" % int(player.get("level", 1))
	enemy_level_label.text = "Lv %d" % int(enemy.get("level", 1))
	_fill_side_stats(true, player, player_side)
	_fill_side_stats(false, enemy, enemy_side)
	player_max_hp = maxi(1, int(player.get("max_hp", 1)))
	enemy_max_hp = maxi(1, int(enemy.get("max_hp", 1)))
	player_shield = int(player.get("shield", 0))
	enemy_shield = int(enemy.get("shield", 0))
	_set_hp(true, player_hp)
	_set_hp(false, enemy_hp)
	hp_shown.emit(player_shown_hp, enemy_shown_hp)
	set_player_exp(int(player.get("level", 1)), int(player.get("exp", 0)), 0)
	_clear_outcomes()
	_reset_frames()
	awaiting_continue = false
	set_blocking(true)
	visible = true
	_set_phase("windows")


func _fill_side_stats(is_player: bool, unit: Dictionary, side: Dictionary) -> void:
	var weapon_label := player_weapon_label if is_player else enemy_weapon_label
	var attack_label := player_attack_label if is_player else enemy_attack_label
	var hit_label := player_hit_label if is_player else enemy_hit_label
	var crit_label := player_crit_label if is_player else enemy_crit_label
	weapon_label.text = str(Catalog.weapon_of(unit).get("name", ""))
	var magic_label := bool(side.get("magic_label", false)) or Combat.shows_magic_attack(unit)
	attack_label.text = "%s %s" % ["Magic attack" if magic_label else "Attack", str(side.get("attack_text", side.get("attack", "")))]
	# forecast_side.hit is Combat.hit_chance: raw hit minus the target's Avoid.
	hit_label.text = "Hit %d%%" % int(side.get("hit", 0))
	crit_label.text = "Crit %d%%" % int(side.get("crit", 0))


func play_crash(attacker_is_player: bool) -> void:
	_set_phase("crash")
	var frame := player_frame if attacker_is_player else enemy_frame
	var other := enemy_frame if attacker_is_player else player_frame
	var home := _home_of(attacker_is_player)
	var travel := REST_GAP - IMPACT_GAP
	var impact := home + (Vector2(travel, 0) if attacker_is_player else Vector2(-travel, 0))
	frame.position = home
	frame.z_index = 2
	other.z_index = 1
	if skip_anim:
		frame.position = home
		return
	var lunge := create_tween()
	lunge.tween_property(frame, "position", impact, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await lunge.finished
	frame.position = impact
	_set_phase("crash_hold")
	await get_tree().create_timer(0.28).timeout
	var back := create_tween()
	back.tween_property(frame, "position", home, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await back.finished
	frame.position = home
	frame.z_index = 1


func show_outcome(hit: bool, crit: bool = false, nullified: bool = false) -> void:
	_set_phase("outcome")
	_clear_outcomes()
	if outcome_label == null:
		return
	if hit and nullified:
		outcome_label.text = "nullified"
		outcome_label.add_theme_font_size_override("font_size", 44)
		outcome_label.add_theme_color_override("font_color", Color(0.86, 0.88, 0.94))
		return
	if crit:
		outcome_label.text = "Crit"
		outcome_label.add_theme_font_size_override("font_size", 52)
		outcome_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.28))
		return
	if hit:
		outcome_label.text = "Hit"
		outcome_label.add_theme_font_size_override("font_size", 48)
		outcome_label.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98))
		return
	outcome_label.text = "Dodged"
	outcome_label.add_theme_font_size_override("font_size", 52)
	outcome_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.42))
	outcome_label.modulate = Color(1, 1, 1, 1)
	if skip_anim:
		return
	dodge_tween = create_tween()
	dodge_tween.tween_interval(0.55)
	dodge_tween.tween_property(outcome_label, "modulate:a", 0.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _clear_outcomes() -> void:
	if dodge_tween and dodge_tween.is_valid():
		dodge_tween.kill()
	dodge_tween = null
	if outcome_label == null:
		return
	outcome_label.text = ""
	outcome_label.modulate = Color.WHITE
	outcome_label.add_theme_font_size_override("font_size", 48)
	outcome_label.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98))


func set_player_exp(level: int, exp: int, gained: int = 0) -> void:
	if player_exp_bar == null or player_exp_label == null:
		return
	player_exp_bar.visible = true
	player_exp_label.visible = true
	player_exp_bar.max_value = 100
	player_exp_bar.value = clampi(exp, 0, 100)
	if gained > 0:
		player_exp_label.text = "EXP %d/100  +%d" % [clampi(exp, 0, 100), gained]
	else:
		player_exp_label.text = "EXP %d/100" % clampi(exp, 0, 100)
	player_level_label.text = "Lv %d" % level


func play_exp_gain(from_level: int, from_exp: int, to_level: int, to_exp: int, gained: int) -> void:
	if player_exp_bar == null:
		return
	_set_phase("exp")
	var shown_level := from_level
	var shown_exp := clampi(from_exp, 0, 100)
	set_player_exp(shown_level, shown_exp, gained)
	if gained <= 0:
		set_player_exp(to_level, to_exp, 0)
		return
	var left := gained
	while left > 0:
		var room := 100 - shown_exp
		var step := mini(left, room)
		var target := shown_exp + step
		player_exp_label.text = "EXP %d/100  +%d" % [shown_exp, gained]
		player_level_label.text = "Lv %d" % shown_level
		if skip_anim:
			player_exp_bar.value = target
			player_exp_label.text = "EXP %d/100  +%d" % [target, gained]
		else:
			var start_val := float(player_exp_bar.value)
			var elapsed := 0.0
			var duration := 0.55
			while elapsed < duration:
				elapsed += get_process_delta_time()
				var t := clampf(elapsed / duration, 0.0, 1.0)
				player_exp_bar.value = lerpf(start_val, float(target), t)
				player_exp_label.text = "EXP %d/100  +%d" % [int(round(player_exp_bar.value)), gained]
				await get_tree().process_frame
			player_exp_bar.value = target
			player_exp_label.text = "EXP %d/100  +%d" % [target, gained]
		shown_exp = target
		left -= step
		if shown_exp >= 100 and shown_level < to_level:
			shown_exp = 0
			shown_level += 1
			player_exp_bar.value = 0
			player_level_label.text = "Lv %d" % shown_level
			player_exp_label.text = "EXP 0/100  +%d" % gained
			if not skip_anim:
				await get_tree().create_timer(0.18).timeout
	set_player_exp(to_level, to_exp, gained)
	if not skip_anim:
		await get_tree().process_frame
	_set_phase("exp_settled")


func show_shield(caster: Dictionary, target: Dictionary, caster_hp: int, target_hp: int) -> void:
	var caster_side := {
		"attack_text": "Light Coat",
		"hit": 100,
		"crit": 0,
	}
	var target_side := {
		"attack_text": "Shield",
		"hit": 0,
		"crit": 0,
	}
	show_fighters(caster, target, caster_side, target_side, caster_hp, target_hp)
	player_weapon_label.text = "Light Coat"
	enemy_weapon_label.text = str(target.get("name", ""))
	player_attack_label.text = "Caster"
	enemy_attack_label.text = "Receiver"
	player_hit_label.text = ""
	enemy_hit_label.text = ""
	player_crit_label.text = ""
	enemy_crit_label.text = ""
	_set_phase("shield")


func set_receiver_shield(shield: int) -> void:
	enemy_shield = maxi(0, shield)
	_place_shield_mark(false)
	if enemy_hp_label:
		enemy_hp_label.text = "HP %d/%d  Shield %d" % [enemy_shown_hp, enemy_max_hp, enemy_shield]


func show_heal(healer: Dictionary, target: Dictionary, healer_hp: int, target_hp: int) -> void:
	var healer_side := {
		"attack_text": "Heal",
		"hit": 100,
		"crit": 0,
	}
	var target_side := {
		"attack_text": "HP",
		"hit": 0,
		"crit": 0,
	}
	var self_heal := str(healer.get("id", "")) != "" and str(healer.get("id", "")) == str(target.get("id", ""))
	show_fighters(healer, target, healer_side, target_side, healer_hp, target_hp)
	player_weapon_label.text = "Heal"
	enemy_weapon_label.text = str(target.get("name", ""))
	player_attack_label.text = "Healer"
	enemy_attack_label.text = "Target"
	player_hit_label.text = ""
	enemy_hit_label.text = ""
	player_crit_label.text = ""
	enemy_crit_label.text = ""
	if self_heal:
		_set_pair_layout(true, true)
		enemy_unit_id = ""
	else:
		_set_pair_layout(false, true)
	_reset_frames()
	_set_phase("heal")


func play_heal_hp(healer_hp: int, target_hp: int) -> void:
	if solo_window:
		await set_hp_values(target_hp, target_hp, true)
		return
	await set_hp_values(healer_hp, target_hp, true)


func set_hp_values(player_hp: int, enemy_hp: int, animate: bool) -> void:
	var player_target := clampi(player_hp, 0, player_max_hp)
	var enemy_target := clampi(enemy_hp, 0, enemy_max_hp)
	if animate and not skip_anim and (player_target != player_shown_hp or enemy_target != enemy_shown_hp):
		_set_phase("hp")
		var steps := maxi(absi(player_target - player_shown_hp), absi(enemy_target - enemy_shown_hp))
		for _i in steps:
			_set_hp(true, _step_toward(player_shown_hp, player_target))
			_set_hp(false, _step_toward(enemy_shown_hp, enemy_target))
			hp_shown.emit(player_shown_hp, enemy_shown_hp)
			await get_tree().process_frame
			await get_tree().create_timer(0.07).timeout
	_set_hp(true, player_target)
	_set_hp(false, enemy_target)
	hp_shown.emit(player_shown_hp, enemy_shown_hp)
	if animate:
		await get_tree().process_frame
		_set_phase("hp_settled")


func _step_toward(current: int, target: int) -> int:
	if current < target:
		return current + 1
	if current > target:
		return current - 1
	return current


func _set_hp(is_player: bool, hp: int) -> void:
	var max_hp := player_max_hp if is_player else enemy_max_hp
	var shown := clampi(hp, 0, max_hp)
	var bar := player_hp_bar if is_player else enemy_hp_bar
	var label := player_hp_label if is_player else enemy_hp_label
	bar.max_value = max_hp
	bar.value = shown
	# Rewrite the label so a same-width number change still redraws.
	label.text = ""
	label.text = "HP %d/%d" % [shown, max_hp]
	label.queue_redraw()
	if is_player:
		player_shown_hp = shown
	else:
		enemy_shown_hp = shown
	_place_shield_mark(is_player)


func _place_shield_mark(is_player: bool) -> void:
	var mark := player_shield_mark if is_player else enemy_shield_mark
	var bar := player_hp_bar if is_player else enemy_hp_bar
	var shield := player_shield if is_player else enemy_shield
	var hp := player_shown_hp if is_player else enemy_shown_hp
	var max_hp := player_max_hp if is_player else enemy_max_hp
	if mark == null or bar == null:
		return
	if shield <= 0 or max_hp <= 0:
		mark.visible = false
		return
	var width := bar.size.x
	if width < 4.0:
		width = 220.0
	var hp_w := width * clampf(float(hp) / float(max_hp), 0.0, 1.0)
	var shield_w := width * clampf(float(shield) / float(max_hp), 0.0, 1.0)
	var shield_x := hp_w - shield_w
	if shield_x < 0.0:
		shield_x = 0.0
	mark.visible = true
	mark.position = Vector2(shield_x, 0)
	mark.size = Vector2(minf(shield_w, width - shield_x), bar.size.y if bar.size.y > 2.0 else 18.0)


func _home_of(is_player: bool) -> Vector2:
	if solo_window and is_player:
		var row_w := FRAME_SIZE.x * 2.0 + REST_GAP
		return Vector2((row_w - FRAME_SIZE.x) * 0.5, 0)
	return Vector2.ZERO if is_player else Vector2(FRAME_SIZE.x + REST_GAP, 0)


func _reset_frames() -> void:
	if player_frame:
		player_frame.position = _home_of(true)
	if enemy_frame:
		enemy_frame.position = _home_of(false)


func _set_pair_layout(solo: bool, right_is_ally: bool) -> void:
	solo_window = solo
	if enemy_frame:
		enemy_frame.visible = not solo
	_paint_frame(player_frame, ALLY_BG, ALLY_BORDER)
	if right_is_ally:
		_paint_frame(enemy_frame, ALLY_BG, ALLY_BORDER)
	else:
		_paint_frame(enemy_frame, ENEMY_BG, ENEMY_BORDER)


func _paint_frame(frame: PanelContainer, bg: Color, border: Color) -> void:
	if frame == null:
		return
	var style := frame.get_theme_stylebox("panel")
	if style is StyleBoxFlat:
		style.bg_color = bg
		style.border_color = border
		frame.add_theme_stylebox_override("panel", style)
