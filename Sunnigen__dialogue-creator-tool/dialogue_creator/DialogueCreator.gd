extends Control
class_name DialogueCreator

# Data structure matching JSON format
var dialogue_data = {
	"id": "",
	"type": "story",
	"skippable": true,
	"sequences": []
}

var sequence_panels: Array[SequencePanel] = []

# UI References
@onready var dialogue_name_edit: LineEdit = $VBoxContainer/HeaderPanel/HBoxContainer/DialogueNameLineEdit
@onready var sequences_list: VBoxContainer = $VBoxContainer/SequencesContainer/SequencesScrollContainer/SequencesList
@onready var preview_text: TextEdit = $VBoxContainer/PreviewPanel/PreviewVBox/PreviewTextEdit
@onready var add_sequence_btn: Button = $VBoxContainer/SequencesContainer/AddSequenceButton
@onready var test_dialogue_btn: Button = $VBoxContainer/PreviewPanel/PreviewVBox/PreviewButtons/TestDialogueButton
@onready var show_json_btn: Button = $VBoxContainer/PreviewPanel/PreviewVBox/PreviewButtons/ShowJSONButton

func _ready():
	# Connect signals
	dialogue_name_edit.text_changed.connect(_on_dialogue_name_changed)
	add_sequence_btn.pressed.connect(_on_add_sequence_pressed)
	$VBoxContainer/HeaderPanel/HBoxContainer/LoadButton.pressed.connect(_on_load_pressed)
	$VBoxContainer/HeaderPanel/HBoxContainer/SaveButton.pressed.connect(_on_save_pressed)
	$VBoxContainer/HeaderPanel/HBoxContainer/ExportButton.pressed.connect(_on_export_pressed)
	test_dialogue_btn.pressed.connect(_on_test_dialogue_pressed)
	show_json_btn.pressed.connect(_on_show_json_pressed)
	
	# Initialize with empty dialogue
	_create_new_dialogue()

func _create_new_dialogue():
	dialogue_data = {
		"id": "new_dialogue",
		"type": "story", 
		"skippable": true,
		"sequences": []
	}
	dialogue_name_edit.text = "new_dialogue"
	_clear_sequences()
	_update_preview()

func _on_add_sequence_pressed():
	var sequence_data = {
		"speaker": "",
		"text": "",
		"portraits": []
	}
	dialogue_data.sequences.append(sequence_data)
	_create_sequence_panel(sequence_data, dialogue_data.sequences.size() - 1)
	_update_preview()

func _create_sequence_panel(sequence_data: Dictionary, index: int):
	var panel_scene = preload("res://dialogue_creator/components/SequencePanel.tscn")
	var panel = panel_scene.instantiate() as SequencePanel
	
	sequences_list.add_child(panel)
	sequence_panels.append(panel)
	
	panel.setup(sequence_data, index)
	panel.sequence_changed.connect(_on_sequence_changed)
	panel.sequence_deleted.connect(_on_sequence_deleted)

func _on_sequence_changed(index: int, sequence_data: Dictionary):
	dialogue_data.sequences[index] = sequence_data
	_update_preview()

func _on_sequence_deleted(index: int):
	dialogue_data.sequences.remove_at(index)
	_remove_sequence_panel(index)
	_reindex_panels()
	_update_preview()

func _update_preview():
	var export_data = {
		"dialogues": {
			dialogue_data.id: dialogue_data
		}
	}
	preview_text.text = JSON.stringify(export_data, "\t")

func _on_dialogue_name_changed(new_text: String):
	dialogue_data.id = new_text
	_update_preview()

func _clear_sequences():
	for panel in sequence_panels:
		if is_instance_valid(panel):
			panel.queue_free()
	sequence_panels.clear()
	for child in sequences_list.get_children():
		child.queue_free()

func _remove_sequence_panel(index: int):
	if index < sequence_panels.size():
		var panel = sequence_panels[index]
		if is_instance_valid(panel):
			panel.queue_free()
		sequence_panels.remove_at(index)

func _reindex_panels():
	for i in range(sequence_panels.size()):
		if is_instance_valid(sequence_panels[i]):
			sequence_panels[i].sequence_index = i
			sequence_panels[i].sequence_label.text = "Sequence %d" % (i + 1)

