class_name OrganIcon
extends Control
## Vẽ hình minh họa 2D hoạt hình pastel dễ thương cho từng cơ quan trong 20 cơ quan.

@export var organ_id: String = "heart":
	set(value):
		organ_id = value
		queue_redraw()

@export var locked: bool = false:
	set(value):
		locked = value
		queue_redraw()

@export var draw_face: bool = true


func _ready() -> void:
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(72, 72)


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.44
	draw_organ(self, organ_id, c, r, locked, draw_face, 0.0)


static func draw_organ(canvas: CanvasItem, id: String, c: Vector2, r: float, is_locked: bool = false, cute_face: bool = false, t: float = 0.0) -> void:
	if is_locked:
		canvas.draw_circle(c, r * 0.88, Color("#E5DFEC"))
		canvas.draw_arc(c, r * 0.88, 0, TAU, 32, Color("#C6BCD1"), maxf(2.0, r * 0.08), true)
		canvas.draw_arc(c + Vector2(0, -r * 0.16), r * 0.24, PI, TAU + 0.55, 16, Color("#988AA8"), maxf(2.5, r * 0.10), true)
		canvas.draw_line(c + Vector2(r * 0.06, r * 0.06), c + Vector2(0, r * 0.24), Color("#988AA8"), maxf(2.5, r * 0.10), true)
		canvas.draw_circle(c + Vector2(0, r * 0.42), r * 0.075, Color("#988AA8"))
		return

	var outline := Color("#4B3B52")
	var lw := maxf(1.8, r * 0.065)

	match id:
		"brain":
			var pulse := 1.0 + sin(t * 2.6) * 0.03
			var br := r * pulse
			var fill := Color("#F7A8C4")
			canvas.draw_circle(c + Vector2(-br * 0.34, -br * 0.12), br * 0.46, fill)
			canvas.draw_circle(c + Vector2(br * 0.34, -br * 0.12), br * 0.46, fill)
			canvas.draw_circle(c + Vector2(-br * 0.24, br * 0.26), br * 0.36, fill)
			canvas.draw_circle(c + Vector2(br * 0.24, br * 0.26), br * 0.36, fill)
			canvas.draw_arc(c + Vector2(-br * 0.34, -br * 0.12), br * 0.46, PI * 0.65, PI * 1.9, 18, outline, lw, true)
			canvas.draw_arc(c + Vector2(br * 0.34, -br * 0.12), br * 0.46, -PI * 0.9, PI * 0.35, 18, outline, lw, true)
			# Đường nếp nhăn đáng yêu
			canvas.draw_line(c + Vector2(0, -br * 0.50), c + Vector2(0, br * 0.52), Color("#C96A8F"), lw * 0.9, true)
			canvas.draw_arc(c + Vector2(-br * 0.30, -br * 0.10), br * 0.22, 0.2, 2.5, 12, Color("#D97A9E"), lw * 0.75, true)
			canvas.draw_arc(c + Vector2(br * 0.30, -br * 0.10), br * 0.22, 0.6, 2.9, 12, Color("#D97A9E"), lw * 0.75, true)
			if cute_face:
				_draw_cute_face(canvas, c + Vector2(0, br * 0.08), br * 0.35)

		"spinal_cord":
			var fill := Color("#FDE68A")
			var col := Color("#D99B26")
			var pts := PackedVector2Array([
				c + Vector2(-r * 0.18, -r * 0.90),
				c + Vector2(r * 0.18, -r * 0.90),
				c + Vector2(r * 0.16, r * 0.85),
				c + Vector2(-r * 0.16, r * 0.85),
			])
			canvas.draw_colored_polygon(pts, fill)
			canvas.draw_polyline(pts + PackedVector2Array([pts[0]]), outline, lw, true)
			for i in 5:
				var yy := lerpf(-r * 0.65, r * 0.65, float(i) / 4.0)
				canvas.draw_line(c + Vector2(-r * 0.16, yy), c + Vector2(-r * 0.52, yy + r * 0.12), col, lw * 0.9, true)
				canvas.draw_line(c + Vector2(r * 0.16, yy), c + Vector2(r * 0.52, yy + r * 0.12), col, lw * 0.9, true)
				canvas.draw_circle(c + Vector2(0, yy), r * 0.09, Color("#FEF3C7"))

		"heart":
			var beat := 1.0 + maxf(0.0, sin(t * 4.4)) * 0.08
			var hr := r * beat
			var fill := Color("#FF6B8B")
			canvas.draw_circle(c + Vector2(-hr * 0.30, -hr * 0.18), hr * 0.42, fill)
			canvas.draw_circle(c + Vector2(hr * 0.30, -hr * 0.18), hr * 0.42, fill)
			var tri := PackedVector2Array([
				c + Vector2(-hr * 0.69, -hr * 0.02),
				c + Vector2(hr * 0.69, -hr * 0.02),
				c + Vector2(0, hr * 0.82),
			])
			canvas.draw_colored_polygon(tri, fill)
			canvas.draw_circle(c + Vector2(-hr * 0.34, -hr * 0.32), hr * 0.14, Color(1, 1, 1, 0.45))
			canvas.draw_arc(c + Vector2(-hr * 0.30, -hr * 0.18), hr * 0.42, PI * 0.95, TAU - 0.15, 16, outline, lw, true)
			canvas.draw_arc(c + Vector2(hr * 0.30, -hr * 0.18), hr * 0.42, -PI + 0.15, 0.05, 16, outline, lw, true)
			canvas.draw_line(c + Vector2(-hr * 0.68, -hr * 0.02), c + Vector2(0, hr * 0.82), outline, lw, true)
			canvas.draw_line(c + Vector2(hr * 0.68, -hr * 0.02), c + Vector2(0, hr * 0.82), outline, lw, true)
			if cute_face:
				_draw_cute_face(canvas, c + Vector2(0, hr * 0.12), hr * 0.36)

		"lungs":
			var breath := 1.0 + sin(t * 2.1) * 0.06
			var lr := r * breath
			var fill := Color("#FDA4AF")
			# Khí quản
			canvas.draw_rect(Rect2(c + Vector2(-lr * 0.11, -lr * 0.88), Vector2(lr * 0.22, lr * 0.48)), Color("#FBCFE8"), true)
			canvas.draw_rect(Rect2(c + Vector2(-lr * 0.11, -lr * 0.88), Vector2(lr * 0.22, lr * 0.48)), outline, false, lw)
			# Hai lá phổi
			_draw_ellipse(canvas, c + Vector2(-lr * 0.44, lr * 0.06), lr * 0.38, lr * 0.66, fill, outline, lw)
			_draw_ellipse(canvas, c + Vector2(lr * 0.44, lr * 0.06), lr * 0.38, lr * 0.66, fill, outline, lw)
			canvas.draw_circle(c + Vector2(-lr * 0.50, -lr * 0.18), lr * 0.10, Color(1, 1, 1, 0.42))
			canvas.draw_circle(c + Vector2(lr * 0.38, -lr * 0.18), lr * 0.10, Color(1, 1, 1, 0.42))

		"blood_vessels":
			var col_r := Color("#EF4444")
			var col_b := Color("#3B82F6")
			canvas.draw_line(c + Vector2(-r * 0.22, -r * 0.85), c + Vector2(-r * 0.18, r * 0.85), col_r, r * 0.22, true)
			canvas.draw_line(c + Vector2(-r * 0.20, -r * 0.15), c + Vector2(-r * 0.72, -r * 0.48), col_r, r * 0.14, true)
			canvas.draw_line(c + Vector2(-r * 0.20, r * 0.15), c + Vector2(-r * 0.74, r * 0.44), col_r, r * 0.12, true)
			canvas.draw_line(c + Vector2(r * 0.22, -r * 0.85), c + Vector2(r * 0.18, r * 0.85), col_b, r * 0.22, true)
			canvas.draw_line(c + Vector2(r * 0.20, -r * 0.15), c + Vector2(r * 0.72, -r * 0.48), col_b, r * 0.14, true)
			canvas.draw_line(c + Vector2(r * 0.20, r * 0.15), c + Vector2(r * 0.74, r * 0.44), col_b, r * 0.12, true)
			canvas.draw_circle(c + Vector2(-r * 0.19, fmod(t * 24.0, r * 1.4) - r * 0.7), r * 0.08, Color("#FECACA"))

		"mouth":
			_draw_ellipse(canvas, c, r * 0.82, r * 0.46, Color("#FB7185"), outline, lw)
			_draw_ellipse(canvas, c + Vector2(0, r * 0.04), r * 0.56, r * 0.24, Color("#9F1239"), Color("#9F1239"), 1.0)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.36, -r * 0.16), Vector2(r * 0.72, r * 0.14)), Color.WHITE, true)
			_draw_ellipse(canvas, c + Vector2(0, r * 0.18), r * 0.30, r * 0.14, Color("#FDA4AF"), Color("#FDA4AF"), 1.0)

		"esophagus":
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.22, -r * 0.86), Vector2(r * 0.44, r * 1.72)), Color("#FDBA74"), true)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.22, -r * 0.86), Vector2(r * 0.44, r * 1.72)), outline, false, lw)
			for i in 4:
				var yy := lerpf(-r * 0.55, r * 0.55, float(i) / 3.0)
				canvas.draw_line(c + Vector2(-r * 0.16, yy), c + Vector2(r * 0.16, yy), Color("#EA580C"), lw * 0.8, true)

		"liver":
			var pts := PackedVector2Array([
				c + Vector2(-r * 0.80, -r * 0.30),
				c + Vector2(r * 0.10, -r * 0.58),
				c + Vector2(r * 0.82, -r * 0.16),
				c + Vector2(r * 0.55, r * 0.44),
				c + Vector2(-r * 0.36, r * 0.50),
				c + Vector2(-r * 0.78, r * 0.20),
			])
			canvas.draw_colored_polygon(pts, Color("#C27C68"))
			canvas.draw_polyline(pts + PackedVector2Array([pts[0]]), outline, lw, true)
			canvas.draw_circle(c + Vector2(-r * 0.32, -r * 0.18), r * 0.12, Color(1, 1, 1, 0.28))

		"stomach":
			var fill := Color("#FBBF24")
			_draw_ellipse(canvas, c + Vector2(r * 0.04, r * 0.10), r * 0.62, r * 0.54, fill, outline, lw)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.34, -r * 0.82), Vector2(r * 0.30, r * 0.62)), fill, true)
			canvas.draw_line(c + Vector2(-r * 0.34, -r * 0.82), c + Vector2(-r * 0.34, -r * 0.12), outline, lw, true)
			canvas.draw_line(c + Vector2(-r * 0.04, -r * 0.82), c + Vector2(-r * 0.04, -r * 0.28), outline, lw, true)
			canvas.draw_circle(c + Vector2(-r * 0.18, r * 0.05), r * 0.12, Color(1, 1, 1, 0.4))
			if cute_face:
				_draw_cute_face(canvas, c + Vector2(r * 0.12, r * 0.16), r * 0.34)

		"pancreas":
			_draw_ellipse(canvas, c, r * 0.82, r * 0.34, Color("#FDE047"), outline, lw)
			canvas.draw_line(c + Vector2(-r * 0.56, 0), c + Vector2(r * 0.58, 0), Color("#CA8A04"), lw * 0.9, true)
			for i in 4:
				var xx := lerpf(-r * 0.42, r * 0.42, float(i) / 3.0)
				canvas.draw_circle(c + Vector2(xx, -r * 0.10), r * 0.08, Color("#FEF9C3"))

		"small_intestine":
			var fill := Color("#F9A8D4")
			for i in 4:
				var yy := lerpf(-r * 0.48, r * 0.48, float(i) / 3.0)
				canvas.draw_line(c + Vector2(-r * 0.52, yy), c + Vector2(r * 0.52, yy), fill, r * 0.26, true)
				canvas.draw_line(c + Vector2(-r * 0.52, yy), c + Vector2(r * 0.52, yy), outline, lw * 0.7, true)
			canvas.draw_circle(c + Vector2(-r * 0.52, -r * 0.32), r * 0.18, fill)
			canvas.draw_circle(c + Vector2(r * 0.52, 0.0), r * 0.18, fill)
			canvas.draw_circle(c + Vector2(-r * 0.52, r * 0.32), r * 0.18, fill)

		"large_intestine":
			var col := Color("#D97706")
			var w := r * 0.30
			canvas.draw_line(c + Vector2(-r * 0.62, r * 0.65), c + Vector2(-r * 0.62, -r * 0.48), col, w, true)
			canvas.draw_line(c + Vector2(-r * 0.62, -r * 0.48), c + Vector2(r * 0.62, -r * 0.48), col, w, true)
			canvas.draw_line(c + Vector2(r * 0.62, -r * 0.48), c + Vector2(r * 0.62, r * 0.48), col, w, true)
			canvas.draw_line(c + Vector2(r * 0.62, r * 0.48), c + Vector2(r * 0.02, r * 0.65), col, w, true)
			for p in [Vector2(-0.62, 0.65), Vector2(-0.62, -0.48), Vector2(0.62, -0.48), Vector2(0.62, 0.48), Vector2(0.02, 0.65)]:
				canvas.draw_circle(c + p * r, w * 0.52, col)

		"left_kidney", "right_kidney":
			var fill := Color("#60A5FA") if id == "left_kidney" else Color("#38BDF8")
			var dir := -1.0 if id == "left_kidney" else 1.0
			_draw_ellipse(canvas, c, r * 0.54, r * 0.72, fill, outline, lw)
			canvas.draw_circle(c + Vector2(dir * r * 0.36, 0), r * 0.24, Color(1, 1, 1, 0.92))
			canvas.draw_circle(c + Vector2(-dir * r * 0.14, -r * 0.28), r * 0.11, Color(1, 1, 1, 0.42))
			if cute_face:
				_draw_cute_face(canvas, c + Vector2(-dir * r * 0.10, 0), r * 0.26)

		"bladder":
			var fill := Color("#93C5FD")
			_draw_ellipse(canvas, c + Vector2(0, -r * 0.04), r * 0.64, r * 0.54, fill, outline, lw)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.14, r * 0.42), Vector2(r * 0.28, r * 0.38)), fill, true)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.14, r * 0.42), Vector2(r * 0.28, r * 0.38)), outline, false, lw)
			canvas.draw_circle(c + Vector2(-r * 0.24, -r * 0.22), r * 0.11, Color(1, 1, 1, 0.45))

		"skull":
			var bone := Color("#F5F2EB")
			canvas.draw_circle(c + Vector2(0, -r * 0.16), r * 0.64, bone)
			canvas.draw_arc(c + Vector2(0, -r * 0.16), r * 0.64, 0, TAU, 28, outline, lw, true)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.36, r * 0.28), Vector2(r * 0.72, r * 0.40)), bone, true)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.36, r * 0.28), Vector2(r * 0.72, r * 0.40)), outline, false, lw)
			canvas.draw_circle(c + Vector2(-r * 0.24, -r * 0.10), r * 0.17, outline)
			canvas.draw_circle(c + Vector2(r * 0.24, -r * 0.10), r * 0.17, outline)
			canvas.draw_circle(c + Vector2(0, r * 0.16), r * 0.08, outline)

		"ribs":
			var bone := Color("#F5F5F4")
			canvas.draw_line(c + Vector2(0, -r * 0.78), c + Vector2(0, r * 0.68), bone, r * 0.20, true)
			canvas.draw_line(c + Vector2(0, -r * 0.78), c + Vector2(0, r * 0.68), outline, lw * 0.9, true)
			for i in 4:
				var yy := lerpf(-r * 0.54, r * 0.34, float(i) / 3.0)
				var rw := r * (0.76 - float(i) * 0.08)
				canvas.draw_arc(c + Vector2(0, yy + r * 0.10), rw, PI * 1.12, PI * 1.88, 16, outline, lw * 1.25, true)
				canvas.draw_arc(c + Vector2(0, yy + r * 0.10), rw, PI * 1.12, PI * 1.88, 16, bone, lw * 0.65, true)

		"spine":
			var bone := Color("#E7E5E4")
			for i in 6:
				var yy := lerpf(-r * 0.72, r * 0.72, float(i) / 5.0)
				var rect := Rect2(c + Vector2(-r * 0.32, yy - r * 0.11), Vector2(r * 0.64, r * 0.22))
				canvas.draw_rect(rect, bone, true)
				canvas.draw_rect(rect, outline, false, lw)

		"pelvis":
			var bone := Color("#F0ECE4")
			_draw_ellipse(canvas, c + Vector2(-r * 0.44, -r * 0.04), r * 0.42, r * 0.52, bone, outline, lw)
			_draw_ellipse(canvas, c + Vector2(r * 0.44, -r * 0.04), r * 0.42, r * 0.52, bone, outline, lw)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.32, -r * 0.18), Vector2(r * 0.64, r * 0.36)), bone, true)
			canvas.draw_circle(c + Vector2(-r * 0.40, r * 0.06), r * 0.15, Color("#FFF6EE"))
			canvas.draw_circle(c + Vector2(r * 0.40, r * 0.06), r * 0.15, Color("#FFF6EE"))

		"muscles":
			var fill := Color("#F87171")
			_draw_ellipse(canvas, c + Vector2(0, r * 0.18), r * 0.68, r * 0.44, fill, outline, lw)
			canvas.draw_line(c + Vector2(-r * 0.48, r * 0.08), c + Vector2(-r * 0.20, -r * 0.64), fill, r * 0.34, true)
			canvas.draw_circle(c + Vector2(-r * 0.18, -r * 0.66), r * 0.20, Color("#FCA5A5"))
			canvas.draw_arc(c + Vector2(-r * 0.02, r * 0.20), r * 0.36, PI * 1.1, PI * 1.9, 12, Color("#FECACA"), lw * 0.85, true)


