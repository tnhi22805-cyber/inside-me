class_name BodyModel
extends Control
## Mô hình cơ thể người hoạt hình 2D pastel có tương tác.
## Tự động bổ sung cơ quan khi hoàn thành từng khu vực!

signal organ_clicked(organ_id: String)

@export var interactive: bool = false
@export var auto_from_save: bool = true
@export var force_show_all: bool = false
@export var highlight_zone: String = ""
@export var show_empty_slots_for_zone: String = ""

## Ghi đè danh sách cơ quan đang hiển thị (dùng trong Organ Puzzle).
var custom_visible_organs: Array = []
var use_custom_visible: bool = false

## Cơ quan đang được nhấn mạnh (gợi ý / vừa mở khóa).
var pulse_organ_id: String = ""

var _time: float = 0.0
var _hover_organ: String = ""

# Thứ tự vẽ để các cơ quan chồng lớp hợp lý về mặt giải phẫu
const DRAW_ORDER := [
	"spine",
	"pelvis",
	"skull",
	"muscles",
	"blood_vessels",
	"left_kidney",
	"right_kidney",
	"bladder",
	"large_intestine",
	"small_intestine",
	"pancreas",
	"liver",
	"stomach",
	"esophagus",
	"mouth",
	"lungs",
	"heart",
	"ribs",
	"spinal_cord",
	"brain",
]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _body_frame() -> Dictionary:
	var h := minf(size.y * 0.94, size.x * 1.65)
	var w := h * 0.56
	var center := size * 0.5
	return {"center": center, "w": w, "h": h}


func get_organ_local_pos(organ_id: String) -> Vector2:
	var f := _body_frame()
	var np: Vector2 = GameData.ORGANS[organ_id]["pos"]
	return f["center"] + Vector2(np.x * f["w"] * 0.58, np.y * f["h"] * 0.48)


func get_organ_global_pos(organ_id: String) -> Vector2:
	return global_position + get_organ_local_pos(organ_id)


func get_organ_radius_px(organ_id: String) -> float:
	var f := _body_frame()
	var nr: float = GameData.ORGANS[organ_id]["puzzle_radius"]
	return nr * f["w"] * 0.72


func _is_visible_organ(organ_id: String) -> bool:
	if force_show_all:
		return true
	if use_custom_visible:
		return organ_id in custom_visible_organs
	if auto_from_save:
		return SaveManager.is_organ_visible_on_body(organ_id)
	return false


func _gui_input(event: InputEvent) -> void:
	if not interactive:
		return
	if event is InputEventMouseMotion:
		var found := _hit_test(event.position)
		if found != _hover_organ:
			_hover_organ = found
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if not found.is_empty() else Control.CURSOR_ARROW
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var found := _hit_test(event.position)
		if not found.is_empty():
			AudioManager.play_sfx("pop")
			organ_clicked.emit(found)


func _hit_test(pos: Vector2) -> String:
	var f := _body_frame()
	var hit_scale: float = f["w"] * 0.14
	for i in range(DRAW_ORDER.size() - 1, -1, -1):
		var oid: String = DRAW_ORDER[i]
		if not _is_visible_organ(oid):
			continue
		if not highlight_zone.is_empty() and GameData.ORGANS[oid]["zone"] != highlight_zone:
			continue
		var op := get_organ_local_pos(oid)
		var rad := maxf(22.0, hit_scale)
		if pos.distance_to(op) <= rad:
			return oid
	return ""


