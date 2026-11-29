class_name UiFonts
extends RefCounted
## Embedded fonts (Chakra Petch + JetBrains Mono) with dynamic CJK + Thai
## fallback chains ordered by active language (for accurate Han glyph forms).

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


static func _apply_fallbacks_to_font(font: Font, ordered: Array[Font]) -> void:
	if font == null:
		return
	if font is FontFile:
		var ff := font as FontFile
		ff.fallbacks = ordered
	elif font is FontVariation:
		var fv := font as FontVariation
		if fv.base_font is FontFile:
			(fv.base_font as FontFile).fallbacks = ordered


static func set_language(lang: String) -> void:
	_current_lang = lang
	var ordered := _ordered_fallbacks(lang)
	for key in _cache:
		_apply_fallbacks_to_font(_cache[key], ordered)
	if ThemeDB.fallback_font != null:
		_apply_fallbacks_to_font(ThemeDB.fallback_font, ordered)


static func chakra(weight: int = 500) -> Font:
	var path := "res://assets/fonts/ChakraPetch-Medium.ttf"
	if weight >= 700:
		path = "res://assets/fonts/ChakraPetch-Bold.ttf"
	elif weight >= 600:
		path = "res://assets/fonts/ChakraPetch-SemiBold.ttf"
	if not _cache.has(path):
		var f: Font = load(path)
		_apply_fallbacks_to_font(f, _ordered_fallbacks(_current_lang))
		_cache[path] = f
	return _cache[path]


static func mono(weight: int = 700) -> Font:
	var key := "mono_%d" % weight
	if not _cache.has(key):
		var fv := FontVariation.new()
		var base: Font = load("res://assets/fonts/JetBrainsMono-Variable.ttf")
		_apply_fallbacks_to_font(base, _ordered_fallbacks(_current_lang))
		fv.base_font = base
		var ts := TextServerManager.get_primary_interface()
		fv.variation_opentype = {ts.name_to_tag("wght"): weight}
		_cache[key] = fv
	return _cache[key]
