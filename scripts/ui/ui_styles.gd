class_name UiStyles
extends RefCounted
## Reusable pixel-art StyleBoxes & button factories matching src/index.css.


static func panel_box(pad_x: float = 16.0, pad_y: float = 16.0) -> PixelStyleBox:
	return PixelStyleBox.make(Color("#fef6e0"), Color("#2b1d12"), 4, pad_x, pad_y) \
		.with_ring(Color("#e8d5a7"), 3) \
		.with_shadow(Color(20 / 255.0, 32 / 255.0, 18 / 255.0, 0.45), 8)


static func badge_light(pad_x: float = 10.0, pad_y: float = 6.0) -> PixelStyleBox:
	return PixelStyleBox.make(Color(254 / 255.0, 246 / 255.0, 224 / 255.0, 0.95), Color("#2b1d12"), 2, pad_x, pad_y)


static func badge_dark(pad_x: float = 12.0, pad_y: float = 6.0, border_col := Color("#365314")) -> PixelStyleBox:
	return PixelStyleBox.make(Color(20 / 255.0, 38 / 255.0, 7 / 255.0, 0.85), border_col, 2, pad_x, pad_y)


static func apply_primary_btn(btn: Button, font_size: int = 18) -> void:
	var normal := PixelStyleBox.make(Color("#e86a17"), Color("#2b1d12"), 3, 18, 10) \
		.with_insets(Color("#ff9c47"), 3, Color("#b84a08"), 3) \
		.with_shadow(Color("#2b1d12"), 4)
	var hover := PixelStyleBox.make(Color("#f47420"), Color("#2b1d12"), 3, 18, 10) \
		.with_insets(Color("#ffaa5c"), 3, Color("#c7520a"), 3) \
		.with_shadow(Color("#2b1d12"), 4)
	var pressed := PixelStyleBox.make(Color("#e86a17"), Color("#2b1d12"), 3, 18, 10) \
		.with_insets(Color("#ff9c47"), 2, Color("#b84a08"), 2) \
		.with_shadow(Color("#2b1d12"), 1)
	pressed.offset_y = 3
	_apply_btn(btn, normal, hover, pressed, Color("#fffbeb"), font_size)


static func apply_secondary_btn(btn: Button, font_size: int = 16) -> void:
	var normal := PixelStyleBox.make(Color("#4d7c0f"), Color("#1a2e05"), 3, 16, 8) \
		.with_insets(Color("#84cc16"), 3, Color("#365314"), 3) \
		.with_shadow(Color("#1a2e05"), 4)
	var hover := PixelStyleBox.make(Color("#578b12"), Color("#1a2e05"), 3, 16, 8) \
		.with_insets(Color("#94db24"), 3, Color("#3d5e17"), 3) \
		.with_shadow(Color("#1a2e05"), 4)
	var pressed := PixelStyleBox.make(Color("#4d7c0f"), Color("#1a2e05"), 3, 16, 8) \
		.with_insets(Color("#84cc16"), 2, Color("#365314"), 2) \
		.with_shadow(Color("#1a2e05"), 1)
	pressed.offset_y = 3
	_apply_btn(btn, normal, hover, pressed, Color("#f7fee7"), font_size)


static func apply_ghost_btn(btn: Button, font_size: int = 16, pad_x: float = 16.0, pad_y: float = 8.0) -> void:
	var sh := Color(20 / 255.0, 32 / 255.0, 18 / 255.0, 0.5)
	var normal := PixelStyleBox.make(Color("#fef6e0"), Color("#2b1d12"), 3, pad_x, pad_y) \
		.with_insets(Color.TRANSPARENT, 0, Color("#d9c28c"), 2) \
		.with_shadow(sh, 3)
	var hover := PixelStyleBox.make(Color("#fffbeb"), Color("#2b1d12"), 3, pad_x, pad_y) \
		.with_insets(Color.TRANSPARENT, 0, Color("#d9c28c"), 2) \
		.with_shadow(sh, 3)
	var pressed := PixelStyleBox.make(Color("#fef6e0"), Color("#2b1d12"), 3, pad_x, pad_y) \
		.with_insets(Color.TRANSPARENT, 0, Color("#d9c28c"), 1) \
		.with_shadow(sh, 1)
	pressed.offset_y = 2
	_apply_btn(btn, normal, hover, pressed, Color("#2b1d12"), font_size)


static func _apply_btn(btn: Button, normal: StyleBox, hover: StyleBox, pressed: StyleBox,
		text_color: Color, font_size: int) -> void:
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color)
	btn.add_theme_color_override("font_pressed_color", text_color)
	btn.add_theme_color_override("font_focus_color", text_color)
	btn.add_theme_font_override("font", UiFonts.chakra(700))
	btn.add_theme_font_size_override("font_size", font_size)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE


static func make_label(text: String, font: Font, size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lbl
