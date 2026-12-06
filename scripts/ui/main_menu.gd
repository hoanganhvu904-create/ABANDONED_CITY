extends Control

@export var game_scene: PackedScene

func _on_play_pressed() -> void:
    if game_scene:
        get_tree().change_scene_to_packed(game_scene)
    else:
        get_tree().change_scene_to_file("res://scenes/main/Main.tscn")
