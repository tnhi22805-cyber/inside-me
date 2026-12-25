extends Control
## How It Works – Cơ thể hoạt động thế nào?:
## Sắp xếp trình tự & nối các bước của quá trình sinh học theo đúng thứ tự, kèm giải thích chi tiết.

var _zone_id: String = "brain_zone"
var _steps_correct: Array = []
var _selected_order: Array = []
var _pool_indices: Array = []
var _wrong_attempts: int = 0

var _chain_box: HBoxContainer
var _pool_box: GridContainer
var _feedback_box: PanelContainer
var _feedback_lbl: Label
var _check_btn: Button
var _reset_btn: Button
var _done_btn: Button
var _explain_box: VBoxContainer


func _ready() -> void:
	_zone_id = SceneRouter.current_zone_id
	if not GameData.PROCESS_FLOWS.has(_zone_id):
		_zone_id = "brain_zone"
	var z: Dictionary = GameData.ZONES[_zone_id]
	var flow: Dictionary = GameData.PROCESS_FLOWS[_zone_id]
	_steps_correct = flow["steps"]

	UITheme.add_pastel_background(self, z["bg_tint"])

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 16)
	margin.add_child(outer)

	var top := TopBar.new("🔄 Cơ thể hoạt động thế nào? – %s" % z["vi_title"], "")
	top.back_pressed.connect(func(): SceneRouter.open_zone(_zone_id))
	outer.add_child(top)

	var card := PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, z["accent"], 28, 3, true))
	outer.add_child(card)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_child(scroll)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 16)
	scroll.add_child(v)

	v.add_child(UITheme.make_label(flow["title"], 24, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UITheme.make_label(flow["mode_hint"] + " (Nhấn từng thẻ theo thứ tự 1 → %d để nối thành dây chuyền)" % _steps_correct.size(), 15, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))

	# Khung chuỗi đã nối
	var chain_panel := PanelContainer.new()
	chain_panel.custom_minimum_size = Vector2(0, 128)
	chain_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FAF7FC"), z["color"], 20, 2, false))
	v.add_child(chain_panel)

	_chain_box = HBoxContainer.new()
	_chain_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_chain_box.add_theme_constant_override("separation", 8)
	chain_panel.add_child(_chain_box)

	# Khung các thẻ bị xáo trộn
	_pool_box = GridContainer.new()
	_pool_box.columns = 3 if _steps_correct.size() >= 5 else 2
	_pool_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pool_box.add_theme_constant_override("h_separation", 12)
	_pool_box.add_theme_constant_override("v_separation", 12)
	v.add_child(_pool_box)

	# Nút điều khiển
	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	v.add_child(btn_row)

	_reset_btn = Button.new()
	_reset_btn.text = "↺ Làm lại"
	_reset_btn.custom_minimum_size = Vector2(150, 46)
	UITheme.style_button(_reset_btn, Color("#F3EDF7"), UITheme.INK_DARK, 16, 16)
	_reset_btn.pressed.connect(_reset_selection)
	btn_row.add_child(_reset_btn)

	_check_btn = Button.new()
	_check_btn.text = "✓ Kiểm tra kết quả"
	_check_btn.custom_minimum_size = Vector2(210, 46)
	UITheme.style_button(_check_btn, UITheme.PASTEL_PEACH, UITheme.INK_DARK, 16, 16)
	_check_btn.pressed.connect(_check_answer)
	btn_row.add_child(_check_btn)

	_done_btn = Button.new()
	_done_btn.text = "Hoàn thành & Nhận thưởng →"
	_done_btn.custom_minimum_size = Vector2(260, 48)
	_done_btn.visible = false
	UITheme.style_button(_done_btn, UITheme.PASTEL_MINT, UITheme.INK_DARK, 16, 16)
	_done_btn.pressed.connect(_finish_task)
	btn_row.add_child(_done_btn)

	_feedback_box = PanelContainer.new()
	_feedback_box.visible = false
	v.add_child(_feedback_box)
	_feedback_lbl = UITheme.make_label("", 16, UITheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	_feedback_box.add_child(_feedback_lbl)

	_explain_box = VBoxContainer.new()
	_explain_box.add_theme_constant_override("separation", 8)
	_explain_box.visible = false
	v.add_child(_explain_box)

	_init_pool()


func _init_pool() -> void:
	_selected_order.clear()
	_pool_indices.clear()
	for i in _steps_correct.size():
		_pool_indices.append(i)
	_pool_indices.shuffle()
	# Đảm bảo xáo trộn khác thứ tự đúng
	var same := true
	for i in _pool_indices.size():
		if _pool_indices[i] != i:
			same = false
	if same and _pool_indices.size() >= 2:
		var tmp: int = int(_pool_indices[0])
		_pool_indices[0] = _pool_indices[1]
		_pool_indices[1] = tmp
	_render_all()


func _reset_selection() -> void:
	_selected_order.clear()
	_feedback_box.visible = false
	_explain_box.visible = false
	_done_btn.visible = false
	_check_btn.visible = true
	_render_all()


func _render_all() -> void:
	for c in _chain_box.get_children():
		c.queue_free()
	for c in _pool_box.get_children():
		c.queue_free()

	if _selected_order.is_empty():
		var hint_lbl := UITheme.make_label("Nhấn vào các thẻ bên dưới để nối bước 1 → bước %d..." % _steps_correct.size(), 16, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER)
		hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_chain_box.add_child(hint_lbl)
	else:
		for pos in _selected_order.size():
			var idx: int = _selected_order[pos]
			var step: Dictionary = _steps_correct[idx]
			if pos > 0:
				_chain_box.add_child(UITheme.make_label("➜", 22, GameData.ZONES[_zone_id]["accent"]))
			var slot := PanelContainer.new()
			slot.custom_minimum_size = Vector2(150, 96)
			slot.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, GameData.ZONES[_zone_id]["accent"], 16, 2, false))
			var sv := VBoxContainer.new()
			sv.alignment = BoxContainer.ALIGNMENT_CENTER
			sv.add_theme_constant_override("separation", 4)
			slot.add_child(sv)
			var ic := OrganIcon.new()
			ic.organ_id = step["organ"]
			ic.custom_minimum_size = Vector2(40, 40)
			ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			sv.add_child(ic)
			sv.add_child(UITheme.make_label("%d. %s" % [pos + 1, step["label"]], 12, UITheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER))
			_chain_box.add_child(slot)

	for idx in _pool_indices:
		var step: Dictionary = _steps_correct[idx]
		var already: bool = idx in _selected_order
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(220, 82)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = already
		UITheme.style_button(btn, Color("#E9E4EE") if already else Color("#FFF9F2"), UITheme.INK_SOFT if already else UITheme.INK_DARK, 16, 15, UITheme.BORDER_SOFT)
		btn.pressed.connect(func():
			if not (idx in _selected_order):
				AudioManager.play_sfx("pop")
				_selected_order.append(idx)
				_render_all()
		)

		var bh := HBoxContainer.new()
		bh.set_anchors_preset(Control.PRESET_FULL_RECT)
		bh.alignment = BoxContainer.ALIGNMENT_CENTER
		bh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bh.add_theme_constant_override("separation", 10)
		btn.add_child(bh)

		var ic := OrganIcon.new()
		ic.organ_id = step["organ"]
		ic.custom_minimum_size = Vector2(48, 48)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bh.add_child(ic)

		var lbl := UITheme.make_label(step["label"], 15, UITheme.INK_SOFT if already else UITheme.INK_DARK, true)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bh.add_child(lbl)

		_pool_box.add_child(btn)

	_check_btn.disabled = _selected_order.size() < _steps_correct.size()


