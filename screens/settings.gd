extends Control
## Màn hình Cài đặt – Settings:
## Chỉnh tên người chơi, âm lượng hiệu ứng, tắt/bật âm thanh và đặt lại tiến trình.

var _name_input: LineEdit
var _vol_slider: HSlider
var _vol_lbl: Label
var _mute_chk: CheckButton
var _status_lbl: Label
var _confirm_reset: bool = false
var _reset_btn: Button


func _ready() -> void:
	UITheme.add_pastel_background(self, UITheme.BG_CREAM)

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

	var top := TopBar.new("⚙ Cài đặt trò chơi", "res://screens/main_menu.tscn")
	outer.add_child(top)

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(640, 0)
	card.add_theme_stylebox_override("panel", UITheme.make_panel(Color.WHITE, UITheme.PASTEL_BLUE, 28, 3, true))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	card.add_child(v)

	# Tên người chơi
	v.add_child(UITheme.make_label("👤 Tên nhà khám phá", 18, UITheme.INK_DARK))
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 12)
	v.add_child(name_row)

	_name_input = LineEdit.new()
	_name_input.text = SaveManager.get_player_name()
	_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_input.custom_minimum_size = Vector2(0, 44)
	_name_input.add_theme_font_size_override("font_size", 17)
	name_row.add_child(_name_input)

	var save_name_btn := Button.new()
	save_name_btn.text = "Lưu tên"
	save_name_btn.custom_minimum_size = Vector2(120, 44)
	UITheme.style_button(save_name_btn, UITheme.PASTEL_MINT, UITheme.INK_DARK, 14, 15)
	save_name_btn.pressed.connect(func():
		SaveManager.set_player_name(_name_input.text)
		_status_lbl.text = "✅ Đã lưu tên người chơi!"
	)
	name_row.add_child(save_name_btn)

	v.add_child(HSeparator.new())

	# Âm thanh
	v.add_child(UITheme.make_label("🔊 Âm thanh hiệu ứng", 18, UITheme.INK_DARK))
	var vol_row := HBoxContainer.new()
	vol_row.add_theme_constant_override("separation", 14)
	v.add_child(vol_row)

	_vol_slider = HSlider.new()
	_vol_slider.min_value = 0.0
	_vol_slider.max_value = 1.0
	_vol_slider.step = 0.05
	_vol_slider.value = SaveManager.get_sfx_volume()
	_vol_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vol_slider.value_changed.connect(func(val):
		SaveManager.set_audio_settings(val, _mute_chk.button_pressed)
		_vol_lbl.text = "%d%%" % int(round(val * 100.0))
	)
	vol_row.add_child(_vol_slider)

	_vol_lbl = UITheme.make_label("%d%%" % int(round(SaveManager.get_sfx_volume() * 100.0)), 16, UITheme.INK_DARK)
	_vol_lbl.custom_minimum_size = Vector2(54, 0)
	vol_row.add_child(_vol_lbl)

	_mute_chk = CheckButton.new()
	_mute_chk.text = "Tắt toàn bộ âm thanh"
	_mute_chk.button_pressed = SaveManager.is_muted()
	_mute_chk.add_theme_font_size_override("font_size", 16)
	_mute_chk.toggled.connect(func(on):
		SaveManager.set_audio_settings(_vol_slider.value, on)
		_status_lbl.text = "Đã tắt âm thanh." if on else "Đã bật âm thanh."
	)
	v.add_child(_mute_chk)

	var test_btn := Button.new()
	test_btn.text = "♪ Nghe thử âm thanh"
	test_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	UITheme.style_button(test_btn, UITheme.PASTEL_YELLOW, UITheme.INK_DARK, 14, 15)
	test_btn.pressed.connect(func(): AudioManager.play_sfx("correct"))
	v.add_child(test_btn)

	v.add_child(HSeparator.new())

	# Dữ liệu lưu cục bộ
	v.add_child(UITheme.make_label("💾 Lưu trữ ngoại tuyến", 18, UITheme.INK_DARK))
	v.add_child(UITheme.make_label("Tiến trình được lưu tự động tại: user://inside_me_save.json (không cần internet hay tài khoản).", 14, UITheme.INK_SOFT, true))

	_reset_btn = Button.new()
	_reset_btn.text = "↺ Đặt lại toàn bộ tiến trình"
	_reset_btn.custom_minimum_size = Vector2(260, 44)
	_reset_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	UITheme.style_button(_reset_btn, UITheme.PASTEL_RED_SOFT, UITheme.INK_DARK, 14, 15)
	_reset_btn.pressed.connect(_on_reset_pressed)
	v.add_child(_reset_btn)

	_status_lbl = UITheme.make_label("", 15, UITheme.PASTEL_MINT_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(_status_lbl)


func _on_reset_pressed() -> void:
	if not _confirm_reset:
		_confirm_reset = true
		_reset_btn.text = "⚠ Nhấn lần nữa để XÁC NHẬN xóa tiến trình"
		_status_lbl.text = "Lưu ý: Toàn bộ điểm, huy hiệu và khu vực đã mở sẽ đặt lại từ đầu."
		return
	SaveManager.reset_progress()
	_confirm_reset = false
	_reset_btn.text = "↺ Đặt lại toàn bộ tiến trình"
	_status_lbl.text = "✅ Đã đặt lại tiến trình thành công! Bạn có thể bắt đầu hành trình mới."
