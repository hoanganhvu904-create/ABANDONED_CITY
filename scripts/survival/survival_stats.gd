extends Node

@export var hunger_drain_per_minute: float = 1.2
@export var thirst_drain_per_minute: float = 2.0
@export var starvation_damage_per_second: float = 1.0

var player: PlayerController

func _ready() -> void:
    player = get_tree().get_first_node_in_group("player") as PlayerController

func _process(delta: float) -> void:
    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player") as PlayerController
        return
    player.hunger = maxf(0.0, player.hunger - hunger_drain_per_minute / 60.0 * delta)
    player.thirst = maxf(0.0, player.thirst - thirst_drain_per_minute / 60.0 * delta)
    if player.hunger <= 0.0 or player.thirst <= 0.0:
        player.apply_damage(starvation_damage_per_second * delta)