func _check_answer() -> void:
	var ok := true
	for i in _steps_correct.size():
		if _selected_order[i] != i:
			ok = false
			break

	_feedback_box.visible = true
	if ok:
		AudioManager.play_sfx("correct")
		_feedback_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#ECFDF5"), UITheme.PASTEL_MINT_DARK, 16, 2, false))
		_feedback_lbl.text = "🎉 Chính xác! Bạn đã nối đúng hoàn toàn quá trình sinh học."
		_check_btn.visible = false
		_done_btn.visible = true
		_show_explanations()
	else:
		AudioManager.play_sfx("wrong")
		_wrong_attempts += 1
		_feedback_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FEF2F2"), UITheme.PASTEL_RED_DARK, 16, 2, false))
		var msg: String = "❌ Thứ tự chưa đúng rồi! (Sai %d lần) Hãy bấm 'Làm lại' và thử sắp xếp lại nhé." % _wrong_attempts
		if _wrong_attempts > 3:
			var first_step: String = str(_steps_correct[0]["label"])
			var second_step: String = str(_steps_correct[1]["label"]) if _steps_correct.size() > 1 else ""
			msg += "\n💡 Gợi ý: Bắt đầu bằng «%s»" % first_step
			if not second_step.is_empty():
				msg += " → tiếp theo là «%s»." % second_step
			else:
				msg += "."
		_feedback_lbl.text = msg


func _show_explanations() -> void:
	for c in _explain_box.get_children():
		c.queue_free()
	_explain_box.visible = true
	_explain_box.add_child(UITheme.make_label("📖 Giải thích từng bước:", 17, UITheme.INK_DARK))
	for i in _steps_correct.size():
		var st: Dictionary = _steps_correct[i]
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#F0FDF4"), Color("#86EFAC"), 14, 1, false))
		p.add_child(UITheme.make_label("Bước %d – %s: %s" % [i + 1, st["label"], st["explain"]], 14, UITheme.INK_DARK, true))
		_explain_box.add_child(p)


func _finish_task() -> void:
	AudioManager.play_sfx("fanfare")
	var earned := 0
	if not SaveManager.is_task_done(_zone_id, "process"):
		earned = GameData.SCORE_PROCESS_COMPLETE
		SaveManager.add_score(earned, _zone_id)
	var reward := SaveManager.mark_task_done(_zone_id, "process")
	SceneRouter.open_result({
		"title": "Hoàn thành Cơ thể hoạt động thế nào!",
		"subtitle": "Bạn đã nắm vững quá trình: %s." % GameData.PROCESS_FLOWS[_zone_id]["title"],
		"score_earned": earned,
		"zone_id": _zone_id,
		"reward": reward,
		"detail": "Khu vực: %s" % GameData.ZONES[_zone_id]["vi_title"],
		"return_to_zone": true,
	})
