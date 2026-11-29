class_name WorldRenderer
extends Node2D
## Port of src/game/renderer.ts — draws the pixel world inside a SubViewport
## whose size equals the engine's virtual resolution (width x 270).
## Score popups and the hit-flash are drawn by PopupLayer at native resolution
## so text (including Vietnamese diacritics) stays crisp.

const PLAYABLE_HEIGHT := GameEngine.PLAYABLE_HEIGHT
const GROUND_HEIGHT := GameEngine.GROUND_HEIGHT

const BIOMES := [
	# 0: Morning Bamboo Mist
	{
		"skyBands": ["#67b7d1", "#85cce0", "#a9dfeb", "#d2f0eb", "#e9f7df"],
		"celestialType": "sun",
		"celestialColor": "#fef08a",
		"celestialGlow": "#fde047",
		"mountainFar": "#7cb5a7",
		"mountainNear": "#5d998a",
		"pagodaColor": "#487a6e",
		"bambooFar": "#4c8566",
		"bambooMid": "#3a6e4c",
		"bambooMidNode": "#2c573b",
		"cloudMain": "#ffffff",
		"cloudShade": "#cde8e8",
		"starAlpha": 0.0,
	},
	# 1: Golden Hour Sunset
	{
		"skyBands": ["#4f3b69", "#8a4f6d", "#c96b59", "#eb9c5c", "#fcd074"],
		"celestialType": "sunset",
		"celestialColor": "#ffedd5",
		"celestialGlow": "#fb923c",
		"mountainFar": "#704c61",
		"mountainNear": "#54384a",
		"pagodaColor": "#3b2436",
		"bambooFar": "#453e4d",
		"bambooMid": "#313638",
		"bambooMidNode": "#222629",
		"cloudMain": "#fde68a",
		"cloudShade": "#e89d6b",
		"starAlpha": 0.25,
	},
	# 2: Moonlit Lantern Night
	{
		"skyBands": ["#0c152b", "#132242", "#1b3259", "#25446b", "#325a7a"],
		"celestialType": "moon",
		"celestialColor": "#fefce8",
		"celestialGlow": "#bae6fd",
		"mountainFar": "#1b354d",
		"mountainNear": "#14293b",
		"pagodaColor": "#0c1a26",
		"bambooFar": "#12302c",
		"bambooMid": "#0d2420",
		"bambooMidNode": "#071714",
		"cloudMain": "#64748b",
		"cloudShade": "#475569",
		"starAlpha": 0.9,
	},
]

var engine: GameEngine
var _color_cache := {}


func _c(hex: String) -> Color:
	var col: Variant = _color_cache.get(hex)
	if col == null:
		col = Color(hex)
		_color_cache[hex] = col
	return col


static func _r(v: float) -> float:
	return floorf(v + 0.5)


func _rect(x: float, y: float, w: float, h: float, col: Color) -> void:
	if w <= 0 or h <= 0:
		return
	draw_rect(Rect2(x, y, w, h), col)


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
	_draw_parallax_bamboo_layer(width, scroll_x * 0.24, 54, 7, _c(biome["bambooFar"]), null)
	_draw_parallax_bamboo_layer(width, scroll_x * 0.45, 76, 11, _c(biome["bambooMid"]), _c(biome["bambooMidNode"]))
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
	var bands: Array = biome["skyBands"]
	var band_height := int(ceil(PLAYABLE_HEIGHT / float(bands.size())))
	for i in bands.size():
		var y := i * band_height
		_rect(-8, y, width + 16, band_height + 1, _c(bands[i]))
		# Checkerboard pixel dithering seam between bands
		if i < bands.size() - 1:
			var seam_y := y + band_height - 2
			var nc := _c(bands[i + 1])
			var x := 0
			while x < width:
				_rect(x, seam_y, 2, 1, nc)
				_rect(x + 2, seam_y + 1, 2, 1, nc)
				x += 4

	var star_alpha: float = biome["starAlpha"]
	if star_alpha > 0:
		for i in 36:
			var px := (i * 97 + 19) % maxi(240, width)
			var py := (i * 53 + 11) % 118
			var twinkle := sin(t * 2.6 + i * 1.7)
			var alpha := star_alpha * (0.45 + 0.55 * (twinkle * 0.5 + 0.5))
			alpha = snappedf(alpha, 0.01)
			var col := Color(254 / 255.0, 240 / 255.0, 138 / 255.0, alpha) if i % 5 == 0 \
				else Color(248 / 255.0, 250 / 255.0, 252 / 255.0, alpha)
			var size := 2 if (i % 7 == 0 and twinkle > 0.4) else 1
			_rect(px, py, size, size, col)


