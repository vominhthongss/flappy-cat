class_name PixelIcon
extends Control
## Small vector icons replacing lucide-react (Volume2, VolumeX, Pause, Play)
## and the pixel medal / "no medal" bamboo sprout SVGs from GameModal.

enum Kind { VOLUME, VOLUME_X, PAUSE, PLAY, MEDAL, NO_MEDAL }

var kind: Kind = Kind.VOLUME
var color := Color("#2b1d12")
var medal := {} # rim / face / highlight / ribbon colors


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(p_kind: Kind, p_medal := {}) -> PixelIcon:
	kind = p_kind
	medal = p_medal
	queue_redraw()
	return self


func _draw() -> void:
	match kind:
		Kind.VOLUME, Kind.VOLUME_X, Kind.PAUSE, Kind.PLAY:
			_draw_lucide()
		Kind.MEDAL:
			_draw_medal()
		Kind.NO_MEDAL:
			_draw_no_medal()


func _draw_lucide() -> void:
	# 20x20 icon centred, lucide 24-unit viewBox
	var box := 20.0
	var s := box / 24.0
	var o := (size - Vector2(box, box)) / 2.0
	var lw := 2.0 * s
	var p := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	match kind:
		Kind.VOLUME, Kind.VOLUME_X:
			var speaker := PackedVector2Array([p.call(11, 5), p.call(6, 9), p.call(2, 9), p.call(2, 15),
				p.call(6, 15), p.call(11, 19), p.call(11, 5)])
			draw_polyline(speaker, color, lw, true)
			if kind == Kind.VOLUME:
				draw_arc(p.call(12.0, 12.0), 5.0 * s, -PI / 4, PI / 4, 12, color, lw, true)
				draw_arc(p.call(12.0, 12.0), 10.0 * s, -PI / 4, PI / 4, 16, color, lw, true)
			else:
				draw_line(p.call(22, 9), p.call(16, 15), color, lw, true)
				draw_line(p.call(16, 9), p.call(22, 15), color, lw, true)
		Kind.PAUSE:
			draw_rect(Rect2(p.call(6, 4), Vector2(4, 16) * s), color)
			draw_rect(Rect2(p.call(14, 4), Vector2(4, 16) * s), color)
		Kind.PLAY:
			draw_colored_polygon(PackedVector2Array([p.call(6, 3), p.call(20, 12), p.call(6, 21)]), color)


func _draw_medal() -> void:
	# viewBox 0 0 20 22, preserveAspectRatio meet, in a 64x64 box
	var s := minf(size.x / 20.0, size.y / 22.0)
	var o := (size - Vector2(20, 22) * s) / 2.0
	var r := func(x: float, y: float, w: float, h: float, c: Color) -> void:
		draw_rect(Rect2(o + Vector2(x, y) * s, Vector2(w, h) * s), c)
	var dark := Color("#2b1d12")
	r.call(6, 0, 3, 5, medal["ribbon"])
	r.call(11, 0, 3, 5, medal["ribbon"])
	r.call(4, 5, 12, 14, dark)
	r.call(3, 7, 14, 10, dark)
	r.call(5, 6, 10, 12, medal["rim"])
	r.call(4, 8, 12, 8, medal["rim"])
	r.call(6, 7, 8, 10, medal["face"])
	r.call(5, 9, 10, 6, medal["face"])
	r.call(6, 8, 3, 2, medal["highlight"])
	r.call(9, 10, 2, 4, medal["highlight"])
	r.call(8, 11, 4, 2, medal["highlight"])


func _draw_no_medal() -> void:
	# 64x64 box: 3px #c4ad7b border, #f3e5be bg, 16-unit sprout icon at 40x40
	draw_rect(Rect2(Vector2.ZERO, size), Color("#c4ad7b"))
	draw_rect(Rect2(Vector2(3, 3), size - Vector2(6, 6)), Color("#f3e5be"))
	var s := 40.0 / 16.0
	var o := (size - Vector2(40, 40)) / 2.0
	var r := func(x: float, y: float, w: float, h: float, c: Color) -> void:
		draw_rect(Rect2(o + Vector2(x, y) * s, Vector2(w, h) * s), c)
	r.call(7, 4, 2, 9, Color("#65a30d"))
	r.call(4, 5, 3, 2, Color("#84cc16"))
	r.call(9, 6, 3, 2, Color("#84cc16"))
	r.call(5, 13, 6, 2, Color("#5c3c24"))
