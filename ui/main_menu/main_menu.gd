extends Control

# Declare constants
const PORT: int = 3000

# Load other scenes
var main_scene: PackedScene = preload("uid://d317lvji8pgdr")

# Declare vars by references
@onready var host_button: Button = $HBoxContainer/HostButton
@onready var join_button: Button = $HBoxContainer/JoinButton

func _ready() -> void:
	# Automatically start the server in headless mode.
	if DisplayServer.get_name() == "headless":
		get_tree().change_scene_to_packed(main_scene)	

	# Access control elements and set subscriber methods to the pressed event
	host_button.pressed.connect(_on_host_pressed)
	join_button.pressed.connect(_on_join_pressed)
	# multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	
func _on_host_pressed() -> void:
	# Create a new Godot server
	var server_peer := ENetMultiplayerPeer.new()
	server_peer.create_server(PORT)
	multiplayer.multiplayer_peer = server_peer
	
	# Change to main scene
	get_tree().change_scene_to_packed(main_scene)	

func _on_join_pressed() -> void:
	# Create a new Godot client
	var client_peer := ENetMultiplayerPeer.new()
	var result = client_peer.create_client("127.0.0.1", PORT)
	print(result)
	multiplayer.multiplayer_peer = client_peer
	
	# OLD: Change to main scene
	# get_tree().change_scene_to_packed(main_scene)

func _on_connected_to_server() -> void:
	get_tree().change_scene_to_packed(main_scene)
		