func _draw_celestial(width: int, biome: Dictionary, t: float) -> void:
	var cx := _r(width * 0.76)
	var cy := 112.0 if biome["celestialType"] == "sunset" else 44.0

	if biome["celestialType"] == "moon":
		var halo := Color(186 / 255.0, 230 / 255.0, 253 / 255.0, 0.14)
		_rect(cx - 14, cy - 12, 28, 24, halo)
		_rect(cx - 12, cy - 14, 24, 28, halo)
		_draw_pixel_circle(cx, cy, 10, _c(biome["celestialColor"]))
		_draw_pixel_circle(cx + 4, cy - 2, 8, _c(biome["skyBands"][1]))
	else:
		var pulse := 1 if sin(t * 1.5) > 0 else 0
		var glow := Color(251 / 255.0, 146 / 255.0, 60 / 255.0, 0.24) if biome["celestialType"] == "sunset" \
			else Color(253 / 255.0, 224 / 255.0, 71 / 255.0, 0.24)
		_draw_pixel_circle(cx, cy, 15 + pulse, glow)
		_draw_pixel_circle(cx, cy, 12, _c(biome["celestialGlow"]))
		_draw_pixel_circle(cx, cy, 9, _c(biome["celestialColor"]))


func _draw_pixel_circle(cx: float, cy: float, r: int, col: Color) -> void:
	for dy in range(-r, r + 1):
		var span := int(floor(sqrt(r * r - dy * dy)))
		_rect(cx - span, cy + dy, span * 2 + 1, 1, col)


func _draw_distant_mountains_and_pagoda(width: int, offset: float, biome: Dictionary) -> void:
	var base_line := PLAYABLE_HEIGHT

	# Far mountain ridge
	var far_col := _c(biome["mountainFar"])
	var span1 := 160.0
	var shift1 := fmod(fmod(offset, span1) + span1, span1)
	var start_x := -shift1 - span1
	while start_x < width + span1:
		var x0 := _r(start_x)
		var dx := 0
		while dx < span1:
			var tt := dx / span1
			var h := _r(34 + sin(tt * PI * 2) * 18 + cos(tt * PI * 4) * 7)
			_rect(x0 + dx, base_line - h, 2, h, far_col)
			dx += 2
		start_x += span1

	# Near mountain ridge with pagoda silhouette
	var near_col := _c(biome["mountainNear"])
	var pagoda := _c(biome["pagodaColor"])
	var span2 := 240.0
	var shift2 := fmod(fmod(offset * 1.35, span2) + span2, span2)
	start_x = -shift2 - span2
	while start_x < width + span2:
		var x0 := _r(start_x)
		var dx := 0
		while dx < span2:
			var tt := dx / span2
			var h := _r(24 + sin(tt * PI * 2 + 1.1) * 14)
			_rect(x0 + dx, base_line - h, 2, h, near_col)
			dx += 2

		var px := x0 + 68
		var py := base_line - 36
		_rect(px - 6, py + 12, 12, 16, pagoda)
		_rect(px - 10, py + 10, 20, 2, pagoda)
		_rect(px - 11, py + 9, 2, 1, pagoda)
		_rect(px + 9, py + 9, 2, 1, pagoda)
		_rect(px - 5, py + 5, 10, 5, pagoda)
		_rect(px - 8, py + 4, 16, 2, pagoda)
		_rect(px - 9, py + 3, 2, 1, pagoda)
		_rect(px + 7, py + 3, 2, 1, pagoda)
		_rect(px - 3, py, 6, 4, pagoda)
		_rect(px - 6, py - 1, 12, 2, pagoda)
		_rect(px - 1, py - 6, 2, 5, pagoda)
		start_x += span2


func _draw_clouds(biome: Dictionary) -> void:
	var shade := _c(biome["cloudShade"])
	var main := _c(biome["cloudMain"])
	for c in engine.clouds:
		var x := _r(c.x)
		var y := _r(c.y)
		var w: float = c.width
		_rect(x + 2, y + 6, w - 4, 4, shade)
		_rect(x, y + 4, w, 4, main)
		_rect(x + 4, y + 1, w - 8, 5, main)
		_rect(x + _r(w * 0.25), y - 2, _r(w * 0.45), 4, main)


