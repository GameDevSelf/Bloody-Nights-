class_name ConfigMgr
extends RefCounted
## Persistent configuration manager (Persona 3 / Silent Hill style).
## Saves/loads to user://config.cfg: Game System, Sound, Graphics, Display, Keybinds.

static var path := "user://config.cfg"

static var defaults := {
	"system": {
		"camera_speed": 1.0,
		"mouse_sensitivity": 1.0,
		"gamepad_sensitivity": 1.0,
		"toggle_mode": true,
		"reduce_shake": false,
		"difficulty": "NORMAL",
	},
	"sound": {
		"master_volume": 100,
		"bgm_volume": 80,
		"se_volume": 90,
		"voice_volume": 100,
		"sound_output": "Headphones",
		"mute": false,
	},
	"graphics": {
		"quality": "High",
		"rendering_scale": 100,
		"shadow_quality": "High",
		"brightness": 50,
		"fps_limit": 60,
		"grain_intensity": 1.0,
	},
	"display": {
		"mode": "Windowed",
		"vsync": true,
		"aspect": "Expand",
	}
}

static var _data := {}


static func load_config() -> Dictionary:
	if not _data.is_empty():
		return _data
	var cf := ConfigFile.new()
	var err := cf.load(path)
	_data = defaults.duplicate(true)
	if err == OK:
		for section in cf.get_sections():
			if not _data.has(section):
				_data[section] = {}
			for key in cf.get_section_keys(section):
				_data[section][key] = cf.get_value(section, key)
	_apply_to_engine()
	return _data


static func save_config() -> bool:
	var cf := ConfigFile.new()
	for section in _data:
		for key in _data[section]:
			cf.set_value(section, key, _data[section][key])
	_apply_to_engine()
	return cf.save(path) == OK


static func get_val(section: String, key: String, fallback = null):
	var d := load_config()
	if d.has(section) and d[section].has(key):
		return d[section][key]
	return fallback


static func set_val(section: String, key: String, val) -> void:
	load_config()
	if not _data.has(section):
		_data[section] = {}
	_data[section][key] = val
	save_config()


static func _apply_to_engine() -> void:
	var cs_tree = Engine.get_main_loop()
	if cs_tree and cs_tree.root and cs_tree.root.has_node("CameraState"):
		var cs = cs_tree.root.get_node("CameraState")
		cs.toggle_mode = get_val("system", "toggle_mode", true)
		cs.reduce_shake = get_val("system", "reduce_shake", false)
		cs.sound_on = not get_val("sound", "mute", false)
		var master: int = get_val("sound", "master_volume", 100)
		if AudioServer.get_bus_count() > 0:
			if cs.sound_on:
				AudioServer.set_bus_volume_db(0, linear_to_db(float(master) / 100.0))
			else:
				AudioServer.set_bus_volume_db(0, -80.0)

	# Engine performance optimizations
	var fps_lim: int = get_val("graphics", "fps_limit", 60)
	Engine.max_fps = fps_lim
	var vsync: bool = get_val("display", "vsync", true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
