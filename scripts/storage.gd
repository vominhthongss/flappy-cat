extends Node
## Tiny persistent key/value store (replacement for the web localStorage).
## On Web exports Godot maps user:// to IndexedDB automatically.

const SAVE_PATH := "user://flappy_cat_save.cfg"
const SECTION := "save"

var _cfg := ConfigFile.new()


func _init() -> void:
	_cfg.load(SAVE_PATH) # Missing file is fine on first launch.


func get_value(key: String, default_value: Variant = null) -> Variant:
	return _cfg.get_value(SECTION, key, default_value)


func set_value(key: String, value: Variant) -> void:
	_cfg.set_value(SECTION, key, value)
	_cfg.save(SAVE_PATH)
