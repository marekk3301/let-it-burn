extends Node

var total_cats_found: int = 0
var max_cats: int = 3

func _ready() -> void:
	print("Game ready")

func add_cat():
	total_cats_found += 1
	print("Cat collected! Total: ", total_cats_found)
