class_name OrganInfoModal
extends Control
## Hộp thoại hiển thị thông tin chi tiết của 1 cơ quan (Organ Information).

signal closed

var _icon: OrganIcon
var _name_lbl: Label
var _zone_lbl: Label
var _loc_lbl: Label
var _func_lbl: Label
var _fact_lbl: Label
var _card: PanelContainer


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0.24, 0.18, 0.30, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(560, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, UITheme.PASTEL_PINK, 28, 3, true))
	center.add_child(_card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_card.add_child(vbox)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	vbox.add_child(header)

	var icon_box := PanelContainer.new()
	icon_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FFF5F8"), UITheme.BORDER_SOFT, 20, 2, false))
	header.add_child(icon_box)

	_icon = OrganIcon.new()
	_icon.custom_minimum_size = Vector2(104, 104)
	icon_box.add_child(_icon)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	title_box.add_theme_constant_override("separation", 6)
	header.add_child(title_box)

	_name_lbl = UITheme.make_label("", 28, UITheme.INK_DARK)
	title_box.add_child(_name_lbl)

	_zone_lbl = UITheme.make_label("", 15, UITheme.INK_SOFT)
	title_box.add_child(_zone_lbl)

	var sep := HSeparator.new()
	vbox.add_child(sep)

	vbox.add_child(UITheme.make_label("📍 Vị trí:", 16, UITheme.PASTEL_PURPLE_DARK))
	_loc_lbl = UITheme.make_label("", 17, UITheme.INK_DARK, true)
	vbox.add_child(_loc_lbl)

	vbox.add_child(UITheme.make_label("✨ Chức năng chính:", 16, UITheme.PASTEL_BLUE_DARK))
	_func_lbl = UITheme.make_label("", 17, UITheme.INK_DARK, true)
	vbox.add_child(_func_lbl)

	var fact_panel := PanelContainer.new()
	fact_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#FFFBEB"), Color("#FCD34D"), 16, 2, false))
	vbox.add_child(fact_panel)

	var fact_v := VBoxContainer.new()
	fact_v.add_theme_constant_override("separation", 4)
	fact_panel.add_child(fact_v)
	fact_v.add_child(UITheme.make_label("💡 Em có biết?", 15, Color("#B45309")))
	_fact_lbl = UITheme.make_label("", 15, UITheme.INK_DARK, true)
	fact_v.add_child(_fact_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var close_btn := Button.new()
	close_btn.text = "Đã hiểu! ✓"
	close_btn.custom_minimum_size = Vector2(180, 46)
	UITheme.style_button(close_btn, UITheme.PASTEL_MINT, UITheme.INK_DARK, 18, 17)
	close_btn.pressed.connect(hide_modal)
	btn_row.add_child(close_btn)


func show_organ(organ_id: String) -> void:
	if not GameData.ORGANS.has(organ_id):
		return
	var o: Dictionary = GameData.ORGANS[organ_id]
	var z: Dictionary = GameData.ZONES[o["zone"]]
	_icon.organ_id = organ_id
	_name_lbl.text = o["name"]
	_zone_lbl.text = "%s • %s" % [z["vi_title"], z["system_name"]]
	_loc_lbl.text = o["location"]
	_func_lbl.text = o["function"]
	_fact_lbl.text = o["fun_fact"]

	visible = true
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.88, 0.88)
	var tw := create_tween()
	tw.tween_property(_card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func hide_modal() -> void:
	visible = false
	closed.emit()
