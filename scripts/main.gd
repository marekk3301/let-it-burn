extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _input(event):
	if event.is_action_pressed("toggle_red"):
		show_red_only()
	elif event.is_action_pressed("toggle_blue"):
		show_blue_only()
	elif event.is_action_pressed("show_all"):
		show_all()

func show_red_only():
	# Hide everything in the blue group, show everything in the red group
	get_tree().call_group("blue_filter_items", "hide")
	get_tree().call_group("red_filter_items", "show")

func show_blue_only():
	get_tree().call_group("red_filter_items", "hide")
	get_tree().call_group("blue_filter_items", "show")

func show_all():
	get_tree().call_group("red_filter_items", "show")
	get_tree().call_group("blue_filter_items", "show")
