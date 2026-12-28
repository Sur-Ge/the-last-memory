extends Node

signal inventory_changed

# item_id -> count
var items: Dictionary = {}

func reset() -> void:
	items.clear()
	add_item("letter_elian", 1, true)
	add_item("forest_berry", 2, true)
	inventory_changed.emit()

func add_item(item_id: String, count: int = 1, silent: bool = false) -> void:
	if count <= 0:
		return
	items[item_id] = int(items.get(item_id, 0)) + count
	inventory_changed.emit()
	if not silent:
		var info: Dictionary = StoryData.ITEMS.get(item_id, {})
		var label: String = info.get("name", item_id)
		GameManager.notify("+%d %s" % [count, label])

func remove_item(item_id: String, count: int = 1) -> bool:
	var cur: int = int(items.get(item_id, 0))
	if cur < count:
		return false
	cur -= count
	if cur <= 0:
		items.erase(item_id)
	else:
		items[item_id] = cur
	inventory_changed.emit()
	return true

func has_item(item_id: String, count: int = 1) -> bool:
	return int(items.get(item_id, 0)) >= count

func get_count(item_id: String) -> int:
	return int(items.get(item_id, 0))

func use_item(item_id: String) -> bool:
	if not has_item(item_id):
		return false
	var info: Dictionary = StoryData.ITEMS.get(item_id, {})
	if info.get("type", "") == "document":
		DialogueManager.open_document(info.get("doc_id", item_id))
		return true
	var heal_amt: int = int(info.get("heal", 0))
	if heal_amt > 0:
		if GameManager.hp >= GameManager.max_hp:
			GameManager.notify("Health is already full.")
			return false
		remove_item(item_id, 1)
		GameManager.heal_player(heal_amt)
		AudioManager.play_sfx("heal")
		GameManager.notify("Restored %d HP" % heal_amt)
		return true
	return false

func get_best_heal_item() -> String:
	for candidate in ["memory_tonic", "forest_berry", "healing_herb"]:
		if has_item(candidate):
			return candidate
	return ""

func can_craft_tonic() -> bool:
	return get_count("healing_herb") >= 2 and get_count("forest_berry") >= 1

func craft_tonic() -> bool:
	if not can_craft_tonic():
		return false
	remove_item("healing_herb", 2)
	remove_item("forest_berry", 1)
	add_item("memory_tonic", 1)
	AudioManager.play_sfx("heal")
	return true

func serialize() -> Dictionary:
	return items.duplicate()

func deserialize(data: Dictionary) -> void:
	items = data.duplicate()
	inventory_changed.emit()
