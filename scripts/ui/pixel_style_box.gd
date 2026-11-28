class_name PixelStyleBox
extends StyleBox
## Stepped pixel-art frame — Godot equivalent of the CSS .pixel-panel /
## .pixel-btn-* classes (solid border, inset bevels, hard drop shadow).

var bg := Color.WHITE
var border_color := Color.BLACK
var border := 0
var inset_ring_color := Color.TRANSPARENT
var inset_ring := 0
var inset_top_color := Color.TRANSPARENT
var inset_top := 0
var inset_bottom_color := Color.TRANSPARENT
var inset_bottom := 0
var shadow_color := Color.TRANSPARENT
var shadow_y := 0
var offset_y := 0


static func make(p_bg: Color, p_border_color: Color, p_border: int, pad_x: float, pad_y: float) -> PixelStyleBox:
	var sb := PixelStyleBox.new()
	sb.bg = p_bg
	sb.border_color = p_border_color
	sb.border = p_border
	sb.content_margin_left = pad_x + p_border
	sb.content_margin_top = pad_y + p_border
	sb.content_margin_right = pad_x + p_border
	sb.content_margin_bottom = pad_y + p_border
	return sb


func with_shadow(col: Color, y: int) -> PixelStyleBox:
	shadow_color = col
	shadow_y = y
	return self


func with_insets(top_col: Color, top: int, bottom_col: Color, bottom: int) -> PixelStyleBox:
	inset_top_color = top_col
	inset_top = top
	inset_bottom_color = bottom_col
	inset_bottom = bottom
	return self


func with_ring(col: Color, width: int) -> PixelStyleBox:
	inset_ring_color = col
	inset_ring = width
	return self


func _draw(ci: RID, rect: Rect2) -> void:
	var r := rect
	r.position.y += offset_y
	var rs := RenderingServer
	if shadow_y > 0 and shadow_color.a > 0:
		rs.canvas_item_add_rect(ci, Rect2(r.position + Vector2(0, shadow_y), r.size), shadow_color)
	if border > 0:
		rs.canvas_item_add_rect(ci, r, border_color)
	var inner := r.grow(-border)
	if inner.size.x <= 0 or inner.size.y <= 0:
		return
	if bg.a > 0:
		rs.canvas_item_add_rect(ci, inner, bg)
	if inset_ring > 0:
		var w := float(inset_ring)
		rs.canvas_item_add_rect(ci, Rect2(inner.position, Vector2(inner.size.x, w)), inset_ring_color)
		rs.canvas_item_add_rect(ci, Rect2(inner.position.x, inner.end.y - w, inner.size.x, w), inset_ring_color)
		rs.canvas_item_add_rect(ci, Rect2(inner.position.x, inner.position.y + w, w, inner.size.y - 2 * w), inset_ring_color)
		rs.canvas_item_add_rect(ci, Rect2(inner.end.x - w, inner.position.y + w, w, inner.size.y - 2 * w), inset_ring_color)
	if inset_top > 0:
		rs.canvas_item_add_rect(ci, Rect2(inner.position, Vector2(inner.size.x, inset_top)), inset_top_color)
	if inset_bottom > 0:
		rs.canvas_item_add_rect(ci, Rect2(inner.position.x, inner.end.y - inset_bottom, inner.size.x, inset_bottom), inset_bottom_color)
