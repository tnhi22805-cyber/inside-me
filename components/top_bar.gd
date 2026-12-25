class_name TopBar
extends PanelContainer
## Thanh điều hướng trên cùng dùng chung: Nút Quay lại, Tiêu đề, Điểm số, Cấp độ, Tắt/Bật âm thanh.

signal back_pressed

var _title_label: Label
var _score_label: Label
var _level_label: Label
var _mute_btn: Button
var _back_target: String = ""


func _init(title_text: String = "", back_scene: String = "") -> void:
	_back_target = back_scene
	add_theme_stylebox_override("panel", UITheme.make_panel(Color(1, 1, 1, 0.90), UITheme.BORDER_SOFT, 18, 2, true))
	custom_minimum_size = Vector2(0, 64)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	add_child(hbox)

	var back_btn := Button.new()
	back_btn.text = "← Quay lại"
	UITheme.style_button(back_btn, Color("#F3EDF7"), UITheme.INK_DARK, 14, 15)
	back_btn.pressed.connect(func():
		if not _back_target.is_empty():
			SceneRouter.go_to(_back_target)
		else:
			back_pressed.emit()
	)
	hbox.add_child(back_btn)

	_title_label = UITheme.make_label(title_text, 22, UITheme.INK_DARK)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(_title_label)

	var score_pill := PanelContainer.new()
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = UITheme.PASTEL_YELLOW
	ssb.set_corner_radius_all(99)
	ssb.content_margin_left = 14
	ssb.content_margin_right = 14
	ssb.content_margin_top = 5
	ssb.content_margin_bottom = 5
	score_pill.add_theme_stylebox_override("panel", ssb)
	_score_label = UITheme.make_label("★ 0 điểm", 15, UITheme.INK_DARK)
	score_pill.add_child(_score_label)
	hbox.add_child(score_pill)

	var lv_pill := PanelContainer.new()
	var lsb := StyleBoxFlat.new()
	lsb.bg_color = UITheme.PASTEL_BLUE
	lsb.set_corner_radius_all(99)
	lsb.content_margin_left = 14
	lsb.content_margin_right = 14
	lsb.content_margin_top = 5
	lsb.content_margin_bottom = 5
	lv_pill.add_theme_stylebox_override("panel", lsb)
	_level_label = UITheme.make_label("Người mới", 14, UITheme.INK_DARK)
	lv_pill.add_child(_level_label)
	hbox.add_child(lv_pill)

	_mute_btn = Button.new()
	_mute_btn.custom_minimum_size = Vector2(96, 0)
	UITheme.style_button(_mute_btn, Color("#FFF0F4"), UITheme.INK_DARK, 14, 14)
	_mute_btn.pressed.connect(func():
		SaveManager.set_audio_settings(SaveManager.get_sfx_volume(), not SaveManager.is_muted())
		refresh()
	)
	hbox.add_child(_mute_btn)


func _ready() -> void:
	SaveManager.progress_changed.connect(refresh)
	refresh()


func set_title(t: String) -> void:
	_title_label.text = t


func set_back_target(scene_path: String) -> void:
	_back_target = scene_path


func refresh() -> void:
	var sc := SaveManager.get_score()
	var lv := GameData.get_level_info(sc)
	_score_label.text = "★ %d điểm" % sc
	_level_label.text = "%s" % lv["vi"]
	_mute_btn.text = "Âm: Tắt" if SaveManager.is_muted() else "Âm: Bật"
