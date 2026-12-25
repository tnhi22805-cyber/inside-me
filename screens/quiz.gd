extends Control
## Knowledge Challenge – Trắc nghiệm kiến thức:
## Hỗ trợ 8 câu hỏi theo từng khu vực hoặc bộ tổng hợp 40 câu hỏi toàn trò chơi.

var _zone_id: String = "brain_zone"
var _is_all_mode: bool = false
var _all_round_questions: Array = []
var _questions: Array = []
var _wrong_entries: Array = []
var _user_answers: Dictionary = {}
var _index: int = 0
var _correct_count: int = 0
var _earned_score: int = 0
var _answered: bool = false
var _round_finished: bool = false
var _last_reward: Dictionary = {}

var _main_card: PanelContainer
var _question_view: VBoxContainer
var _summary_view: VBoxContainer
var _progress_bar: ProgressBar
var _counter_lbl: Label
var _question_lbl: Label
var _options_box: VBoxContainer
var _feedback_box: PanelContainer
var _feedback_lbl: Label
var _prev_btn: Button
var _next_btn: Button


func _ready() -> void:
	_zone_id = SceneRouter.current_zone_id
	_is_all_mode = (_zone_id == "all")
	var bg_tint := UITheme.BG_CREAM
	var title_txt := "Thử thách tổng hợp (40 câu hỏi)"
	var start_mode: String = SceneRouter.quiz_mode
	SceneRouter.quiz_mode = "all"
	if _is_all_mode:
		_all_round_questions = GameData.get_all_quiz_questions()
		_all_round_questions.shuffle()
		_questions = _all_round_questions.duplicate()
	else:
		if not GameData.QUIZ_QUESTIONS.has(_zone_id):
			_zone_id = "brain_zone"
		var z: Dictionary = GameData.ZONES[_zone_id]
		bg_tint = z["bg_tint"]
		title_txt = "Trắc nghiệm kiến thức – %s" % z["vi_title"]
		_all_round_questions = GameData.QUIZ_QUESTIONS[_zone_id].duplicate()
		if start_mode == "wrong_only":
			var hist: Dictionary = SaveManager.get_quiz_history(_zone_id)
			var w_idx: Array = hist.get("wrong_indices", [])
			var subset: Array = []
			for idx_val in w_idx:
				var idx_int: int = int(idx_val)
				if idx_int >= 0 and idx_int < _all_round_questions.size():
					subset.append(_all_round_questions[idx_int])
			_questions = subset if not subset.is_empty() else _all_round_questions.duplicate()
		else:
			_questions = _all_round_questions.duplicate()

	UITheme.add_pastel_background(self, bg_tint)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 60)
	margin.add_theme_constant_override("margin_right", 60)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 26)
	add_child(margin)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 18)
	margin.add_child(outer)

	var top := TopBar.new(title_txt, "")
	top.back_pressed.connect(func():
		if _is_all_mode:
			SceneRouter.go_to("res://screens/main_menu.tscn")
		else:
			SceneRouter.open_zone(_zone_id)
	)
	outer.add_child(top)

	_main_card = PanelContainer.new()
	_main_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var accent: Color = UITheme.PASTEL_MINT_DARK if _is_all_mode else (GameData.ZONES[_zone_id]["accent"] as Color)
	_main_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, accent, 28, 3, true))
	outer.add_child(_main_card)

	_question_view = VBoxContainer.new()
	_question_view.add_theme_constant_override("separation", 16)
	_main_card.add_child(_question_view)

	var v := _question_view

	var header_h := HBoxContainer.new()
	header_h.add_theme_constant_override("separation", 14)
	v.add_child(header_h)

	_counter_lbl = UITheme.make_label("", 16, accent)
	header_h.add_child(_counter_lbl)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0
	_progress_bar.max_value = _questions.size()
	_progress_bar.show_percentage = false
	_progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_bar.custom_minimum_size = Vector2(0, 14)
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color("#F2E8F5")
	bg_sb.set_corner_radius_all(99)
	var fg_sb := StyleBoxFlat.new()
	fg_sb.bg_color = accent
	fg_sb.set_corner_radius_all(99)
	_progress_bar.add_theme_stylebox_override("background", bg_sb)
	_progress_bar.add_theme_stylebox_override("fill", fg_sb)
	header_h.add_child(_progress_bar)

	var q_panel := PanelContainer.new()
	q_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FAF7FC"), UITheme.BORDER_SOFT, 20, 2, false))
	v.add_child(q_panel)
	_question_lbl = UITheme.make_label("", 22, UITheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	q_panel.add_child(_question_lbl)

	_options_box = VBoxContainer.new()
	_options_box.add_theme_constant_override("separation", 10)
	_options_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_options_box)

	_feedback_box = PanelContainer.new()
	_feedback_box.visible = false
	v.add_child(_feedback_box)
	_feedback_lbl = UITheme.make_label("", 15, UITheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	_feedback_box.add_child(_feedback_lbl)

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 14)
	v.add_child(bottom)

	_prev_btn = Button.new()
	_prev_btn.text = "Câu trước"
	_prev_btn.custom_minimum_size = Vector2(180, 48)
	_prev_btn.visible = false
	UITheme.style_button(_prev_btn, Color("#F3EDF7"), UITheme.INK_DARK, 18, 17)
	_prev_btn.pressed.connect(_on_prev)
	bottom.add_child(_prev_btn)

	_next_btn = Button.new()
	_next_btn.text = "Câu tiếp theo"
	_next_btn.custom_minimum_size = Vector2(220, 48)
	_next_btn.visible = false
	UITheme.style_button(_next_btn, UITheme.PASTEL_BLUE, UITheme.INK_DARK, 18, 17)
	_next_btn.pressed.connect(_on_next)
	bottom.add_child(_next_btn)

	_summary_view = VBoxContainer.new()
	_summary_view.visible = false
	_summary_view.add_theme_constant_override("separation", 14)
	_main_card.add_child(_summary_view)

	_show_question()


