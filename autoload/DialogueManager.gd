extends Node

signal dialogue_started(speaker: String, portrait_path: String)
signal dialogue_node_updated(text: String, choices: Array)
signal dialogue_ended
signal document_opened(title: String, body: String)

var active_dialogue: Dictionary = {}
var current_node_id: String = ""
var is_open: bool = false

func start_npc_dialogue(npc_id: String) -> void:
	var dlg := DialogueScripts.get_npc_dialogue(npc_id, GameManager)
	if dlg.is_empty():
		return
	active_dialogue = dlg
	current_node_id = "start"
	is_open = true
	GameManager.in_menu = true
	dialogue_started.emit(dlg.get("speaker", "???"), dlg.get("portrait", ""))
	_emit_current_node()

func _emit_current_node() -> void:
	var nodes: Dictionary = active_dialogue.get("nodes", {})
	if not nodes.has(current_node_id):
		close_dialogue()
		return
	var node: Dictionary = nodes[current_node_id]
	dialogue_node_updated.emit(node.get("text", ""), node.get("choices", []))

func select_choice(index: int) -> void:
	var nodes: Dictionary = active_dialogue.get("nodes", {})
	if not nodes.has(current_node_id):
		close_dialogue()
		return
	var choices: Array = nodes[current_node_id].get("choices", [])
	if index < 0 or index >= choices.size():
		close_dialogue()
		return
	var choice: Dictionary = choices[index]
	AudioManager.play_sfx("ui_click")
	if choice.has("effects"):
		_apply_effects(choice["effects"])
	var next_id: String = str(choice.get("next", "end"))
	if next_id == "end" or next_id == "":
		close_dialogue()
	else:
		current_node_id = next_id
		_emit_current_node()

func _apply_effects(fx: Dictionary) -> void:
	if fx.has("add_item"):
		var a: Array = fx["add_item"]
		InventoryManager.add_item(str(a[0]), int(a[1]))
	if fx.has("remove_item"):
		var r: Array = fx["remove_item"]
		InventoryManager.remove_item(str(r[0]), int(r[1]))
	if fx.has("set_flag"):
		var fl: Array = fx["set_flag"]
		GameManager.set_flag(str(fl[0]), fl[1])
	if fx.has("set_flags"):
		var fdict: Dictionary = fx["set_flags"]
		for k in fdict.keys():
			GameManager.set_flag(str(k), fdict[k])
	if fx.has("start_quest"):
		QuestManager.start_quest(str(fx["start_quest"]))
	if fx.has("advance_quest"):
		var aq: Array = fx["advance_quest"]
		QuestManager.advance_quest(str(aq[0]), int(aq[1]))
	if fx.has("complete_quest"):
		QuestManager.complete_quest(str(fx["complete_quest"]))
	if fx.has("rel"):
		var rl: Array = fx["rel"]
		GameManager.add_relationship(str(rl[0]), int(rl[1]))
	if fx.has("upgrade_attack"):
		GameManager.attack_power += int(fx["upgrade_attack"])
		GameManager.notify("Echo Blade Reforged! Attack +%d" % int(fx["upgrade_attack"]))
	if fx.has("trigger_ending"):
		close_dialogue()
		GameManager.trigger_ending(str(fx["trigger_ending"]))
		return
	SaveManager.save_game()

func close_dialogue() -> void:
	is_open = false
	GameManager.in_menu = false
	active_dialogue = {}
	dialogue_ended.emit()

func open_document(doc_id: String) -> void:
	var doc: Dictionary = StoryData.DOCUMENTS.get(doc_id, {})
	if doc.is_empty():
		return
	GameManager.in_menu = true
	AudioManager.play_sfx("ui_click")
	document_opened.emit(doc.get("title", "Document"), doc.get("body", ""))
