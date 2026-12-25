extends Control
## Màn hình Thành tựu – Achievements:
## Hiển thị tiến trình cấp độ (Beginner -> Master) và 5 huy hiệu thành tựu.


func _ready() -> void:
	UITheme.add_pastel_background(self, Color("#F6F0FF"))

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 42)
	margin.add_theme_constant_override("margin_right", 42)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 18)
	margin.add_child(outer)

	var top := TopBar.new("Thành tựu & Cấp độ", "res://screens/main_menu.tscn")
	outer.add_child(top)

	# --- Thẻ cấp độ hiện tại ---
	var sc := SaveManager.get_score()
	var lv := GameData.get_level_info(sc)
	var lv_card := PanelContainer.new()
	lv_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, lv["color"], 24, 3, true))
	outer.add_child(lv_card)

	var lvv := VBoxContainer.new()
	lvv.add_theme_constant_override("separation", 10)
	lv_card.add_child(lvv)

	lvv.add_child(UITheme.make_label("Cấp độ hiện tại: %s – %s (%d điểm)" % [lv["title"], lv["vi"], sc], 24, UITheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER))

	var pb := ProgressBar.new()
	pb.min_value = 0
	pb.max_value = 1000
	pb.value = mini(sc, 1000)
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(0, 22)
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color("#EFEAF4")
	bg_sb.set_corner_radius_all(99)
	var fg_sb := StyleBoxFlat.new()
	fg_sb.bg_color = lv["color"]
	fg_sb.set_corner_radius_all(99)
	pb.add_theme_stylebox_override("background", bg_sb)
	pb.add_theme_stylebox_override("fill", fg_sb)
	lvv.add_child(pb)

	var lv_row := HBoxContainer.new()
	lv_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lv_row.add_theme_constant_override("separation", 10)
	lvv.add_child(lv_row)
	for item in GameData.LEVELS:
		var active: bool = (sc >= int(item["min"]))
		var txt: String = "%s (%d+)" % [item["vi"], item["min"]]
		var pill: PanelContainer = UITheme.make_badge_pill(txt, (item["color"] as Color) if active else Color("#ECE8F0"), UITheme.INK_DARK if active else UITheme.INK_SOFT, 13)
		lv_row.add_child(pill)

	lvv.add_child(UITheme.make_label("Thống kê: %d/5 khu vực hoàn thành  •  %d/20 cơ quan đã khám phá  •  %d câu trắc nghiệm trả lời đúng" % [
		SaveManager.data["completed_zones"].size(),
		SaveManager.data["discovered_organs"].size(),
		SaveManager.get_correct_quiz_count(),
	], 15, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))

	# --- 5 huy hiệu thành tựu ---
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 14)
	outer.add_child(grid)

	var emoji_map := {
		"star": "1",
		"book": "2",
		"puzzle": "3",
		"brain": "4",
		"trophy": "5",
	}

	for a in GameData.ACHIEVEMENTS:
		var unlocked := SaveManager.has_badge(a["id"])
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE if unlocked else Color("#F1EEF3"), a["color"] if unlocked else Color("#D8D0E0"), 22, 3 if unlocked else 1, unlocked))
		grid.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		card.add_child(row)

		var ic_panel := PanelContainer.new()
		ic_panel.custom_minimum_size = Vector2(72, 72)
		ic_panel.add_theme_stylebox_override("panel", UITheme.make_panel(a["color"] if unlocked else Color("#E2DCE8"), Color.WHITE, 99, 2, false))
		row.add_child(ic_panel)
		ic_panel.add_child(UITheme.make_label(emoji_map.get(a["icon"], "1") if unlocked else "?", 28, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER))

		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.add_theme_constant_override("separation", 4)
		row.add_child(tv)

		tv.add_child(UITheme.make_label(a["title"] + (" (Đã đạt)" if unlocked else ""), 19, UITheme.INK_DARK if unlocked else UITheme.INK_SOFT))
		tv.add_child(UITheme.make_label(a["desc"], 14, UITheme.INK_SOFT, true))
