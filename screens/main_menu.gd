extends Control
## Màn hình chính – Main Menu:
## Hiển thị tên game, mô hình cơ thể đang được hoàn thiện theo tiến trình, và các nút điều hướng.

var _guide_modal: Control
var _body: BodyModel
var _stats_lbl: Label
var _progress_bar: ProgressBar
var _greet_lbl: Label


func _ready() -> void:
	UITheme.add_pastel_background(self, UITheme.BG_CREAM)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 42)
	margin.add_theme_constant_override("margin_right", 42)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	var root_h := HBoxContainer.new()
	root_h.add_theme_constant_override("separation", 36)
	margin.add_child(root_h)

	# --- Cột trái: Tiêu đề & Nút chức năng ---
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.15
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_theme_constant_override("separation", 14)
	root_h.add_child(left)

	var title := UITheme.make_label("INSIDE ME", 60, Color("#D9468F"))
	left.add_child(title)

	var subtitle := UITheme.make_label("Khám phá cơ thể người kỳ diệu", 26, UITheme.INK_DARK)
	left.add_child(subtitle)

	_greet_lbl = UITheme.make_label("", 17, UITheme.INK_SOFT, true)
	left.add_child(_greet_lbl)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	left.add_child(spacer)

	# Hàng nút chính: Bắt đầu + Chơi lại từ đầu
	var main_row := HBoxContainer.new()
	main_row.add_theme_constant_override("separation", 12)
	main_row.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left.add_child(main_row)

	var start_btn := Button.new()
	start_btn.text = "🚀  Bắt đầu hành trình"
	start_btn.custom_minimum_size = Vector2(270, 58)
	UITheme.style_button(start_btn, UITheme.PASTEL_PINK, UITheme.INK_DARK, 22, 20)
	start_btn.pressed.connect(func(): SceneRouter.go_to("res://screens/world_map.tscn"))
	main_row.add_child(start_btn)

	var restart_btn := Button.new()
	restart_btn.text = "↺ Chơi lại từ đầu"
	restart_btn.custom_minimum_size = Vector2(180, 58)
	UITheme.style_button(restart_btn, Color.WHITE, UITheme.INK_DARK, 22, 16, UITheme.PASTEL_RED_SOFT)
	restart_btn.pressed.connect(_show_reset_confirm)
	main_row.add_child(restart_btn)

	# Lưới 2x2 các nút chức năng phụ
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left.add_child(grid)

	var explore_btn := Button.new()
	explore_btn.text = "🧍 Khám phá cơ thể"
	explore_btn.custom_minimum_size = Vector2(210, 48)
	UITheme.style_button(explore_btn, UITheme.PASTEL_BLUE, UITheme.INK_DARK, 16, 16)
	explore_btn.pressed.connect(func(): SceneRouter.go_to("res://screens/body_explorer.tscn"))
	grid.add_child(explore_btn)

	var enc_btn := Button.new()
	enc_btn.text = "📖 Bách khoa cơ thể"
	enc_btn.custom_minimum_size = Vector2(210, 48)
	UITheme.style_button(enc_btn, UITheme.PASTEL_PEACH, UITheme.INK_DARK, 16, 16)
	enc_btn.pressed.connect(func(): SceneRouter.go_to("res://screens/encyclopedia.tscn"))
	grid.add_child(enc_btn)

	var ach_btn := Button.new()
	ach_btn.text = "🏆 Thành tựu"
	ach_btn.custom_minimum_size = Vector2(210, 48)
	UITheme.style_button(ach_btn, UITheme.PASTEL_PURPLE, UITheme.INK_DARK, 16, 16)
	ach_btn.pressed.connect(func(): SceneRouter.go_to("res://screens/achievements.tscn"))
	grid.add_child(ach_btn)

	var quiz_btn := Button.new()
	quiz_btn.text = "❓ Thử thách tổng hợp"
	quiz_btn.custom_minimum_size = Vector2(210, 48)
	UITheme.style_button(quiz_btn, UITheme.PASTEL_MINT, UITheme.INK_DARK, 16, 16)
	quiz_btn.pressed.connect(func():
		SceneRouter.current_zone_id = "all"
		SceneRouter.go_to("res://screens/quiz.tscn")
	)
	grid.add_child(quiz_btn)

	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 12)
	left.add_child(bottom_row)

	var guide_btn := Button.new()
	guide_btn.text = "💡 Hướng dẫn chơi"
	guide_btn.custom_minimum_size = Vector2(180, 44)
	UITheme.style_button(guide_btn, Color.WHITE, UITheme.INK_DARK, 15, 15, UITheme.BORDER_SOFT)
	guide_btn.pressed.connect(func(): _guide_modal.visible = true)
	bottom_row.add_child(guide_btn)

	var set_btn := Button.new()
	set_btn.text = "⚙ Cài đặt"
	set_btn.custom_minimum_size = Vector2(150, 44)
	UITheme.style_button(set_btn, Color.WHITE, UITheme.INK_DARK, 15, 15, UITheme.BORDER_SOFT)
	set_btn.pressed.connect(func(): SceneRouter.go_to("res://screens/settings.tscn"))
	bottom_row.add_child(set_btn)

	# --- Cột phải: Thẻ mô hình cơ thể đang hoàn thiện ---
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.size_flags_stretch_ratio = 0.88
	right_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color(1, 1, 1, 0.90), UITheme.BORDER_SOFT, 30, 3, true))
	root_h.add_child(right_card)

	var right_v := VBoxContainer.new()
	right_v.add_theme_constant_override("separation", 10)
	right_card.add_child(right_v)

	var card_title := UITheme.make_label("Mô hình cơ thể của bạn", 21, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER)
	right_v.add_child(card_title)

	_body = BodyModel.new()
	_body.auto_from_save = true
	_body.interactive = false
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.custom_minimum_size = Vector2(300, 380)
	right_v.add_child(_body)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0
	_progress_bar.max_value = GameData.get_total_organ_count()
	_progress_bar.custom_minimum_size = Vector2(0, 22)
	_progress_bar.show_percentage = false
	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = Color("#F2E8F5")
	pb_bg.set_corner_radius_all(99)
	var pb_fg := StyleBoxFlat.new()
	pb_fg.bg_color = UITheme.PASTEL_PINK_DARK
	pb_fg.set_corner_radius_all(99)
	_progress_bar.add_theme_stylebox_override("background", pb_bg)
	_progress_bar.add_theme_stylebox_override("fill", pb_fg)
	right_v.add_child(_progress_bar)

	_stats_lbl = UITheme.make_label("", 15, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER)
	right_v.add_child(_stats_lbl)

	_build_guide_modal()
	_refresh()


