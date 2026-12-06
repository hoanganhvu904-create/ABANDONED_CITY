extends Node3D

@export var spawn_loot_count: int = 8

func _ready() -> void:
    _create_test_buildings()
    _create_loot()
    _create_test_monster()
    print("ABANDONED CITY loaded. Prototype map ready.")

func _create_test_buildings() -> void:
    # Simple placeholder structures; replace with authored modular city assets.
    for i in range(5):
        var building := StaticBody3D.new()
        building.name = "PlaceholderBuilding_%02d" % i
        var mesh_instance := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(5.0, randf_range(4.0, 8.0), 5.0)
        mesh_instance.mesh = box
        mesh_instance.position.y = box.size.y * 0.5
        var material := StandardMaterial3D.new()
        material.albedo_color = Color(0.12, 0.14, 0.15)
        material.roughness = 1.0
        mesh_instance.material_override = material
        building.add_child(mesh_instance)
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = box.size
        collision.shape = shape
        collision.position.y = box.size.y * 0.5
        building.add_child(collision)
        building.position = Vector3(-14.0 + i * 7.0, 0.0, -15.0 - (i % 2) * 8.0)
        add_child(building)

func _create_loot() -> void:
    for i in range(spawn_loot_count):
        var loot := Area3D.new()
        loot.name = "Loot_%02d" % i
        loot.set_script(load("res://scripts/inventory/loot_pickup.gd"))
        var mesh_instance := MeshInstance3D.new()
        var mesh := SphereMesh.new()
        mesh.radius = 0.22
        mesh.height = 0.44
        mesh_instance.mesh = mesh
        var material := StandardMaterial3D.new()
        material.albedo_color = Color(0.8, 0.65, 0.22)
        material.emission_enabled = true
        material.emission = Color(0.2, 0.12, 0.02)
        mesh_instance.material_override = material
        loot.add_child(mesh_instance)
        var collision := CollisionShape3D.new()
        var shape := SphereShape3D.new()
        shape.radius = 1.1
        collision.shape = shape
        loot.add_child(collision)
        loot.position = Vector3(randf_range(-18, 18), 0.4, randf_range(-18, 18))
        add_child(loot)


func _create_test_monster() -> void:
    var monster := CharacterBody3D.new()
    monster.name = "TestStalker"
    monster.set_script(load("res://scripts/monster_ai/monster_ai.gd"))
    var mesh_instance := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.48
    mesh.height = 2.0
    mesh_instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.08, 0.025, 0.03)
    material.roughness = 1.0
    mesh_instance.material_override = material
    mesh_instance.position.y = 1.0
    monster.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.48
    shape.height = 2.0
    collision.shape = shape
    collision.position.y = 1.0
    monster.add_child(collision)
    monster.position = Vector3(8, 1, -8)
    add_child(monster)
