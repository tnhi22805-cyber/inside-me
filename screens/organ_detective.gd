extends Control
## Organ Detective – Thám tử cơ quan:
## Quan sát hình ảnh và đọc gợi ý chức năng để chọn đúng cơ quan.

var _zone_id: String = "brain_zone"
var _tasks: Array = []
var _index: int = 0
var _correct_count: int = 0
var _earned_score: int = 0
var _answered: bool = false

var _step_lbl: Label
var _clue_lbl: Label
var _options_grid: GridContainer
var _feedback_box: PanelContainer
var _feedback_lbl: Label
var _next_btn: Button


func _ready() -> void:
	_zone_id = SceneRouter.current_zone_id
	if not GameData.DETECTIVE_TASKS.has(_zone_id):
		_zone_id = "brain_zone"
	var z: Dictionary = GameData.ZONES[_zone_id]
	_tasks = GameData.DETECTIVE_TASKS[_zone_id].duplicate()

	UITheme.add_pastel_background(self, z["bg_tint"])

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 26)
	add_child(margin)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 18)
	margin.add_child(outer)

	var top := TopBar.new("Thám tử cơ quan – %s" % z["vi_title"], "")
	top.back_pressed.connect(func(): SceneRouter.open_zone(_zone_id))
	outer.add_child(top)

	var card := PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, z["accent"], 28, 3, true))
	outer.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	card.add_child(v)

	_step_lbl = UITheme.make_label("", 16, z["accent"], false, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(_step_lbl)

	var clue_panel := PanelContainer.new()
	clue_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FFFBEB"), Color("#FCD34D"), 20, 2, false))
	v.add_child(clue_panel)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	clue_panel.add_child(cv)
	cv.add_child(UITheme.make_label("Manh mối chức năng:", 16, Color("#B45309"), false, HORIZONTAL_ALIGNMENT_CENTER))
	_clue_lbl = UITheme.make_label("", 22, UITheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	cv.add_child(_clue_lbl)

	_options_grid = GridContainer.new()
	_options_grid.columns = 4
	_options_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_options_grid.add_theme_constant_override("h_separation", 16)
	_options_grid.add_theme_constant_override("v_separation", 16)
	v.add_child(_options_grid)

	_feedback_box = PanelContainer.new()
	_feedback_box.visible = false
	v.add_child(_feedback_box)
	_feedback_lbl = UITheme.make_label("", 16, UITheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	_feedback_box.add_child(_feedback_lbl)

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(bottom)

	_next_btn = Button.new()
	_next_btn.text = "Manh mối tiếp theo"
	_next_btn.custom_minimum_size = Vector2(240, 48)
	_next_btn.visible = false
	UITheme.style_button(_next_btn, UITheme.PASTEL_BLUE, UITheme.INK_DARK, 18, 17)
	_next_btn.pressed.connect(_on_next)
	bottom.add_child(_next_btn)

	_show_task()


func _show_task() -> void:
	_answered = false
	_feedback_box.visible = false
	_next_btn.visible = false
	for c in _options_grid.get_children():
		c.queue_free()

	var task: Dictionary = _tasks[_index]
	_step_lbl.text = "Hồ sơ %d / %d — Đâu là cơ quan được mô tả?" % [_index + 1, _tasks.size()]
	_clue_lbl.text = "\"%s\"" % task["clue"]

	var opts: Array = task["options"].duplicate()
	opts.shuffle()
	for oid in opts:
		var o: Dictionary = GameData.ORGANS[oid]
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(180, 170)
		UITheme.style_button(btn, Color("#FAF7FC"), UITheme.INK_DARK, 20, 16, UITheme.BORDER_SOFT)
		btn.set_meta("organ_id", oid)
		btn.pressed.connect(_choose_option.bind(oid, btn))

		var bv := VBoxContainer.new()
		bv.set_anchors_preset(Control.PRESET_FULL_RECT)
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bv.add_theme_constant_override("separation", 10)
		btn.add_child(bv)

		var ic := OrganIcon.new()
		ic.organ_id = oid
		ic.custom_minimum_size = Vector2(92, 92)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bv.add_child(ic)

		var lbl := UITheme.make_label(o["name"], 18, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bv.add_child(lbl)

		_options_grid.add_child(btn)


func _choose_option(chosen_id: String, clicked_btn: Button) -> void:
	if _answered:
		return
	_answered = true
	var task: Dictionary = _tasks[_index]
	var target_id: String = task["target"]
	var target_organ: Dictionary = GameData.ORGANS[target_id]

	var correct_btn: Button = null
	for b in _options_grid.get_children():
		if b is Button:
			var opt_btn := b as Button
			opt_btn.mouse_default_cursor_shape = Control.CURSOR_ARROW
			UITheme.style_answer_result(opt_btn, Color("#FFFFFF"), UITheme.BORDER_SOFT, UITheme.INK_SOFT, 20, 16, 2)
			if str(opt_btn.get_meta("organ_id", "")) == target_id:
				correct_btn = opt_btn

	_feedback_box.visible = true
	if chosen_id == target_id:
		AudioManager.play_sfx("correct")
		_correct_count += 1
		UITheme.style_answer_result(clicked_btn, Color("#ECFDF5"), UITheme.PASTEL_MINT_DARK, Color("#065F46"), 20, 16, 3)
		_feedback_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#ECFDF5"), UITheme.PASTEL_MINT_DARK, 16, 2, false))
		_feedback_lbl.text = "Chính xác! Đó là %s.\n%s" % [target_organ["name"], target_organ["function"]]
		SaveManager.discover_organ(target_id)
		if not SaveManager.is_task_done(_zone_id, "detective"):
			_earned_score += GameData.SCORE_DETECTIVE_ORGAN
			SaveManager.add_score(GameData.SCORE_DETECTIVE_ORGAN, _zone_id)
	else:
		AudioManager.play_sfx("wrong")
		UITheme.style_answer_result(clicked_btn, Color("#FEF2F2"), UITheme.PASTEL_RED_DARK, Color("#991B1B"), 20, 16, 3)
		if correct_btn != null:
			UITheme.style_answer_result(correct_btn, Color("#ECFDF5"), UITheme.PASTEL_MINT_DARK, Color("#065F46"), 20, 16, 3)
		_feedback_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FEF2F2"), UITheme.PASTEL_RED_DARK, 16, 2, false))
		_feedback_lbl.text = "Chưa đúng rồi! Đáp án chính xác là %s.\n%s" % [target_organ["name"], target_organ["function"]]

	_next_btn.visible = true
	_next_btn.text = "Hoàn thành!" if _index >= _tasks.size() - 1 else "Manh mối tiếp theo"


func _on_next() -> void:
	_index += 1
	if _index >= _tasks.size():
		AudioManager.play_sfx("fanfare")
		var reward := SaveManager.mark_task_done(_zone_id, "detective")
		SceneRouter.open_result({
			"title": "Hoàn thành Thám tử cơ quan!",
			"subtitle": "Bạn đã giải mã đúng %d / %d hồ sơ cơ quan." % [_correct_count, _tasks.size()],
			"score_earned": _earned_score,
			"zone_id": _zone_id,
			"reward": reward,
			"detail": "Khu vực: %s" % GameData.ZONES[_zone_id]["vi_title"],
			"return_to_zone": true,
		})
	else:
		_show_task()
