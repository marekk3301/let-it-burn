extends CharacterBody2D


#------------WALKING------------
const SPEED = 175.0
@onready var anim = $AnimatedSprite2D

const MAX_WATER_DIST = 120.0 # Maximum reach of your hose
@onready var water_particles = $GPUParticles2D

@onready var muzzle = $Muzzle
var muzzle_positions = {
	"s":  Vector2(-10, -10),
	"n":  Vector2(10, -10),
	"e":  Vector2(0, -10),
	"w":  Vector2(0, -10),
	"se": Vector2(-7, -10),
	"sw": Vector2(-7, -15),
	"ne": Vector2(8, -10),
	"nw": Vector2(5, -15),
}

# We store the last direction string to know which idle to play
var last_dir = "s"

@onready var mask_texture = $CanvasLayer/TextureRect 

func _ready():
	if GameManager.is_mask_equipped:
		mask_texture.show() 
	else:
		mask_texture.hide()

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
		if muzzle_positions.has(final_dir_string):
			$Muzzle.position = muzzle_positions[final_dir_string]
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
@onready var heart_ui = $CanvasLayer/Health 

func take_damage(amount):
	health -= amount
	print("Health remaining: ", health)
	
	# 1. Calculate the percentage (0.0 to 1.0)
	# We use float() to make sure the math is precise
	var health_percent = float(health) / 100 # Change 100 to your max_health variable
	
	# 2. Call the update function we wrote for the heart
	if heart_ui.has_method("update_heart_visual"):
		heart_ui.update_heart_visual(health_percent)
	
	if health <= 0:
		die()

func die():
	print("Player died!")
	# You can restart the scene or play an animation here
	get_tree().reload_current_scene()

#------------WATER------------

func _process(_delta):
	var mouse_pos = get_global_mouse_position()
	
	# 1. Align particles to muzzle
	water_particles.global_position = muzzle.global_position
	water_particles.look_at(mouse_pos)
	
	# 2. Check distance for gameplay (from center/feet)
	var dist_to_player = global_position.distance_to(mouse_pos)
	var is_in_range = dist_to_player <= MAX_WATER_DIST
	
	# 3. Calculate visual lifetime (from Muzzle to Mouse)
	var visual_dist = muzzle.global_position.distance_to(mouse_pos)
	# Speed must match your ParticleProcessMaterial 'Initial Velocity'
	var particle_speed = 300.0 
	water_particles.lifetime = visual_dist / particle_speed
	
	# 4. Toggle emission
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and is_in_range:
		water_particles.emitting = true
	else:
		water_particles.emitting = false
	#water_particles.global_position = $Muzzle.global_position
	#water_particles.look_at(get_global_mouse_position())


func _on_exit_button_pressed() -> void:
	pass # Replace with function body.
