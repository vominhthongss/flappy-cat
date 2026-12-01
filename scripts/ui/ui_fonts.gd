class_name UiFonts
extends RefCounted
## Font pixel 8-bit cho toàn bộ chữ trong game (tạo bởi tools/build_fonts.py):
## Galmuri11 (Latin/Việt/Nhật/Hàn/Hán) -> Flappy Pixel CJK (Hán Trung còn thiếu)
## -> Noto Sans Thai (tiếng Thái, không có bản pixel).

const MAIN_PATH := "res://assets/fonts/Galmuri11-subset.ttf"
const MONO_PATH := "res://assets/fonts/GalmuriMono11-subset.ttf"
const FALLBACK_PATHS: Array[String] = [
	"res://assets/fonts/FlappyPixelCJK-subset.ttf",
	"res://assets/fonts/NotoSansThai-Medium.ttf",
]

static var _cache := {}
static var _fallbacks: Array[Font] = []


static func _load_fallbacks() -> Array[Font]:
	if _fallbacks.is_empty():
		for path in FALLBACK_PATHS:
			if ResourceLoader.exists(path):
				var f: Font = load(path)
				if f != null:
					_make_crisp(f, path.contains("Pixel"))
					_fallbacks.append(f)
	return _fallbacks


static func _make_crisp(font: Font, pixel: bool) -> void:
	# Pixel font: tắt khử răng cưa + hinting để nét chữ vuông vức
	if font is FontFile and pixel:
		var ff := font as FontFile
		ff.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		ff.hinting = TextServer.HINTING_NONE
		ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED


static func _load_font(path: String, extra_fallbacks: Array[Font] = []) -> Font:
	if not _cache.has(path):
		var f: Font = load(path)
		_make_crisp(f, true)
		if f is FontFile:
			var chain: Array[Font] = extra_fallbacks.duplicate()
			chain.append_array(_load_fallbacks())
			(f as FontFile).fallbacks = chain
		_cache[path] = f
	return _cache[path]


## Giữ lại để tương thích nơi gọi; chuỗi fallback pixel không phụ thuộc ngôn ngữ.
static func set_language(_lang: String) -> void:
	var main := chakra()
	if ThemeDB.fallback_font != null and ThemeDB.fallback_font != main:
		_make_crisp(ThemeDB.fallback_font, true)
		if ThemeDB.fallback_font is FontFile:
			(ThemeDB.fallback_font as FontFile).fallbacks = _load_fallbacks()


## Font chữ chính (tên cũ giữ nguyên để khỏi sửa nơi gọi; weight bỏ qua vì bản đậm thiếu dấu tiếng Việt).
static func chakra(_weight: int = 500) -> Font:
	return _load_font(MAIN_PATH)


## Font số/đơn cách (điểm, đồng hồ); thiếu chữ thì rơi về font chính.
static func mono(_weight: int = 700) -> Font:
	return _load_font(MONO_PATH, [chakra()])