static func _draw_ellipse(canvas: CanvasItem, center: Vector2, rx: float, ry: float, fill: Color, stroke: Color, lw: float) -> void:
	var pts := PackedVector2Array()
	var steps := 28
	for i in steps:
		var a := float(i) * TAU / float(steps)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	canvas.draw_colored_polygon(pts, fill)
	canvas.draw_polyline(pts + PackedVector2Array([pts[0]]), stroke, lw, true)


static func _draw_cute_face(canvas: CanvasItem, c: Vector2, r: float) -> void:
	var ink := Color("#3E3247")
	canvas.draw_circle(c + Vector2(-r * 0.42, -r * 0.12), maxf(1.5, r * 0.12), ink)
	canvas.draw_circle(c + Vector2(r * 0.42, -r * 0.12), maxf(1.5, r * 0.12), ink)
	canvas.draw_arc(c + Vector2(0, r * 0.02), r * 0.30, 0.2, PI - 0.2, 10, ink, maxf(1.4, r * 0.09), true)
	canvas.draw_circle(c + Vector2(-r * 0.62, r * 0.12), maxf(1.5, r * 0.13), Color(1.0, 0.55, 0.68, 0.55))
	canvas.draw_circle(c + Vector2(r * 0.62, r * 0.12), maxf(1.5, r * 0.13), Color(1.0, 0.55, 0.68, 0.55))
