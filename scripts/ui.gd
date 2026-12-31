class_name Ui
extends RefCounted

const W := 390.0
const H := 844.0
const BLUE := Color("0a7aff")
const GREEN := Color("34c759")
const RED := Color("ff3b30")
const ORANGE := Color("ff9f0a")
const YELLOW := Color("e0a100")
const INK := Color("111114")
const GRAY := Color("85858b")
const LINE := Color("d4d4d8")
const PAPER := Color("f2f2f7")
const BUBBLE := Color("e9e9eb")

const BASE_FONT := preload("res://assets/fonts/NotoSansKR.ttf")
const JAPANESE_FONT := "res://assets/fonts/NotoSansJP.ttf"

static var _fonts := {}


static func font(weight := 400) -> Font:
	var profile := GamePreferences.ui("meta.fontProfile")
	var key := "%s:%d" % [profile, weight]
	if not _fonts.has(key):
		var face := FontVariation.new()
		var japanese := profile == "jp_sans"
		face.base_font = load(JAPANESE_FONT) if japanese else BASE_FONT
		if japanese:
			face.fallbacks = [BASE_FONT]
		face.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		_fonts[key] = face
	return _fonts[key]


static func measure(text: String, font_size: int, weight := 400, width := -1.0) -> Vector2:
	return font(weight).get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, font_size, -1,
		TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)


static func label(parent: Node, text: String, rect: Rect2, font_size: int, color: Color, weight := 400, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_override("font", font(weight))
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", color)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.horizontal_alignment = align
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.clip_text = true
	node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	return node


## Wrapped text sized to its own height, so callers can stack content below it.
static func para(parent: Node, text: String, pos: Vector2, width: float, font_size: int, color: Color, weight := 400, align := HORIZONTAL_ALIGNMENT_LEFT, line_gap := 0) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_override("font", font(weight))
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", color)
	node.add_theme_constant_override("line_spacing", line_gap)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.horizontal_alignment = align
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(node)
	node.position = pos
	node.size = Vector2(width, 0)
	node.size.y = node.get_minimum_size().y
	var tall := measure(text, font_size, weight, width)
	var rows := roundf(tall.y / maxf(font(weight).get_height(font_size), 1.0))
	node.size.y = maxf(node.size.y, tall.y + rows * line_gap)
	return node


static func box(color: Color, radius := 0.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(radius))
	style.corner_detail = 12
	return style


static func panel(parent: Node, rect: Rect2, color: Color, radius := 0.0) -> Panel:
	var node := Panel.new()
	node.add_theme_stylebox_override("panel", box(color, radius))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	return node


static func wallpaper(parent: Node) -> TextureRect:
	return picture(parent, load("res://assets/photos/%s.jpg" % CaseFile.current.wallpaper), Rect2(0, 0, W, H))


static func image(parent: Node, path: String, rect: Rect2, tint := Color.WHITE) -> TextureRect:
	return picture(parent, load("res://assets/%s.svg" % path), rect, tint)


static func picture(parent: Node, texture: Texture2D, rect: Rect2, tint := Color.WHITE) -> TextureRect:
	var node := TextureRect.new()
	node.texture = texture
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	node.modulate = tint
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	return node


static func gradient(parent: Node, rect: Rect2, top: Color, bottom: Color, radius := 0.0) -> TextureRect:
	var ramp := Gradient.new()
	ramp.set_color(0, top)
	ramp.set_color(1, bottom)
	var fill := GradientTexture2D.new()
	fill.gradient = ramp
	fill.fill_from = Vector2(0, 0)
	fill.fill_to = Vector2(0, 1)
	var node := TextureRect.new()
	node.texture = fill
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if radius > 0.0:
		var shape := ShaderMaterial.new()
		shape.shader = PhotoScene.GRAIN
		shape.set_shader_parameter("grain", 0.0)
		shape.set_shader_parameter("radius", radius)
		shape.set_shader_parameter("extent", rect.size)
		node.material = shape
		## Cards that grow to fit their text would otherwise keep the first size's corners and lose the rest.
		node.resized.connect(func() -> void: shape.set_shader_parameter("extent", node.size))
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	return node


static func frost(parent: Node, tint: Color, amount := 1.0) -> ColorRect:
	var node := ColorRect.new()
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://assets/shaders/frost.gdshader")
	glass.set_shader_parameter("tint", tint)
	glass.set_shader_parameter("amount", amount)
	node.material = glass
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	node.size = Vector2(W, H)
	return node


## Same look as frost over the wallpaper, without reading the screen back.
static func blurred_wall(parent: Node, dim: float) -> void:
	var node := TextureRect.new()
	node.texture = load("res://assets/photos/%s_blur.png" % CaseFile.current.wallpaper)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.modulate = Color.WHITE.lerp(Color.BLACK, dim)
	parent.add_child(node)
	node.size = Vector2(W, H)


static func symbol(parent: Node, name: String, rect: Rect2, tint := Color.WHITE) -> TextureRect:
	return image(parent, "symbols/" + name, rect, tint)


static func blank(parent: Node, rect: Rect2) -> Control:
	var node := Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	return node


static func layer(parent: Node) -> Control:
	return blank(parent, Rect2(0, 0, W, H))


static func touch(parent: Node, rect: Rect2, action := Callable(), feedback := TouchArea.Feedback.FADE) -> TouchArea:
	var node := TouchArea.new()
	node.feedback = feedback
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	if action.is_valid():
		node.tapped.connect(action)
	return node


static func text_button(parent: Node, text: String, rect: Rect2, color: Color, action: Callable, font_size := 17, weight := 400, align := HORIZONTAL_ALIGNMENT_CENTER) -> TouchArea:
	var node := touch(parent, rect, action)
	label(node, text, Rect2(Vector2.ZERO, rect.size), font_size, color, weight, align)
	return node


static func fill_button(parent: Node, text: String, rect: Rect2, color: Color, action: Callable, ink := Color.WHITE) -> TouchArea:
	var node := touch(parent, rect, action)
	panel(node, Rect2(Vector2.ZERO, rect.size), color, 14)
	label(node, text, Rect2(Vector2.ZERO, rect.size), 17, ink, 600, HORIZONTAL_ALIGNMENT_CENTER)
	return node


static func avatar(parent: Node, who: String, center: Vector2, diameter: float, person_id := "") -> Control:
	var node := blank(parent, Rect2(center - Vector2.ONE * diameter * 0.5, Vector2.ONE * diameter))
	if CaseFile.current.portraits.has(who):
		PhotoScene.make(node, CaseFile.current.portraits[who], Rect2(Vector2.ZERO, node.size)).radius = diameter * 0.5
		return node
	var known := not CaseFile.current.strangers.has(who)
	var role: String = CaseFile.current.avatar_roles.get(person_id, "")
	var tone := Color("a5aab8") if not known else (Color("e58a6b") if role == "family" else Color("6d8fd6"))
	panel(node, Rect2(Vector2.ZERO, node.size), tone, diameter * 0.5)
	if known:
		label(node, who.substr(0, 1), Rect2(Vector2.ZERO, node.size), int(diameter * 0.44), Color.WHITE, 600, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		symbol(node, "person", Rect2(node.size * 0.17, node.size * 0.66))
	return node


static func clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
