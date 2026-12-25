extends Control
## Màn hình Khám phá cơ thể – Body Explorer:
## Cho phép người chơi tương tác trực tiếp với mô hình cơ thể, lọc theo hệ cơ quan và xem thông tin chi tiết.

var _body: BodyModel
var _modal: OrganInfoModal
var _list_box: VBoxContainer
var _count_lbl: Label
var _filter_zone: String = ""


func _ready() -> void:
	UITheme.add_pastel_background(self, UITheme.BG_CREAM)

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

	var top := TopBar.new("🧍 Khám phá cơ thể người", "res://screens/main_menu.tscn")
	outer.add_child(top)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 24)
	outer.add_child(content)

	# --- Trái: Bộ lọc khu vực ---
	var filter_card := PanelContainer.new()
	filter_card.custom_minimum_size = Vector2(230, 0)
	filter_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color(1, 1, 1, 0.92), UITheme.BORDER_SOFT, 24, 2, true))
	content.add_child(filter_card)

	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 10)
	filter_card.add_child(fv)

	fv.add_child(UITheme.make_label("Chọn hệ cơ quan", 18, UITheme.INK_DARK))

	var all_btn := Button.new()
	all_btn.text = "✨ Tất cả (20)"
	UITheme.style_button(all_btn, UITheme.PASTEL_YELLOW, UITheme.INK_DARK, 14, 15)
	all_btn.pressed.connect(func(): _apply_filter(""))
	fv.add_child(all_btn)

	for zid in GameData.ZONE_ORDER:
		var z: Dictionary = GameData.ZONES[zid]
		var b := Button.new()
		b.text = "%s (%d)" % [z["vi_title"], z["organs"].size()]
		UITheme.style_button(b, z["color"], UITheme.INK_DARK, 14, 15)
		b.pressed.connect(func(): _apply_filter(zid))
		fv.add_child(b)

	var sep := HSeparator.new()
	fv.add_child(sep)

	_count_lbl = UITheme.make_label("", 15, UITheme.INK_SOFT, true)
	fv.add_child(_count_lbl)

	fv.add_child(UITheme.make_label("Mẹo: Nhấn vào cơ quan trên mô hình hoặc danh sách bên phải để xem kiến thức chi tiết!", 13, UITheme.INK_SOFT, true))

	# --- Giữa: Mô hình cơ thể lớn ---
	var body_card := PanelContainer.new()
	body_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color(1, 1, 1, 0.92), UITheme.BORDER_SOFT, 28, 2, true))
	content.add_child(body_card)

	_body = BodyModel.new()
	_body.auto_from_save = true
	_body.interactive = true
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.organ_clicked.connect(_open_organ)
	body_card.add_child(_body)

	# --- Phải: Danh sách cơ quan ---
	var list_card := PanelContainer.new()
	list_card.custom_minimum_size = Vector2(310, 0)
	list_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color(1, 1, 1, 0.92), UITheme.BORDER_SOFT, 24, 2, true))
	content.add_child(list_card)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 10)
	list_card.add_child(lv)
	lv.add_child(UITheme.make_label("Danh sách cơ quan", 18, UITheme.INK_DARK))

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(sc)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 8)
	sc.add_child(_list_box)

	_modal = OrganInfoModal.new()
	add_child(_modal)

	_apply_filter("")


func _apply_filter(zone_id: String) -> void:
	_filter_zone = zone_id
	_body.highlight_zone = zone_id
	_refresh_list()


func _refresh_list() -> void:
	for child in _list_box.get_children():
		child.queue_free()

	var found: int = SaveManager.data["discovered_organs"].size()
	_count_lbl.text = "Đã mở khóa: %d / %d cơ quan" % [found, GameData.get_total_organ_count()]

	var target_ids: Array = []
	if _filter_zone.is_empty():
		for zid in GameData.ZONE_ORDER:
			target_ids.append_array(GameData.get_organs_in_zone(zid))
	else:
		target_ids = GameData.get_organs_in_zone(_filter_zone)

	for oid in target_ids:
		var o: Dictionary = GameData.ORGANS[oid]
		var z: Dictionary = GameData.ZONES[o["zone"]]
		var unlocked := SaveManager.is_organ_visible_on_body(oid)
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 44)
		if unlocked:
			btn.text = "  ●  %s" % o["name"]
			UITheme.style_button(btn, z["bg_tint"], UITheme.INK_DARK, 14, 15, z["color"])
			btn.pressed.connect(_open_organ.bind(oid))
		else:
			btn.text = "  🔒  ??? (Hoàn thành %s)" % z["vi_title"]
			btn.disabled = true
			UITheme.style_button(btn, Color("#F1EEF3"), UITheme.INK_SOFT, 14, 14)
		_list_box.add_child(btn)


func _open_organ(organ_id: String) -> void:
	if SaveManager.discover_organ(organ_id):
		_refresh_list()
	_modal.show_organ(organ_id)
