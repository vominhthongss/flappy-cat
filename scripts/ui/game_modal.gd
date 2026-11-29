class_name GameModal
extends ColorRect
## Port of src/components/GameModal.tsx (Pause & Game Over dialogs + medals).

signal resume_pressed
signal continue_ad_pressed
signal restart_pressed
signal return_title_pressed

var _lang := "en"
var _state: GameEngine.State = GameEngine.State.TITLE_MENU
var _score := 0
var _high_score := 0
var _pipes_cleared := 0
var _fish_collected := 0
var _is_new_best := false
var _can_revive := false
var _cat_skin := "ginger"

var _margin: MarginContainer

# Pause view nodes
var _pause_root: VBoxContainer
var _pause_cat: TextureRect
var _pause_title: Label
var _pause_score_text: Label
var _pause_score_num: Label
var _pause_resume_btn: Button
var _pause_restart_btn: Button
var _pause_menu_btn: Button

# Game over view nodes
var _over_root: VBoxContainer
var _over_title: Label
var _medal_hdr: Label
var _medal_icon: PixelIcon
var _medal_name: Label
var _score_hdr: Label
var _score_val: Label
var _new_badge_panel: PanelContainer
var _new_badge_lbl: Label
var _best_hdr: Label
var _best_val: Label
var _pipes_lbl: Label
var _fish_lbl: Label
var _over_continue_box: VBoxContainer
var _over_continue_hint: Label
var _over_continue_btn: Button
var _over_restart_btn: Button
var _over_menu_btn: Button


func _ready() -> void:
	color = Color(0, 0, 0, 0.5)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	refresh()


func set_safe_margins(left: int, top: int, right: int, bottom: int) -> void:
	if _margin == null:
		return
	_margin.add_theme_constant_override("margin_left", left + 16)
	_margin.add_theme_constant_override("margin_top", top + 16)
	_margin.add_theme_constant_override("margin_right", right + 16)
	_margin.add_theme_constant_override("margin_bottom", bottom + 16)


func update_state(lang: String, state: GameEngine.State, score: int, high_score: int,
		pipes_cleared: int, fish_collected: int, is_new_best: bool, cat_skin: String,
		can_revive: bool = false) -> void:
	_lang = lang
	_state = state
	_score = score
	_high_score = high_score
	_pipes_cleared = pipes_cleared
	_fish_collected = fish_collected
	_is_new_best = is_new_best
	_cat_skin = cat_skin
	_can_revive = can_revive
	if is_node_ready():
		refresh()


func _build_ui() -> void:
	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.add_theme_constant_override("margin_left", 16)
	_margin.add_theme_constant_override("margin_right", 16)
	_margin.add_theme_constant_override("margin_top", 16)
	_margin.add_theme_constant_override("margin_bottom", 16)
	add_child(_margin)

	var center := CenterContainer.new()
	_margin.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(320, 0)
	card.add_theme_stylebox_override("panel", UiStyles.panel_box(20, 20))
	center.add_child(card)

	var stack := VBoxContainer.new()
	card.add_child(stack)

	_build_pause_view(stack)
	_build_gameover_view(stack)


func _build_pause_view(parent: Node) -> void:
	_pause_root = VBoxContainer.new()
	_pause_root.alignment = BoxContainer.ALIGNMENT_CENTER
	_pause_root.add_theme_constant_override("separation", 12)
	parent.add_child(_pause_root)

	var cat_wrap := CenterContainer.new()
	_pause_root.add_child(cat_wrap)
	_pause_cat = TextureRect.new()
	_pause_cat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pause_cat.stretch_mode = TextureRect.STRETCH_SCALE
	_pause_cat.custom_minimum_size = Vector2(66, 48)
	cat_wrap.add_child(_pause_cat)

	_pause_title = UiStyles.make_label("", UiFonts.chakra(700), 28, Color("#2b1d12"))
	_pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pause_root.add_child(_pause_title)

	var sc_row := HBoxContainer.new()
	sc_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sc_row.add_theme_constant_override("separation", 4)
	_pause_root.add_child(sc_row)
	_pause_score_text = UiStyles.make_label("", UiFonts.chakra(500), 14, Color("#5c3c24"))
	_pause_score_num = UiStyles.make_label("0", UiFonts.mono(700), 14, Color("#2b1d12"))
	sc_row.add_child(_pause_score_text)
	sc_row.add_child(_pause_score_num)

	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	_pause_root.add_child(btns)

	_pause_resume_btn = Button.new()
	_pause_resume_btn.custom_minimum_size = Vector2(0, 46)
	UiStyles.apply_primary_btn(_pause_resume_btn, 18)
	_pause_resume_btn.pressed.connect(func() -> void: resume_pressed.emit())
	btns.add_child(_pause_resume_btn)

	_pause_restart_btn = Button.new()
	_pause_restart_btn.custom_minimum_size = Vector2(0, 44)
	UiStyles.apply_secondary_btn(_pause_restart_btn, 16)
	_pause_restart_btn.pressed.connect(func() -> void: restart_pressed.emit())
	btns.add_child(_pause_restart_btn)

	_pause_menu_btn = Button.new()
	_pause_menu_btn.custom_minimum_size = Vector2(0, 44)
	UiStyles.apply_ghost_btn(_pause_menu_btn, 16)
	_pause_menu_btn.pressed.connect(func() -> void: return_title_pressed.emit())
	btns.add_child(_pause_menu_btn)


