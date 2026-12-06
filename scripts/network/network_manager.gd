extends Node
class_name NetworkManager

signal connection_status_changed(message: String)
signal player_joined(peer_id: int)
signal player_left(peer_id: int)

const DEFAULT_PORT: int = 2456
const MAX_PLAYERS: int = 50

var peer: ENetMultiplayerPeer

func host_game(port: int = DEFAULT_PORT) -> Error:
    peer = ENetMultiplayerPeer.new()
    var result := peer.create_server(port, MAX_PLAYERS - 1)
    if result != OK:
        connection_status_changed.emit("Could not start server: %s" % error_string(result))
        return result
    multiplayer.multiplayer_peer = peer
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)
    connection_status_changed.emit("Server started. Port %d, capacity %d players." % [port, MAX_PLAYERS])
    return OK

func join_game(address: String, port: int = DEFAULT_PORT) -> Error:
    if address.strip_edges().is_empty():
        return ERR_INVALID_PARAMETER
    peer = ENetMultiplayerPeer.new()
    var result := peer.create_client(address.strip_edges(), port)
    if result != OK:
        connection_status_changed.emit("Could not connect: %s" % error_string(result))
        return result
    multiplayer.multiplayer_peer = peer
    connection_status_changed.emit("Connecting to %s:%d..." % [address, port])
    return OK

func disconnect_from_game() -> void:
    multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
    peer = null
    connection_status_changed.emit("Disconnected.")

func _on_peer_connected(id: int) -> void:
    player_joined.emit(id)
    print("Peer connected: ", id)

func _on_peer_disconnected(id: int) -> void:
    player_left.emit(id)
    print("Peer disconnected: ", id)
