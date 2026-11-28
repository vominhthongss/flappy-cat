extends Control
## Root scene controller (port of src/App.tsx).
## Hosts the pixel-art SubViewport inside a portrait phone-aspect stage
## (edge-to-edge on phones, centered on wide desktop screens), plus overlays,
## safe-area handling, keyboard/touch input, and focus-loss auto-pause.

const PORTRAIT_MAX_ASPECT := 0.5625 # 9:16 phone frame on wide screens
const DESKTOP_CLAMP_THRESHOLD := 0.62

var engine: GameEngine
var _language := "en"
var _cat_skin := "ginger"
var _muted := false
var _snapshot := {}

var _bg: ColorRect
var _stage: Control
var _world_view: TextureRect
var _subviewport: SubViewport
var _world_renderer: WorldRenderer
var _popup_layer: PopupLayer
var _hud: HudOverlay
var _title_overlay: TitleOverlay
var _modal: GameModal


func _ready() -> void:
	_language = I18n.load_saved_language()
	_muted = SoundFX.is_muted()

	engine = GameEngine.new()
	engine.set_language(_language)
	_cat_skin = engine.get_cat_skin()
	engine.snapshot_changed.connect(_on_snapshot_changed)

	_build_scene()
	_snapshot = engine.get_snapshot()
	_sync_ui()
	_apply_window_title()

	get_viewport().size_changed.connect(_on_viewport_resized)
	_on_viewport_resized()


func _build_scene() -> void:
	# Outer dark forest backdrop (#122117) visible on sides of wide screens
	_bg = ColorRect.new()
	_bg.color = Color("#122117")
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)

	# Portrait stage (fills full viewport on phones, centered 9:16 on desktop)
	_stage = Control.new()
	_stage.clip_contents = true
	_stage.mouse_filter = Control.MOUSE_FILTER_STOP
	_stage.gui_input.connect(_on_stage_gui_input)
	add_child(_stage)

	# Crisp pixel-art canvas via offscreen SubViewport + nearest-filtered TextureRect
	_subviewport = SubViewport.new()
	_subviewport.disable_3d = true
	_subviewport.transparent_bg = false
	_subviewport.handle_input_locally = false
	_subviewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_subviewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_subviewport.size = Vector2i(engine.virtual_width, engine.virtual_height)
	_stage.add_child(_subviewport)

	_world_renderer = WorldRenderer.new()
	_world_renderer.engine = engine
	_world_renderer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_subviewport.add_child(_world_renderer)

	_world_view = TextureRect.new()
	_world_view.texture = _subviewport.get_texture()
	_world_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_world_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_world_view.stretch_mode = TextureRect.STRETCH_SCALE
	_world_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_world_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_world_view)

	# Crisp native-res popup & impact flash layer
	_popup_layer = PopupLayer.new()
	_popup_layer.engine = engine
	_popup_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.add_child(_popup_layer)

	# Title screen
	_title_overlay = TitleOverlay.new()
	_title_overlay.language_selected.connect(_on_change_language)
	_title_overlay.skin_selected.connect(_on_select_skin)
	_title_overlay.start_pressed.connect(_on_start)
	_stage.add_child(_title_overlay)

	# Perimeter HUD (above title so top-right Mute button stays clickable)
	_hud = HudOverlay.new()
	_hud.mute_toggled.connect(_on_toggle_mute)
	_hud.pause_toggled.connect(_on_toggle_pause)
	_stage.add_child(_hud)

	# Pause & Game Over modals
	_modal = GameModal.new()
	_modal.resume_pressed.connect(_on_toggle_pause)
	_modal.restart_pressed.connect(_on_start)
	_modal.return_title_pressed.connect(_on_return_title)
	_stage.add_child(_modal)


func _on_viewport_resized() -> void:
	var vp_size := get_viewport_rect().size
	if vp_size.x <= 0 or vp_size.y <= 0:
		return

	var aspect := vp_size.x / vp_size.y
	var stage_w := vp_size.x
	var stage_h := vp_size.y
	if aspect > DESKTOP_CLAMP_THRESHOLD:
		stage_w = floorf(vp_size.y * PORTRAIT_MAX_ASPECT)
	var stage_x := floorf((vp_size.x - stage_w) * 0.5)

	_stage.position = Vector2(stage_x, 0)
	_stage.size = Vector2(stage_w, stage_h)

	engine.resize(stage_w, stage_h)
	_subviewport.size = Vector2i(engine.virtual_width, engine.virtual_height)
	_popup_layer.world_scale = stage_h / float(engine.virtual_height)

	_apply_safe_area(vp_size)


