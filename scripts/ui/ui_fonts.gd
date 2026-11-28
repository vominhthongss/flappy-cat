class_name UiFonts
extends RefCounted
## Embedded fonts (Chakra Petch + JetBrains Mono, both with full Vietnamese
## coverage) so text never depends on the system / Google Fonts at runtime.

static var _cache := {}


static func chakra(weight: int = 500) -> Font:
	var path := "res://assets/fonts/ChakraPetch-Medium.ttf"
	if weight >= 700:
		path = "res://assets/fonts/ChakraPetch-Bold.ttf"
	elif weight >= 600:
		path = "res://assets/fonts/ChakraPetch-SemiBold.ttf"
	if not _cache.has(path):
		_cache[path] = load(path)
	return _cache[path]


static func mono(weight: int = 700) -> Font:
	var key := "mono_%d" % weight
	if not _cache.has(key):
		var fv := FontVariation.new()
		fv.base_font = load("res://assets/fonts/JetBrainsMono-Variable.ttf")
		var ts := TextServerManager.get_primary_interface()
		fv.variation_opentype = {ts.name_to_tag("wght"): weight}
		_cache[key] = fv
	return _cache[key]
