extends Node
## Chụp tự động 5 ảnh màn hình ĐÚNG KÍCH THƯỚC PIXEL cho Google Play / App Store
## (render qua SubViewport ngoài màn hình nên không bao giờ bị thanh menu macOS cắt chiều cao).
##
## Chạy:
##   godot --path . --rendering-driver opengl3 res://tools/store_screenshots.tscn \
##     -- store/screenshots/iphone_6.3/vi vi 1206x2622

const MAIN_SCENE := preload("res://scenes/main.tscn")

var _out_dir := "store/screenshots/play/en"
var _lang := "en"
var _target_w := 1080
var _target_h := 1920
var _capture_vp: SubViewport


func _ready() -> void:
	AdManager.screenshot_mode = true
	AdManager.hide_banner()

	var args := OS.get_cmdline_user_args()
	if args.size() >= 1 and args[0] != "":
		_out_dir = args[0]
	if args.size() >= 2 and args[1] != "":
		_lang = args[1]
	if args.size() >= 3 and args[2].contains("x"):
		var parts := args[2].split("x")
		_target_w = int(parts[0])
		_target_h = int(parts[1])

	var abs_dir := ProjectSettings.globalize_path("res://" + _out_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)

	# SubViewport đúng pixel mục tiêu + content_scale theo chiều ngang 390px giống điện thoại thật
	var logical_w := 390
	var logical_h := int(round(float(logical_w) * float(_target_h) / float(_target_w)))
	_capture_vp = SubViewport.new()
	_capture_vp.disable_3d = true
	_capture_vp.transparent_bg = false
	_capture_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_capture_vp.size = Vector2i(_target_w, _target_h)
	_capture_vp.size_2d_override = Vector2i(logical_w, logical_h)
	_capture_vp.size_2d_override_stretch = true
	add_child(_capture_vp)

	var main_inst := MAIN_SCENE.instantiate()
	_capture_vp.add_child(main_inst)
	for _i in 4:
		await get_tree().process_frame
		await RenderingServer.frame_post_draw

	# Áp ngôn ngữ mà không ghi đè save thật
	UiFonts.set_language(_lang)
	main_inst._language = _lang
	main_inst.engine.set_language(_lang)
	main_inst.engine.high_score = 42
	main_inst._on_viewport_resized()

	# 01: Màn hình chính
	main_inst._cat_skin = "ginger"
	main_inst.engine.cat_skin = "ginger"
	main_inst.engine.game_state = GameEngine.State.TITLE_MENU
	main_inst.engine.score = 0
	main_inst.engine.time = 0.8
	main_inst.engine._emit_snapshot()
	await _snap(abs_dir + "/01_title.png")

	# 02: Rừng trúc buổi sáng + Cá Vàng +2
	main_inst.engine.game_state = GameEngine.State.PLAYING
	main_inst.engine.score = 4
	main_inst.engine.pipes_cleared = 2
	main_inst.engine.fish_collected = 1
	main_inst.engine.cat_skin = "ginger"
	main_inst._cat_skin = "ginger"
	main_inst.engine.cat.is_dead = false
	main_inst.engine.cat.y = 108.0
	main_inst.engine.cat.rotation = -0.22
	main_inst.engine.cat.flap_timer = 0.14
	main_inst.engine.invincible_timer = 0.0
	_set_showcase_pipes(main_inst.engine, false)
	main_inst.engine._emit_snapshot()
	await _snap(abs_dir + "/02_morning_play.png")

	# 03: Hoàng hôn + ống tre di chuyển (Mèo Tam Thể)
	main_inst.engine.score = 16
	main_inst.engine.pipes_cleared = 12
	main_inst.engine.fish_collected = 2
	main_inst.engine.cat_skin = "calico"
	main_inst._cat_skin = "calico"
	main_inst.engine.cat.y = 92.0
	main_inst.engine.cat.rotation = -0.15
	main_inst.engine.cat.flap_timer = 0.14
	_set_showcase_pipes(main_inst.engine, true)
	main_inst.engine._emit_snapshot()
	await _snap(abs_dir + "/03_sunset_moving.png")

	# 04: Đêm trăng sao + Mèo Mực
	main_inst.engine.score = 28
	main_inst.engine.pipes_cleared = 22
	main_inst.engine.fish_collected = 3
	main_inst.engine.cat_skin = "tuxedo"
	main_inst._cat_skin = "tuxedo"
	main_inst.engine.cat.y = 118.0
	main_inst.engine.cat.rotation = 0.08
	main_inst.engine.cat.flap_timer = 0.0
	_set_showcase_pipes(main_inst.engine, true)
	main_inst.engine._emit_snapshot()
	await _snap(abs_dir + "/04_night_lantern.png")

	# 05: Game Over với huy chương Vàng & nút Tiếp tục giữ chuỗi (xem quảng cáo)
	main_inst.engine.score = 32
	main_inst.engine.high_score = 32
	main_inst.engine.is_new_best = true
	main_inst.engine.pipes_cleared = 24
	main_inst.engine.fish_collected = 4
	main_inst.engine.revives_used = 0
	main_inst.engine.game_state = GameEngine.State.GAME_OVER
	main_inst.engine._emit_snapshot()
	if main_inst._modal != null and main_inst._modal._over_continue_box != null:
		main_inst._modal._over_continue_box.visible = true
		main_inst._modal._over_continue_hint.text = I18n.t(_lang, "continuePrompt")
		main_inst._modal._over_continue_btn.text = I18n.t(_lang, "continueAdBtn")
	await _snap(abs_dir + "/05_gameover_continue.png")

	get_tree().quit(0)


func _set_showcase_pipes(eng: GameEngine, moving: bool) -> void:
	eng.pipes.clear()
	eng.fishes.clear()
	var w := float(eng.virtual_width)
	var xs := [w * 0.56, w * 1.05]
	var ys := [104.0, 136.0]
	for i in xs.size():
		var p := GameEngine.Pipe.new()
		p.x = xs[i]
		p.width = GameEngine.PIPE_WIDTH
		p.gap_y = ys[i]
		p.base_gap_y = ys[i]
		p.gap_height = 70
		p.is_moving = moving and i == 0
		var l := GameEngine.LeafDeco.new()
		l.offset_y = 22
		l.side = -1 if i == 0 else 1
		l.variant = i
		p.top_leaves = [l]
		eng.pipes.append(p)
	var f := GameEngine.Fish.new()
	f.x = xs[0] + GameEngine.PIPE_WIDTH * 0.5
	f.y = ys[0]
	f.base_y = ys[0]
	f.phase = 0.5
	eng.fishes.append(f)


func _snap(abs_path: String) -> void:
	AdManager.hide_banner()
	for _i in 3:
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
	var img := _capture_vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var err := img.save_png(abs_path)
	print("Shot: ", abs_path, " (", img.get_width(), "x", img.get_height(), ") err=", err)