func _draw_parallax_bamboo_layer(width: int, offset: float, spacing: int, stalk_width: int,
		stalk_color: Color, node_color: Variant) -> void:
	var shift := fmod(fmod(offset, spacing) + spacing, spacing)
	var idx := int(floor(offset / spacing))
	var x := -shift - spacing
	while x < width + spacing:
		var px := _r(x + ((idx * 17) % 14) - 7)
		var w := stalk_width + (idx % 2)
		_rect(px, 0, w, PLAYABLE_HEIGHT, stalk_color)

		if node_color != null:
			var ny := 18 + ((idx * 11) % 16)
			while ny < PLAYABLE_HEIGHT:
				_rect(px - 1, ny, w + 2, 2, node_color)
				ny += 28
			var leaf_y := 48 + ((idx * 29) % 80)
			var dir := 1 if idx % 2 == 0 else -1
			var lx := px + w if dir > 0 else px - 6
			_rect(lx, leaf_y, 6, 2, stalk_color)
			_rect(lx + (2 if dir > 0 else -2), leaf_y + 2, 5, 1, stalk_color)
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
		_rect(x, shaft_y, w, shaft_h, _c("#142607"))
		_rect(x + 1, shaft_y, 3, shaft_h, _c("#365314"))
		_rect(x + 4, shaft_y, 3, shaft_h, _c("#4d7c0f"))
		_rect(x + 7, shaft_y, w - 14, shaft_h, _c("#65a30d"))
		_rect(x + 8, shaft_y, 3, shaft_h, _c("#a3e635"))
		_rect(x + 9, shaft_y, 1, shaft_h, _c("#d9f99d"))
		_rect(x + w - 7, shaft_y, 4, shaft_h, _c("#3f6212"))
		_rect(x + w - 3, shaft_y, 2, shaft_h, _c("#263d0b"))

		var node_step := 26
		if is_top:
			var ny := cap_y - node_step
			while ny > y + 3:
				_draw_bamboo_node_ring(x, ny, w)
				ny -= node_step
		else:
			var ny2 := cap_y + cap_height + node_step
			while ny2 < y + h - 4:
				_draw_bamboo_node_ring(x, ny2, w)
				ny2 += node_step

		for leaf in leaves:
			var ly: float = cap_y - leaf.offset_y if is_top else cap_y + cap_height + leaf.offset_y
			if ly > shaft_y + 4 and ly < shaft_y + shaft_h - 6:
				_draw_sprouting_leaf(x, ly, w, leaf.side, leaf.variant, t)

	# Beveled cut-bamboo rim cap at the gap opening
	var cap_x := x - 2
	var cap_w := w + 4
	_rect(cap_x, cap_y, cap_w, cap_height, _c("#142607"))
	_rect(cap_x + 1, cap_y + 1, 4, cap_height - 2, _c("#365314"))
	_rect(cap_x + 5, cap_y + 1, cap_w - 11, cap_height - 2, _c("#65a30d"))
	_rect(cap_x + 9, cap_y + 1, 4, cap_height - 2, _c("#bef264"))
	_rect(cap_x + 10, cap_y + 1, 1, cap_height - 2, _c("#ecfccb"))
	_rect(cap_x + cap_w - 6, cap_y + 1, 5, cap_height - 2, _c("#3f6212"))
	_rect(cap_x + 2, cap_y + cap_height - 2 if is_top else cap_y + 1, cap_w - 4, 1, _c("#d9f99d"))
	_rect(x + 1, cap_y - 1 if is_top else cap_y + cap_height, w - 2, 1, _c("#1a2e05"))

	# Moving pipe telegraph
	if is_moving:
		var pulse := sin(t * 6) > 0
		var marker_y := cap_y + 3
		_rect(cap_x + 4, marker_y, cap_w - 8, 2, _c("#fef08a") if pulse else _c("#38bdf8"))
		var mid_x := _r(cap_x + cap_w / 2.0)
		_rect(mid_x - 2, marker_y - 1, 4, 4, _c("#142607"))
		_rect(mid_x - 1, marker_y, 2, 2, _c("#fef08a"))


func _draw_bamboo_node_ring(x: float, ny: float, w: int) -> void:
	_rect(x - 1, ny, w + 2, 3, _c("#142607"))
	_rect(x, ny, w, 1, _c("#29420b"))
	_rect(x + 1, ny + 1, w - 3, 1, _c("#a3e635"))
	_rect(x + 8, ny + 1, 3, 1, _c("#ecfccb"))


