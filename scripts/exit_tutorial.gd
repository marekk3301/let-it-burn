extends Area2D

# This allows you to drag and drop the .tscn file directly in the Inspector
@export_file("*.tscn") var target_level_path: String

func _ready():
	# Connect the signal to detect the player
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "PlayerNode" or body.is_in_group("player"):
		if target_level_path == "":
			print("No level path set!")
			return
			
		# This is the magic command to swap levels
		get_tree().change_scene_to_file(target_level_path)