func _apply_safe_area(vp_size: Vector2) -> void:
	var left := 0
	var top := 0
	var right := 0
	var bottom := 0

	if OS.has_feature("mobile"):
		var win_size := Vector2(DisplayServer.window_get_size())
		if win_size.x > 0 and win_size.y > 0:
			var safe := DisplayServer.get_display_safe_area()
			var sx := vp_size.x / win_size.x
			var sy := vp_size.y / win_size.y
			left = int(round(safe.position.x * sx))
			top = int(round(safe.position.y * sy))
			right = int(round(maxf(0, win_size.x - safe.end.x) * sx))
			bottom = int(round(maxf(0, win_size.y - safe.end.y) * sy))

	_hud.set_safe_margins(left, top, right, bottom)
	_title_overlay.set_safe_margins(left, top, right, bottom)


func _process(delta: float) -> void:
	var dt := clampf(delta, 0.0, 0.05)
	engine.update(dt)
	_world_renderer.queue_redraw()
	_popup_layer.queue_redraw()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			if engine != null:
				engine.pause_if_playing()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			# Android back button: pause during play or return to title from pause/game over
			if engine == null:
				return
			var st := engine.get_game_state()
			if st == GameEngine.State.PLAYING or st == GameEngine.State.PAUSED:
				engine.toggle_pause()
			elif st == GameEngine.State.GAME_OVER or st == GameEngine.State.READY:
				engine.return_to_title()
			else:
				get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var ke := event as InputEventKey
	if not ke.pressed:
		return

	if ke.keycode == KEY_M:
		if not ke.echo:
			_on_toggle_mute()
			get_viewport().set_input_as_handled()
		return

	if ke.keycode == KEY_ESCAPE or ke.keycode == KEY_P:
		if ke.echo:
			return
		var st := engine.get_game_state()
		if st == GameEngine.State.PLAYING or st == GameEngine.State.PAUSED:
			engine.toggle_pause()
			get_viewport().set_input_as_handled()
		return

	var is_jump := ke.keycode == KEY_SPACE or ke.keycode == KEY_UP or ke.keycode == KEY_W
	var is_confirm := ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER
	if not is_jump and not is_confirm:
		return
	if ke.echo:
		return

	var state := engine.get_game_state()
	if state == GameEngine.State.TITLE_MENU:
		if ke.keycode == KEY_SPACE or is_confirm:
			engine.start_new_game()
			get_viewport().set_input_as_handled()
	elif state == GameEngine.State.READY or state == GameEngine.State.PLAYING:
		if is_jump:
			engine.trigger_jump_input()
			get_viewport().set_input_as_handled()
	elif state == GameEngine.State.GAME_OVER:
		if (ke.keycode == KEY_SPACE or is_confirm) and engine.can_restart_from_game_over():
			engine.start_new_game()
			get_viewport().set_input_as_handled()


func _on_stage_gui_input(event: InputEvent) -> void:
	# pointing/emulate_mouse_from_touch=true converts touch presses into left-click
	# InputEventMouseButton, so handling only MouseButton avoids double-triggering.
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var state := engine.get_game_state()
			if state == GameEngine.State.READY or state == GameEngine.State.PLAYING:
				engine.trigger_jump_input()


func _on_snapshot_changed(snap: Dictionary) -> void:
	_snapshot = snap
	_sync_ui()


func _on_change_language(next_lang: String) -> void:
	SoundFX.play_click()
	_language = next_lang
	I18n.save_language(next_lang)
	engine.set_language(next_lang)
	_apply_window_title()
	_sync_ui()


func _on_toggle_mute() -> void:
	_muted = SoundFX.toggle_mute()
	_sync_ui()


func _on_select_skin(skin: String) -> void:
	SoundFX.play_click()
	_cat_skin = skin
	engine.set_cat_skin(skin)
	_sync_ui()


func _on_start() -> void:
	engine.start_new_game()


func _on_toggle_pause() -> void:
	engine.toggle_pause()


func _on_return_title() -> void:
	engine.return_to_title()


func _apply_window_title() -> void:
	DisplayServer.window_set_title(I18n.t(_language, "docTitle"))


func _sync_ui() -> void:
	var st: GameEngine.State = _snapshot.get("gameState", GameEngine.State.TITLE_MENU)
	var score: int = _snapshot.get("score", 0)
	var high_score: int = _snapshot.get("highScore", 0)
	var pipes_cleared: int = _snapshot.get("pipesCleared", 0)
	var fish_collected: int = _snapshot.get("fishCollected", 0)
	var is_new_best: bool = _snapshot.get("isNewBest", false)

	_title_overlay.visible = st == GameEngine.State.TITLE_MENU
	_title_overlay.update_state(_language, _cat_skin, high_score)
	_hud.update_state(_language, st, score, high_score, _muted)
	_modal.update_state(_language, st, score, high_score, pipes_cleared, fish_collected, is_new_best, _cat_skin)
