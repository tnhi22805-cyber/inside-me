extends Control
## Bản đồ 5 khu vực – World Map:
## Hiển thị trạng thái mở khóa/hoàn thành của từng khu vực cùng mô hình cơ thể xem trước.


func _ready() -> void:
	UITheme.add_pastel_background(self, UITheme.BG_PEACH)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 18)
	margin.add_child(outer)

	var top := TopBar.new("🗺 Bản đồ 5 khu vực khám phá", "res://screens/main_menu.tscn")
	outer.add_child(top)

	var body_h := HBoxContainer.new()
	body_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_h.add_theme_constant_override("separation", 24)
	outer.add_child(body_h)

	# --- Danh sách 5 khu vực ---
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.45
	body_h.add_child(scroll)

	var list_v := VBoxContainer.new()
	list_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_v.add_theme_constant_override("separation", 14)
	scroll.add_child(list_v)

	for i in GameData.ZONE_ORDER.size():
		var zid: String = GameData.ZONE_ORDER[i]
		var z: Dictionary = GameData.ZONES[zid]
		var unlocked := SaveManager.is_zone_unlocked(zid)
		var completed := SaveManager.is_zone_completed(zid)
		var done_tasks := SaveManager.get_zone_task_progress(zid)
		var z_score: int = int(SaveManager.data["zone_scores"].get(zid, 0))

		var card := PanelContainer.new()
		var bg_col: Color = z["bg_tint"] if unlocked else Color("#F1EEF3")
		var bd_col: Color = z["accent"] if unlocked else Color("#CFC7D6")
		card.add_theme_stylebox_override("panel", UITheme.make_panel(bg_col, bd_col, 22, 2 if unlocked else 1, unlocked))
		list_v.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		card.add_child(row)

		var icon_wrap := PanelContainer.new()
		icon_wrap.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, z["color"] if unlocked else Color("#DCD6E2"), 18, 2, false))
		row.add_child(icon_wrap)

		var icon := OrganIcon.new()
		icon.organ_id = z["icon_organ"]
		icon.locked = not unlocked
		icon.custom_minimum_size = Vector2(72, 72)
		icon_wrap.add_child(icon)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		info.add_theme_constant_override("separation", 4)
		row.add_child(info)

		var title_line := "%d. %s – %s" % [i + 1, z["title"], z["vi_title"]]
		info.add_child(UITheme.make_label(title_line, 20, UITheme.INK_DARK if unlocked else UITheme.INK_SOFT))
		info.add_child(UITheme.make_label("%s • %d cơ quan" % [z["system_name"], z["organs"].size()], 14, UITheme.INK_SOFT))

		var status_text := ""
		if completed:
			status_text = "✅ Hoàn thành (%d/4 nhiệm vụ)  •  ★ %d điểm" % [done_tasks, z_score]
		elif unlocked:
			status_text = "🔓 Đang mở (%d/4 nhiệm vụ)  •  ★ %d điểm" % [done_tasks, z_score]
		else:
			status_text = "🔒 Hoàn thành khu vực trước để mở khóa"
		info.add_child(UITheme.make_label(status_text, 14, z["accent"] if unlocked else UITheme.INK_SOFT))

		var enter_btn := Button.new()
		enter_btn.custom_minimum_size = Vector2(142, 48)
		enter_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if completed:
			enter_btn.text = "Chơi lại"
			UITheme.style_button(enter_btn, UITheme.PASTEL_MINT, UITheme.INK_DARK, 16, 16)
		elif unlocked:
			enter_btn.text = "Khám phá →"
			UITheme.style_button(enter_btn, z["color"], UITheme.INK_DARK, 16, 16)
		else:
			enter_btn.text = "Đã khóa"
			enter_btn.disabled = true
			UITheme.style_button(enter_btn, Color("#E5E0EA"), UITheme.INK_SOFT, 16, 15)
		enter_btn.pressed.connect(SceneRouter.open_zone.bind(zid))
		row.add_child(enter_btn)

	# --- Cột phải: Tiến trình hoàn thiện cơ thể ---
	var preview_card := PanelContainer.new()
	preview_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_card.size_flags_stretch_ratio = 0.72
	preview_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color(1, 1, 1, 0.92), UITheme.BORDER_SOFT, 26, 2, true))
	body_h.add_child(preview_card)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	preview_card.add_child(pv)

	pv.add_child(UITheme.make_label("Tiến trình cơ thể", 20, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER))

	var body := BodyModel.new()
	body.auto_from_save = true
	body.interactive = false
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(body)

	var done_z: int = SaveManager.data["completed_zones"].size()
	var found: int = SaveManager.data["discovered_organs"].size()
	pv.add_child(UITheme.make_label("%d/5 khu vực hoàn thành\n%d/%d cơ quan đã mở" % [done_z, found, GameData.get_total_organ_count()], 15, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))

	var ex_btn := Button.new()
	ex_btn.text = "🧍 Xem chi tiết cơ thể"
	UITheme.style_button(ex_btn, UITheme.PASTEL_BLUE, UITheme.INK_DARK, 16, 15)
	ex_btn.pressed.connect(func(): SceneRouter.go_to("res://screens/body_explorer.tscn"))
	pv.add_child(ex_btn)
