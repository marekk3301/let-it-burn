extends Control

# Drag and drop your Level 1 scene here in the Inspector
@export_file("*.tscn") var start_level_path: String

func _ready():
	# Connect signals via code (or use the Node tab)
	$Start.pressed.connect(_on_start_pressed)
	$Quit.pressed.connect(_on_quit_pressed)

func _on_start_pressed():
	if start_level_path != "":
		get_tree().change_scene_to_file(start_level_path)
	else:
		print("Don't forget to set the Start Level Path in the Inspector!")

func _on_quit_pressed():
	get_tree().quit()
