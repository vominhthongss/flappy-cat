class_name WorldRenderer
extends Node2D
## Port of src/game/renderer.ts — draws the pixel world inside a SubViewport
## whose size equals the engine's virtual resolution (width x 270).
## Mọi hình đều lấy từ PNG trong assets/tiles/ và assets/sprites/
## (tạo bởi tools/bake_tiles.py); file này chỉ lo vị trí + chuyển động.
## Score popups and the hit-flash are drawn by PopupLayer at native resolution
## so text (including Vietnamese diacritics) stays crisp.

const PLAYABLE_HEIGHT := GameEngine.PLAYABLE_HEIGHT
const GROUND_HEIGHT := GameEngine.GROUND_HEIGHT

const TILES := "res://assets/tiles/"
const PIPE := TILES + "bamboo_pipe/"
const FX := TILES + "fx/"

const BIOMES := [
	# 0: Morning Bamboo Mist
	{"dir": "morning", "celestialType": "sun", "starAlpha": 0.0},
	# 1: Golden Hour Sunset
	{"dir": "sunset", "celestialType": "sunset", "starAlpha": 0.25},
	# 2: Moonlit Lantern Night
	{"dir": "night", "celestialType": "moon", "starAlpha": 0.9},
]

var engine: GameEngine
static var _tex_cache := {}


func _init() -> void:
	# Sky, ground, mountains, bamboo shafts are tiled via draw_texture_rect(..., true)
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


static func _tex(path: String) -> Texture2D:
	var tex: Variant = _tex_cache.get(path)
	if tex == null:
		tex = load(path)
		_tex_cache[path] = tex
	return tex


static func _btex(biome: Dictionary, name: String) -> Texture2D:
	return _tex("%s%s/%s.png" % [TILES, biome["dir"], name])


static func _r(v: float) -> float:
	return floorf(v + 0.5)


func _draw() -> void:
	if engine == null:
		return
	var width := engine.virtual_width
	var t := engine.time
	var scroll_x := engine.scroll_x
	var biome: Dictionary = BIOMES[int(floor(engine.score / 12.0)) % 3]

	# Camera shake snapped to whole pixels
	var sx := _r(engine.shake_x)
	var sy := _r(engine.shake_y)
	draw_set_transform(Vector2(sx, sy))

	_draw_pixel_sky(width, biome, t)
	_draw_celestial(width, biome, t)
	_draw_distant_mountains_and_pagoda(width, scroll_x * 0.08, biome)
	_draw_clouds(biome)
	_draw_parallax_bamboo_layer(width, scroll_x * 0.24, 54, 7, biome, "far")
	_draw_parallax_bamboo_layer(width, scroll_x * 0.45, 76, 11, biome, "mid")
	_draw_particles(true)
	for pipe in engine.pipes:
		_draw_bamboo_pipe(pipe, t)
	for fish in engine.fishes:
		if not fish.collected:
			_draw_collectible_fish(fish, t)
	_draw_particles(false)
	_draw_ground(width, scroll_x)
	_draw_cat_hero(sx, sy, t)
	draw_set_transform(Vector2.ZERO)
	# Steps 13-14 (score popups + hit flash) are drawn by PopupLayer on top.


func _draw_pixel_sky(width: int, biome: Dictionary, t: float) -> void:
	var sky := _btex(biome, "sky")
	draw_texture_rect(sky, Rect2(-8, 0, width + 16, sky.get_height()), true)

	var star_alpha: float = biome["starAlpha"]
	if star_alpha > 0:
		var dot := _tex(FX + "dot.png")
		for i in 36:
			var px := (i * 97 + 19) % maxi(240, width)
			var py := (i * 53 + 11) % 118
			var twinkle := sin(t * 2.6 + i * 1.7)
			var alpha := star_alpha * (0.45 + 0.55 * (twinkle * 0.5 + 0.5))
			alpha = snappedf(alpha, 0.01)
			var col := Color(254 / 255.0, 240 / 255.0, 138 / 255.0, alpha) if i % 5 == 0 \
				else Color(248 / 255.0, 250 / 255.0, 252 / 255.0, alpha)
			var size := 2 if (i % 7 == 0 and twinkle > 0.4) else 1
			draw_texture_rect(dot, Rect2(px, py, size, size), false, col)


func _draw_celestial(width: int, biome: Dictionary, t: float) -> void:
	var cx := _r(width * 0.76)
	var cy := 112.0 if biome["celestialType"] == "sunset" else 44.0
	var tex := _btex(biome, "celestial")
	if biome["celestialType"] != "moon" and sin(t * 1.5) > 0:
		tex = _btex(biome, "celestial_pulse")
	draw_texture(tex, Vector2(cx - floorf(tex.get_width() / 2.0), cy - floorf(tex.get_height() / 2.0)))


