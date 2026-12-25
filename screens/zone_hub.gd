extends Control
## Màn hình Khu vực chi tiết – Zone Hub:
## Triển khai quy trình 5 bước: Giới thiệu -> Khám phá cơ quan -> 4 Thử thách -> Kiểm tra kết quả -> Hoàn thành.

var _zone_id: String = "brain_zone"
var _modal: OrganInfoModal
var _quiz_retry_modal: Control


func _ready() -> void:
	_zone_id = SceneRouter.current_zone_id
	if not GameData.ZONES.has(_zone_id):
		_zone_id = "brain_zone"
	var z: Dictionary = GameData.ZONES[_zone_id]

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

	var top := TopBar.new("%s – %s" % [z["title"], z["vi_title"]], "res://screens/world_map.tscn")
	outer.add_child(top)

	var body_h := HBoxContainer.new()
	body_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_h.add_theme_constant_override("separation", 22)
	outer.add_child(body_h)

	# --- Cột trái: Giới thiệu + Khám phá nhanh các cơ quan trong khu vực ---
	var left_card := PanelContainer.new()
	left_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_card.size_flags_stretch_ratio = 0.95
	left_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, z["accent"], 26, 2, true))
	body_h.add_child(left_card)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 12)
	left_card.add_child(lv)

	var badge := UITheme.make_badge_pill(z["system_name"], z["color"], UITheme.INK_DARK, 14)
	badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lv.add_child(badge)

	lv.add_child(UITheme.make_label("🎯 Giới thiệu & mục tiêu", 21, UITheme.INK_DARK))
	lv.add_child(UITheme.make_label(z["description"], 16, UITheme.INK_DARK, true))
	lv.add_child(UITheme.make_label("Nhiệm vụ: " + z["goal"], 15, UITheme.INK_SOFT, true))

	var sep := HSeparator.new()
	lv.add_child(sep)

	lv.add_child(UITheme.make_label("🔍 Chạm để khám phá %d cơ quan trong khu vực:" % z["organs"].size(), 17, UITheme.INK_DARK))

	var organ_scroll := ScrollContainer.new()
	organ_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(organ_scroll)

	var organ_grid := GridContainer.new()
	organ_grid.columns = 2
	organ_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	organ_grid.add_theme_constant_override("h_separation", 10)
	organ_grid.add_theme_constant_override("v_separation", 10)
	organ_scroll.add_child(organ_grid)

	for oid in z["organs"]:
		var o: Dictionary = GameData.ORGANS[oid]
		var obtn := Button.new()
		obtn.custom_minimum_size = Vector2(180, 74)
		obtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UITheme.style_button(obtn, z["bg_tint"], UITheme.INK_DARK, 16, 15, z["color"])
		obtn.pressed.connect(func():
			SaveManager.discover_organ(oid)
			_modal.show_organ(oid)
		)

		var oh := HBoxContainer.new()
		oh.set_anchors_preset(Control.PRESET_FULL_RECT)
		oh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		oh.add_theme_constant_override("separation", 8)
		oh.alignment = BoxContainer.ALIGNMENT_CENTER
		obtn.add_child(oh)

		var ic := OrganIcon.new()
		ic.organ_id = oid
		ic.custom_minimum_size = Vector2(46, 46)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		oh.add_child(ic)

		var lbl := UITheme.make_label(o["name"], 15, UITheme.INK_DARK)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		oh.add_child(lbl)

		organ_grid.add_child(obtn)

	# --- Cột phải: 4 Thử thách của khu vực ---
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.size_flags_stretch_ratio = 1.05
	right_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, UITheme.BORDER_SOFT, 26, 2, true))
	body_h.add_child(right_card)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 14)
	right_card.add_child(rv)

	var done_count := SaveManager.get_zone_task_progress(_zone_id)
	var completed := SaveManager.is_zone_completed(_zone_id)
	rv.add_child(UITheme.make_label("🎮 Thử thách khu vực (%d/4)" % done_count, 22, UITheme.INK_DARK))

	var pb := ProgressBar.new()
	pb.min_value = 0
	pb.max_value = 4
	pb.value = done_count
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(0, 18)
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color("#F2E8F5")
	bg_sb.set_corner_radius_all(99)
	var fg_sb := StyleBoxFlat.new()
	fg_sb.bg_color = z["accent"]
	fg_sb.set_corner_radius_all(99)
	pb.add_theme_stylebox_override("background", bg_sb)
	pb.add_theme_stylebox_override("fill", fg_sb)
	rv.add_child(pb)

	var tasks := [
		{
			"key": "puzzle",
			"title": "1. Organ Puzzle – Ghép cơ quan",
			"desc": "Kéo thả đúng %d cơ quan vào vị trí trên cơ thể (+%d điểm/cơ quan)." % [z["organs"].size(), GameData.SCORE_PUZZLE_ORGAN],
			"scene": "res://screens/organ_puzzle.tscn",
			"color": UITheme.PASTEL_PINK,
		},
		{
			"key": "detective",
			"title": "2. Organ Detective – Thám tử cơ quan",
			"desc": "Đọc manh mối chức năng và chọn đúng cơ quan (+%d điểm/câu)." % GameData.SCORE_DETECTIVE_ORGAN,
			"scene": "res://screens/organ_detective.tscn",
			"color": UITheme.PASTEL_BLUE,
		},
		{
			"key": "process",
			"title": "3. How It Works – Cơ thể hoạt động thế nào?",
			"desc": "Sắp xếp & nối đúng trình tự %s (+%d điểm)." % [z["process_title"].to_lower(), GameData.SCORE_PROCESS_COMPLETE],
			"scene": "res://screens/how_it_works.tscn",
			"color": UITheme.PASTEL_PEACH,
		},
		{
			"key": "quiz",
			"title": "4. Knowledge Challenge – Trắc nghiệm",
			"desc": "Trả lời %d câu hỏi kiến thức về %s (+%d điểm/câu)." % [GameData.QUIZ_QUESTIONS[_zone_id].size(), z["vi_title"], GameData.SCORE_QUIZ_CORRECT],
			"scene": "res://screens/quiz.tscn",
			"color": UITheme.PASTEL_MINT,
		},
	]

	for t in tasks:
		var is_done := SaveManager.is_task_done(_zone_id, t["key"])
		var tcard := PanelContainer.new()
		tcard.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#F6FFF9") if is_done else Color("#FAF7FC"), UITheme.PASTEL_MINT_DARK if is_done else UITheme.BORDER_SOFT, 18, 2, false))
		rv.add_child(tcard)

		var th := HBoxContainer.new()
		th.add_theme_constant_override("separation", 12)
		tcard.add_child(th)

		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 4)
		th.add_child(tv)

		var title_txt: String = ("✅ " if is_done else "▶ ") + str(t["title"])
		tv.add_child(UITheme.make_label(title_txt, 17, UITheme.INK_DARK))
		tv.add_child(UITheme.make_label(t["desc"], 13, UITheme.INK_SOFT, true))

		var play_btn := Button.new()
		play_btn.text = "Chơi lại" if is_done else "Bắt đầu"
		play_btn.custom_minimum_size = Vector2(118, 44)
		play_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		UITheme.style_button(play_btn, UITheme.PASTEL_MINT if is_done else t["color"], UITheme.INK_DARK, 14, 15)
		var scene_target: String = t["scene"]
		var task_key: String = str(t["key"])
		var task_done: bool = is_done
		play_btn.pressed.connect(func():
			if task_key == "quiz" and task_done and not SaveManager.get_quiz_history(_zone_id).is_empty():
				_show_quiz_retry_modal()
			else:
				SceneRouter.current_zone_id = _zone_id
				SceneRouter.quiz_mode = "all"
				SceneRouter.go_to(scene_target)
		)
		th.add_child(play_btn)

	if completed:
		var done_banner := PanelContainer.new()
		done_banner.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#ECFDF5"), UITheme.PASTEL_MINT_DARK, 16, 2, false))
		rv.add_child(done_banner)
		done_banner.add_child(UITheme.make_label("🎉 Tuyệt vời! Khu vực đã hoàn thành và các cơ quan đã được lắp vào mô hình cơ thể chính.", 15, Color("#047857"), true, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		rv.add_child(UITheme.make_label("Hoàn thành cả 4 thử thách để nhận +%d điểm thưởng và lắp cơ quan vào cơ thể!" % GameData.SCORE_ZONE_COMPLETE, 14, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))

	_modal = OrganInfoModal.new()
	add_child(_modal)


func _show_quiz_retry_modal() -> void:
	if _quiz_retry_modal != null:
		_quiz_retry_modal.queue_free()

	var hist: Dictionary = SaveManager.get_quiz_history(_zone_id)
	var wrong_indices: Array = hist.get("wrong_indices", [])
	var wrong_count: int = wrong_indices.size()
	var has_hist: bool = not hist.is_empty()

	_quiz_retry_modal = Control.new()
	_quiz_retry_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_quiz_retry_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_quiz_retry_modal)

	var dim := ColorRect.new()
	dim.color = Color(0.24, 0.18, 0.30, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_quiz_retry_modal.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_quiz_retry_modal.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(520, 0)
	card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, GameData.ZONES[_zone_id]["accent"], 28, 3, true))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	card.add_child(v)

	v.add_child(UITheme.make_label("📋 Kết quả Knowledge Challenge", 24, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER))

	var info_box := PanelContainer.new()
	if has_hist:
		var pct: int = int(hist.get("pct", 0))
		var correct: int = int(hist.get("correct", 0))
		var total: int = int(hist.get("total", 0))
		info_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#ECFDF5") if wrong_count == 0 else Color("#FFFBEB"), UITheme.PASTEL_MINT_DARK if wrong_count == 0 else Color("#F59E0B"), 18, 2, false))
		var msg := "Lần làm gần nhất: Đúng %d / %d câu (%d%%)" % [correct, total, pct]
		if wrong_count == 0:
			msg += "\n🎉 Tuyệt vời! Bạn đã trả lời đúng 100%, không có câu sai nào."
		else:
			msg += "\nBạn có %d câu chưa đúng. Bạn muốn làm lại như thế nào?" % wrong_count
		info_box.add_child(UITheme.make_label(msg, 16, UITheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		info_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FAF7FC"), UITheme.BORDER_SOFT, 18, 2, false))
		info_box.add_child(UITheme.make_label("Chưa có dữ liệu chi tiết câu sai cho lượt trước.\nHãy chọn Làm lại toàn bộ để hệ thống ghi nhận kết quả mới nhé!", 15, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(info_box)

	var btn_col := VBoxContainer.new()
	btn_col.add_theme_constant_override("separation", 10)
	v.add_child(btn_col)

	if has_hist and wrong_count > 0:
		var wrong_btn := Button.new()
		wrong_btn.text = "🎯 Chỉ làm lại câu sai (%d câu)" % wrong_count
		wrong_btn.custom_minimum_size = Vector2(0, 48)
		UITheme.style_button(wrong_btn, UITheme.PASTEL_PEACH, UITheme.INK_DARK, 16, 16)
		wrong_btn.pressed.connect(func():
			SceneRouter.current_zone_id = _zone_id
			SceneRouter.quiz_mode = "wrong_only"
			SceneRouter.go_to("res://screens/quiz.tscn")
		)
		btn_col.add_child(wrong_btn)

	var all_btn := Button.new()
	all_btn.text = "🔁 Làm lại toàn bộ (%d câu)" % GameData.QUIZ_QUESTIONS[_zone_id].size()
	all_btn.custom_minimum_size = Vector2(0, 48)
	UITheme.style_button(all_btn, UITheme.PASTEL_BLUE, UITheme.INK_DARK, 16, 16)
	all_btn.pressed.connect(func():
		SceneRouter.current_zone_id = _zone_id
		SceneRouter.quiz_mode = "all"
		SceneRouter.go_to("res://screens/quiz.tscn")
	)
	btn_col.add_child(all_btn)

	var close_btn := Button.new()
	close_btn.text = "Đóng"
	close_btn.custom_minimum_size = Vector2(0, 42)
	UITheme.style_button(close_btn, Color("#F3EDF7"), UITheme.INK_DARK, 14, 15)
	close_btn.pressed.connect(func():
		_quiz_retry_modal.queue_free()
		_quiz_retry_modal = null
	)
	btn_col.add_child(close_btn)