func _build_gameover_view(parent: Node) -> void:
	_over_root = VBoxContainer.new()
	_over_root.alignment = BoxContainer.ALIGNMENT_CENTER
	_over_root.add_theme_constant_override("separation", 16)
	parent.add_child(_over_root)

	_over_title = UiStyles.make_label("", UiFonts.chakra(700), 28, Color("#b84a08"))
	_over_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_over_root.add_child(_over_title)

	# Scoreboard Panel
	var board := PanelContainer.new()
	board.add_theme_stylebox_override("panel", PixelStyleBox.make(Color("#fffbeb"), Color("#c4ad7b"), 3, 14, 14))
	_over_root.add_child(board)

	var board_row := HBoxContainer.new()
	board_row.add_theme_constant_override("separation", 16)
	board.add_child(board_row)

	# Left: Medal
	var medal_col := VBoxContainer.new()
	medal_col.alignment = BoxContainer.ALIGNMENT_CENTER
	medal_col.add_theme_constant_override("separation", 4)
	board_row.add_child(medal_col)

	_medal_hdr = UiStyles.make_label("", UiFonts.chakra(700), 12, Color("#7c5335"))
	_medal_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	medal_col.add_child(_medal_hdr)

	_medal_icon = PixelIcon.new()
	_medal_icon.custom_minimum_size = Vector2(64, 64)
	medal_col.add_child(_medal_icon)

	_medal_name = UiStyles.make_label("", UiFonts.chakra(700), 12, Color("#5c3c24"))
	_medal_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	medal_col.add_child(_medal_name)

	# Right: Score & Best
	var score_col := VBoxContainer.new()
	score_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_col.alignment = BoxContainer.ALIGNMENT_CENTER
	score_col.add_theme_constant_override("separation", 8)
	board_row.add_child(score_col)

	var s_box := VBoxContainer.new()
	s_box.add_theme_constant_override("separation", 2)
	score_col.add_child(s_box)
	_score_hdr = UiStyles.make_label("", UiFonts.chakra(700), 12, Color("#7c5335"))
	_score_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_score_val = UiStyles.make_label("0", UiFonts.mono(700), 28, Color("#2b1d12"))
	_score_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	s_box.add_child(_score_hdr)
	s_box.add_child(_score_val)

	var b_box := VBoxContainer.new()
	b_box.add_theme_constant_override("separation", 2)
	score_col.add_child(b_box)

	var b_hdr_row := HBoxContainer.new()
	b_hdr_row.alignment = BoxContainer.ALIGNMENT_END
	b_hdr_row.add_theme_constant_override("separation", 6)
	b_box.add_child(b_hdr_row)

	_new_badge_panel = PanelContainer.new()
	_new_badge_panel.add_theme_stylebox_override("panel", PixelStyleBox.make(Color("#dc2626"), Color.TRANSPARENT, 0, 5, 1))
	_new_badge_lbl = UiStyles.make_label("", UiFonts.chakra(700), 10, Color.WHITE)
	_new_badge_panel.add_child(_new_badge_lbl)
	b_hdr_row.add_child(_new_badge_panel)

	_best_hdr = UiStyles.make_label("", UiFonts.chakra(700), 12, Color("#7c5335"))
	b_hdr_row.add_child(_best_hdr)

	_best_val = UiStyles.make_label("0", UiFonts.mono(700), 22, Color("#4d7c0f"))
	_best_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b_box.add_child(_best_val)

	# Breakdown metadata row
	var meta_row := HBoxContainer.new()
	meta_row.alignment = BoxContainer.ALIGNMENT_CENTER
	meta_row.add_theme_constant_override("separation", 10)
	_over_root.add_child(meta_row)

	_pipes_lbl = UiStyles.make_label("", UiFonts.chakra(600), 12, Color("#5c3c24"))
	var dot := UiStyles.make_label("·", UiFonts.chakra(600), 12, Color("#5c3c24"))
	_fish_lbl = UiStyles.make_label("", UiFonts.chakra(600), 12, Color("#5c3c24"))
	meta_row.add_child(_pipes_lbl)
	meta_row.add_child(dot)
	meta_row.add_child(_fish_lbl)

	# Buttons
	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 10)
	_over_root.add_child(btns)

	# Rewarded continue CTA (1x per run when score >= 1)
	_over_continue_box = VBoxContainer.new()
	_over_continue_box.add_theme_constant_override("separation", 4)
	btns.add_child(_over_continue_box)

	_over_continue_hint = UiStyles.make_label("", UiFonts.chakra(600), 12, Color("#4d7c0f"))
	_over_continue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_over_continue_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_over_continue_box.add_child(_over_continue_hint)

	_over_continue_btn = Button.new()
	_over_continue_btn.custom_minimum_size = Vector2(0, 48)
	UiStyles.apply_secondary_btn(_over_continue_btn, 16)
	_over_continue_btn.pressed.connect(func() -> void: continue_ad_pressed.emit())
	_over_continue_box.add_child(_over_continue_btn)

	_over_restart_btn = Button.new()
	_over_restart_btn.custom_minimum_size = Vector2(0, 46)
	UiStyles.apply_primary_btn(_over_restart_btn, 17)
	_over_restart_btn.pressed.connect(func() -> void: restart_pressed.emit())
	btns.add_child(_over_restart_btn)

	_over_menu_btn = Button.new()
	_over_menu_btn.custom_minimum_size = Vector2(0, 42)
	UiStyles.apply_ghost_btn(_over_menu_btn, 15)
	_over_menu_btn.pressed.connect(func() -> void: return_title_pressed.emit())
	btns.add_child(_over_menu_btn)


