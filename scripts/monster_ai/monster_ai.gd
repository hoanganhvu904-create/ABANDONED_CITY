extends CharacterBody3D
class_name MonsterAI

enum State { PATROL, INVESTIGATE, CHASE, ATTACK }

@export var patrol_speed: float = 1.8
@export var chase_speed: float = 4.0
@export var detection_range: float = 16.0
@export var attack_range: float = 1.6
@export var attack_damage: float = 12.0
@export var attack_cooldown: float = 1.4

var state: State = State.PATROL
var target: Node3D
var _attack_timer: float = 0.0
var _patrol_target: Vector3

func _ready() -> void:
    _patrol_target = global_position + Vector3(8, 0, 0)
    add_to_group("monsters")

func _physics_process(delta: float) -> void:
    _attack_timer = maxf(0.0, _attack_timer - delta)
    if not is_instance_valid(target):
        target = get_tree().get_first_node_in_group("player") as Node3D

    if is_instance_valid(target):
        var distance := global_position.distance_to(target.global_position)
        if distance <= detection_range:
            state = State.CHASE
        elif state == State.CHASE:
            state = State.PATROL

    match state:
        State.PATROL:
            _move_toward(_patrol_target, patrol_speed, delta)
            if global_position.distance_to(_patrol_target) < 1.0:
                _patrol_target = global_position + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9))
        State.CHASE:
            if is_instance_valid(target):
                var distance := global_position.distance_to(target.global_position)
                if distance <= attack_range:
                    state = State.ATTACK
                else:
                    _move_toward(target.global_position, chase_speed, delta)
        State.ATTACK:
            velocity = Vector3.ZERO
            if is_instance_valid(target):
                if global_position.distance_to(target.global_position) > attack_range * 1.4:
                    state = State.CHASE
                elif _attack_timer <= 0.0:
                    if target.has_method("apply_damage"):
                        target.apply_damage(attack_damage)
                    _attack_timer = attack_cooldown
        State.INVESTIGATE:
            pass

    if not is_on_floor():
        velocity.y -= 24.0 * delta
    move_and_slide()

func _move_toward(point: Vector3, speed: float, delta: float) -> void:
    var flat := point - global_position
    flat.y = 0.0
    if flat.length() > 0.2:
        var direction := flat.normalized()
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), 5.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, speed * delta)
        velocity.z = move_toward(velocity.z, 0.0, speed * delta)