func _show_question() -> void:
	_answered = false
	_feedback_box.visible = false
	_next_btn.visible = false
	for c in _options_box.get_children():
		c.queue_free()

	var q: Dictionary = _questions[_index]
	_counter_lbl.text = "Câu %d / %d" % [_index + 1, _questions.size()]
	_progress_bar.value = _index + 1
	_question_lbl.text = q["q"]

	var letters := ["A", "B", "C", "D"]
	for i in q["options"].size():
		var btn := Button.new()
		btn.text = "  %s.   %s" % [letters[i], q["options"][i]]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 56)
		UITheme.style_button(btn, Color("#FFFFFF"), UITheme.INK_DARK, 16, 17, UITheme.BORDER_SOFT)
		btn.pressed.connect(_select_answer.bind(i, btn))
		_options_box.add_child(btn)


	_prev_btn.visible = (_index > 0)

	if _user_answers.has(_index):
		_answered = true
		_apply_answer_visuals(int(_user_answers[_index]), false)


func _select_answer(choice_idx: int, _clicked_btn: Button) -> void:
	if _answered:
		return
	_answered = true
	_user_answers[_index] = choice_idx
	var q: Dictionary = _questions[_index]
	var correct_idx: int = int(q["answer"])
	if choice_idx == correct_idx:
		_correct_count += 1
		SaveManager.record_quiz_correct(1)
		var target_z: String = q.get("zone", _zone_id) if _is_all_mode else _zone_id
		if _is_all_mode or not SaveManager.is_task_done(_zone_id, "quiz"):
			_earned_score += GameData.SCORE_QUIZ_CORRECT
			SaveManager.add_score(GameData.SCORE_QUIZ_CORRECT, target_z)
	else:
		_wrong_entries.append({
			"question": q,
			"chosen_text": str(q["options"][choice_idx]),
			"correct_text": str(q["options"][correct_idx]),
		})
	_apply_answer_visuals(choice_idx, true)


