extends Node
## Quản lý lưu trữ tiến trình ngoại tuyến bằng JSON (user://inside_me_save.json).

signal progress_changed

const SAVE_PATH := "user://inside_me_save.json"

var data: Dictionary = {}


func _ready() -> void:
	load_game()


func _default_data() -> Dictionary:
	return {
		"player_name": "Nhà khám phá tí hon",
		"total_score": 0,
		"unlocked_zones": ["brain_zone"],
		"completed_zones": [],
		"zone_scores": {
			"brain_zone": 0,
			"oxygen_world": 0,
			"food_factory": 0,
			"filter_station": 0,
			"movement_world": 0,
		},
		"zone_tasks": {
			"brain_zone": {"puzzle": false, "detective": false, "process": false, "quiz": false},
			"oxygen_world": {"puzzle": false, "detective": false, "process": false, "quiz": false},
			"food_factory": {"puzzle": false, "detective": false, "process": false, "quiz": false},
			"filter_station": {"puzzle": false, "detective": false, "process": false, "quiz": false},
			"movement_world": {"puzzle": false, "detective": false, "process": false, "quiz": false},
		},
		"discovered_organs": [],
		"correct_quiz_count": 0,
		"quiz_history": {},
		"badges": [],
		"game_completed_bonus": false,
		"settings": {
			"sfx_volume": 0.85,
			"muted": false,
		},
	}


func load_game() -> void:
	data = _default_data()
	if not FileAccess.file_exists(SAVE_PATH):
		save_game()
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) == TYPE_DICTIONARY:
		_merge_defaults(data, parsed)


func _merge_defaults(target: Dictionary, source: Dictionary) -> void:
	for k in source.keys():
		if target.has(k) and typeof(target[k]) == TYPE_DICTIONARY and typeof(source[k]) == TYPE_DICTIONARY:
			_merge_defaults(target[k], source[k])
		else:
			target[k] = source[k]


func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


func reset_progress() -> void:
	var prev_settings: Dictionary = data.get("settings", {"sfx_volume": 0.85, "muted": false}).duplicate()
	var prev_name: String = str(data.get("player_name", "Nhà khám phá tí hon"))
	data = _default_data()
	data["settings"] = prev_settings
	data["player_name"] = prev_name
	save_game()
	progress_changed.emit()


func get_score() -> int:
	return int(data.get("total_score", 0))


func get_player_name() -> String:
	return str(data.get("player_name", "Nhà khám phá tí hon"))


func set_player_name(new_name: String) -> void:
	var trimmed := new_name.strip_edges()
	if trimmed.is_empty():
		trimmed = "Nhà khám phá tí hon"
	data["player_name"] = trimmed
	save_game()
	progress_changed.emit()


func add_score(amount: int, zone_id: String = "") -> void:
	if amount <= 0:
		return
	data["total_score"] = int(data.get("total_score", 0)) + amount
	if not zone_id.is_empty() and data["zone_scores"].has(zone_id):
		data["zone_scores"][zone_id] = int(data["zone_scores"][zone_id]) + amount
	_check_achievements()
	save_game()
	progress_changed.emit()


func is_zone_unlocked(zone_id: String) -> bool:
	return zone_id in data.get("unlocked_zones", [])


func is_zone_completed(zone_id: String) -> bool:
	return zone_id in data.get("completed_zones", [])


func is_organ_visible_on_body(organ_id: String) -> bool:
	if organ_id in data.get("discovered_organs", []):
		return true
	if GameData.ORGANS.has(organ_id):
		return is_zone_completed(GameData.ORGANS[organ_id]["zone"])
	return false


func is_organ_discovered(organ_id: String) -> bool:
	return organ_id in data.get("discovered_organs", [])


func discover_organ(organ_id: String) -> bool:
	if not GameData.ORGANS.has(organ_id):
		return false
	if organ_id in data["discovered_organs"]:
		return false
	data["discovered_organs"].append(organ_id)
	_check_achievements()
	save_game()
	progress_changed.emit()
	return true


func is_task_done(zone_id: String, task_key: String) -> bool:
	if data["zone_tasks"].has(zone_id):
		return bool(data["zone_tasks"][zone_id].get(task_key, false))
	return false


func get_zone_task_progress(zone_id: String) -> int:
	var count := 0
	if data["zone_tasks"].has(zone_id):
		for k in ["puzzle", "detective", "process", "quiz"]:
			if bool(data["zone_tasks"][zone_id].get(k, false)):
				count += 1
	return count


