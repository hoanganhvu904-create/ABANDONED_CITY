extends CharacterBody3D
class_name PlayerController

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.5
@export var jump_velocity: float = 6.0
@export var mouse_sensitivity: float = 0.003
@export var touch_sensitivity: float = 0.006

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var health: float = 100.0
var stamina: float = 100.0
var hunger: float = 100.0
var thirst: float = 100.0
var _touch_look_id: int = -1
var _last_touch_position: Vector2 = Vector2.ZERO

func _ready() -> void:
    add_to_group("player")
    if not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
        set_multiplayer_authority(get_multiplayer_authority())
    # In desktop testing, click the game window to capture the mouse.
    if OS.has_feature("pc"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and OS.has_feature("pc"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_camera(event.relative * mouse_sensitivity)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventScreenTouch:
        if event.pressed and _touch_look_id == -1 and event.position.x > get_viewport().get_visible_rect().size.x * 0.35:
            _touch_look_id = event.index
            _last_touch_position = event.position
        elif not event.pressed and event.index == _touch_look_id:
            _touch_look_id = -1
    elif event is InputEventScreenDrag and event.index == _touch_look_id:
        var delta: Vector2 = event.position - _last_touch_position
        _last_touch_position = event.position
        _rotate_camera(delta * touch_sensitivity)

func _rotate_camera(delta: Vector2) -> void:
    camera_pivot.rotation.y -= delta.x
    camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - delta.y, deg_to_rad(-55), deg_to_rad(35))

func _physics_process(delta: float) -> void:
    if not is_multiplayer_authority():
        return

    if not is_on_floor():
        velocity.y -= gravity * delta

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity

    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var camera_basis := camera_pivot.global_basis
    var forward := -camera_basis.z
    var right := camera_basis.x
    forward.y = 0.0
    right.y = 0.0
    forward = forward.normalized()
    right = right.normalized()
    var direction := (right * input_vector.x + forward * -input_vector.y).normalized()

    var wants_sprint := Input.is_action_pressed("sprint") and stamina > 1.0 and direction.length() > 0.1
    var speed := sprint_speed if wants_sprint else walk_speed
    if wants_sprint:
        stamina = maxf(0.0, stamina - 22.0 * delta)
    else:
        stamina = minf(100.0, stamina + 14.0 * delta)

    if direction.length() > 0.05:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        var target_angle := atan2(direction.x, direction.z)
        rotation.y = lerp_angle(rotation.y, target_angle, 10.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * 8.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * 8.0 * delta)

    move_and_slide()

func apply_damage(amount: float) -> void:
    health = clampf(health - amount, 0.0, 100.0)
    if health <= 0.0:
        print("Player down. Add respawn flow in the next milestone.")

func consume_food(food_value: float, water_value: float) -> void:
    hunger = clampf(hunger + food_value, 0.0, 100.0)
    thirst = clampf(thirst + water_value, 0.0, 100.0)