func _apply_answer_visuals(choice_idx: int, play_sfx: bool) -> void:
	var q: Dictionary = _questions[_index]
	var correct_idx: int = int(q["answer"])
	var buttons := _options_box.get_children()
	for b in buttons:
		if b is Button:
			var opt_btn := b as Button
			opt_btn.mouse_default_cursor_shape = Control.CURSOR_ARROW
			UITheme.style_answer_result(opt_btn, Color("#FFFFFF"), UITheme.BORDER_SOFT, UITheme.INK_SOFT, 16, 17, 2)

	_feedback_box.visible = true
	if choice_idx == correct_idx:
		if play_sfx:
			AudioManager.play_sfx("correct")
		if choice_idx >= 0 and choice_idx < buttons.size():
			UITheme.style_answer_result(buttons[choice_idx] as Button, Color("#ECFDF5"), UITheme.PASTEL_MINT_DARK, Color("#065F46"), 16, 17, 3)
		_feedback_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#ECFDF5"), UITheme.PASTEL_MINT_DARK, 16, 2, false))
		_feedback_lbl.text = "Chính xác! (+%d điểm)\n%s" % [GameData.SCORE_QUIZ_CORRECT, q["explain"]]
	else:
		if play_sfx:
			AudioManager.play_sfx("wrong")
		if choice_idx >= 0 and choice_idx < buttons.size():
			UITheme.style_answer_result(buttons[choice_idx] as Button, Color("#FEF2F2"), UITheme.PASTEL_RED_DARK, Color("#991B1B"), 16, 17, 3)
		if correct_idx >= 0 and correct_idx < buttons.size():
			UITheme.style_answer_result(buttons[correct_idx] as Button, Color("#ECFDF5"), UITheme.PASTEL_MINT_DARK, Color("#065F46"), 16, 17, 3)
		_feedback_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FEF2F2"), UITheme.PASTEL_RED_DARK, 16, 2, false))
		_feedback_lbl.text = "Chưa đúng rồi! Đáp án đúng là: %s.\n%s" % [q["options"][correct_idx], q["explain"]]

	_next_btn.visible = true
	_next_btn.text = "Tổng kết bài làm" if _index >= _questions.size() - 1 else "Câu tiếp theo"


func _on_prev() -> void:
	if _index > 0:
		_index -= 1
		_show_question()


func _on_next() -> void:
	_index += 1
	if _index >= _questions.size():
		AudioManager.play_sfx("fanfare")
		if not _is_all_mode:
			var wrong_indices: Array = []
			var base_list: Array = GameData.QUIZ_QUESTIONS[_zone_id]
			for entry_val in _wrong_entries:
				var wq: Dictionary = (entry_val as Dictionary)["question"]
				for bi in base_list.size():
					var bq: Dictionary = base_list[bi]
					if str(bq["q"]) == str(wq["q"]) and not (bi in wrong_indices):
						wrong_indices.append(bi)
						break
			SaveManager.save_quiz_history(_zone_id, _correct_count, _questions.size(), wrong_indices)
		if not _round_finished:
			_round_finished = true
			if not _is_all_mode:
				_last_reward = SaveManager.mark_task_done(_zone_id, "quiz")
		_show_summary()
	else:
		_show_question()


func _restart_quiz(question_list: Array) -> void:
	_questions = question_list.duplicate()
	_wrong_entries.clear()
	_user_answers.clear()
	_index = 0
	_correct_count = 0
	_earned_score = 0
	_progress_bar.max_value = max(_questions.size(), 1)
	_summary_view.visible = false
	_question_view.visible = true
	_show_question()


