extends Node2D

# Using @onready to grab references to the filter nodes
@onready var red_filter: ColorRect = $FilterLayer/RedFilter
@onready var blue_filter: ColorRect = $FilterLayer/BlueFilter

func _input(event):
	if event.is_action_pressed("toggle_red"):
		show_red_only()
	elif event.is_action_pressed("toggle_blue"):
		show_blue_only()
	elif event.is_action_pressed("show_all"):
		default()

func show_red_only():
	# UI/Filter Logic
	red_filter.show()
	blue_filter.hide()
	
	# World Logic: Hide blue items, show red items
	get_tree().call_group("blue_filter_items", "hide")
	get_tree().call_group("red_filter_items", "show")
	get_tree().call_group("red_filter_disappear", "hide")
	get_tree().call_group("blue_filter_disappear", "show")
	
	get_tree().call_group("red_filter_disappear", "set", "disabled", true)
	get_tree().call_group("blue_filter_disappear", "set", "disabled", false)

func show_blue_only():
	# UI/Filter Logic
	blue_filter.show()
	red_filter.hide()
	
	# World Logic: Hide red items, show blue items
	get_tree().call_group("red_filter_items", "hide")
	get_tree().call_group("blue_filter_items", "show")
	get_tree().call_group("red_filter_disappear", "show")
	get_tree().call_group("blue_filter_disappear", "hide")
	
	get_tree().call_group("red_filter_disappear", "set", "disabled", false)
	get_tree().call_group("blue_filter_disappear", "set", "disabled", true)

func show_all():
	# UI/Filter Logic: Hide both overlay filters
	red_filter.hide()
	blue_filter.hide()
	
	# World Logic: Show everything
	get_tree().call_group("red_filter_disappear", "set", "disabled", true)
	get_tree().call_group("blue_filter_disappear", "set", "disabled", true)
	
	get_tree().call_group("red_filter_items", "show")
	get_tree().call_group("blue_filter_items", "show")
	get_tree().call_group("red_filter_disappear", "show")
	get_tree().call_group("blue_filter_disappear", "show")
	
	
	
func default():
	# UI/Filter Logic: Hide both overlay filters
	red_filter.hide()
	blue_filter.hide()
	
	# World Logic: Show everything
	get_tree().call_group("red_filter_items", "hide")
	get_tree().call_group("blue_filter_items", "hide")
	get_tree().call_group("red_filter_disappear", "show")
	get_tree().call_group("blue_filter_disappear", "show")
	
	get_tree().call_group("red_filter_disappear", "set", "disabled", false)
	get_tree().call_group("blue_filter_disappear", "set", "disabled", false)
