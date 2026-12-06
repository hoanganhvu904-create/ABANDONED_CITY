extends Node
class_name Inventory

signal inventory_changed(items: Dictionary)

var items: Dictionary = {}

func _ready() -> void:
    add_to_group("inventory")

func add_item(item_id: String, amount: int = 1) -> void:
    if amount <= 0:
        return
    items[item_id] = int(items.get(item_id, 0)) + amount
    inventory_changed.emit(items.duplicate(true))
    print("Inventory: ", items)

func remove_item(item_id: String, amount: int = 1) -> bool:
    if amount <= 0 or int(items.get(item_id, 0)) < amount:
        return false
    items[item_id] = int(items[item_id]) - amount
    if int(items[item_id]) <= 0:
        items.erase(item_id)
    inventory_changed.emit(items.duplicate(true))
    return true

func has_item(item_id: String, amount: int = 1) -> bool:
    return int(items.get(item_id, 0)) >= amount
