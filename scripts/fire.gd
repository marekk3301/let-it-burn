extends Area2D

@export var FILTER_GROUP = "red_filter_items"
@export var damage_amount = 5
@export var fire_spread: bool = true

@onready var damage_timer = $DamageTimer
@onready var ext_timer = $ExtinguishTimer
@onready var spread_timer = $SpreadTimer
@onready var anim = $AnimatedSprite2D
@onready var ray = $RayCast2D

# Preload scene for efficiency
@onready var fire_scene = load("res://scenes/Fire.tscn")

var player_in_range = null

func _ready():
	# Initial Setup
	damage_timer.stop()
	ext_timer.one_shot = true # Ensure it only triggers once per fire
	ext_timer.timeout.connect(_on_extinguish_success)
	
	# Fix Z-sorting so fires appear correctly
	z_index = 1 
	
	randomize_and_start_timer()

# --- DAMAGE LOGIC ---

func _on_body_entered(body):
	if body.name == "PlayerNode" and self.visible:
		player_in_range = body
		damage_timer.start()
		player_in_range.take_damage(damage_amount)

func _on_body_exited(body):
	if body == player_in_range:
		player_in_range = null
		damage_timer.stop()

func _on_timer_timeout():
	if player_in_range and self.visible:
		player_in_range.take_damage(damage_amount)

# --- EXTINGUISH LOGIC (FIXED) ---

func _on_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and self.visible:
			start_extinguishing()
		else:
			stop_extinguishing()

func _on_mouse_entered() -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and self.visible:
		start_extinguishing()

func _on_mouse_exited() -> void:
	stop_extinguishing()

func start_extinguishing():
	# If timer was never started, start it. If it was paused, resume it.
	if ext_timer.is_stopped():
		ext_timer.start()
	else:
		ext_timer.set_paused(false)
	
	anim.modulate = Color(0.5, 0.5, 1.0) 

func stop_extinguishing():
	ext_timer.set_paused(true)
	anim.modulate = Color(1, 1, 1)

func _on_extinguish_success():
	# Disable collisions immediately so it doesn't block new fires or hit player
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	
	damage_timer.stop()
	ext_timer.stop()
	
	anim.play("end")
	await anim.animation_finished
	queue_free()

# --- SPREADING LOGIC (FIXED) ---

func randomize_and_start_timer():
	if fire_spread:
		spread_timer.wait_time = randf_range(3.0, 5.0)
		spread_timer.start()

func _on_spread_timer_timeout():
	# Optimization: check group size before doing heavy math
	if get_tree().get_nodes_in_group(FILTER_GROUP).size() < 50:
		spread_fire()
	randomize_and_start_timer()

func spread_fire():
	var random_angle = randf_range(0, TAU)
	var distance = randf_range(5, 10) # Increased distance; 2-4 is likely too small for pixels
	
	# Vector relative to this fire
	var local_spread_pos = Vector2.RIGHT.rotated(random_angle) * distance
	
	# Update Raycast to check the gap
	ray.target_position = local_spread_pos
	ray.force_raycast_update()
	
	if not ray.is_colliding():
		var target_global_pos = global_position + local_spread_pos
		if not is_pos_occupied(target_global_pos):
			spawn_new_fire(target_global_pos)

func spawn_new_fire(target_global_pos):
	var f = fire_scene.instantiate()
	# This prevents the fire from inheriting 'drifting' coordinates.
	get_tree().current_scene.add_child(f)
	
	# FIX 2: Set global_position AFTER adding to tree
	f.global_position = target_global_pos
	
	f.add_to_group(FILTER_GROUP)
	
	var sprite = f.get_node_or_null("AnimatedSprite2D")
	if sprite:
		sprite.play("start")

func is_pos_occupied(target_pos):
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = target_pos
	# Layer 4 is bitmask 8 (2 to the power of 4-1)
	query.collision_mask = 8 
	
	var results = space_state.intersect_point(query)
	return results.size() > 0
