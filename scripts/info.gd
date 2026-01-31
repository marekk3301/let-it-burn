extends Node2D

@onready var label = $Control/ChangeFilterTip
@onready var timer = $Timer

@export var label_text = "[center][wave amp=30 freq=2][color=white]You are an ordinary firefighter in a not so ordinary world.[/color][color=gold] Use 2 and 3 key to change magic masks![/color][/wave][/center]"
@export var x_offset = 0
@export var y_offset = 0


func _ready():
	label.text = label_text
	label.position += Vector2(x_offset, y_offset)
	if label:
		label.visible = false

func _on_area_2d_body_entered(body):
	# Check if the node entering is actually the player
	if label and (body.name == "PlayerNode" or body.is_in_group("player")):
		label.visible = true
		timer.stop()

func _on_area_2d_body_exited(body):
	if label and (body.name == "PlayerNode" or body.is_in_group("player")):
		timer.start()

func _on_timer_timeout() -> void:
	label.visible = false
	timer.stop()
