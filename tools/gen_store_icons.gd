extends SceneTree
## Tạo các file icon còn thiếu cho Google Play & Android 13+ monochrome:
## - assets/icons/android_monochrome.png (432x432 RGBA hình bóng trắng)
## - store/play_store_icon_512.png (512x512 RGBA alpha=1.0)
##
## Chạy: /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script res://tools/gen_store_icons.gd

func _init() -> void:
	# 1. Play Store 512x512 (PNG 32-bit, không trong suốt) từ icon_1024.png
	var icon := Image.new()
	var err := icon.load("res://assets/icons/icon_1024.png")
	if err != OK:
		push_error("Không đọc được res://assets/icons/icon_1024.png: %d" % err)
		quit(1)
		return
	icon.convert(Image.FORMAT_RGBA8)
	icon.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	# Đảm bảo alpha đặc 100%
	for y in 512:
		for x in 512:
			var c := icon.get_pixel(x, y)
			c.a = 1.0
			icon.set_pixel(x, y, c)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://store"))
	var e1 := icon.save_png("res://store/play_store_icon_512.png")
	print("play_store_icon_512.png -> ", e1)

	# 2. Android 13+ adaptive monochrome (432x432, silhouette trắng từ android_fg.png)
	var fg := Image.new()
	var err2 := fg.load("res://assets/icons/android_fg.png")
	if err2 != OK:
		push_error("Không đọc được res://assets/icons/android_fg.png: %d" % err2)
		quit(1)
		return
	fg.convert(Image.FORMAT_RGBA8)
	var mono := Image.create(fg.get_width(), fg.get_height(), false, Image.FORMAT_RGBA8)
	for y in fg.get_height():
		for x in fg.get_width():
			var c := fg.get_pixel(x, y)
			if c.a > 0.1:
				mono.set_pixel(x, y, Color(1.0, 1.0, 1.0, c.a))
			else:
				mono.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
	var e2 := mono.save_png("res://assets/icons/android_monochrome.png")
	print("android_monochrome.png -> ", e2)

	quit(0)
