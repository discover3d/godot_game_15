extends AcceptDialog
class_name DialogueSelectionDialog

signal dialogue_selected(dialogue_data: Dictionary)

var dialogues_data: Dictionary = {}

# UI References
@onready var dialogue_list: ItemList = $VBoxContainer/DialogueList
@onready var load_button: Button = $VBoxContainer/ButtonContainer/LoadButton
@onready var cancel_button: Button = $VBoxContainer/ButtonContainer/CancelButton

func _ready():
	# Connect signals
	load_button.pressed.connect(_on_load_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)
	dialogue_list.item_selected.connect(_on_item_selected)
	dialogue_list.item_activated.connect(_on_item_activated)  # Double-click to load

func setup_dialogues(dialogues: Dictionary):
	dialogues_data = dialogues
	dialogue_list.clear()
	
	# Populate the list with dialogue IDs
	var dialogue_keys = dialogues.keys()
	dialogue_keys.sort()  # Sort alphabetically for better UX
	
	for dialogue_id in dialogue_keys:
		var dialogue_data = dialogues[dialogue_id]
		var display_text = dialogue_id
		
		# Add some extra info if available
		if dialogue_data.has("type"):
			display_text += " (" + dialogue_data["type"] + ")"
		
		dialogue_list.add_item(display_text)
		dialogue_list.set_item_metadata(dialogue_list.get_item_count() - 1, dialogue_id)
	
	# Select first item by default
	if dialogue_list.get_item_count() > 0:
		dialogue_list.select(0)
		_update_load_button_state()

func _on_item_selected(index: int):
	_update_load_button_state()

func _on_item_activated(index: int):
	# Double-click to load immediately
	_load_selected_dialogue()

func _on_load_pressed():
	_load_selected_dialogue()

func _on_cancel_pressed():
	hide()

func _load_selected_dialogue():
	var selected_items = dialogue_list.get_selected_items()
	if selected_items.size() > 0:
		var selected_index = selected_items[0]
		var dialogue_id = dialogue_list.get_item_metadata(selected_index)
		var dialogue_data = dialogues_data[dialogue_id]
		
		dialogue_selected.emit(dialogue_data)
		hide()

func _update_load_button_state():
	var has_selection = dialogue_list.get_selected_items().size() > 0
	load_button.disabled = not has_selection