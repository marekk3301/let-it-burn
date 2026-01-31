extends StaticBody2D

func remove_obstacle():
	print("The path is clear!")
	# You can add a fancy fade-out here
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0) # Fade to transparent
	tween.tween_callback(queue_free) # Delete when fade is done
