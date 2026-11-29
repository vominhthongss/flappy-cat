class_name HudOverlay
extends MarginContainer
## Port of src/components/HudOverlay.tsx

signal mute_toggled
signal pause_toggled

var _lang := "en"
var _state: GameEngine.State = GameEngine.State.TITLE_MENU
var _score := 0
var _high_score := 0
var _muted := false
var _is_revived := false

var _best_panel: PanelContainer
var _best_title: Label
var _best_val: Label
var _score_label: Label
var _mute_btn: Button
var _mute_icon: PixelIcon
var _pause_btn: Button
var _pause_icon: PixelIcon
var _ready_box: Control
var _ready_label: Label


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


func update_state(lang: String, state: GameEngine.State, score: int, high_score: int,
		muted: bool, is_revived: bool = false) -> void:
	_lang = lang
	_state = state
	_score = score
	_high_score = high_score
	_muted = muted
	_is_revived = is_revived
	if is_node_ready():
		refresh()


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(root)

	# --- Top Perimeter HUD ---
	var top := Control.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.custom_minimum_size = Vector2(0, 64)
	top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(top)

	# Top-left: Best score badge
	_best_panel = PanelContainer.new()
	_best_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_best_panel.add_theme_stylebox_override("panel", UiStyles.badge_dark(10, 6, Color("#365314")))
	_best_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	top.add_child(_best_panel)

	var best_row := HBoxContainer.new()
	best_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	best_row.add_theme_constant_override("separation", 6)
	_best_panel.add_child(best_row)

	_best_title = UiStyles.make_label("", UiFonts.chakra(600), 12, Color("#bef264"))
	_best_val = UiStyles.make_label("0", UiFonts.mono(700), 12, Color("#fef6e0"))
	best_row.add_child(_best_title)
	best_row.add_child(_best_val)

	# Top-center: Crisp score
	_score_label = UiStyles.make_label("0", UiFonts.mono(800), 48, Color("#fffbeb"))
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_score_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_score_label.add_theme_color_override("font_outline_color", Color("#1a2e05"))
	_score_label.add_theme_constant_override("outline_size", 8)
	_score_label.add_theme_color_override("font_shadow_color", Color("#1a2e05"))
	_score_label.add_theme_constant_override("shadow_offset_x", 0)
	_score_label.add_theme_constant_override("shadow_offset_y", 4)
	top.add_child(_score_label)

	# Top-right: Mute & Pause buttons (>=44px touch targets)
	var right_row := HBoxContainer.new()
	right_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_row.add_theme_constant_override("separation", 8)
	right_row.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right_row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	top.add_child(right_row)

	_mute_btn = Button.new()
	_mute_btn.custom_minimum_size = Vector2(44, 44)
	UiStyles.apply_ghost_btn(_mute_btn, 16, 0, 0)
	_mute_btn.pressed.connect(func() -> void: mute_toggled.emit())
	_mute_icon = PixelIcon.new().setup(PixelIcon.Kind.VOLUME)
	_mute_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mute_btn.add_child(_mute_icon)
	right_row.add_child(_mute_btn)

	_pause_btn = Button.new()
	_pause_btn.custom_minimum_size = Vector2(44, 44)
	UiStyles.apply_ghost_btn(_pause_btn, 16, 0, 0)
	_pause_btn.pressed.connect(func() -> void: pause_toggled.emit())
	_pause_icon = PixelIcon.new().setup(PixelIcon.Kind.PAUSE)
	_pause_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_btn.add_child(_pause_icon)
	right_row.add_child(_pause_btn)

	# Spacer
	var sp1 := Control.new()
	sp1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(sp1)

	# Ready prompt
	_ready_box = CenterContainer.new()
	_ready_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_ready_box)

	var ready_panel := PanelContainer.new()
	ready_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ready_panel.add_theme_stylebox_override("panel",
		UiStyles.badge_dark(16, 10, Color("#84cc16")).with_shadow(Color(20 / 255.0, 38 / 255.0, 7 / 255.0, 0.5), 4))
	_ready_box.add_child(ready_panel)

	_ready_label = UiStyles.make_label("", UiFonts.chakra(700), 15, Color("#fef08a"))
	_ready_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ready_panel.add_child(_ready_label)

	var sp2 := Control.new()
	sp2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp2.size_flags_stretch_ratio = 0.7
	root.add_child(sp2)


func refresh() -> void:
	var show_score := _state == GameEngine.State.PLAYING \
		or _state == GameEngine.State.READY \
		or _state == GameEngine.State.PAUSED
	var show_pause := _state == GameEngine.State.PLAYING or _state == GameEngine.State.PAUSED

	_best_panel.visible = _state != GameEngine.State.TITLE_MENU
	_best_title.text = I18n.t(_lang, "bestLabel")
	_best_val.text = str(_high_score)

	_score_label.visible = show_score
	_score_label.text = str(_score)

	_mute_icon.setup(PixelIcon.Kind.VOLUME_X if _muted else PixelIcon.Kind.VOLUME)
	_mute_btn.tooltip_text = "%s (M)" % I18n.t(_lang, "unmuteLabel" if _muted else "muteLabel")

	_pause_btn.visible = show_pause
	_pause_icon.setup(PixelIcon.Kind.PLAY if _state == GameEngine.State.PAUSED else PixelIcon.Kind.PAUSE)
	_pause_btn.tooltip_text = "%s (P)" % I18n.t(_lang, "resumeLabel" if _state == GameEngine.State.PAUSED else "pauseLabel")

	_ready_box.visible = _state == GameEngine.State.READY
	_ready_label.text = I18n.t(_lang, "reviveReadyPrompt" if _is_revived else "readyPrompt")
