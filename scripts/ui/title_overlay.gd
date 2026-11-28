class_name TitleOverlay
extends MarginContainer
## Port of src/components/TitleOverlay.tsx — portrait-optimized layout.

signal language_selected(lang: String)
signal skin_selected(skin: String)
signal start_pressed

const SKIN_IDS := ["ginger", "calico", "tuxedo"]

var _lang := "en"
var _selected_skin := "ginger"
var _high_score := 0

var _grove_label: Label
var _best_dot: Label
var _best_label: Label
var _en_btn: Button
var _vi_btn: Button
var _lockup: TitleLockup
var _choose_label: Label
var _fish_hint_label: Label
var _skin_buttons := {} # id -> Button
var _skin_labels := {}  # id -> Label
var _start_btn: Button
var _controls_label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	refresh()


func set_safe_margins(left: int, top: int, right: int, bottom: int) -> void:
	add_theme_constant_override("margin_left", left + 16)
	add_theme_constant_override("margin_top", top + 16)
	add_theme_constant_override("margin_right", right + 16)
	add_theme_constant_override("margin_bottom", bottom + 16)


func update_state(lang: String, skin: String, high_score: int) -> void:
	_lang = lang
	_selected_skin = skin
	_high_score = high_score
	if is_node_ready():
		refresh()


func _build_ui() -> void:
	var root_vbox := VBoxContainer.new()
	root_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(root_vbox)

	# --- Top row: grove tag + language switcher (leaving 52px on right for Mute button) ---
	var top_margin := MarginContainer.new()
	top_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_margin.add_theme_constant_override("margin_right", 52)
	root_vbox.add_child(top_margin)

	var top_row := HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_theme_constant_override("separation", 8)
	top_margin.add_child(top_row)

	var meta_panel := PanelContainer.new()
	meta_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meta_panel.add_theme_stylebox_override("panel", UiStyles.badge_light(10, 6))
	meta_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_row.add_child(meta_panel)

	var meta_box := HBoxContainer.new()
	meta_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meta_box.add_theme_constant_override("separation", 6)
	meta_panel.add_child(meta_box)

	_grove_label = UiStyles.make_label("", UiFonts.chakra(600), 12, Color("#1a2e05"))
	_best_dot = UiStyles.make_label("·", UiFonts.chakra(600), 12, Color("#1a2e05"))
	_best_label = UiStyles.make_label("", UiFonts.mono(700), 12, Color("#1a2e05"))
	meta_box.add_child(_grove_label)
	meta_box.add_child(_best_dot)
	meta_box.add_child(_best_label)

	var top_spacer := Control.new()
	top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(top_spacer)

	# Language switcher
	var lang_panel := PanelContainer.new()
	lang_panel.add_theme_stylebox_override("panel",
		PixelStyleBox.make(Color(20 / 255.0, 38 / 255.0, 7 / 255.0, 0.9), Color("#2b1d12"), 2, 3, 3))
	lang_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_row.add_child(lang_panel)

	var lang_box := HBoxContainer.new()
	lang_box.add_theme_constant_override("separation", 2)
	lang_panel.add_child(lang_box)

	_en_btn = _make_lang_btn("EN", "en")
	_vi_btn = _make_lang_btn("VI", "vi")
	lang_box.add_child(_en_btn)
	lang_box.add_child(_vi_btn)

	# --- Middle spacer + center column ---
	var sp1 := Control.new()
	sp1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(sp1)

	var center_col := VBoxContainer.new()
	center_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_col.alignment = BoxContainer.ALIGNMENT_CENTER
	center_col.add_theme_constant_override("separation", 18)
	root_vbox.add_child(center_col)

	# Title Lockup SVG port
	var lockup_wrap := CenterContainer.new()
	lockup_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_col.add_child(lockup_wrap)

	_lockup = TitleLockup.new()
	_lockup.custom_minimum_size = Vector2(320, 78)
	lockup_wrap.add_child(_lockup)

	# Cat skin selector panel
	var skin_panel := PanelContainer.new()
	skin_panel.add_theme_stylebox_override("panel", UiStyles.panel_box(12, 12))
	skin_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_col.add_child(skin_panel)

	var skin_vbox := VBoxContainer.new()
	skin_vbox.add_theme_constant_override("separation", 10)
	skin_panel.add_child(skin_vbox)

	var skin_hdr := HBoxContainer.new()
	skin_vbox.add_child(skin_hdr)

	_choose_label = UiStyles.make_label("", UiFonts.chakra(700), 12, Color("#5c3c24"))
	_choose_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fish_hint_label = UiStyles.make_label("", UiFonts.chakra(700), 12, Color("#4d7c0f"))
	skin_hdr.add_child(_choose_label)
	skin_hdr.add_child(_fish_hint_label)

	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 8)
	skin_vbox.add_child(grid)

	for sid in SKIN_IDS:
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 76)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.pressed.connect(func() -> void: skin_selected.emit(sid))
		grid.add_child(btn)

		var inner := VBoxContainer.new()
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.add_theme_constant_override("separation", 6)
		btn.add_child(inner)

		var tex_wrap := CenterContainer.new()
		tex_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(tex_wrap)

		var preview := TextureRect.new()
		preview.texture = Sprites.get_cat_sprite(sid, "glide")
		preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		preview.stretch_mode = TextureRect.STRETCH_SCALE
		preview.custom_minimum_size = Vector2(44, 32)
		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tex_wrap.add_child(preview)

		var lbl := UiStyles.make_label("", UiFonts.chakra(700), 11, Color("#2b1d12"))
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inner.add_child(lbl)

		_skin_buttons[sid] = btn
		_skin_labels[sid] = lbl

	# Start CTA button
	var btn_wrap := CenterContainer.new()
	btn_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_col.add_child(btn_wrap)

	_start_btn = Button.new()
	_start_btn.custom_minimum_size = Vector2(220, 52)
	UiStyles.apply_primary_btn(_start_btn, 20)
	_start_btn.pressed.connect(func() -> void: start_pressed.emit())
	btn_wrap.add_child(_start_btn)

	var sp2 := Control.new()
	sp2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(sp2)

	# --- Bottom controls hint ---
	var hint_wrap := CenterContainer.new()
	hint_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_child(hint_wrap)

	var hint_panel := PanelContainer.new()
	hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_panel.add_theme_stylebox_override("panel", UiStyles.badge_dark(12, 6, Color("#365314")))
	hint_wrap.add_child(hint_panel)

	_controls_label = UiStyles.make_label("", UiFonts.chakra(500), 11, Color("#fef6e0"))
	_controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_panel.add_child(_controls_label)