func _draw_distant_mountains_and_pagoda(width: int, offset: float, biome: Dictionary) -> void:
	# Far ridge, then near ridge with pagoda; each tile sits on the playfield floor
	var far := _btex(biome, "mountains_far")
	_draw_scrolling_strip(far, width, offset)
	var near := _btex(biome, "mountains_near")
	_draw_scrolling_strip(near, width, offset * 1.35)


func _draw_scrolling_strip(tex: Texture2D, width: int, offset: float) -> void:
	var span := float(tex.get_width())
	var shift := fmod(fmod(offset, span) + span, span)
	var x0 := _r(-shift - span)
	draw_texture_rect(tex, Rect2(x0, PLAYABLE_HEIGHT - tex.get_height(), width + span * 2 - x0, tex.get_height()), true)


func _draw_clouds(biome: Dictionary) -> void:
	for c in engine.clouds:
		var w := int(c.width)
		if not [28, 40, 52].has(w):
			w = 40
		draw_texture(_btex(biome, "cloud_%d" % w), Vector2(_r(c.x), _r(c.y) - 2))


func _draw_parallax_bamboo_layer(width: int, offset: float, spacing: int, stalk_width: int,
		biome: Dictionary, layer: String) -> void:
	var with_details := layer == "mid"
	var shift := fmod(fmod(offset, spacing) + spacing, spacing)
	var idx := int(floor(offset / spacing))
	var x := -shift - spacing
	while x < width + spacing:
		var px := _r(x + ((idx * 17) % 14) - 7)
		var w := stalk_width + posmod(idx, 2)
		draw_texture(_btex(biome, "bamboo_%s_%d" % [layer, w]), Vector2(px, 0))

		if with_details:
			var node := _btex(biome, "bamboo_mid_node_%d" % w)
			var ny := 18 + ((idx * 11) % 16)
			while ny < PLAYABLE_HEIGHT:
				draw_texture(node, Vector2(px - 1, ny))
				ny += 28
			var leaf_y := 48 + ((idx * 29) % 80)
			if idx % 2 == 0:
				draw_texture(_btex(biome, "bamboo_mid_leaf_right"), Vector2(px + w, leaf_y))
			else:
				draw_texture(_btex(biome, "bamboo_mid_leaf_left"), Vector2(px - 8, leaf_y))
		idx += 1
		x += spacing


func _draw_bamboo_pipe(pipe: GameEngine.Pipe, t: float) -> void:
	var x := _r(pipe.x)
	var w := pipe.width
	var top_end := _r(pipe.gap_y - pipe.gap_height / 2.0)
	var bottom_start := _r(pipe.gap_y + pipe.gap_height / 2.0)
	if top_end > 0:
		_draw_segmented_bamboo_column(x, 0, w, top_end, true, pipe.is_moving, t, pipe.top_leaves)
	if bottom_start < PLAYABLE_HEIGHT:
		_draw_segmented_bamboo_column(x, bottom_start, w, PLAYABLE_HEIGHT - bottom_start, false,
			pipe.is_moving, t, pipe.bottom_leaves)


func _draw_segmented_bamboo_column(x: float, y: float, w: int, h: float, is_top: bool,
		is_moving: bool, t: float, leaves: Array) -> void:
	var cap_height := 8
	var cap_y := y + h - cap_height if is_top else y
	var shaft_y := y if is_top else y + cap_height
	var shaft_h := maxf(0, h - cap_height)

	if shaft_h > 0:
		draw_texture_rect(_tex(PIPE + "shaft.png"), Rect2(x, shaft_y, w, shaft_h), true)

		var ring := _tex(PIPE + "node_ring.png")
		var node_step := 26
		if is_top:
			var ny := cap_y - node_step
			while ny > y + 3:
				draw_texture(ring, Vector2(x - 1, ny))
				ny -= node_step
		else:
			var ny2 := cap_y + cap_height + node_step
			while ny2 < y + h - 4:
				draw_texture(ring, Vector2(x - 1, ny2))
				ny2 += node_step

		for leaf in leaves:
			var ly: float = cap_y - leaf.offset_y if is_top else cap_y + cap_height + leaf.offset_y
			if ly > shaft_y + 4 and ly < shaft_y + shaft_h - 6:
				_draw_sprouting_leaf(x, ly, w, leaf.side, leaf.variant, t)

	# Beveled cut-bamboo rim cap at the gap opening (+1px dark lip toward the shaft)
	var cap_x := x - 2
	if is_top:
		draw_texture(_tex(PIPE + "cap_top.png"), Vector2(cap_x, cap_y - 1))
	else:
		draw_texture(_tex(PIPE + "cap_bottom.png"), Vector2(cap_x, cap_y))

	# Moving pipe telegraph
	if is_moving:
		var marker := "marker_yellow.png" if sin(t * 6) > 0 else "marker_blue.png"
		draw_texture(_tex(PIPE + marker), Vector2(cap_x + 4, cap_y + 2))


