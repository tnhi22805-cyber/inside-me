class_name UITheme
extends RefCounted
## Bộ style pastel hoạt hình dùng chung cho toàn bộ màn hình của Inside Me.

const BG_CREAM := Color("#FFF6EE")
const BG_PEACH := Color("#FFEFE6")
const CARD_WHITE := Color("#FFFFFF")
const INK_DARK := Color("#3E3247")
const INK_SOFT := Color("#6D5E78")
const BORDER_SOFT := Color("#EEDCE8")

const PASTEL_PINK := Color("#FFB3C6")
const PASTEL_PINK_DARK := Color("#EC4899")
const PASTEL_PURPLE := Color("#D5BAFF")
const PASTEL_PURPLE_DARK := Color("#8B5CF6")
const PASTEL_BLUE := Color("#A0D2F7")
const PASTEL_BLUE_DARK := Color("#0EA5E9")
const PASTEL_MINT := Color("#A8E6CF")
const PASTEL_MINT_DARK := Color("#10B981")
const PASTEL_PEACH := Color("#FFD6A5")
const PASTEL_PEACH_DARK := Color("#F97316")
const PASTEL_YELLOW := Color("#FFF0A6")
const PASTEL_RED_SOFT := Color("#FCA5A5")
const PASTEL_RED_DARK := Color("#EF4444")


static func make_panel(bg: Color = CARD_WHITE, border: Color = BORDER_SOFT, radius: int = 22, border_width: int = 2, shadow: bool = true) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	if shadow:
		sb.shadow_color = Color(0.28, 0.18, 0.34, 0.08)
		sb.shadow_size = 10
		sb.shadow_offset = Vector2(0, 4)
	return sb


static func style_button(btn: Button, bg: Color, text_color: Color = INK_DARK, radius: int = 18, font_size: int = 18, border_color: Color = Color(0, 0, 0, 0)) -> void:
	var bcol := border_color
	if bcol.a <= 0.01:
		bcol = bg.darkened(0.14)
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = bcol
	normal.set_border_width_all(2)
	normal.border_width_bottom = 4
	normal.set_corner_radius_all(radius)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10

	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg.lightened(0.08)

	var pressed: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.darkened(0.08)
	pressed.border_width_bottom = 2
	pressed.content_margin_top = 12
	pressed.content_margin_bottom = 8

	var disabled: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("#E7E2EC")
	disabled.border_color = Color("#CFC7D6")

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color)
	btn.add_theme_color_override("font_pressed_color", text_color)
	btn.add_theme_color_override("font_focus_color", text_color)
	btn.add_theme_color_override("font_disabled_color", Color("#9B91A6"))
	btn.add_theme_font_size_override("font_size", font_size)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if not btn.pressed.is_connected(AudioManager.play_sfx.bind("click")):
		btn.pressed.connect(AudioManager.play_sfx.bind("click"))


static func style_answer_result(btn: Button, bg: Color, border: Color, text_color: Color = INK_DARK, radius: int = 16, font_size: int = 17, border_width: int = 3) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(border_width)
	box.border_width_bottom = border_width + 2
	box.set_corner_radius_all(radius)
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		btn.add_theme_stylebox_override(state, box)
	for c_key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		btn.add_theme_color_override(c_key, text_color)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.mouse_default_cursor_shape = Control.CURSOR_ARROW


static func make_label(text: String, size: int = 18, color: Color = INK_DARK, autowrap: bool = false, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	lbl.horizontal_alignment = align
	if autowrap:
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return lbl


static func make_badge_pill(text: String, bg: Color, text_color: Color = INK_DARK, font_size: int = 14) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(99)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	pc.add_theme_stylebox_override("panel", sb)
	var lbl := make_label(text, font_size, text_color, false, HORIZONTAL_ALIGNMENT_CENTER)
	pc.add_child(lbl)
	return pc


static func add_pastel_background(parent: Control, base_color: Color = BG_CREAM) -> void:
	var bg := PastelBgControl.new()
	bg.base_color = base_color
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(bg)
	parent.move_child(bg, 0)


class PastelBgControl extends Control:
	var base_color: Color = Color("#FFF6EE")

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), base_color, true)
		var w := size.x
		var h := size.y
		# Các vòng tròn pastel trang trí dịu mắt
		draw_circle(Vector2(w * 0.08, h * 0.14), w * 0.11, Color(1.0, 0.85, 0.90, 0.35))
		draw_circle(Vector2(w * 0.92, h * 0.16), w * 0.13, Color(0.82, 0.93, 1.0, 0.35))
		draw_circle(Vector2(w * 0.14, h * 0.88), w * 0.12, Color(0.79, 0.96, 0.87, 0.32))
		draw_circle(Vector2(w * 0.88, h * 0.86), w * 0.14, Color(0.90, 0.84, 1.0, 0.32))
		draw_circle(Vector2(w * 0.52, h * 0.06), w * 0.05, Color(1.0, 0.94, 0.72, 0.38))
		draw_circle(Vector2(w * 0.45, h * 0.95), w * 0.06, Color(1.0, 0.86, 0.74, 0.30))