## Đánh dấu hoàn thành 1 nhiệm vụ trong khu vực.
## Trả về Dictionary thông tin phần thưởng mới (nếu khu vực vừa hoàn thành).
func mark_task_done(zone_id: String, task_key: String) -> Dictionary:
	var reward_info := {
		"zone_just_completed": false,
		"game_just_completed": false,
		"new_badges": [],
		"unlocked_next_zone": "",
	}
	if not data["zone_tasks"].has(zone_id):
		return reward_info

	var badges_before: Array = data["badges"].duplicate()
	data["zone_tasks"][zone_id][task_key] = true

	# Kiểm tra xem khu vực đã hoàn thành đủ 4 nhiệm vụ chưa
	if get_zone_task_progress(zone_id) >= 4 and not is_zone_completed(zone_id):
		data["completed_zones"].append(zone_id)
		reward_info["zone_just_completed"] = true
		data["total_score"] = int(data["total_score"]) + GameData.SCORE_ZONE_COMPLETE
		data["zone_scores"][zone_id] = int(data["zone_scores"].get(zone_id, 0)) + GameData.SCORE_ZONE_COMPLETE

		# Tự động bổ sung tất cả cơ quan của khu vực vào danh sách đã khám phá
		for oid in GameData.get_organs_in_zone(zone_id):
			if not (oid in data["discovered_organs"]):
				data["discovered_organs"].append(oid)

		# Mở khóa khu vực kế tiếp
		var idx := GameData.ZONE_ORDER.find(zone_id)
		if idx >= 0 and idx + 1 < GameData.ZONE_ORDER.size():
			var next_zid: String = GameData.ZONE_ORDER[idx + 1]
			if not (next_zid in data["unlocked_zones"]):
				data["unlocked_zones"].append(next_zid)
				reward_info["unlocked_next_zone"] = next_zid

		# Kiểm tra hoàn thành toàn bộ 5 khu vực
		if data["completed_zones"].size() >= GameData.ZONE_ORDER.size() and not bool(data.get("game_completed_bonus", false)):
			data["game_completed_bonus"] = true
			data["total_score"] = int(data["total_score"]) + GameData.SCORE_GAME_COMPLETE
			reward_info["game_just_completed"] = true

	_check_achievements()
	for b in data["badges"]:
		if not (b in badges_before):
			reward_info["new_badges"].append(b)

	save_game()
	progress_changed.emit()
	return reward_info


func record_quiz_correct(amount: int = 1) -> void:
	data["correct_quiz_count"] = int(data.get("correct_quiz_count", 0)) + amount
	_check_achievements()
	save_game()


func get_correct_quiz_count() -> int:
	return int(data.get("correct_quiz_count", 0))


func save_quiz_history(zone_id: String, correct: int, total: int, wrong_indices: Array) -> void:
	if not data.has("quiz_history") or typeof(data["quiz_history"]) != TYPE_DICTIONARY:
		data["quiz_history"] = {}
	var pct: int = int(round(100.0 * float(correct) / float(max(total, 1))))
	data["quiz_history"][zone_id] = {
		"correct": correct,
		"total": total,
		"pct": pct,
		"wrong_indices": wrong_indices.duplicate(),
	}
	save_game()


func get_quiz_history(zone_id: String) -> Dictionary:
	if data.has("quiz_history") and typeof(data["quiz_history"]) == TYPE_DICTIONARY:
		if data["quiz_history"].has(zone_id):
			return data["quiz_history"][zone_id]
	return {}


func has_badge(badge_id: String) -> bool:
	return badge_id in data.get("badges", [])


func _grant_badge(badge_id: String) -> void:
	if not (badge_id in data["badges"]):
		data["badges"].append(badge_id)


func _check_achievements() -> void:
	if data["completed_zones"].size() >= 1:
		_grant_badge("first_zone")

	if data["discovered_organs"].size() >= GameData.get_total_organ_count():
		_grant_badge("all_organs")

	var all_puzzles := true
	for zid in GameData.ZONE_ORDER:
		if not is_task_done(zid, "puzzle"):
			all_puzzles = false
			break
	if all_puzzles:
		_grant_badge("puzzle_master")

	if get_correct_quiz_count() >= 20:
		_grant_badge("quiz_scholar")

	if data["completed_zones"].size() >= GameData.ZONE_ORDER.size():
		_grant_badge("complete_body")


func get_sfx_volume() -> float:
	return float(data["settings"].get("sfx_volume", 0.85))


func is_muted() -> bool:
	return bool(data["settings"].get("muted", false))


func set_audio_settings(volume: float, muted: bool) -> void:
	data["settings"]["sfx_volume"] = clampf(volume, 0.0, 1.0)
	data["settings"]["muted"] = muted
	save_game()
	progress_changed.emit()
