class_name TitleLockup
extends Control
## Port of the inline SVG bamboo-scroll title lockup (viewBox 360x88).

var text := "FLAPPY CAT"
var font_px := 29.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _vb(s: float, x: float, y: float, w: float, h: float, col: Color, ox := 0.0, oy := 0.0) -> void:
	draw_rect(Rect2(x * s + ox, y * s + oy, w * s, h * s), col)


func _corner(s: float, x: float, y: float, ox := 0.0, oy := 0.0, shadow := Color.TRANSPARENT) -> void:
	# 12x12 square with 3px stroke centred on its edge
	if shadow.a > 0:
		_vb(s, x - 1.5, y - 1.5, 15, 15, shadow, ox, oy)
		return
	_vb(s, x - 1.5, y - 1.5, 15, 15, Color("#142607"))
	_vb(s, x + 1.5, y + 1.5, 9, 9, Color("#84cc16"))


func _draw() -> void:
	var s := size.x / 360.0
	# drop-shadow(0 6px 0 rgba(20,38,7,0.55)) — silhouette offset by 6px
	var sh := Color(20 / 255.0, 38 / 255.0, 7 / 255.0, 0.55)
	_vb(s, 6, 6, 348, 76, sh, 0, 6)
	for p in [Vector2(4, 4), Vector2(344, 4), Vector2(4, 72), Vector2(344, 72)]:
		_corner(s, p.x, p.y, 0, 6, sh)

	_vb(s, 6, 6, 348, 76, Color("#142607"))
	_vb(s, 10, 10, 340, 68, Color("#4d7c0f"))
	_vb(s, 14, 14, 332, 60, Color("#fef6e0"))
	for p in [Vector2(4, 4), Vector2(344, 4), Vector2(4, 72), Vector2(344, 72)]:
		_corner(s, p.x, p.y)
	_vb(s, 326, 16, 10, 4, Color("#65a30d"))
	_vb(s, 332, 21, 8, 4, Color("#84cc16"))

	var font := UiFonts.chakra(700)
	var fs := int(round(font_px * s))
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, Vector2(180 * s - tw / 2.0, 54 * s), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#2b1d12"))
