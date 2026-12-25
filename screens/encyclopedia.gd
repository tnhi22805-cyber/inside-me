extends Control
## Bách khoa cơ thể – Encyclopedia:
## Tổng hợp toàn bộ 20 cơ quan với bộ lọc theo khu vực và trạng thái đã khám phá / khóa.

var _grid: GridContainer
var _modal: OrganInfoModal
var _count_lbl: Label
var _filter_zone: String = ""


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
	outer.add_theme_constant_override("separation", 16)
	margin.add_child(outer)

	var top := TopBar.new("📖 Bách khoa cơ thể", "res://screens/main_menu.tscn")
	outer.add_child(top)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	outer.add_child(bar)

	var all_btn := Button.new()
	all_btn.text = "Tất cả (20)"
	UITheme.style_button(all_btn, UITheme.PASTEL_YELLOW, UITheme.INK_DARK, 14, 14)
	all_btn.pressed.connect(func(): _set_filter(""))
	bar.add_child(all_btn)

	for zid in GameData.ZONE_ORDER:
		var z: Dictionary = GameData.ZONES[zid]
		var b := Button.new()
		b.text = z["vi_title"]
		UITheme.style_button(b, z["color"], UITheme.INK_DARK, 14, 14)
		b.pressed.connect(func(): _set_filter(zid))
		bar.add_child(b)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(spacer)

	_count_lbl = UITheme.make_label("", 16, UITheme.INK_DARK)
	bar.add_child(_count_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(_grid)

	_modal = OrganInfoModal.new()
	add_child(_modal)

	_set_filter("")


func _set_filter(zone_id: String) -> void:
	_filter_zone = zone_id
	for c in _grid.get_children():
		c.queue_free()

	var found: int = SaveManager.data["discovered_organs"].size()
	_count_lbl.text = "Đã sưu tầm: %d / %d cơ quan" % [found, GameData.get_total_organ_count()]

	var ids: Array = []
	if zone_id.is_empty():
		for zid in GameData.ZONE_ORDER:
			ids.append_array(GameData.get_organs_in_zone(zid))
	else:
		ids = GameData.get_organs_in_zone(zone_id)

	for oid in ids:
		var o: Dictionary = GameData.ORGANS[oid]
		var z: Dictionary = GameData.ZONES[o["zone"]]
		var unlocked := SaveManager.is_organ_visible_on_body(oid)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(200, 175)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if unlocked:
			UITheme.style_button(btn, Color.WHITE, UITheme.INK_DARK, 20, 15, z["color"])
			btn.pressed.connect(func(): _modal.show_organ(oid))
		else:
			UITheme.style_button(btn, Color("#EFEBF3"), UITheme.INK_SOFT, 20, 14, Color("#D7CFE0"))
			btn.disabled = true

		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_theme_constant_override("separation", 6)
		btn.add_child(v)

		var ic := OrganIcon.new()
		ic.organ_id = oid
		ic.locked = not unlocked
		ic.custom_minimum_size = Vector2(82, 82)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(ic)

		var name_lbl := UITheme.make_label(o["name"] if unlocked else "Chưa mở khóa", 16, UITheme.INK_DARK if unlocked else UITheme.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER)
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(name_lbl)

		var zone_lbl := UITheme.make_label(z["vi_title"], 12, z["accent"] if unlocked else UITheme.INK_SOFT, false, HORIZONTAL_ALIGNMENT_CENTER)
		zone_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(zone_lbl)

		_grid.add_child(btn)
