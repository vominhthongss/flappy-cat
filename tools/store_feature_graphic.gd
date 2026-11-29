extends Control
## Tạo ảnh nổi bật Google Play 1024x500 (PNG 24-bit RGB, không alpha) từ art game thật.
## Chạy:
##   /Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 \
##     --resolution 1024x500 res://tools/store_feature_graphic.tscn -- store/feature_graphic_1024x500.png

var _out_path := "store/feature_graphic_1024x500.png"


func _ready() -> void:
	AdManager.screenshot_mode = true
	AdManager.hide_banner()

	var args := OS.get_cmdline_user_args()
	if args.size() >= 1 and args[0] != "":
		_out_path = args[0]

	var vp_size := Vector2i(1024, 500)
	get_window().size = vp_size

	var engine := GameEngine.new()
	engine.resize(1024, 500)
	engine.score = 4
	engine.time = 1.2
	engine.scroll_x = 140.0
	engine.game_state = GameEngine.State.PLAYING
	engine.cat.x = 135.0
	engine.cat.y = 112.0
	engine.cat.rotation = -0.18
	engine.cat.flap_timer = 0.12

	# Dựng 3 ống tre + 2 cá vàng cân bố cục khung ngang 1024x500
	engine.pipes.clear()
	engine.fishes.clear()
	var pipe_specs := [
		[62.0, 128.0, 76, false],
		[252.0, 96.0, 74, false],
		[418.0, 134.0, 72, true],
	]
	for spec in pipe_specs:
		var p := GameEngine.Pipe.new()
		p.x = spec[0]
		p.width = GameEngine.PIPE_WIDTH
		p.gap_y = spec[1]
		p.base_gap_y = spec[1]
		p.gap_height = spec[2]
		p.is_moving = spec[3]
		var l1 := GameEngine.LeafDeco.new()
		l1.offset_y = 24
		l1.side = -1
		l1.variant = 0
		p.top_leaves = [l1]
		var l2 := GameEngine.LeafDeco.new()
		l2.offset_y = 26
		l2.side = 1
		l2.variant = 1
		p.bottom_leaves = [l2]
		engine.pipes.append(p)

	for fx in [Vector2(265.0, 96.0), Vector2(431.0, 130.0)]:
		var f := GameEngine.Fish.new()
		f.x = fx.x
		f.y = fx.y
		f.base_y = fx.y
		f.phase = 0.4
		engine.fishes.append(f)

	var sv := SubViewport.new()
	sv.disable_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	sv.size = Vector2i(engine.virtual_width, engine.virtual_height)
	add_child(sv)

	var wr := WorldRenderer.new()
	wr.engine = engine
	wr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sv.add_child(wr)

	var view := TextureRect.new()
	view.texture = sv.get_texture()
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_SCALE
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(view)

	# Khung chữ tiêu đề + bộ 3 chú mèo nổi bật ở trung tâm
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	center.add_child(box)

	var lockup := TitleLockup.new()
	lockup.text = "FLAPPY CAT"
	lockup.font_px = 42.0
	lockup.custom_minimum_size = Vector2(560, 128)
	box.add_child(lockup)

	var cats_row := HBoxContainer.new()
	cats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cats_row.add_theme_constant_override("separation", 28)
	box.add_child(cats_row)

	for sid in ["ginger", "calico", "tuxedo"]:
		var badge := PanelContainer.new()
		badge.add_theme_stylebox_override("panel", UiStyles.panel_box(16, 12))
		var tr := TextureRect.new()
		tr.texture = Sprites.get_cat_sprite(sid, "flap")
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.custom_minimum_size = Vector2(88, 64)
		badge.add_child(tr)
		cats_row.add_child(badge)

	var tag_wrap := CenterContainer.new()
	box.add_child(tag_wrap)
	var tag_panel := PanelContainer.new()
	tag_panel.add_theme_stylebox_override("panel", UiStyles.badge_dark(22, 8, Color("#84cc16")))
	var tag := UiStyles.make_label("2D PIXEL ART BAMBOO ARCADE", UiFonts.chakra(700), 20, Color("#fef08a"))
	tag_panel.add_child(tag)
	tag_wrap.add_child(tag_panel)

	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	var img := get_viewport().get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	if img.get_width() != 1024 or img.get_height() != 500:
		img.resize(1024, 500, Image.INTERPOLATE_LANCZOS)
	var abs_out := ProjectSettings.globalize_path("res://" + _out_path)
	DirAccess.make_dir_recursive_absolute(abs_out.get_base_dir())
	var err := img.save_png(abs_out)
	print("Saved feature graphic -> ", _out_path, " err=", err)
	get_tree().quit(0 if err == OK else 1)
