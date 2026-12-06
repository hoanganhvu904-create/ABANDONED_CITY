extends Area3D

@export var item_id: String = "scrap"
@export var display_name: String = "Scrap"
@export var amount: int = 1

var _player_nearby: bool = false

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
    if _player_nearby and Input.is_action_just_pressed("interact"):
        var inventory := get_tree().get_first_node_in_group("inventory")
        if inventory:
            inventory.add_item(item_id, amount)
        print("Picked up: ", display_name)
        queue_free()

func _on_body_entered(body: Node3D) -> void:
    if body.is_in_group("player"):
        _player_nearby = true

func _on_body_exited(body: Node3D) -> void:
    if body.is_in_group("player"):
        _player_nearby = false
