extends Area2D

var is_teleporting = false

func _ready():
	$GPUParticles2D.emitting = false
	input_event.connect(_on_input_event)
	body_entered.connect(_on_body_entered)

func _on_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and not is_teleporting:
			teleport_to_new_spot()

func teleport_to_new_spot():
	is_teleporting = true
	
	# Start the smoke puff
	$GPUParticles2D.emitting = true
	
	var spots_container = get_tree().get_first_node_in_group("cat_hiding_places")
	if spots_container:
		var valid_spots = spots_container.get_children()
		var next_spot = valid_spots.pick_random()
		
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 0.0, 0.2)
		tween.tween_callback(func(): 
			global_position = next_spot.global_position
			# Optional: Puff again at the new location!
			$GPUParticles2D.emitting = true 
		)
		tween.tween_property(self, "modulate:a", 1.0, 0.2)
		await tween.finished
	$GPUParticles2D.emitting = false
	is_teleporting = false

func _on_body_entered(body):
	if not is_teleporting and (body.name == "PlayerNode" or body.is_in_group("player")):
		GameManager.add_cat()
		queue_free()