func _get_medal(score: int) -> Dictionary:
	if score >= 50:
		return {"label": I18n.medal(_lang, "platinum"), "rim": Color("#0e7490"), "face": Color("#67e8f9"), "highlight": Color("#ecfeff"), "ribbon": Color("#0284c7")}
	if score >= 30:
		return {"label": I18n.medal(_lang, "gold"), "rim": Color("#b45309"), "face": Color("#facc15"), "highlight": Color("#fef9c3"), "ribbon": Color("#dc2626")}
	if score >= 15:
		return {"label": I18n.medal(_lang, "silver"), "rim": Color("#475569"), "face": Color("#cbd5e1"), "highlight": Color("#f8fafc"), "ribbon": Color("#2563eb")}
	if score >= 5:
		return {"label": I18n.medal(_lang, "bronze"), "rim": Color("#7c2d12"), "face": Color("#d97706"), "highlight": Color("#fed7aa"), "ribbon": Color("#15803d")}
	return {}


func refresh() -> void:
	visible = _state == GameEngine.State.PAUSED or _state == GameEngine.State.GAME_OVER
	if not visible:
		return

	var is_paused := _state == GameEngine.State.PAUSED
	_pause_root.visible = is_paused
	_over_root.visible = not is_paused

	if is_paused:
		_pause_cat.texture = Sprites.get_cat_sprite(_cat_skin, "glide")
		_pause_title.text = I18n.t(_lang, "pauseTitle")
		_pause_score_text.text = "%s:" % I18n.t(_lang, "currentScore")
		_pause_score_num.text = str(_score)
		_pause_resume_btn.text = I18n.t(_lang, "resumeBtn")
		_pause_restart_btn.text = I18n.t(_lang, "playAgainBtn")
		_pause_menu_btn.text = I18n.t(_lang, "mainMenuBtn")
	else:
		_over_title.text = I18n.t(_lang, "gameOverTitle")
		_medal_hdr.text = I18n.t(_lang, "medalLabel")
		var m := _get_medal(_score)
		if m.is_empty():
			_medal_icon.setup(PixelIcon.Kind.NO_MEDAL)
			_medal_name.visible = false
		else:
			_medal_icon.setup(PixelIcon.Kind.MEDAL, m)
			_medal_name.text = m["label"]
			_medal_name.visible = true

		_score_hdr.text = I18n.t(_lang, "scoreLabel")
		_score_val.text = str(_score)
		_new_badge_panel.visible = _is_new_best
		_new_badge_lbl.text = I18n.t(_lang, "newBadge")
		_best_hdr.text = I18n.t(_lang, "bestLabel")
		_best_val.text = str(_high_score)

		_pipes_lbl.text = "%s: %d" % [I18n.t(_lang, "pipesCleared"), _pipes_cleared]
		_fish_lbl.text = "%s: %d" % [I18n.t(_lang, "goldFishLabel"), _fish_collected]

		var show_continue := _can_revive and AdManager.should_show_rewarded_button()
		_over_continue_box.visible = show_continue
		if show_continue:
			_over_continue_hint.text = I18n.t(_lang, "continuePrompt")
			_over_continue_btn.text = I18n.t(_lang, "continueAdBtn")

		_over_restart_btn.text = I18n.t(_lang, "playAgainBtn")
		_over_menu_btn.text = I18n.t(_lang, "mainMenuBtn")
