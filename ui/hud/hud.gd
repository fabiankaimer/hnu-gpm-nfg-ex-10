extends Control

@onready var ping: RichTextLabel = $VBoxContainer/HBoxContainer/Ping
@onready var jitter: RichTextLabel = $VBoxContainer/HBoxContainer2/Jitter
@onready var packet_loss: RichTextLabel = $VBoxContainer/HBoxContainer3/PacketLoss
@onready var lag: RichTextLabel = $VBoxContainer/HBoxContainer4/Lag
@onready var lct: RichTextLabel = $VBoxContainer/HBoxContainer5/LCT

const peer_id := 1  # Server-ID
const ping_update_interval := 0.2  # in Sekunden
var time_acc := 0.0
var loop_cycle_ms := 0.0
var packet_peer: ENetPacketPeer

func _ready() -> void:
	var peer := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	packet_peer = peer.get_peer(peer_id) as ENetPacketPeer
	
func _process(delta):
	# Calculate loop cycle time
	calculate_loop_cycle_time()
	
	# Refresh display values
	time_acc += delta
	if time_acc >= ping_update_interval:
		time_acc = 0.0
		update_stats()
		
func calculate_loop_cycle_time():
	var t0 = Time.get_ticks_usec()        # Startzeit in Mikrosekunden
	multiplayer.poll()                    # Netzwerk-Pakete verarbeiten
	var t1 = Time.get_ticks_usec()        # Endzeit
	loop_cycle_ms = (t1 - t0) / 1000.0   # µs → ms
	
func update_stats():
	if packet_peer:
		# Get and calculate values
		var ping_ms		= packet_peer.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)
		var jitter_ms	= packet_peer.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME_VARIANCE)
		var loss_pct	= (packet_peer.get_statistic(ENetPacketPeer.PEER_PACKET_LOSS) / ENetPacketPeer.PACKET_LOSS_SCALE) * 100.0
		var lag_ms		= ping_ms / 2.0
				
		# Display and update values
		ping.text = str(ping_ms) + " ms"
		jitter.text = str(jitter_ms) + " ms"
		packet_loss.text = str(loss_pct) + " %"
		lag.text = str(lag_ms) + " ms"
		lct.text = str(loop_cycle_ms) + " ms"	
