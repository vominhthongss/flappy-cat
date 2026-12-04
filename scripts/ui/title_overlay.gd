class_name TitleOverlay
extends MarginContainer
## Portrait-optimized Title Screen with 7-language picker popup, cat skin selector,
## and Store-compliant Privacy Policy + Ad Privacy Options footer.

signal language_selected(lang: String)
signal skin_selected(skin: String)
signal start_pressed
signal privacy_policy_pressed
signal ad_options_pressed
signal support_pressed

const SKIN_IDS := ["ginger", "calico", "tuxedo"]

var _lang := "en"
var _selected_skin := "ginger"
var _high_score := 0
var _show_ad_options := false

var _grove_label: Label
var _best_dot: Label
var _best_label: Label
var _lang_btn: Button
var _lockup: TitleLockup
var _choose_label: Label
var _fish_hint_label: Label
var _skin_buttons := {} # id -> Button
var _skin_labels := {}  # id -> Label
var _start_btn: Button
var _controls_label: Label
var _privacy_btn: Button
var _ad_options_btn: Button
var _support_btn: Button

# Language picker overlay (full rect inside TitleOverlay)
var _lang_popup: ColorRect
var _lang_popup_title: Label
var _lang_popup_btns := {} # lang -> Button
var _lang_popup_close: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_build_lang_popup()
	refresh()


func set_safe_margins(left: int, top: int, right: int, bottom: int) -> void:
	add_theme_constant_override("margin_left", left + 16)
	add_theme_constant_override("margin_top", top + 16)
	add_theme_constant_override("margin_right", right + 16)
	add_theme_constant_override("margin_bottom", bottom + 14)


func update_state(lang: String, skin: String, high_score: int, show_ad_options: bool = false) -> void:
	_lang = lang
	_selected_skin = skin
	_high_score = high_score
	_show_ad_options = show_ad_options
	if is_node_ready():
		refresh()


func close_popups() -> bool:
	if _lang_popup != null and _lang_popup.visible:
		_lang_popup.visible = false
		return true
	return false


func _build_ui() -> void:
	var root_vbox := VBoxContainer.new()
	root_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 6)
	add_child(root_vbox)

	# --- Top row: grove tag + compact language button (leaving 52px on right for Mute button) ---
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

	# Compact language picker button (opens 7-language modal)
	_lang_btn = Button.new()
	_lang_btn.custom_minimum_size = Vector2(56, 44)
	_lang_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_lang_btn.focus_mode = Control.FOCUS_NONE
	_lang_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var lang_sb := PixelStyleBox.make(Color(20 / 255.0, 38 / 255.0, 7 / 255.0, 0.92), Color("#2b1d12"), 2, 10, 5)
	var lang_sb_hover := PixelStyleBox.make(Color(34 / 255.0, 62 / 255.0, 12 / 255.0, 0.96), Color("#84cc16"), 2, 10, 5)
	# Leave room on the right for the drawn caret (font has no ▾ glyph)
	lang_sb.content_margin_right += 10
	lang_sb_hover.content_margin_right += 10
	_lang_btn.add_theme_stylebox_override("normal", lang_sb)
	_lang_btn.add_theme_stylebox_override("hover", lang_sb_hover)
	_lang_btn.add_theme_stylebox_override("pressed", lang_sb_hover)
	_lang_btn.add_theme_stylebox_override("focus", lang_sb)
	_lang_btn.add_theme_color_override("font_color", Color("#fef6e0"))
	_lang_btn.add_theme_color_override("font_hover_color", Color("#fef08a"))
	_lang_btn.add_theme_color_override("font_pressed_color", Color("#fef08a"))
	_lang_btn.add_theme_font_override("font", UiFonts.chakra(700))
	_lang_btn.add_theme_font_size_override("font_size", 12)
	_lang_btn.pressed.connect(_open_lang_popup)
	top_row.add_child(_lang_btn)
	var caret := Control.new()
	caret.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caret.set_anchors_preset(Control.PRESET_FULL_RECT)
	caret.draw.connect(func() -> void:
		var hovered := _lang_btn.is_hovered() or _lang_btn.button_pressed
		var col := Color("#fef08a") if hovered else Color("#fef6e0")
		var cx := caret.size.x - 14.0
		var cy := caret.size.y * 0.5 - 1.0
		caret.draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 4, cy - 2), Vector2(cx + 4, cy - 2), Vector2(cx, cy + 3)]), col))
	_lang_btn.mouse_entered.connect(caret.queue_redraw)
	_lang_btn.mouse_exited.connect(caret.queue_redraw)
	_lang_btn.add_child(caret)

	# --- Middle spacer + center column ---
	var sp1 := Control.new()
	sp1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(sp1)

	var center_col := VBoxContainer.new()
	center_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_col.alignment = BoxContainer.ALIGNMENT_CENTER
	center_col.add_theme_constant_override("separation", 16)
	root_vbox.add_child(center_col)

	# Title Lockup
	var lockup_wrap := CenterContainer.new()
	lockup_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_col.add_child(lockup_wrap)

	_lockup = TitleLockup.new()
	_lockup.custom_minimum_size = Vector2(320, 74)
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
		btn.custom_minimum_size = Vector2(0, 74)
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

	# --- Bottom controls hint + Privacy / Ad Choices links ---
	var footer_vbox := VBoxContainer.new()
	footer_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	footer_vbox.add_theme_constant_override("separation", 6)
	root_vbox.add_child(footer_vbox)

	var hint_wrap := CenterContainer.new()
	hint_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer_vbox.add_child(hint_wrap)

	var hint_panel := PanelContainer.new()
	hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_panel.add_theme_stylebox_override("panel", UiStyles.badge_dark(12, 5, Color("#365314")))
	hint_wrap.add_child(hint_panel)

	_controls_label = UiStyles.make_label("", UiFonts.chakra(500), 11, Color("#fef6e0"))
	_controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_panel.add_child(_controls_label)

	var legal_row := HBoxContainer.new()
	legal_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	legal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	legal_row.add_theme_constant_override("separation", 8)
	footer_vbox.add_child(legal_row)

	_privacy_btn = _make_footer_link_btn()
	_privacy_btn.pressed.connect(func() -> void: privacy_policy_pressed.emit())
	legal_row.add_child(_privacy_btn)

	_support_btn = _make_footer_link_btn()
	_support_btn.pressed.connect(func() -> void: support_pressed.emit())
	legal_row.add_child(_support_btn)

	_ad_options_btn = _make_footer_link_btn()
	_ad_options_btn.pressed.connect(func() -> void: ad_options_pressed.emit())
	legal_row.add_child(_ad_options_btn)


