extends Control
## Màn hình Kết quả – Result:
## Hiển thị điểm số, thưởng hoàn thành khu vực, huy hiệu mới và mô hình cơ thể được cập nhật!


func _ready() -> void:
	var info: Dictionary = SceneRouter.last_result
	var reward: Dictionary = info.get("reward", {})
	var zone_just_done: bool = bool(reward.get("zone_just_completed", false))
	var game_just_done: bool = bool(reward.get("game_just_completed", false))
	var zone_id: String = str(info.get("zone_id", ""))
	var return_to_zone: bool = bool(info.get("return_to_zone", false))

	var bg := Color("#FFF7EC") if (zone_just_done or game_just_done) else UITheme.BG_CREAM
	UITheme.add_pastel_background(self, bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 42)
	margin.add_theme_constant_override("margin_right", 42)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 28)
	margin.add_child(hbox)

	# --- Cột trái: Thông tin kết quả ---
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_stretch_ratio = 1.15
	card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, UITheme.PASTEL_PINK_DARK if game_just_done else UITheme.PASTEL_MINT_DARK, 30, 3, true))
	hbox.add_child(card)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	card.add_child(v)

	var emoji_lbl := UITheme.make_label("HOÀN THÀNH!" if game_just_done else ("XUẤT SẮC!" if zone_just_done else "TỐT LẮM!"), 36, UITheme.PASTEL_PINK_DARK if game_just_done else UITheme.PASTEL_MINT_DARK, false, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(emoji_lbl)

	v.add_child(UITheme.make_label(str(info.get("title", "Hoàn thành thử thách!")), 30, UITheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UITheme.make_label(str(info.get("subtitle", "")), 18, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))

	var detail := str(info.get("detail", ""))
	if not detail.is_empty():
		v.add_child(UITheme.make_label(detail, 15, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))

	var score_earned: int = int(info.get("score_earned", 0))
	var bonus_text := "+%d điểm thử thách" % score_earned
	if zone_just_done:
		bonus_text += "\n+%d điểm thưởng hoàn thành khu vực!" % GameData.SCORE_ZONE_COMPLETE
	if game_just_done:
		bonus_text += "\n+%d điểm thưởng HOÀN THÀNH TOÀN BỘ TRÒ CHƠI!" % GameData.SCORE_GAME_COMPLETE

	var score_box := PanelContainer.new()
	score_box.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.PASTEL_YELLOW, Color("#F59E0B"), 18, 2, false))
	v.add_child(score_box)
	score_box.add_child(UITheme.make_label(bonus_text, 18, UITheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER))

	if zone_just_done and not zone_id.is_empty():
		var z: Dictionary = GameData.ZONES[zone_id]
		var unlock_box := PanelContainer.new()
		unlock_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#ECFDF5"), UITheme.PASTEL_MINT_DARK, 18, 2, false))
		v.add_child(unlock_box)
		var msg := "Các cơ quan của %s đã được tự động bổ sung vào mô hình cơ thể!" % z["vi_title"]
		var next_zid: String = str(reward.get("unlocked_next_zone", ""))
		if not next_zid.is_empty():
			msg += "\n→ Đã mở khóa khu vực mới: %s – %s!" % [GameData.ZONES[next_zid]["title"], GameData.ZONES[next_zid]["vi_title"]]
		unlock_box.add_child(UITheme.make_label(msg, 15, Color("#047857"), true, HORIZONTAL_ALIGNMENT_CENTER))

	var new_badges: Array = reward.get("new_badges", [])
	if not new_badges.is_empty():
		var names: Array = []
		for bid in new_badges:
			for a in GameData.ACHIEVEMENTS:
				if a["id"] == bid:
					names.append(a["title"])
		var b_panel := PanelContainer.new()
		b_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#F5EEFF"), UITheme.PASTEL_PURPLE_DARK, 16, 2, false))
		v.add_child(b_panel)
		b_panel.add_child(UITheme.make_label("Huy hiệu mới đạt được: " + ", ".join(names), 15, UITheme.PASTEL_PURPLE_DARK, true, HORIZONTAL_ALIGNMENT_CENTER))

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	v.add_child(btn_row)

	if return_to_zone and not zone_id.is_empty():
		var z_btn := Button.new()
		z_btn.text = "← Về khu vực"
		z_btn.custom_minimum_size = Vector2(180, 48)
		UITheme.style_button(z_btn, UITheme.PASTEL_BLUE, UITheme.INK_DARK, 16, 16)
		z_btn.pressed.connect(SceneRouter.open_zone.bind(zone_id))
		btn_row.add_child(z_btn)

	var map_btn := Button.new()
	map_btn.text = "Bản đồ khu vực"
	map_btn.custom_minimum_size = Vector2(200, 48)
	UITheme.style_button(map_btn, UITheme.PASTEL_PINK, UITheme.INK_DARK, 16, 16)
	map_btn.pressed.connect(func(): SceneRouter.go_to("res://screens/world_map.tscn"))
	btn_row.add_child(map_btn)

	var home_btn := Button.new()
	home_btn.text = "Màn hình chính"
	home_btn.custom_minimum_size = Vector2(190, 48)
	UITheme.style_button(home_btn, UITheme.PASTEL_MINT, UITheme.INK_DARK, 16, 16)
	home_btn.pressed.connect(func(): SceneRouter.go_to("res://screens/main_menu.tscn"))
	btn_row.add_child(home_btn)

	# --- Cột phải: Mô hình cơ thể cập nhật ---
	var body_card := PanelContainer.new()
	body_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_card.size_flags_stretch_ratio = 0.85
	body_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, UITheme.BORDER_SOFT, 30, 2, true))
	hbox.add_child(body_card)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 8)
	body_card.add_child(bv)
	bv.add_child(UITheme.make_label("Cơ thể hiện tại của bạn", 20, UITheme.INK_DARK, false, HORIZONTAL_ALIGNMENT_CENTER))

	var body := BodyModel.new()
	body.auto_from_save = true
	body.highlight_zone = zone_id if zone_just_done else ""
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bv.add_child(body)

	var found: int = SaveManager.data["discovered_organs"].size()
	bv.add_child(UITheme.make_label("Hoàn thiện: %d / %d cơ quan  •  Tổng điểm: %d" % [found, GameData.get_total_organ_count(), SaveManager.get_score()], 15, UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))
