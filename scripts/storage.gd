extends Node
## Autoload Store : sauvegarde locale des scores et de la progression.
## localStorage sur le web (JavaScriptBridge), fichier user:// sur desktop.

const KEY_SCORES := "mathsworld6_scores"
const KEY_UNLOCKED := "mathsworld6_unlocked"


func get_scores() -> Dictionary:
	var txt := _read(KEY_SCORES, "{}")
	var data = JSON.parse_string(txt)
	return data if data is Dictionary else {}


func get_best(level_index: int) -> int:
	var scores := get_scores()
	return int(scores.get("level_%d" % (level_index + 1), 0))


func save_score(level_index: int, value: int) -> void:
	var scores := get_scores()
	var key := "level_%d" % (level_index + 1)
	if value > int(scores.get(key, 0)):
		scores[key] = value
		_write(KEY_SCORES, JSON.stringify(scores))


func get_unlocked() -> int:
	return maxi(1, int(_read(KEY_UNLOCKED, "1")))


func unlock_next(level_index: int, total: int) -> void:
	var unlocked := get_unlocked()
	if level_index + 2 > unlocked:
		_write(KEY_UNLOCKED, str(mini(level_index + 2, total)))


func _read(key: String, fallback: String) -> String:
	if OS.has_feature("web"):
		var v = JavaScriptBridge.eval(
			"localStorage.getItem('%s') || '%s'" % [key, fallback])
		return str(v) if v != null else fallback
	var path := "user://%s.txt" % key
	if FileAccess.file_exists(path):
		return FileAccess.get_file_as_string(path)
	return fallback


func _write(key: String, value: String) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("localStorage.setItem('%s', %s)" % [key, JSON.stringify(value)])
	else:
		var f := FileAccess.open("user://%s.txt" % key, FileAccess.WRITE)
		if f:
			f.store_string(value)
