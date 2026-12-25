extends Control
## Organ Puzzle – Ghép cơ quan (Kéo và thả chuột vào đúng vị trí trên mô hình cơ thể).

var _zone_id: String = "brain_zone"
var _body: BodyModel
var _tray: GridContainer
var _feedback_lbl: Label
var _progress_lbl: Label
var _hint_lbl: Label
var _placed: Array = []
var _total_organs: Array = []
var _earned_score: int = 0
var _mistakes: int = 0

var _drag_layer: Control
var _drag_organ_id: String = ""
var _drag_ghost: PanelContainer = null
var _drag_source_card: Control = null


func _ready() -> void:
	_zone_id = SceneRouter.current_zone_id
	if not GameData.ZONES.has(_zone_id):
		_zone_id = "brain_zone"
	var z: Dictionary = GameData.ZONES[_zone_id]
	_total_organs = z["organs"].duplicate()

	UITheme.add_pastel_background(self, z["bg_tint"])

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 16)
	margin.add_child(outer)

	var top := TopBar.new("🧩 Ghép cơ quan – %s" % z["vi_title"], "")
	top.back_pressed.connect(func(): SceneRouter.open_zone(_zone_id))
	outer.add_child(top)

	var main_h := HBoxContainer.new()
	main_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_h.add_theme_constant_override("separation", 24)
	outer.add_child(main_h)

	# --- Bên trái: Mô hình cơ thể có ô trống ---
	var body_card := PanelContainer.new()
	body_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_card.size_flags_stretch_ratio = 1.0
	body_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, z["accent"], 28, 2, true))
	main_h.add_child(body_card)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 8)
	body_card.add_child(bv)

	_progress_lbl = UITheme.make_label("", 18, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER)
	bv.add_child(_progress_lbl)

	_body = BodyModel.new()
	_body.auto_from_save = false
	_body.use_custom_visible = true
	_body.custom_visible_organs = _placed
	_body.show_empty_slots_for_zone = _zone_id
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bv.add_child(_body)

	# --- Bên phải: Khay kéo cơ quan & gợi ý ---
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.size_flags_stretch_ratio = 1.0
	right_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, UITheme.BORDER_SOFT, 28, 2, true))
	main_h.add_child(right_card)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 14)
	right_card.add_child(rv)

	rv.add_child(UITheme.make_label("Kéo thả các cơ quan vào đúng vị trí!", 20, UITheme.INK_DARK))
	rv.add_child(UITheme.make_label("Giữ chuột trái trên cơ quan bên dưới và kéo sang ô tròn nhấp nháy bên trái.", 15, UITheme.INK_SOFT, true))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(scroll)

	_tray = GridContainer.new()
	_tray.columns = 2
	_tray.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tray.add_theme_constant_override("h_separation", 12)
	_tray.add_theme_constant_override("v_separation", 12)
	scroll.add_child(_tray)

	var fb_panel := PanelContainer.new()
	fb_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FAF5FF"), UITheme.PASTEL_PURPLE, 18, 2, false))
	rv.add_child(fb_panel)

	var fb_v := VBoxContainer.new()
	fb_v.add_theme_constant_override("separation", 4)
	fb_panel.add_child(fb_v)
	_feedback_lbl = UITheme.make_label("Hãy bắt đầu kéo cơ quan đầu tiên nhé!", 16, UITheme.INK_DARK, true)
	fb_v.add_child(_feedback_lbl)
	_hint_lbl = UITheme.make_label("", 14, UITheme.PASTEL_PURPLE_DARK, true)
	fb_v.add_child(_hint_lbl)

	# Lớp phủ trên cùng để vẽ miếng ghép khi đang kéo
	_drag_layer = Control.new()
	_drag_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_drag_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_drag_layer)

	_build_tray()
	_update_progress()


