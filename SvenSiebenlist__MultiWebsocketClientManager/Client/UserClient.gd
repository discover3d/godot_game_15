class_name UserClient
extends Window

var _USER = preload("res://Client/User/User.tscn");
var socket = WebSocketMultiplayerPeer.new();

# Called when the node enters the scene tree for the first time.
func _ready():
	socket.connect("peer_connected", Callable(self, "_on_peer_connected"));
	socket.connect("peer_disconnected", Callable(self, "_on_peer_disconnected"));
	pass # Replace with function body.

func handleProcess(obj):
	print("GOT: ", obj);
	
	match obj.action:
		"UPDATE_USER":
			for user in obj.data:
				var _user = _USER.instantiate();
				_user.position = Vector2(user.position.x, user.position.y);
				_user.modulate = Color(user.color.r, user.color.g, user.color.b, user.color.a);
				%MiniMap.add_child(_user);
			pass;
		
		_:
			pass;
	
	return true;


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	socket.poll();
	
	var packets = socket.get_available_packet_count();
	if(packets):
		var raw = socket.get_packet();
		var text = raw.get_string_from_utf8();
		var obj = JSON.parse_string(text);
		
		var result = handleProcess(obj);
		pass;


func connectTo(host: String, port: int, tls_options = null):
	var status = socket.create_client(str("ws://", host, ":", port), tls_options); # somehow I can't see if I am connected or not :(
	return status;
	
func _on_peer_connected(peerId):
	print("Peer Connected");
	
func _on_peer_disconnected(peerId):
	print("Peer DisConnected");