func _draw_sprouting_leaf(x: float, y: float, w: int, side: int, variant: int, t: float) -> void:
	var sway := _r(sin(t * 3.2 + y * 0.1) * 0.7)
	if side == -1:
		var lx := x - 7
		draw_texture(_tex(PIPE + "leaf_stem_left.png"), Vector2(lx + 3, y - 1))
		draw_texture(_tex(PIPE + "leaf_blade_left.png"), Vector2(lx, y - 2 + sway))
		if variant == 1:
			draw_texture(_tex(PIPE + "leaf_bud_left.png"), Vector2(lx + 2, y + 2))
	else:
		var lx := x + w
		draw_texture(_tex(PIPE + "leaf_stem_right.png"), Vector2(lx, y - 1))
		draw_texture(_tex(PIPE + "leaf_blade_right.png"), Vector2(lx + 2, y - 2 + sway))
		if variant == 1:
			draw_texture(_tex(PIPE + "leaf_bud_right.png"), Vector2(lx + 1, y + 2))


func _draw_collectible_fish(fish: GameEngine.Fish, t: float) -> void:
	var sprite := Sprites.get_golden_fish_sprite()
	var draw_x := _r(fish.x - sprite.get_width() / 2.0)
	var draw_y := _r(fish.y - sprite.get_height() / 2.0)
	if sin(t * 6 + fish.phase) > 0:
		draw_texture(Sprites.get_fish_shimmer_sprite(), Vector2(draw_x - 2, draw_y - 2))
	draw_texture(sprite, Vector2(draw_x, draw_y))


func _draw_ground(width: int, scroll_x: float) -> void:
	var ground := _tex(TILES + "ground.png")
	var tile_w := ground.get_width()
	var shift := ((int(_r(scroll_x)) % tile_w) + tile_w) % tile_w
	var x := -shift - tile_w
	draw_texture_rect(ground, Rect2(x, PLAYABLE_HEIGHT, width + tile_w * 2 - x, GROUND_HEIGHT), true)


func _draw_cat_hero(shake_x: float, shake_y: float, t: float) -> void:
	var cat := engine.cat
	var state := engine.game_state
	var frame := "glide"
	if cat.is_dead:
		frame = "bonk"
	elif state == GameEngine.State.TITLE_MENU or state == GameEngine.State.READY:
		if cat.blink_timer > 0:
			frame = "blink"
		else:
			frame = "flap" if sin(t * 7) > 0.45 else "glide"
	else:
		if cat.flap_timer > 0:
			frame = "flap"
		elif cat.vy > 70:
			frame = "fall"
		elif cat.blink_timer > 0:
			frame = "blink"
		else:
			frame = "glide"

	var sprite := Sprites.get_cat_sprite(engine.cat_skin, frame)
	var pos := Vector2(_r(cat.x) + shake_x, _r(cat.y) + shake_y)
	if engine.invincible_timer > 0.0:
		var ring := Sprites.get_invincible_ring_sprite()
		var ring_alpha := 0.35 + 0.2 * sin(t * 14.0)
		var half := floorf(ring.get_width() / 2.0)
		draw_texture(ring, Vector2(_r(cat.x) - half, _r(cat.y) - half), Color(1.0, 1.0, 1.0, ring_alpha))
	draw_set_transform(pos, cat.rotation, Vector2(cat.scale_x, cat.scale_y))
	var tint := Color.WHITE
	if engine.invincible_timer > 0.0 and int(floor(t * 16.0)) % 2 == 0:
		tint = Color(1.0, 1.0, 1.0, 0.55)
	draw_texture(sprite, Vector2(_r(-sprite.get_width() / 2.0), _r(-sprite.get_height() / 2.0)), tint)
	draw_set_transform(Vector2(shake_x, shake_y))


func _draw_particles(fireflies: bool) -> void:
	var dot := _tex(FX + "dot.png")
	for p in engine.particles:
		if not p.active:
			continue
		var is_firefly: bool = p.kind == GameEngine.PK.FIREFLY
		if fireflies != is_firefly:
			continue
		var life_ratio := maxf(0, p.life / p.max_life)
		var alpha := 0.45 + 0.45 * sin(p.phase) if is_firefly else life_ratio
		var col: Color = p.color
		col.a = clampf(alpha, 0.0, 1.0)
		var px := _r(p.x)
		var py := _r(p.y)
		if p.kind == GameEngine.PK.STAR:
			draw_texture(_tex(FX + "star.png"), Vector2(px - 1, py - 1), col)
		elif p.kind == GameEngine.PK.LEAF:
			draw_texture(_tex(FX + "leaf.png"), Vector2(px, py), col)
		else:
			var s := maxf(1, _r(p.size))
			draw_texture_rect(dot, Rect2(px, py, s, s), false, col)