func _build_tray() -> void:
	for c in _tray.get_children():
		c.queue_free()

	var shuffled := _total_organs.duplicate()
	shuffled.shuffle()
	for oid in shuffled:
		var o: Dictionary = GameData.ORGANS[oid]
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(180, 108)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FFF9FC"), UITheme.PASTEL_PINK, 18, 2, true))
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.set_meta("organ_id", oid)
		card.gui_input.connect(_on_card_input.bind(oid, card))

		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_theme_constant_override("separation", 4)
		card.add_child(v)

		var ic := OrganIcon.new()
		ic.organ_id = oid
		ic.custom_minimum_size = Vector2(58, 58)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(ic)

		var lbl := UITheme.make_label(o["name"], 15, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(lbl)

		_tray.add_child(card)


func _on_card_input(event: InputEvent, organ_id: String, card: Control) -> void:
	if organ_id in _placed:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_start_drag(organ_id, card, event.global_position)


func _start_drag(organ_id: String, card: Control, gpos: Vector2) -> void:
	AudioManager.play_sfx("pop")
	_drag_organ_id = organ_id
	_drag_source_card = card
	card.modulate.a = 0.35

	_drag_ghost = PanelContainer.new()
	_drag_ghost.add_theme_stylebox_override("panel", UITheme.make_panel(Color(1, 1, 1, 0.92), GameData.ZONES[_zone_id]["accent"], 20, 3, true))
	_drag_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic := OrganIcon.new()
	ic.organ_id = organ_id
	ic.custom_minimum_size = Vector2(78, 78)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drag_ghost.add_child(ic)
	_drag_layer.add_child(_drag_ghost)
	_drag_ghost.global_position = gpos - Vector2(52, 52)


func _input(event: InputEvent) -> void:
	if _drag_organ_id.is_empty():
		return
	if event is InputEventMouseMotion and _drag_ghost != null:
		_drag_ghost.global_position = event.global_position - Vector2(52, 52)
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_finish_drag(event.global_position)


func _finish_drag(drop_gpos: Vector2) -> void:
	var oid := _drag_organ_id
	var target_gpos := _body.get_organ_global_pos(oid)
	var hit_radius := maxf(54.0, _body.get_organ_radius_px(oid) * 1.15)
	var dist := drop_gpos.distance_to(target_gpos)

	if _drag_ghost != null:
		_drag_ghost.queue_free()
		_drag_ghost = null

	if dist <= hit_radius:
		# Thả đúng vị trí!
		AudioManager.play_sfx("correct")
		_placed.append(oid)
		_body.custom_visible_organs = _placed
		_body.pulse_organ_id = oid
		if _drag_source_card != null:
			_drag_source_card.modulate.a = 0.25
			_drag_source_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_drag_source_card.mouse_default_cursor_shape = Control.CURSOR_ARROW

		SaveManager.discover_organ(oid)
		if not SaveManager.is_task_done(_zone_id, "puzzle"):
			_earned_score += GameData.SCORE_PUZZLE_ORGAN
			SaveManager.add_score(GameData.SCORE_PUZZLE_ORGAN, _zone_id)

		var o: Dictionary = GameData.ORGANS[oid]
		_feedback_lbl.text = "✅ Chính xác! %s" % o["name"]
		_hint_lbl.text = o["function"]
		_update_progress()

		if _placed.size() >= _total_organs.size():
			_on_puzzle_complete()
	else:
		# Thả sai -> quay về + gợi ý!
		AudioManager.play_sfx("wrong")
		_mistakes += 1
		if _drag_source_card != null:
			_drag_source_card.modulate.a = 1.0
		_body.pulse_organ_id = oid
		var o: Dictionary = GameData.ORGANS[oid]
		_feedback_lbl.text = "❌ Chưa đúng vị trí của %s, thử lại nhé!" % o["name"]
		_hint_lbl.text = "💡 Gợi ý: %s" % o["hint"]

	_drag_organ_id = ""
	_drag_source_card = null


func _update_progress() -> void:
	_progress_lbl.text = "Đã ghép: %d / %d cơ quan" % [_placed.size(), _total_organs.size()]


func _on_puzzle_complete() -> void:
	AudioManager.play_sfx("fanfare")
	var reward := SaveManager.mark_task_done(_zone_id, "puzzle")
	await get_tree().create_timer(0.65).timeout
	SceneRouter.open_result({
		"title": "Hoàn thành Ghép cơ quan!",
		"subtitle": "Bạn đã lắp đúng tất cả %d cơ quan của %s." % [_total_organs.size(), GameData.ZONES[_zone_id]["vi_title"]],
		"score_earned": _earned_score,
		"zone_id": _zone_id,
		"reward": reward,
		"detail": "Số lần thử lại: %d" % _mistakes,
		"return_to_zone": true,
	})
