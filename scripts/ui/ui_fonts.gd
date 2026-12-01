class_name UiFonts
extends RefCounted
## Chữ Latin/tiếng Việt: font pixel 8-bit Galmuri11 (tạo bởi tools/build_fonts.py).
## Chữ Nhật/Hàn/Trung: Noto Sans JP/TC/SC/KR, xếp theo ngôn ngữ đang chọn để chữ Hán đúng dáng.
## Tiếng Thái: Noto Sans Thai.

const MAIN_PATH := "res://assets/fonts/Galmuri11-subset.ttf"
const MONO_PATH := "res://assets/fonts/GalmuriMono11-subset.ttf"
const FALLBACK_PATHS := {
	"ja": "res://assets/fonts/NotoSansJP-Bold-subset.ttf",
	"zh_TW": "res://assets/fonts/NotoSansTC-Bold-subset.ttf",
	"zh_CN": "res://assets/fonts/NotoSansSC-Bold-subset.ttf",
	"ko": "res://assets/fonts/NotoSansKR-Bold-subset.ttf",
	"th": "res://assets/fonts/NotoSansThai-Medium.ttf",
}
const FALLBACK_ORDER := ["ja", "zh_TW", "zh_CN", "ko", "th"]

static var _cache := {}
static var _fallbacks := {}
static var _current_lang := "en"


static func _ensure_fallbacks_loaded() -> void:
	if not _fallbacks.is_empty():
		return
	for code in FALLBACK_PATHS:
		var path: String = FALLBACK_PATHS[code]
		if ResourceLoader.exists(path):
			var f: Font = load(path)
			if f != null:
				_fallbacks[code] = f


static func _ordered_fallbacks(lang: String) -> Array[Font]:
	_ensure_fallbacks_loaded()
	var list: Array[Font] = []
	if _fallbacks.has(lang):
		list.append(_fallbacks[lang])
	for code in FALLBACK_ORDER:
		if _fallbacks.has(code) and not list.has(_fallbacks[code]):
			list.append(_fallbacks[code])
	return list


static func _make_crisp(font: Font) -> void:
	# Pixel font: tắt khử răng cưa + hinting để nét chữ vuông vức
	if font is FontFile:
		var ff := font as FontFile
		ff.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		ff.hinting = TextServer.HINTING_NONE
		ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED


static func _apply_fallbacks(path: String, font: Font) -> void:
	if not font is FontFile:
		return
	var chain: Array[Font] = []
	if path == MONO_PATH:
		chain.append(chakra())
	chain.append_array(_ordered_fallbacks(_current_lang))
	(font as FontFile).fallbacks = chain


static func _load_font(path: String) -> Font:
	if not _cache.has(path):
		var f: Font = load(path)
		_make_crisp(f)
		_cache[path] = f
		_apply_fallbacks(path, f)
	return _cache[path]


## Đổi thứ tự font Noto theo ngôn ngữ (chữ Hán Nhật/Trung phồn/Trung giản khác dáng).
static func set_language(lang: String) -> void:
	_current_lang = lang
	for path in _cache:
		_apply_fallbacks(path, _cache[path])
	var fb := ThemeDB.fallback_font
	if fb is FontFile and fb != chakra():
		(fb as FontFile).fallbacks = _ordered_fallbacks(lang)


## Font chữ chính (tên cũ giữ nguyên để khỏi sửa nơi gọi; weight bỏ qua vì bản đậm thiếu dấu tiếng Việt).
static func chakra(_weight: int = 500) -> Font:
	return _load_font(MAIN_PATH)


## Font số/đơn cách (điểm, đồng hồ); thiếu chữ thì rơi về font chính rồi Noto.
static func mono(_weight: int = 700) -> Font:
	return _load_font(MONO_PATH)
