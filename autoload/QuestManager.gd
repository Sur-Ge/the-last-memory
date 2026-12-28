extends Node

signal quests_updated

# quest_id -> {"step": int, "completed": bool}
var quests: Dictionary = {}

func reset() -> void:
	quests.clear()
	start_quest("q_awakening", true)
	quests_updated.emit()

func start_quest(quest_id: String, silent: bool = false) -> void:
	if quests.has(quest_id):
		return
	quests[quest_id] = {"step": 0, "completed": false}
	quests_updated.emit()
	if not silent:
		var q: Dictionary = StoryData.QUESTS.get(quest_id, {})
		GameManager.notify("New Quest: %s" % q.get("title", quest_id))

func advance_quest(quest_id: String, to_step: int) -> void:
	if not quests.has(quest_id):
		start_quest(quest_id, true)
	var entry: Dictionary = quests[quest_id]
	if entry["completed"]:
		return
	if to_step > int(entry["step"]):
		entry["step"] = to_step
		quests_updated.emit()
		var q: Dictionary = StoryData.QUESTS.get(quest_id, {})
		GameManager.notify("Quest Updated: %s" % q.get("title", quest_id))

func complete_quest(quest_id: String) -> void:
	if not quests.has(quest_id):
		start_quest(quest_id, true)
	var entry: Dictionary = quests[quest_id]
	if entry["completed"]:
		return
	entry["completed"] = true
	var q: Dictionary = StoryData.QUESTS.get(quest_id, {})
	entry["step"] = q.get("steps", []).size()
	quests_updated.emit()
	AudioManager.play_sfx("quest_complete")
	GameManager.notify("Quest Completed: %s" % q.get("title", quest_id))

func is_active(quest_id: String) -> bool:
	return quests.has(quest_id) and not bool(quests[quest_id]["completed"])

func is_completed(quest_id: String) -> bool:
	return quests.has(quest_id) and bool(quests[quest_id]["completed"])

func get_current_objective_text() -> String:
	for qid in quests.keys():
		var entry: Dictionary = quests[qid]
		if not entry["completed"]:
			var q: Dictionary = StoryData.QUESTS.get(qid, {})
			var steps: Array = q.get("steps", [])
			var idx: int = clamp(int(entry["step"]), 0, max(0, steps.size() - 1))
			if steps.size() > 0:
				return "%s: %s" % [q.get("title", ""), steps[idx]]
	return "Explore Aethelgard and uncover the Last Memory"

func serialize() -> Dictionary:
	return quests.duplicate(true)

func deserialize(data: Dictionary) -> void:
	quests = data.duplicate(true)
	quests_updated.emit()
