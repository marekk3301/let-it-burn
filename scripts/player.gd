extends CharacterBody2D


#------------WALKING------------
const SPEED = 175.0
@onready var anim = $AnimatedSprite2D

# We store the last direction string to know which idle to play
var last_dir = "s"

func _physics_process(_delta):
	# 1. Get input and move
	var input_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_direction * SPEED
	move_and_slide()

	var final_dir_string = ""

	# 2. Decide which angle to use
	if input_direction != Vector2.ZERO:
		# Moving: Look where we are walking
		var walk_angle = input_direction.angle()
		final_dir_string = get_direction_from_angle(walk_angle)
		anim.play("run_" + final_dir_string)
	else:
		# Stationary: Look at the mouse
		var mouse_pos = get_global_mouse_position()
		var angle_to_mouse = global_position.angle_to_point(mouse_pos)
		final_dir_string = get_direction_from_angle(angle_to_mouse)
		anim.play("idle_" + final_dir_string)

func get_direction_from_angle(angle):
	# Convert radians to degrees and snap to the nearest 45-degree increment
	# Godot angles: 0 is Right, PI/2 is Down, PI is Left, -PI/2 is Up
	var degrees = rad_to_deg(angle)
	
	if degrees >= -22.5 and degrees < 22.5: return "e"
	if degrees >= 22.5 and degrees < 67.5: return "se"
	if degrees >= 67.5 and degrees < 112.5: return "s"
	if degrees >= 112.5 and degrees < 157.5: return "sw"
	if (degrees >= 157.5) or (degrees < -157.5): return "w"
	if degrees >= -157.5 and degrees < -112.5: return "nw"
	if degrees >= -112.5 and degrees < -67.5: return "n"
	if degrees >= -67.5 and degrees < -22.5: return "ne"
	
	return "s" # Fallback

#------------HEALTH------------
var health = 100

func take_damage(amount):
	health -= amount
	print("Health remaining: ", health)
	if health <= 0:
		die()

func die():
	print("Player died!")
	# You can restart the scene or play an animation here
	get_tree().reload_current_scene()
