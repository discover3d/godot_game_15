extends Control

var UserClient = preload("res://Client/UserClient.tscn");

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass;


func _on_button_pressed():
	var host = %ConnectHost.text;
	var port = int(%ConnectPort.text);
	
	get_window().set_embedding_subwindows(false);
	var user:UserClient = UserClient.instantiate();
	user.visible = true;
	user.position = get_screen_position();
	
	user.size = Vector2(300,300);
	user.position.x -= user.size.x + 10;
	user.title = str("WebSocket CLIENT ", host, ":", port);
	
	var status = user.connectTo(host, port);
	print("ERROR: ", status);
	
	
	add_child(user);
	
	pass # Replace with function body.
