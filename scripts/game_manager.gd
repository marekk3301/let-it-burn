extends Node

var total_cats_found: int = 0
var max_cats: int = 3
var is_mask_equipped: bool = false

func _ready() -> void:
	print("Game ready")
	print("Mask equiped", is_mask_equipped)

func add_cat():
	total_cats_found += 1
	print("Cat collected! Total: ", total_cats_found)
