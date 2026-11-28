class_name Sprites
extends RefCounted
## Port of src/game/sprites.ts — pixel matrices baked into ImageTextures.

const CAT_FRAME_FLAP: Array[String] = [
	".........OO......OO...",
	"........OBBO....OBBO..",
	"........OBPOOOOOOBPO..",
	".......OBBBBBBBBBBBBO.",
	".......OBBSBBBSBBBBBO.",
	".......OBBGEBBBGEBBBO.",
	"..OO...OBBBBBPBBBBBBO.",
	".OBBO..OWWWWWWWWWWWWO.",
	".OBSO.OCCCCCCCCCCCCO..",
	"..OBBOOBBBBBBBBLBBO...",
	"..OBBBBBBSBBBSBBBBO...",
	"...OBBBBBBBBBBBBBO....",
	"...OWWOBBBBBBBOWWO....",
	"....OO.OBBBBBO.OO.....",
	".......OWWOOWWO.......",
	"........OO..OO........",
]

const CAT_FRAME_GLIDE: Array[String] = [
	".........OO......OO...",
	"........OBBO....OBBO..",
	"........OBPOOOOOOBPO..",
	".......OBBBBBBBBBBBBO.",
	".......OBBSBBBSBBBBBO.",
	".......OBBGEBBBGEBBBO.",
	".......OBBBBBPBBBBBBO.",
	".OOO...OWWWWWWWWWWWWO.",
	"OBBSOOOCCCCCLLLLCCCCO.",
	"OOBBBBBBBBBBBBBBBBO...",
	"..OBBBBSBBBSBBBBBBO...",
	"...OBBBBBBBBBBBBBO....",
	"...OBBBOWWOBBBOWWO....",
	"....OO..OO..OO..OO....",
	"......................",
	"......................",
]

const CAT_FRAME_FALL: Array[String] = [
	".........OO......OO...",
	"........OBBO....OBBO..",
	"........OBPOOOOOOBPO..",
	".......OBBBBBBBBBBBBO.",
	".......OBBSBBBSBBBBBO.",
	".......OBBGEBBBGEBBBO.",
	".......OBBBBBPBBBBBBO.",
	"....OO.OWWWWWWWWWWWWO.",
	"...OBBOCCCCCCCCCCCCO..",
	"..OBSOOBBBBBBBBLBBO...",
	"..OBBOOBBSBBBSBBBBO...",
	"...OO..OBBBBBBBBBO....",
	".......OWWOBBBOWWO....",
	"........OOOBBBOOO.....",
	"..........OWWO........",
	"...........OO.........",
]

const CAT_FRAME_BLINK: Array[String] = [
	".........OO......OO...",
	"........OBBO....OBBO..",
	"........OBPOOOOOOBPO..",
	".......OBBBBBBBBBBBBO.",
	".......OBBSBBBSBBBBBO.",
	".......OBBOOOBBOOOBBO.",
	".......OBBBBBPBBBBBBO.",
	".OOO...OWWWWWWWWWWWWO.",
	"OBBSOOOCCCCCLLLLCCCCO.",
	"OOBBBBBBBBBBBBBBBBO...",
	"..OBBBBSBBBSBBBBBBO...",
	"...OBBBBBBBBBBBBBO....",
	"...OBBBOWWOBBBOWWO....",
	"....OO..OO..OO..OO....",
	"......................",
	"......................",
]

const CAT_FRAME_BONK: Array[String] = [
	".........OO......OO...",
	"........OBBO....OBBO..",
	"........OBPOOOOOOBPO..",
	".......OBBBBBBBBBBBBO.",
	".......OBBSBBBSBBBBBO.",
	".......OBOOBBBBOOBBBO.",
	".......OBOBBPBBOBBBBO.",
	".OOO...OWWWWWWWWWWWWO.",
	"OBBSOOOCCCCCLLLLCCCCO.",
	"OOBBBBBBBBBBBBBBBBO...",
	"..OBBBBSBBBSBBBBBBO...",
	"...OBBBBBBBBBBBBBO....",
	"...OWWOBBBBBBBOWWO....",
	"....OO.OBBBBBO.OO.....",
	"........OO..OO........",
	"......................",
]

const SKIN_PALETTES := {
	"ginger": {
		"O": "#261710", "B": "#f59e0b", "S": "#c2410c", "D": "#d97706", "W": "#fef3c7",
		"P": "#fb7185", "E": "#15803d", "G": "#ffffff", "C": "#dc2626", "L": "#fde047",
	},
	"calico": {
		"O": "#241b17", "B": "#fffbeb", "S": "#ea580c", "D": "#44403c", "W": "#ffffff",
		"P": "#f472b6", "E": "#b45309", "G": "#ffffff", "C": "#0d9488", "L": "#fde047",
	},
	"tuxedo": {
		"O": "#0f172a", "B": "#27272a", "S": "#3f3f46", "D": "#18181b", "W": "#f8fafc",
		"P": "#fda4af", "E": "#eab308", "G": "#ffffff", "C": "#e11d48", "L": "#fde047",
	},
}

const GOLDEN_FISH_MATRIX: Array[String] = [
	"....OOOO....",
	"..OOYYYYOO..",
	"OOGYYYYYEYO.",
	"OYOYYYYYYYO.",
	"OYOYYYYYYDO.",
	"OOGYYYYYDDO.",
	"..OODDDDOO..",
	"....OOOO....",
]

const FISH_PALETTE := {
	"O": "#451a03", "Y": "#facc15", "G": "#fef9c3", "D": "#ea580c", "E": "#1e293b",
}

static var _image_cache := {}
static var _texture_cache := {}


static func _bake_matrix(matrix: Array[String], palette: Dictionary) -> Image:
	var h := matrix.size()
	var w := matrix[0].length()
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in h:
		var row: String = matrix[y]
		for x in w:
			var ch := row[x]
			if ch == "." or not palette.has(ch):
				continue
			img.set_pixel(x, y, Color(palette[ch]))
	return img


static func _frame_matrix(frame: String) -> Array[String]:
	match frame:
		"flap":
			return CAT_FRAME_FLAP
		"fall":
			return CAT_FRAME_FALL
		"blink":
			return CAT_FRAME_BLINK
		"bonk":
			return CAT_FRAME_BONK
	return CAT_FRAME_GLIDE


static func get_cat_image(skin: String, frame: String) -> Image:
	var key := "cat_%s_%s" % [skin, frame]
	if _image_cache.has(key):
		return _image_cache[key]
	var img := _bake_matrix(_frame_matrix(frame), SKIN_PALETTES[skin])
	if skin == "calico":
		# Dark charcoal calico patch on ear/back (true 3-color look)
		var patch := Color("#332924")
		img.fill_rect(Rect2i(9, 1, 2, 2), patch)
		img.fill_rect(Rect2i(10, 4, 3, 2), patch)
		img.fill_rect(Rect2i(2, 8, 2, 2), patch)
		img.fill_rect(Rect2i(10, 10, 4, 2), patch)
	_image_cache[key] = img
	return img


static func get_cat_sprite(skin: String, frame: String) -> ImageTexture:
	var key := "cat_%s_%s" % [skin, frame]
	if not _texture_cache.has(key):
		_texture_cache[key] = ImageTexture.create_from_image(get_cat_image(skin, frame))
	return _texture_cache[key]


static func get_golden_fish_sprite() -> ImageTexture:
	if not _texture_cache.has("golden_fish"):
		var img := _bake_matrix(GOLDEN_FISH_MATRIX, FISH_PALETTE)
		_texture_cache["golden_fish"] = ImageTexture.create_from_image(img)
	return _texture_cache["golden_fish"]
