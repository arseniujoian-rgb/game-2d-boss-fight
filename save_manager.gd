extends Node

const SLOT_COUNT = 3

var current_slot = 0
var data = {}

func _path(slot):
	return "user://save_%d.json" % slot

func slot_exists(slot):
	return FileAccess.file_exists(_path(slot))

func read_slot(slot):
	if not slot_exists(slot):
		return {}
	var f = FileAccess.open(_path(slot), FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		return parsed
	return {}

func new_data():
	return {
		"bosses_defeated": [],
		"deaths": 0,
	}

func select_slot(slot):
	current_slot = slot
	if slot_exists(slot):
		data = read_slot(slot)
		var defaults = new_data()
		for k in defaults:
			if not data.has(k):
				data[k] = defaults[k]
	else:
		data = new_data()
		save()

func save():
	if current_slot == 0:
		return
	var f = FileAccess.open(_path(current_slot), FileAccess.WRITE)
	f.store_string(JSON.stringify(data))

func delete_slot(slot):
	var d = DirAccess.open("user://")
	if d and slot_exists(slot):
		d.remove("save_%d.json" % slot)
