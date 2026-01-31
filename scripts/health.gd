extends TextureRect

# The width of one heart state in pixels (e.g., 16 or 32)
@export var frame_width : int = 19

func update_heart_visual(health_percent: float):
	# We access the 'atlas' resource assigned to this TextureRect
	# We use 'texture' because that's where the AtlasTexture lives
	var atlas_res = texture as AtlasTexture
	
	if not atlas_res:
		return

	if health_percent >= 1.0:
		atlas_res.region.position.x = 0 # Full
	elif health_percent > 0.66:
		atlas_res.region.position.x = frame_width # 3/4
	elif health_percent > 0.33:
		atlas_res.region.position.x = frame_width * 2 # 1/2
	elif health_percent > 0.0:
		atlas_res.region.position.x = frame_width * 3 # 1/4
	else:
		atlas_res.region.position.x = frame_width * 4 # Empty