func _show_reset_confirm() -> void:
	var confirm_modal := Control.new()
	confirm_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(confirm_modal)

	var dim := ColorRect.new()
	dim.color = Color(0.24, 0.18, 0.30, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_modal.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_modal.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(460, 0)
	card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, UITheme.PASTEL_RED_SOFT, 26, 3, true))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	card.add_child(v)

	v.add_child(UITheme.make_label("↺ Chơi lại từ đầu?", 24, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UITheme.make_label("Toàn bộ điểm số, khu vực đã mở, lịch sử trắc nghiệm và huy hiệu sẽ được đặt lại về ban đầu.", 15, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)

	var cancel_btn := Button.new()
	cancel_btn.text = "Hủy"
	cancel_btn.custom_minimum_size = Vector2(140, 44)
	UITheme.style_button(cancel_btn, Color("#F3EDF7"), UITheme.INK_DARK, 16, 15)
	cancel_btn.pressed.connect(func(): confirm_modal.queue_free())
	row.add_child(cancel_btn)

	var ok_btn := Button.new()
	ok_btn.text = "Xác nhận chơi lại"
	ok_btn.custom_minimum_size = Vector2(180, 44)
	UITheme.style_button(ok_btn, UITheme.PASTEL_RED_SOFT, UITheme.INK_DARK, 16, 15)
	ok_btn.pressed.connect(func():
		SaveManager.reset_progress()
		_refresh()
		confirm_modal.queue_free()
	)
	row.add_child(ok_btn)


func _refresh() -> void:
	var sc := SaveManager.get_score()
	var lv := GameData.get_level_info(sc)
	var done_zones: int = SaveManager.data["completed_zones"].size()
	var found: int = SaveManager.data["discovered_organs"].size()
	var total := GameData.get_total_organ_count()

	_greet_lbl.text = "Chào %s! Cấp độ: %s (%d điểm)" % [SaveManager.get_player_name(), lv["vi"], sc]
	_progress_bar.value = found
	_stats_lbl.text = "Đã mở khóa: %d/%d cơ quan  •  Hoàn thành: %d/5 khu vực" % [found, total, done_zones]


func _build_guide_modal() -> void:
	_guide_modal = Control.new()
	_guide_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_guide_modal.visible = false
	add_child(_guide_modal)

	var dim := ColorRect.new()
	dim.color = Color(0.24, 0.18, 0.30, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_guide_modal.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_guide_modal.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(620, 0)
	card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, UITheme.PASTEL_BLUE, 28, 3, true))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	v.add_child(UITheme.make_label("💡 Hướng dẫn hành trình Inside Me", 24, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER))
	var lines := [
		"1. Chọn 'Bắt đầu hành trình' để vào Bản đồ 5 khu vực cơ thể.",
		"2. Trong mỗi khu vực, hoàn thành đủ 4 thử thách:",
		"   • Ghép cơ quan (kéo thả cơ quan vào đúng vị trí).",
		"   • Thám tử cơ quan (đọc gợi ý & nhận diện đúng cơ quan).",
		"   • Cơ thể hoạt động thế nào? (sắp xếp trình tự & nối bước).",
		"   • Trắc nghiệm kiến thức (trả lời câu hỏi nhận điểm).",
		"3. Mỗi khi hoàn thành 1 khu vực, các cơ quan tương ứng sẽ tự động xuất hiện trên mô hình cơ thể người tại màn hình chính!",
		"4. Tiến trình, điểm số, cấp độ và huy hiệu được tự động lưu ngoại tuyến.",
	]
	for l in lines:
		v.add_child(UITheme.make_label(l, 16, UITheme.INK_DARK, true))

	var close_row := HBoxContainer.new()
	close_row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(close_row)

	var ok_btn := Button.new()
	ok_btn.text = "Sẵn sàng khám phá!"
	ok_btn.custom_minimum_size = Vector2(220, 46)
	UITheme.style_button(ok_btn, UITheme.PASTEL_MINT, UITheme.INK_DARK, 18, 17)
	ok_btn.pressed.connect(func(): _guide_modal.visible = false)
	close_row.add_child(ok_btn)