func _show_summary() -> void:
	_question_view.visible = false
	_summary_view.visible = true
	for c in _summary_view.get_children():
		c.queue_free()

	var total: int = _questions.size()
	var pct: int = int(round(100.0 * float(_correct_count) / float(max(total, 1))))
	var wrong_count: int = _wrong_entries.size()

	_summary_view.add_child(UITheme.make_label("Tổng kết Knowledge Challenge", 26, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER))
	_summary_view.add_child(UITheme.make_label("Đúng %d / %d câu (%d%%)  •  Sai %d câu  •  +%d điểm" % [_correct_count, total, pct, wrong_count, _earned_score], 17, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_summary_view.add_child(scroll)

	var list_v := VBoxContainer.new()
	list_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_v.add_theme_constant_override("separation", 10)
	scroll.add_child(list_v)

	if _wrong_entries.is_empty():
		var perfect := PanelContainer.new()
		perfect.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#ECFDF5"), UITheme.PASTEL_MINT_DARK, 20, 2, false))
		perfect.add_child(UITheme.make_label("Xuất sắc! Bạn không sai câu nào trong lượt này!", 18, Color("#047857"), true, HORIZONTAL_ALIGNMENT_CENTER))
		list_v.add_child(perfect)
	else:
		list_v.add_child(UITheme.make_label("Danh sách câu trả lời sai (%d câu):" % wrong_count, 16, UITheme.PASTEL_RED_DARK))
		for i in _wrong_entries.size():
			var entry: Dictionary = _wrong_entries[i]
			var q: Dictionary = entry["question"]
			var item_panel := PanelContainer.new()
			item_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FFF7F7"), UITheme.PASTEL_RED_SOFT, 16, 2, false))
			list_v.add_child(item_panel)

			var iv := VBoxContainer.new()
			iv.add_theme_constant_override("separation", 4)
			item_panel.add_child(iv)
			iv.add_child(UITheme.make_label("%d. %s" % [i + 1, str(q["q"])], 16, UITheme.INK_DARK, true))
			iv.add_child(UITheme.make_label("   - Bạn chọn: %s" % str(entry["chosen_text"]), 14, Color("#DC2626"), true))
			iv.add_child(UITheme.make_label("   - Đáp án đúng: %s" % str(entry["correct_text"]), 14, Color("#059669"), true))
			iv.add_child(UITheme.make_label("   • %s" % str(q["explain"]), 13, UITheme.INK_SOFT, true))

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	_summary_view.add_child(btn_row)

	var retry_all_btn := Button.new()
	retry_all_btn.text = "Làm lại toàn bộ"
	retry_all_btn.custom_minimum_size = Vector2(200, 48)
	UITheme.style_button(retry_all_btn, UITheme.PASTEL_BLUE, UITheme.INK_DARK, 16, 16)
	retry_all_btn.pressed.connect(func(): _restart_quiz(_all_round_questions))
	btn_row.add_child(retry_all_btn)

	if not _wrong_entries.is_empty():
		var retry_wrong_btn := Button.new()
		retry_wrong_btn.text = "Chỉ làm lại câu sai (%d)" % wrong_count
		retry_wrong_btn.custom_minimum_size = Vector2(240, 48)
		UITheme.style_button(retry_wrong_btn, UITheme.PASTEL_PEACH, UITheme.INK_DARK, 16, 16)
		retry_wrong_btn.pressed.connect(func():
			var only_wrong: Array = []
			for e in _wrong_entries:
				only_wrong.append((e as Dictionary)["question"])
			_restart_quiz(only_wrong)
		)
		btn_row.add_child(retry_wrong_btn)

	var finish_btn := Button.new()
	finish_btn.text = "Hoàn thành & Nhận thưởng"
	finish_btn.custom_minimum_size = Vector2(240, 48)
	UITheme.style_button(finish_btn, UITheme.PASTEL_MINT, UITheme.INK_DARK, 16, 16)
	finish_btn.pressed.connect(func():
		SceneRouter.open_result({
			"title": "Hoàn thành Trắc nghiệm kiến thức!",
			"subtitle": "Bạn trả lời đúng %d / %d câu hỏi." % [_correct_count, total],
			"score_earned": _earned_score,
			"zone_id": _zone_id if not _is_all_mode else "",
			"reward": _last_reward,
			"detail": "Tỷ lệ chính xác: %d%%" % pct,
			"return_to_zone": not _is_all_mode,
		})
	)
	btn_row.add_child(finish_btn)