func _draw_sprouting_leaf(x: float, y: float, w: int, side: int, variant: int, t: float) -> void:
	var sway := _r(sin(t * 3.2 + y * 0.1) * 0.7)
	var lx := x - 7 if side == -1 else x + w
	var outline := _c("#142607")
	if side == -1:
		_rect(lx + 3, y - 1, 4, 3, outline)
		_rect(lx, y - 2 + sway, 5, 3, outline)
		_rect(lx + 1, y - 1 + sway, 4, 1, _c("#65a30d"))
		_rect(lx + 2, y - 1 + sway, 2, 1, _c("#a3e635"))
		if variant == 1:
			_rect(lx + 2, y + 2, 4, 2, _c("#4d7c0f"))
	else:
		_rect(lx, y - 1, 4, 3, outline)
		_rect(lx + 2, y - 2 + sway, 5, 3, outline)
		_rect(lx + 2, y - 1 + sway, 4, 1, _c("#65a30d"))
		_rect(lx + 3, y - 1 + sway, 2, 1, _c("#a3e635"))
		if variant == 1:
			_rect(lx + 1, y + 2, 4, 2, _c("#4d7c0f"))


func _draw_collectible_fish(fish: GameEngine.Fish, t: float) -> void:
	var sprite := Sprites.get_golden_fish_sprite()
	var sw := sprite.get_width()
	var sh := sprite.get_height()
	var draw_x := _r(fish.x - sw / 2.0)
	var draw_y := _r(fish.y - sh / 2.0)
	var pulse := sin(t * 6 + fish.phase)
	if pulse > 0:
		var shimmer := Color(254 / 255.0, 240 / 255.0, 138 / 255.0, 0.5)
		_rect(draw_x - 2, draw_y + 3, 1, 2, shimmer)
		_rect(draw_x + sw + 1, draw_y + 3, 1, 2, shimmer)
		_rect(draw_x + 5, draw_y - 2, 2, 1, shimmer)
		_rect(draw_x + 5, draw_y + sh + 1, 2, 1, shimmer)
	draw_texture(sprite, Vector2(draw_x, draw_y))


func _draw_ground(width: int, scroll_x: float) -> void:
	var gy := PLAYABLE_HEIGHT
	_rect(-8, gy, width + 16, 2, _c("#142607"))
	_rect(-8, gy + 2, width + 16, 6, _c("#4d7c0f"))

	var tile_w := 16
	var shift := ((int(_r(scroll_x)) % tile_w) + tile_w) % tile_w
	var x := -shift - tile_w
	while x < width + tile_w:
		_rect(x, gy + 2, 8, 3, _c("#84cc16"))
		_rect(x + 1, gy + 2, 5, 1, _c("#bef264"))
		_rect(x + 4, gy + 7, 3, 2, _c("#365314"))
		_rect(x + 11, gy + 7, 4, 3, _c("#365314"))
		x += tile_w

	_rect(-8, gy + 8, width + 16, GROUND_HEIGHT - 8, _c("#5c3c24"))
	_rect(-8, gy + 16, width + 16, GROUND_HEIGHT - 16, _c("#462c19"))

	var soil_tile := 32
	var soil_shift := ((int(_r(scroll_x)) % soil_tile) + soil_tile) % soil_tile
	var sx := -soil_shift - soil_tile
	while sx < width + soil_tile:
		_rect(sx + 4, gy + 12, 4, 2, _c("#7c5335"))
		_rect(sx + 19, gy + 20, 5, 2, _c("#7c5335"))
		_rect(sx + 13, gy + 14, 3, 2, _c("#362112"))
		_rect(sx + 26, gy + 24, 4, 2, _c("#362112"))
		sx += soil_tile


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
		var ring_col := Color(254 / 255.0, 240 / 255.0, 138 / 255.0, 0.35 + 0.2 * sin(t * 14.0))
		_draw_pixel_circle(_r(cat.x), _r(cat.y), 11, ring_col)
	draw_set_transform(pos, cat.rotation, Vector2(cat.scale_x, cat.scale_y))
	var tint := Color.WHITE
	if engine.invincible_timer > 0.0 and int(floor(t * 16.0)) % 2 == 0:
		tint = Color(1.0, 1.0, 1.0, 0.55)
	draw_texture(sprite, Vector2(_r(-sprite.get_width() / 2.0), _r(-sprite.get_height() / 2.0)), tint)
	draw_set_transform(Vector2(shake_x, shake_y))


func _draw_particles(fireflies: bool) -> void:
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
		var s := maxf(1, _r(p.size))
		if p.kind == GameEngine.PK.STAR:
			_rect(px - 1, py, 3, 1, col)
			_rect(px, py - 1, 1, 3, col)
		elif p.kind == GameEngine.PK.LEAF:
			_rect(px, py, 3, 1, col)
			_rect(px + 1, py + 1, 2, 1, col)
		else:
			_rect(px, py, s, s, col)
