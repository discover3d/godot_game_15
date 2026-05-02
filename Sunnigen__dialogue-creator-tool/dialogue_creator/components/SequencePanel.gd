extends Panel
class_name SequencePanel

signal sequence_changed(index: int, sequence_data: Dictionary)
signal sequence_deleted(index: int)

var sequence_index: int = 0
var sequence_data: Dictionary = {}

# Available characters (loaded from portrait assets)
var available_characters: Array[String] = []

# Character mapping: JSON character IDs → actual portrait filenames
var character_mapping = {
	"village_elder": "villager old man",
	"random_hero": "villager young man",
	"villager_young_man": "villager young man",
	"bandit_leader": "soldier red",  # Map bandit_leader to soldier red portrait
	"eirika": "eirika",
	"ephraim": "ephraim", 
	"Seth": "Seth",
	"natasha": "Natasha",
	"vanessa": "Vanessa"
}

# Reverse mapping: portrait filenames → JSON character IDs
var reverse_character_mapping = {}

# UI References
@onready var sequence_label: Label = $VBoxContainer/HeaderContainer/SequenceLabel
@onready var delete_button: Button = $VBoxContainer/HeaderContainer/DeleteButton
@onready var speaker_edit: LineEdit = $VBoxContainer/ContentContainer/LeftPanel/SpeakerContainer/SpeakerLineEdit
@onready var text_edit: TextEdit = $VBoxContainer/ContentContainer/LeftPanel/TextContainer/TextEdit
@onready var portraits_list: VBoxContainer = $VBoxContainer/ContentContainer/RightPanel/ScrollContainer/PortraitsList
@onready var add_portrait_btn: Button = $VBoxContainer/ContentContainer/RightPanel/AddPortraitButton

func _ready():
	_load_available_characters()
	_build_reverse_mapping()
	
	# Connect signals
	delete_button.pressed.connect(_on_delete_pressed)
	speaker_edit.text_changed.connect(_on_speaker_changed)
	text_edit.text_changed.connect(_on_text_changed)
	add_portrait_btn.pressed.connect(_on_add_portrait_pressed)

func setup(data: Dictionary, index: int):
	sequence_index = index
	sequence_data = data
	
	sequence_label.text = "Sequence %d" % (index + 1)
	speaker_edit.text = data.get("speaker", "")
	text_edit.text = data.get("text", "")
	
	# Handle both single portrait and multi-portrait formats
	var portraits = []
	if data.has("portraits"):
		portraits = data.get("portraits", [])
	elif data.has("portrait"):
		portraits = [data.get("portrait", {})]
	
	# Create portrait editors
	for i in range(portraits.size()):
		_create_portrait_editor(portraits[i], i)

func _load_available_characters():
	# Clear any existing characters
	available_characters.clear()
	
	# Scan portrait assets directory
	var dir = DirAccess.open("res://game_core/assets/portraits/talking_frames/")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			# Skip directories and only process PNG files
			if not dir.current_is_dir() and file_name.ends_with(".png"):
				var character_id = file_name.get_basename()
				available_characters.append(character_id)
			file_name = dir.get_next()
		dir.list_dir_end()
	
	available_characters.sort()
	print("DEBUG: Loaded ", available_characters.size(), " characters: ", available_characters)

func _build_reverse_mapping():
	# Build reverse mapping for converting portrait filenames back to JSON character IDs
	reverse_character_mapping.clear()
	for json_id in character_mapping.keys():
		var portrait_name = character_mapping[json_id]
		reverse_character_mapping[portrait_name] = json_id

func _on_speaker_changed(new_text: String):
	sequence_data["speaker"] = new_text
	sequence_changed.emit(sequence_index, sequence_data)

func _on_text_changed():
	sequence_data["text"] = text_edit.text
	sequence_changed.emit(sequence_index, sequence_data)

func _on_add_portrait_pressed():
	var portrait_data = {
		"character": "",
		"emotion": "neutral",
		"position": "left"
	}
	
	if not sequence_data.has("portraits"):
		sequence_data["portraits"] = []
	
	sequence_data["portraits"].append(portrait_data)
	_create_portrait_editor(portrait_data, sequence_data["portraits"].size() - 1)
	sequence_changed.emit(sequence_index, sequence_data)

