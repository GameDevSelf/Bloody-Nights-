extends RefCounted
## Silent Hill / Persona 3 style multi-slot Save & Load system.
## Stores: stage, playtime, timestamp, location name, evidence list, battery, score.

const SLOTS := 4
const AUTOSAVE_SLOT := 0
static var path_template := "user://save_slot_%d.cfg"


static func delete_slot(slot_idx: int) -> bool:
	var abs_p := ProjectSettings.globalize_path(path_template % slot_idx)
	if FileAccess.file_exists(abs_p):
		return DirAccess.remove_absolute(abs_p) == OK
	return false


static func slot_info(slot_idx: int) -> Dictionary:
	var path := path_template % slot_idx
	var cf := ConfigFile.new()
	if cf.load(path) != OK:
		return {"exists": false, "label": "No Data"}
	return {
		"exists": true,
		"location": cf.get_value("save", "location", "Kuzunodai - Old Foundation"),
		"objective": cf.get_value("save", "objective", "Investigate the facility"),
		"date": cf.get_value("save", "date", "2026-11-29 22:13:00"),
		"playtime": cf.get_value("save", "playtime", "00:05:22"),
		"stage": int(cf.get_value("save", "stage", 1)),
		"evidence_count": int(cf.get_value("save", "evidence_count", 0)),
		"battery": float(cf.get_value("save", "battery", 100.0)),
	}


static func save_game(slot_idx: int, stage_idx: int, stats: Dictionary, battery: float, ev_list: Array = []) -> bool:
	var path := path_template % slot_idx
	var cf := ConfigFile.new()
	var dt := Time.get_datetime_dict_from_system()
	var date_str := "%04d/%02d/%02d %02d:%02d:%02d" % [dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second]
	var stage_info: Dictionary = StageData.get_stage(stage_idx)

	var ids := ev_list
	if ids.is_empty():
		var ml := Engine.get_main_loop()
		if ml and ml.root and ml.root.has_node("Evidence"):
			ids = ml.root.get_node("Evidence").collected_ids()

	cf.set_value("save", "location", stage_info.get("title", "Menara Sultan Abdul Samad"))
	cf.set_value("save", "objective", stage_info.get("subtitle", "Document the erased past"))
	cf.set_value("save", "date", date_str)
	cf.set_value("save", "playtime", RankRules.clock(stats.get("seconds", 0.0)))
	cf.set_value("save", "stage", stage_idx)
	cf.set_value("save", "evidence_list", ids)
	cf.set_value("save", "evidence_count", ids.size())
	cf.set_value("save", "battery", battery)
	cf.set_value("save", "stats", stats)
	return cf.save(path) == OK


static func load_game(slot_idx: int) -> Dictionary:
	var path := path_template % slot_idx
	var cf := ConfigFile.new()
	if cf.load(path) != OK:
		return {}
	return {
		"stage": int(cf.get_value("save", "stage", 1)),
		"evidence_list": cf.get_value("save", "evidence_list", []),
		"battery": float(cf.get_value("save", "battery", 100.0)),
		"stats": cf.get_value("save", "stats", RankRules.new_stats()),
	}