func _on_test_dialogue_pressed():
	# Test dialogue using existing DialogueManager
	if dialogue_data.sequences.is_empty():
		print("No sequences to test!")
		return
	
	# Temporarily add dialogue to DialogueManager's data
	var temp_dialogues = {
		"dialogues": {
			dialogue_data.id: dialogue_data
		}
	}
	
	# Save current DialogueManager state
	var original_data = DialogueManager.character_portrait_data.duplicate()
	
	# Load our dialogue data temporarily
	DialogueManager.character_portrait_data = temp_dialogues
	
	# Start the dialogue
	DialogueManager.start_dialogue(dialogue_data.id)
	
	# Wait for dialogue to complete, then restore original data
	await DialogueManager.dialogue_completed
	DialogueManager.character_portrait_data = original_data
	
	print("Dialogue test completed!")

func _on_show_json_pressed():
	# Toggle JSON preview visibility
	if preview_text.visible:
		preview_text.visible = false
		show_json_btn.text = "Show JSON"
	else:
		preview_text.visible = true
		show_json_btn.text = "Hide JSON"
		_update_preview()

func export_to_json() -> String:
	var export_data = {
		"dialogues": {
			dialogue_data.id: dialogue_data
		}
	}
	return JSON.stringify(export_data, "\t")

func _on_save_pressed():
	# Save to current project - simpler than export
	var file_path = "res://game_core/data/dialogue/" + dialogue_data.id + ".json"
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		file.store_string(export_to_json())
		file.close()
		print("Dialogue saved to: ", file_path)
	else:
		print("Failed to save dialogue")

func _on_export_pressed():
	var json_content = export_to_json()
	
	# Save to file
	var file_dialog = FileDialog.new()
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog.add_filter("*.json", "JSON Files")
	
	# Set absolute path to dialogue directory
	var dialogue_dir = ProjectSettings.globalize_path("res://game_core/data/dialogue/")
	file_dialog.current_dir = dialogue_dir
	file_dialog.current_file = dialogue_data.id + ".json"
	
	add_child(file_dialog)
	file_dialog.file_selected.connect(_on_export_file_selected)
	file_dialog.popup_centered(Vector2i(800, 600))

func _on_export_file_selected(path: String):
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(export_to_json())
		file.close()
		print("Dialogue exported to: ", path)
	else:
		print("Failed to export dialogue")

func _on_load_pressed():
	var file_dialog = FileDialog.new()
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.add_filter("*.json", "JSON Files")
	
	# Set absolute path to dialogue directory
	var dialogue_dir = ProjectSettings.globalize_path("res://game_core/data/dialogue/")
	file_dialog.current_dir = dialogue_dir
	
	add_child(file_dialog)
	file_dialog.file_selected.connect(_on_load_file_selected)
	file_dialog.popup_centered(Vector2i(800, 600))

func _on_load_file_selected(path: String):
	# Clean up file dialog first to avoid window conflicts
	await _cleanup_file_dialogs()
	
	var file = FileAccess.open(path, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			var data = json.data
			if data.has("dialogues"):
				var dialogue_keys = data["dialogues"].keys()
				if dialogue_keys.size() == 1:
					# Single dialogue - load directly
					_load_dialogue_data(data["dialogues"][dialogue_keys[0]])
				else:
					# Multiple dialogues - show selection dialog
					_show_dialogue_selection_dialog(data["dialogues"])
		else:
			print("Failed to parse JSON file")
	else:
		print("Failed to load dialogue file")

func _cleanup_file_dialogs():
	# Remove any existing FileDialog instances to prevent window conflicts
	for child in get_children():
		if child is FileDialog:
			child.hide()  # Hide immediately
			child.queue_free()  # Then queue for deletion
	
	# Wait a frame to ensure cleanup completes
	await get_tree().process_frame

func _show_dialogue_selection_dialog(dialogues: Dictionary):
	var dialog_scene = preload("res://dialogue_creator/components/DialogueSelectionDialog.tscn")
	var dialog = dialog_scene.instantiate() as DialogueSelectionDialog
	
	add_child(dialog)
	dialog.setup_dialogues(dialogues)
	dialog.dialogue_selected.connect(_on_dialogue_selected)
	dialog.popup_centered()

func _on_dialogue_selected(dialogue_data: Dictionary):
	_load_dialogue_data(dialogue_data)

func _load_dialogue_data(data: Dictionary):
	dialogue_data = data
	dialogue_name_edit.text = data.get("id", "")
	
	_clear_sequences()
	
	var sequences = data.get("sequences", [])
	for i in range(sequences.size()):
		_create_sequence_panel(sequences[i], i)
	
	_update_preview()