func _draw() -> void:
	var f := _body_frame()
	var c: Vector2 = f["center"]
	var w: float = f["w"]
	var h: float = f["h"]
	var breath := sin(_time * 2.0) * 1.6

	# Nền hào quang tròn mềm phía sau cơ thể
	draw_circle(c, h * 0.48, Color(1.0, 0.92, 0.95, 0.45))

	# Màu da pastel dịu nhẹ
	var skin := Color("#FFE2CF")
	var skin_border := Color("#E2AE93")
	var lw := maxf(2.2, w * 0.015)

	# Hai tay
	_draw_capsule(c + Vector2(-w * 0.43, -h * 0.16), c + Vector2(-w * 0.56, h * 0.12), w * 0.105, skin, skin_border, lw)
	_draw_capsule(c + Vector2(w * 0.43, -h * 0.16), c + Vector2(w * 0.56, h * 0.12), w * 0.105, skin, skin_border, lw)

	# Hai chân
	_draw_capsule(c + Vector2(-w * 0.18, h * 0.18), c + Vector2(-w * 0.21, h * 0.46), w * 0.125, skin, skin_border, lw)
	_draw_capsule(c + Vector2(w * 0.18, h * 0.18), c + Vector2(w * 0.21, h * 0.46), w * 0.125, skin, skin_border, lw)

	# Thân mình (hơi phập phồng theo nhịp thở)
	_draw_rounded_rect(c + Vector2(0, -h * 0.02), Vector2(w * 0.72 + breath, h * 0.46), w * 0.22, skin, skin_border, lw)

	# Cổ
	draw_rect(Rect2(c + Vector2(-w * 0.11, -h * 0.30), Vector2(w * 0.22, h * 0.10)), skin, true)

	# Đầu
	var head_c := c + Vector2(0, -h * 0.365)
	var head_r := w * 0.29
	draw_circle(head_c, head_r, skin)
	draw_arc(head_c, head_r, 0, TAU, 36, skin_border, lw, true)

	# Nếu chưa hiển thị não/sọ thì vẽ khuôn mặt cười dễ thương trên đầu
	var show_brain_or_skull := _is_visible_organ("brain") or _is_visible_organ("skull")
	if not show_brain_or_skull:
		var ink := Color("#5A4A5F")
		draw_circle(head_c + Vector2(-head_r * 0.32, -head_r * 0.02), head_r * 0.08, ink)
		draw_circle(head_c + Vector2(head_r * 0.32, -head_r * 0.02), head_r * 0.08, ink)
		draw_arc(head_c + Vector2(0, head_r * 0.12), head_r * 0.22, 0.2, PI - 0.2, 12, ink, lw * 0.9, true)
		draw_circle(head_c + Vector2(-head_r * 0.48, head_r * 0.12), head_r * 0.11, Color(1.0, 0.62, 0.70, 0.55))
		draw_circle(head_c + Vector2(head_r * 0.48, head_r * 0.12), head_r * 0.11, Color(1.0, 0.62, 0.70, 0.55))

	# Cửa sổ trong suốt nhẹ bên trong thân mình để làm nổi bật cơ quan
	_draw_rounded_rect(c + Vector2(0, -h * 0.01), Vector2(w * 0.58, h * 0.39), w * 0.17, Color(1, 1, 1, 0.42), Color(1, 1, 1, 0.7), 1.5)

	# Vẽ ô trống gợi ý khi chơi Ghép cơ quan (Organ Puzzle)
	if not show_empty_slots_for_zone.is_empty():
		var z_organs := GameData.get_organs_in_zone(show_empty_slots_for_zone)
		var z_color: Color = GameData.ZONES[show_empty_slots_for_zone]["accent"]
		for oid in z_organs:
			if not _is_visible_organ(oid):
				var p := get_organ_local_pos(oid)
				var rr := maxf(20.0, w * 0.115)
				var dash_alpha := 0.45 + sin(_time * 3.5) * 0.20
				draw_circle(p, rr, Color(z_color.r, z_color.g, z_color.b, 0.12))
				draw_arc(p, rr, 0, TAU, 24, Color(z_color.r, z_color.g, z_color.b, dash_alpha), 2.5, true)
				draw_circle(p, 4.0, Color(z_color.r, z_color.g, z_color.b, 0.65))

	# Vẽ các cơ quan đã mở khóa / đang hiển thị
	var any_visible := false
	for oid in DRAW_ORDER:
		if not _is_visible_organ(oid):
			continue
		any_visible = true
		var p := get_organ_local_pos(oid)
		var scale_mul := 1.0
		if oid == _hover_organ:
			scale_mul = 1.18
		elif oid == pulse_organ_id:
			scale_mul = 1.0 + absf(sin(_time * 5.0)) * 0.22

		var organ_r := _get_organ_draw_radius(oid, w) * scale_mul
		var in_focus: bool = highlight_zone.is_empty() or GameData.ORGANS[oid]["zone"] == highlight_zone
		if oid == _hover_organ or oid == pulse_organ_id:
			draw_circle(p, organ_r * 1.25, Color(1.0, 0.94, 0.65, 0.55))

		OrganIcon.draw_organ(self, oid, p, organ_r, false, oid in ["heart", "brain", "stomach"], _time)

		if not in_focus:
			draw_circle(p, organ_r * 0.95, Color(1, 0.95, 0.92, 0.35))

	# Nếu chưa có cơ quan nào được mở khóa, hiện dòng gợi ý nhẹ
	if not any_visible and show_empty_slots_for_zone.is_empty():
		draw_circle(c + Vector2(0, -h * 0.02), w * 0.16, Color(0.95, 0.90, 0.96, 0.55))
		draw_arc(c + Vector2(0, -h * 0.02), w * 0.16, 0, TAU, 24, Color("#C6B2D6"), 2.0, true)


func _get_organ_draw_radius(oid: String, w: float) -> float:
	match oid:
		"brain": return w * 0.18
		"skull": return w * 0.22
		"lungs": return w * 0.20
		"ribs": return w * 0.20
		"heart": return w * 0.105
		"spinal_cord": return w * 0.15
		"spine": return w * 0.18
		"blood_vessels": return w * 0.14
		"mouth": return w * 0.09
		"esophagus": return w * 0.10
		"liver": return w * 0.12
		"stomach": return w * 0.115
		"pancreas": return w * 0.085
		"small_intestine": return w * 0.125
		"large_intestine": return w * 0.155
		"left_kidney", "right_kidney": return w * 0.09
		"bladder": return w * 0.095
		"pelvis": return w * 0.16
		"muscles": return w * 0.135
	return w * 0.11


func _draw_capsule(a: Vector2, b: Vector2, radius: float, fill: Color, border: Color, lw: float) -> void:
	draw_line(a, b, border, radius * 2.0 + lw * 2.0, true)
	draw_circle(a, radius + lw, border)
	draw_circle(b, radius + lw, border)
	draw_line(a, b, fill, radius * 2.0, true)
	draw_circle(a, radius, fill)
	draw_circle(b, radius, fill)


func _draw_rounded_rect(center: Vector2, rect_size: Vector2, radius: float, fill: Color, border: Color, lw: float) -> void:
	var r := Rect2(center - rect_size * 0.5, rect_size)
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(int(ceil(lw)))
	sb.set_corner_radius_all(int(radius))
	draw_style_box(sb, r)
