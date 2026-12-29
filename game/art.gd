extends Node
## Loads the sprite sheets and fonts, and hands them out.

class Sheet:
	var tex: Texture2D
	var src: Dictionary = {}   ## name -> part of the picture
	var dst: Dictionary = {}   ## name -> where it goes, in units from its origin
	var box: Dictionary = {}   ## name -> the full square it was drawn in
	var info: Dictionary = {}  ## colours and other extras
	var many: Dictionary = {}  ## movement -> how many frames it has
	var grids: Dictionary = {} ## worked out once: see Pen.bent

	## A frame of a movement that goes round and round. x counts the rounds.
	func loop(tag: String, x: float) -> String:
		var n: int = many.get(tag, 1)
		return "%s_%d" % [tag, int(fposmod(x, 1.0) * n) % n]

	## A frame of a movement that happens once: k goes from 0 to 1.
	func once(tag: String, k: float) -> String:
		var n: int = many.get(tag, 1)
		return "%s_%d" % [tag, clampi(int(k * n), 0, n - 1)]

var _sheets: Dictionary = {}
var _icons: Dictionary = {}
var chonk: Font
var chonk_fat: Font
var chonk_shine: Font
var text: Font
var text_bold: Font
var text_black: Font
var bits: Sheet
var things: Sheet


func _enter_tree() -> void:
	# loaded here rather than preloaded, so a fresh copy of the project can
	# be opened before the editor has imported anything
	chonk = load("res://fonts/Chonk.ttf")
	chonk_fat = load("res://fonts/ChonkFat.ttf")
	chonk_shine = load("res://fonts/ChonkShine.ttf")
	text = load("res://fonts/Text-Medium.ttf")
	text_bold = load("res://fonts/Text-Bold.ttf")
	text_black = load("res://fonts/Text-Black.ttf")
	bits = sheet("bits")
	things = sheet("things")

func sheet(name_: String) -> Sheet:
	if _sheets.has(name_):
		return _sheets[name_]
	var s := Sheet.new()
	s.tex = load("res://art/%s.png" % name_)
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://art/%s.json" % name_))
	if raw is Dictionary:
		for id: String in raw.frames:
			var f: Array = raw.frames[id]
			var k: float = f[6]
			# one empty pixel all round, so edges fade out instead of being cut
			s.src[id] = Rect2(f[0] - 1.0, f[1] - 1.0, f[2] + 2.0, f[3] + 2.0)
			s.dst[id] = Rect2(f[4] - 1.0 / k, f[5] - 1.0 / k, (f[2] + 2.0) / k, (f[3] + 2.0) / k)
			s.box[id] = Rect2(f[7], f[8], f[9] - f[7], f[10] - f[8])
			var cut := id.rfind("_")
			if cut > 0 and id.substr(cut + 1).is_valid_int():
				s.many[id.left(cut)] = maxi(s.many.get(id.left(cut), 0), int(id.substr(cut + 1)) + 1)
		raw.erase("frames")
		s.info = raw
	else:
		push_error("Missing sprite sheet: " + name_)
	_sheets[name_] = s
	return s

## Only true if it is here already: nothing in the scenery is worth a wait.
func has_sheet(name_: String) -> bool:
	return _sheets.has(name_)

## Starts reading a sheet in the background, ready for when it's needed.
func fetch_early(name_: String) -> void:
	if not _sheets.has(name_):
		ResourceLoader.load_threaded_request("res://art/%s.png" % name_)

func picture(name_: String) -> Texture2D:
	return load("res://art/%s.png" % name_)

## Lets go of big sheets that the next chase won't need.
func keep_only(names: Array) -> void:
	for key: String in _sheets.keys():
		if key in names or key in ["cat/wear", "cat/kittens"]:
			continue
		if key.get_slice("/", 0) in ["mice", "cat", "story", "intro", "decor"]:
			_sheets.erase(key)

func drop(name_: String) -> void:
	_sheets.erase(name_)

## A picture from a sheet as a texture for menus, padded back to its square.
func icon(id: String, sheet_name := "icons") -> Texture2D:
	var key := sheet_name + ":" + id
	if _icons.has(key):
		return _icons[key]
	var s := sheet(sheet_name)
	if not s.src.has(id):
		push_error("Missing picture: " + key)
		return null
	var t := AtlasTexture.new()
	var src: Rect2 = s.src[id]
	var dst: Rect2 = s.dst[id]
	var box: Rect2 = s.box[id]
	var k := src.size.x / dst.size.x
	t.atlas = s.tex
	t.region = src
	if sheet_name != "things":
		t.margin = Rect2((dst.position - box.position) * k, box.size * k - src.size)
	t.filter_clip = true
	_icons[key] = t
	return t
