class_name PopupLayer
extends Control
## Draws floating score popups and the impact flash over the world view at
## native resolution (renderer.ts steps 13 & 14), mapped from world space.

var engine: GameEngine
var world_scale := 1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _draw() -> void:
	if engine == null:
		return
	var s := world_scale
	var sx := floorf(engine.shake_x + 0.5)
	var sy := floorf(engine.shake_y + 0.5)

	if not engine.popups.is_empty():
		var font := UiFonts.chakra(700)
		var font_size := int(round(8.0 * s))
		var shadow := Color("#142607")
		for pop in engine.popups:
			var alpha := clampf(pop.life / pop.max_life, 0.0, 1.0)
			var x := floorf(pop.x + 0.5) + sx
			var y := floorf(pop.y + 0.5) + sy
			var tw := font.get_string_size(pop.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			var base := Vector2(x * s - tw / 2.0, y * s)
			var sc := shadow
			sc.a = alpha
			draw_string(font, base + Vector2(s, s), pop.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, sc)
			var fc: Color = pop.color
			fc.a = alpha
			draw_string(font, base, pop.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, fc)

	if engine.flash_alpha > 0.01:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 251 / 255.0, 235 / 255.0, engine.flash_alpha))