func _create_portrait_editor(portrait_data: Dictionary, portrait_index: int):
	# Ensure characters are loaded before creating dropdown
	if available_characters.is_empty():
		print("WARNING: available_characters is empty, reloading...")
		_load_available_characters()
		_build_reverse_mapping()
	
	# Create portrait editor UI
	var portrait_container = HBoxContainer.new()
	portraits_list.add_child(portrait_container)
	
	# Character dropdown
	var character_option = OptionButton.new()
	character_option.add_item("Select Character")
	for character in available_characters:
		character_option.add_item(character)
	
	print("DEBUG: Created dropdown with ", character_option.get_item_count(), " items for ", available_characters.size(), " characters")
	
	if portrait_data.get("character", "") != "":
		var json_character = portrait_data["character"]
		var portrait_name = character_mapping.get(json_character, json_character)  # Use mapping or fallback to original
		var char_index = available_characters.find(portrait_name)
		if char_index >= 0:
			character_option.selected = char_index + 1
	
	# Emotion dropdown
	var emotion_option = OptionButton.new()
	emotion_option.add_item("neutral")
	emotion_option.add_item("determined")
	emotion_option.add_item("worried")
	emotion_option.add_item("angry")
	emotion_option.add_item("happy")
	emotion_option.add_item("sad")
	emotion_option.add_item("serious")
	emotion_option.add_item("curious")
	
	var emotions = ["neutral", "determined", "worried", "angry", "happy", "sad", "serious", "curious"]
	var emotion_index = emotions.find(portrait_data.get("emotion", "neutral"))
	if emotion_index >= 0:
		emotion_option.selected = emotion_index
	
	# Position dropdown
	var position_option = OptionButton.new()
	position_option.add_item("left")
	position_option.add_item("center_left") 
	position_option.add_item("center")
	position_option.add_item("center_right")
	position_option.add_item("right")
	
	var positions = ["left", "center_left", "center", "center_right", "right"]
	var pos_index = positions.find(portrait_data.get("position", "left"))
	if pos_index >= 0:
		position_option.selected = pos_index
	
	# Delete button
	var delete_portrait_btn = Button.new()
	delete_portrait_btn.text = "X"
	
	portrait_container.add_child(character_option)
	portrait_container.add_child(emotion_option)
	portrait_container.add_child(position_option)
	portrait_container.add_child(delete_portrait_btn)
	
	# Connect signals
	character_option.item_selected.connect(_on_portrait_character_changed.bind(portrait_index))
	emotion_option.item_selected.connect(_on_portrait_emotion_changed.bind(portrait_index))
	position_option.item_selected.connect(_on_portrait_position_changed.bind(portrait_index))
	delete_portrait_btn.pressed.connect(_on_portrait_deleted.bind(portrait_index, portrait_container))

func _on_portrait_character_changed(portrait_index: int, item_index: int):
	print("DEBUG: Character selection - item_index: ", item_index, ", available_characters.size(): ", available_characters.size())
	
	# Extra safety: ensure characters are loaded
	if available_characters.is_empty():
		print("ERROR: available_characters is empty during selection!")
		_load_available_characters()
		_build_reverse_mapping()
	
	# Validate portrait_index
	if portrait_index < 0 or portrait_index >= sequence_data.get("portraits", []).size():
		print("ERROR: Invalid portrait_index: ", portrait_index)
		return
	
	# Validate item_index bounds with extra safety margin
	if item_index > 0 and item_index <= available_characters.size() and (item_index - 1) < available_characters.size():
		var selected_portrait_name = available_characters[item_index - 1]
		print("DEBUG: Selected character: ", selected_portrait_name)
		var json_character = reverse_character_mapping.get(selected_portrait_name, selected_portrait_name)  # Use reverse mapping or fallback
		sequence_data["portraits"][portrait_index]["character"] = json_character
	else:
		if item_index > 0:
			print("ERROR: Character selection out of bounds - item_index: ", item_index, ", available_characters.size(): ", available_characters.size())
			print("ERROR: available_characters: ", available_characters)
		sequence_data["portraits"][portrait_index]["character"] = ""
	sequence_changed.emit(sequence_index, sequence_data)

func _on_portrait_emotion_changed(portrait_index: int, item_index: int):
	var emotions = ["neutral", "determined", "worried", "angry", "happy", "sad", "serious", "curious"]
	sequence_data["portraits"][portrait_index]["emotion"] = emotions[item_index]
	sequence_changed.emit(sequence_index, sequence_data)

func _on_portrait_position_changed(portrait_index: int, item_index: int):
	var positions = ["left", "center_left", "center", "center_right", "right"]
	sequence_data["portraits"][portrait_index]["position"] = positions[item_index]
	sequence_changed.emit(sequence_index, sequence_data)

func _on_portrait_deleted(portrait_index: int, container: Node):
	sequence_data["portraits"].remove_at(portrait_index)
	container.queue_free()
	sequence_changed.emit(sequence_index, sequence_data)
	
	# Recreate all portrait editors to fix indices
	_recreate_portrait_editors()

func _recreate_portrait_editors():
	# Clear existing portrait editors
	for child in portraits_list.get_children():
		child.queue_free()
	
	# Recreate all portrait editors with correct indices
	var portraits = sequence_data.get("portraits", [])
	for i in range(portraits.size()):
		_create_portrait_editor(portraits[i], i)

func _on_delete_pressed():
	sequence_deleted.emit(sequence_index)
