extends Node
## Điều phối chuyển màn hình mượt mà và truyền ngữ cảnh (zone_id, kết quả thử thách...).

var current_zone_id: String = "brain_zone"
var quiz_mode: String = "all"
var last_result: Dictionary = {}

var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _busy: bool = false


func _ready() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.99, 0.96, 0.94, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_layer.add_child(_fade_rect)


func go_to(scene_path: String) -> void:
	if _busy:
		return
	_busy = true
	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", 1.0, 0.14)
	tween.tween_callback(func():
		get_tree().change_scene_to_file(scene_path)
	)
	tween.tween_interval(0.03)
	tween.tween_property(_fade_rect, "color:a", 0.0, 0.18)
	tween.tween_callback(func():
		_busy = false
	)


func open_zone(zone_id: String) -> void:
	current_zone_id = zone_id
	go_to("res://screens/zone_hub.tscn")


func open_result(info: Dictionary) -> void:
	last_result = info
	go_to("res://screens/result.tscn")
