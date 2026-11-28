extends Node
## Case file: the nine key evidence items that decide the ending.
## Autoload as Evidence. See ideas/story-and-endings.md.

signal changed(found: int, total: int)

## id -> vague hint shown while the item is missing (area and kind, not the spot).
const KEY_ITEMS := {
	"crew_photo": "A photograph from the foundation is missing",
	"capsule": "Something sealed under the foundation is missing",
	"original_photo": "The original photograph has not been recreated",
	"torn_log": "A record from the clock tower is missing",
	"clock_mechanism": "Something about the stopped clock is missing",
	"night_worker_belongings": "Something left in the clock tower is missing",
	"verdict_recording": "A recording from the tunnel is missing",
	"cell_register": "Something is hidden near the holding cells",
	"official_signature": "A signature on the foundation record is missing",
}

var _found := {}


func total() -> int:
	return KEY_ITEMS.size()


func count() -> int:
	return _found.size()


func has_item(id: String) -> bool:
	return _found.has(id)


func is_complete() -> bool:
	return count() == total()


## Returns true if the item was new. Unknown ids and repeats are ignored.
func collect(id: String) -> bool:
	if not KEY_ITEMS.has(id) or _found.has(id):
		return false
	_found[id] = true
	changed.emit(count(), total())
	return true


func missing_ids() -> Array:
	var out: Array = []
	for id in KEY_ITEMS:
		if not _found.has(id):
			out.append(id)
	return out


func missing_hints() -> Array:
	var out: Array = []
	for id in missing_ids():
		out.append(KEY_ITEMS[id])
	return out


func reset() -> void:
	_found.clear()
	changed.emit(count(), total())
