extends Node2D

@export var FILTER_GROUP = "blue_filter_items"
@export var MAX_WATER_DISTANCE = 120.0 # Adjust this value in the Inspector

@export var damage_amount = 5
@export var fire_spread: bool = true

@onready var area = $Area2D
@onready var damage_timer = $Area2D/DamageTimer
@onready var ext_timer = $Area2D/ExtinguishTimer
@onready var spread_timer = $Area2D/SpreadTimer
@onready var anim = $Area2D/AnimatedSprite2D
@onready var ray = $Area2D/RayCast2D

# Preload scene for efficiency
@onready var fire_scene = load("res://scenes/Fire.tscn")

var player_in_range = null
	

func _ready():
	# Initial Setup
	add_to_group(FILTER_GROUP)
	damage_timer.stop()
	ext_timer.one_shot = true # Ensure it only triggers once per fire
	ext_timer.timeout.connect(_on_extinguish_success)
	
	# Fix Z-sorting so fires appear correctly
	z_index = 1
	randomize_and_start_timer()

# --- DAMAGE LOGIC ---

func _on_body_entered(body):
	if body.name == "PlayerNode":
		player_in_range = body
		damage_timer.start()
		player_in_range.take_damage(damage_amount)

func _on_body_exited(body):
	if body == player_in_range:
		player_in_range = null
		damage_timer.stop()

func _on_timer_timeout():
	if player_in_range:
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
	var player = get_tree().root.find_child("PlayerNode", true, false)	
	if player:
		var distance_to_player = global_position.distance_to(player.global_position)
		if distance_to_player <= MAX_WATER_DISTANCE:
			if ext_timer.is_stopped():
				ext_timer.start()
			else:
				ext_timer.set_paused(false)
			
			if FILTER_GROUP == "red_filter_items":
				anim.modulate = Color( 1.0, 0.5, 0.5)
			elif FILTER_GROUP == "blue_filter_items":
				anim.modulate = Color(0.5, 0.5, 1.0)
			else:
				anim.modulate = Color(1.0, 1.0, 1.0)
			return # Exit successfully

	# If player is too far or doesn't exist, stop the process
	stop_extinguishing()

func stop_extinguishing():
	ext_timer.set_paused(true)
	anim.modulate = Color(1, 1, 1)

func _on_extinguish_success():
	# 1. Disable Area2D properties (using 'area' reference from your root script)
	area.set_deferred("monitoring", false)
	area.set_deferred("monitorable", false)
	
	damage_timer.stop()
	ext_timer.stop()
	
	# 2. Play animation and wait
	anim.play("end")
	await anim.animation_finished
	
	# 3. Remove the fire
	queue_free()
	
	# 4. Check if this was the last fire in the group.
	# We use 'call_deferred' to wait until the current fire is truly gone 
	# from the tree before counting.
	check_all_fires_gone.call_deferred()

func check_all_fires_gone():
	# Use your existing FILTER_GROUP variable to check the count
	var remaining_red_fires = get_tree().get_nodes_in_group("red_filter_items")
	var remaining_blue_fires = get_tree().get_nodes_in_group("blue_filter_items")
	var remaining_fires = remaining_red_fires.size() + remaining_blue_fires.size()
	
	# If count is 0 (or 1 if this function runs split-second before free)
	if remaining_fires <= 3:
		# Tell the obstacle group to clear the path
		get_tree().call_group("obstacle", "remove_obstacle")

# --- SPREADING LOGIC (FIXED) ---

func randomize_and_start_timer():
	#if fire_spread:
	if get_tree().get_nodes_in_group(FILTER_GROUP).size() < 4:
		spread_timer.wait_time = randf_range(4.0, 7.0)
	elif get_tree().get_nodes_in_group(FILTER_GROUP).size() < 10:
		spread_timer.wait_time = randf_range(5.0, 10.0)
	else:
		spread_timer.wait_time = randf_range(15.0, 20.0)
	spread_timer.start()

func _on_spread_timer_timeout():
	# Optimization: check group size before doing heavy math
	if get_tree().get_nodes_in_group(FILTER_GROUP).size() < 50 and fire_spread:
		spread_fire()
	randomize_and_start_timer()

func spread_fire():
	var random_angle = randf_range(0, TAU)
	var distance = randf_range(8, 15) 
	
	var local_spread_pos = Vector2.RIGHT.rotated(random_angle) * distance
	
	ray.target_position = local_spread_pos
	ray.force_raycast_update()
	
	if not ray.is_colliding():
		var target_global_pos = global_position + local_spread_pos
		if not is_pos_occupied(target_global_pos):
			# PASS the current fire's FILTER_GROUP to the new fire
			spawn_new_fire(target_global_pos, FILTER_GROUP)

func spawn_new_fire(target_global_pos, group_to_inherit):
	var f = fire_scene.instantiate()
	
	# Option A: Access the variable directly (ensure the script is attached to the scene)
	# We use 'set' to be safe, or cast the type
	f.set("FILTER_GROUP", group_to_inherit)
	
	get_tree().current_scene.add_child(f)
	f.global_position = target_global_pos
	
	# Add to the actual Godot group
	f.add_to_group(group_to_inherit)
	
	# Match visibility to the rest of the group
	var group_nodes = get_tree().get_nodes_in_group(group_to_inherit)
	if group_nodes.size() > 1:
		f.visible = group_nodes[0].visible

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
