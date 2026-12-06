extends CanvasLayer

class ABVirtualJoystick extends Control:
    signal moved(direction: Vector2)

    var finger_id: int = -1
    var knob: Vector2 = Vector2.ZERO
    var radius: float = 65.0

    func _ready() -> void:
        custom_minimum_size = Vector2(160, 160)
        mouse_filter = Control.MOUSE_FILTER_STOP
        queue_redraw()

    func _input(event: InputEvent) -> void:
        if event is InputEventScreenTouch:
            var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position

            if event.pressed and finger_id == -1:
                if Rect2(Vector2.ZERO, size).has_point(local_pos):
                    finger_id = event.index
                    _update_knob(local_pos)
                    get_viewport().set_input_as_handled()

            elif not event.pressed and event.index == finger_id:
                finger_id = -1
                knob = Vector2.ZERO
                moved.emit(Vector2.ZERO)
                queue_redraw()
                get_viewport().set_input_as_handled()

        elif event is InputEventScreenDrag and event.index == finger_id:
            var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
            _update_knob(local_pos)
            get_viewport().set_input_as_handled()

    func _update_knob(pos: Vector2) -> void:
        var center := size / 2.0
        var offset := pos - center
        if offset.length() > radius:
            offset = offset.normalized() * radius
        knob = offset
        moved.emit(knob / radius)
        queue_redraw()

    func _draw() -> void:
        var center := size / 2.0
        draw_circle(center, radius + 9.0, Color(0.05, 0.08, 0.10, 0.48))
        draw_arc(center, radius, 0.0, TAU, 64, Color(0.4, 0.85, 0.9, 0.8), 3.0)
        draw_circle(center + knob, 27.0, Color(0.2, 0.85, 0.95, 0.85))
        draw_arc(center + knob, 27.0, 0.0, TAU, 48, Color.WHITE, 2.0)

@onready var status_label: Label = $Panel/VBox/Status
@onready var health_bar: ProgressBar = $Panel/VBox/Health
@onready var stamina_bar: ProgressBar = $Panel/VBox/Stamina
@onready var inventory_label: Label = $Panel/VBox/Inventory

var player: PlayerController

func _ready() -> void:
    player = get_tree().get_first_node_in_group("player") as PlayerController
    _make_touch_buttons()
    _refresh_inventory()

func _process(_delta: float) -> void:
    if is_instance_valid(player):
        health_bar.value = player.health
        stamina_bar.value = player.stamina
        status_label.text = "HP %d   STAMINA %d   HUNGER %d   THIRST %d" % [
            int(player.health), int(player.stamina),
            int(player.hunger), int(player.thirst)
        ]

func _refresh_inventory() -> void:
    var inventory := get_tree().get_first_node_in_group("inventory")
    if inventory:
        inventory_label.text = "BAG: " + str(inventory.items)

func _make_touch_buttons() -> void:
    var controls := $TouchControls

    var joystick := ABVirtualJoystick.new()
    joystick.name = "VirtualJoystick"
    joystick.anchor_left = 0.0
    joystick.anchor_right = 0.0
    joystick.anchor_top = 1.0
    joystick.anchor_bottom = 1.0
    joystick.position = Vector2(35, -195)
    joystick.size = Vector2(160, 160)
    joystick.moved.connect(_on_joystick_moved)
    controls.add_child(joystick)

    _add_action_button(controls, "RUN", Vector2(-190, -115), "sprint")
    _add_action_button(controls, "USE", Vector2(-100, -65), "interact")
    _add_action_button(controls, "JUMP", Vector2(-100, -145), "jump")

func _on_joystick_moved(direction: Vector2) -> void:
    _set_action_strength("move_right", maxf(direction.x, 0.0))
    _set_action_strength("move_left", maxf(-direction.x, 0.0))
    _set_action_strength("move_back", maxf(direction.y, 0.0))
    _set_action_strength("move_forward", maxf(-direction.y, 0.0))

func _set_action_strength(action: String, strength: float) -> void:
    if strength > 0.01:
        Input.action_press(action, strength)
    else:
        Input.action_release(action)

func _add_action_button(parent: Control, caption: String, offset: Vector2, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(72, 64)
    button.anchor_left = 1.0
    button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    button.modulate = Color(1, 1, 1, 0.78)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    parent.add_child(button)