func _make_lang_btn(text: String, lang: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(34, 30)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", UiFonts.chakra(700))
	btn.add_theme_font_size_override("font_size", 12)
	btn.pressed.connect(func() -> void: language_selected.emit(lang))
	return btn


func _style_lang_btn(btn: Button, active: bool) -> void:
	var bg := Color("#fef6e0") if active else Color.TRANSPARENT
	var sb := PixelStyleBox.make(bg, Color.TRANSPARENT, 0, 8, 4)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("focus", sb)
	var col := Color("#1a2e05") if active else Color("#d9f99d")
	btn.add_theme_color_override("font_color", col)
	btn.add_theme_color_override("font_hover_color", Color("#1a2e05") if active else Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", col)


func refresh() -> void:
	_grove_label.text = I18n.t(_lang, "groveTag")
	var show_best := _high_score > 0
	_best_dot.visible = show_best
	_best_label.visible = show_best
	if show_best:
		_best_label.text = "%s: %d" % [I18n.t(_lang, "bestLabel"), _high_score]

	_style_lang_btn(_en_btn, _lang == "en")
	_style_lang_btn(_vi_btn, _lang == "vi")

	_lockup.text = I18n.t(_lang, "gameTitle")
	_lockup.font_px = 29.0
	_lockup.queue_redraw()

	_choose_label.text = I18n.t(_lang, "chooseCat")
	_fish_hint_label.text = I18n.t(_lang, "goldFishHint")

	var active_sb := PixelStyleBox.make(Color("#fde68a"), Color("#2b1d12"), 3, 4, 6) \
		.with_insets(Color.TRANSPARENT, 0, Color("#f59e0b"), 3)
	var idle_sb := PixelStyleBox.make(Color("#fffbeb"), Color("#c4ad7b"), 3, 4, 6)
	var idle_hover := PixelStyleBox.make(Color("#fffbeb"), Color("#7c5335"), 3, 4, 6)

	for sid in SKIN_IDS:
		var btn: Button = _skin_buttons[sid]
		var is_active: bool = sid == _selected_skin
		btn.add_theme_stylebox_override("normal", active_sb if is_active else idle_sb)
		btn.add_theme_stylebox_override("hover", active_sb if is_active else idle_hover)
		btn.add_theme_stylebox_override("pressed", active_sb)
		var lbl: Label = _skin_labels[sid]
		lbl.text = I18n.cat_skin(_lang, sid)

	_start_btn.text = I18n.t(_lang, "startBtn")
	_controls_label.text = I18n.t(_lang, "controlsHint")
