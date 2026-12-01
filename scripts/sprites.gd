class_name Sprites
extends RefCounted
## Sprite nhân vật + vật phẩm, load từ PNG trong assets/sprites/.
## Sprite sheet mèo: 5 frame xếp ngang theo FRAME_ORDER, mỗi frame
## FRAME_SIZE, cách nhau FRAME_GAP px trong suốt.

const FRAME_ORDER: Array[String] = ["flap", "glide", "fall", "blink", "bonk"]
const FRAME_SIZE := Vector2i(22, 16)
const FRAME_GAP := 2

static var _texture_cache := {}


static func _load(path: String) -> Texture2D:
	if not _texture_cache.has(path):
		_texture_cache[path] = load(path)
	return _texture_cache[path]


static func get_cat_sprite(skin: String, frame: String) -> Texture2D:
	var key := "cat_%s_%s" % [skin, frame]
	if not _texture_cache.has(key):
		var idx := FRAME_ORDER.find(frame)
		if idx < 0:
			idx = FRAME_ORDER.find("glide")
		var atlas := AtlasTexture.new()
		atlas.atlas = _load("res://assets/sprites/cat_%s.png" % skin)
		atlas.region = Rect2(idx * (FRAME_SIZE.x + FRAME_GAP), 0, FRAME_SIZE.x, FRAME_SIZE.y)
		_texture_cache[key] = atlas
	return _texture_cache[key]


static func get_golden_fish_sprite() -> Texture2D:
	return _load("res://assets/sprites/golden_fish.png")


static func get_fish_shimmer_sprite() -> Texture2D:
	return _load("res://assets/sprites/fish_shimmer.png")


static func get_invincible_ring_sprite() -> Texture2D:
	return _load("res://assets/sprites/invincible_ring.png")