func _make_footer_link_btn() -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb := PixelStyleBox.make(Color(20 / 255.0, 38 / 255.0, 7 / 255.0, 0.72), Color("#365314"), 2, 10, 4)
	var sb_h := PixelStyleBox.make(Color(34 / 255.0, 62 / 255.0, 12 / 255.0, 0.9), Color("#84cc16"), 2, 10, 4)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)
	btn.add_theme_stylebox_override("focus", sb)
	btn.add_theme_color_override("font_color", Color("#d9f99d"))
	btn.add_theme_color_override("font_hover_color", Color("#fef08a"))
	btn.add_theme_color_override("font_pressed_color", Color("#fef08a"))
	btn.add_theme_font_override("font", UiFonts.chakra(600))
	btn.add_theme_font_size_override("font_size", 11)
	return btn


func _build_lang_popup() -> void:
	_lang_popup = ColorRect.new()
	_lang_popup.visible = false
	_lang_popup.color = Color(0, 0, 0, 0.55)
	_lang_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lang_popup.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_lang_popup)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lang_popup.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(290, 0)
	card.add_theme_stylebox_override("panel", UiStyles.panel_box(18, 16))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	card.add_child(vbox)

	_lang_popup_title = UiStyles.make_label("", UiFonts.chakra(700), 20, Color("#2b1d12"))
	_lang_popup_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_lang_popup_title)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	vbox.add_child(grid)

	for code in I18n.SUPPORTED_LANGS:
		var btn := Button.new()
		btn.text = I18n.native_name(code)
		btn.custom_minimum_size = Vector2(122, 44)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", UiFonts.chakra(700))
		btn.add_theme_font_size_override("font_size", 14)
		btn.pressed.connect(_on_pick_language.bind(code))
		grid.add_child(btn)
		_lang_popup_btns[code] = btn

	_lang_popup_close = Button.new()
	_lang_popup_close.custom_minimum_size = Vector2(0, 44)
	UiStyles.apply_ghost_btn(_lang_popup_close, 14)
	_lang_popup_close.pressed.connect(func() -> void:
		SoundFX.play_click()
		_lang_popup.visible = false
	)
	vbox.add_child(_lang_popup_close)


func _open_lang_popup() -> void:
	SoundFX.play_click()
	_refresh_lang_popup()
	_lang_popup.visible = true


func _on_pick_language(code: String) -> void:
	_lang_popup.visible = false
	language_selected.emit(code)


func _refresh_lang_popup() -> void:
	_lang_popup_title.text = I18n.t(_lang, "chooseLanguageTitle")
	_lang_popup_close.text = I18n.t(_lang, "closeBtn")
	var active_sb := PixelStyleBox.make(Color("#4d7c0f"), Color("#1a2e05"), 3, 8, 6) \
		.with_insets(Color("#84cc16"), 2, Color("#365314"), 2)
	var idle_sb := PixelStyleBox.make(Color("#fffbeb"), Color("#c4ad7b"), 3, 8, 6)
	var idle_hover := PixelStyleBox.make(Color("#fde68a"), Color("#2b1d12"), 3, 8, 6)
	for code in I18n.SUPPORTED_LANGS:
		var btn: Button = _lang_popup_btns[code]
		var is_cur: bool = code == _lang
		btn.add_theme_stylebox_override("normal", active_sb if is_cur else idle_sb)
		btn.add_theme_stylebox_override("hover", active_sb if is_cur else idle_hover)
		btn.add_theme_stylebox_override("pressed", active_sb)
		var col := Color("#f7fee7") if is_cur else Color("#2b1d12")
		btn.add_theme_color_override("font_color", col)
		btn.add_theme_color_override("font_hover_color", col)
		btn.add_theme_color_override("font_pressed_color", col)


func refresh() -> void:
	_grove_label.text = I18n.t(_lang, "groveTag")
	var show_best := _high_score > 0
	_best_dot.visible = show_best
	_best_label.visible = show_best
	if show_best:
		_best_label.text = "%s: %d" % [I18n.t(_lang, "bestLabel"), _high_score]

	_lang_btn.text = I18n.short_code(_lang)
	_lang_btn.tooltip_text = I18n.t(_lang, "languageLabel")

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
	_privacy_btn.text = I18n.t(_lang, "privacyPolicyBtn")
	_support_btn.text = I18n.t(_lang, "supportBtn")
	_ad_options_btn.text = I18n.t(_lang, "adOptionsBtn")
	_ad_options_btn.visible = _show_ad_options

	if _lang_popup != null and _lang_popup.visible:
		_refresh_lang_popup()
