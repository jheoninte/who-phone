class_name PhotoScene
extends Control
## Shows one photo, cropped to fill whatever rect it is given.

const GRAIN := preload("res://assets/shaders/photo.gdshader")

var kind := "":
	set(value):
		kind = value
		_texture = load("res://assets/photos/%s.jpg" % value) if value != "" else null
		queue_redraw()
var gain := 1.0:
	set(value):
		gain = value
		if material:
			(material as ShaderMaterial).set_shader_parameter("gain", value)

var radius := 0.0:
	set(value):
		radius = value
		_shape()

## A wallpaper covers its screen even when its sides are cropped.
var covers := false:
	set(value):
		covers = value
		queue_redraw()

var _texture: Texture2D


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	resized.connect(_shape)
	var grain := ShaderMaterial.new()
	grain.shader = GRAIN
	material = grain


static func make(parent: Node, scene: String, rect: Rect2) -> PhotoScene:
	var node := PhotoScene.new()
	node.kind = scene
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	return node


func _shape() -> void:
	if material:
		(material as ShaderMaterial).set_shader_parameter("radius", radius)
		(material as ShaderMaterial).set_shader_parameter("extent", size)
	queue_redraw()


func _draw() -> void:
	if _texture == null or size.x < 1.0 or size.y < 1.0:
		return
	var full := _texture.get_size()
	# Wide photos stay whole, so a room number at the edge is not cropped away.
	var zoom := minf(size.x / full.x, size.y / full.y) if full.x / full.y > size.x / size.y and not covers else maxf(size.x / full.x, size.y / full.y)
	var shown := full * zoom
	var corner := (size - shown) * 0.5
	draw_texture_rect(_texture, Rect2(corner, shown), false)
	var plate := CaseFile.current.plate if CaseFile.current else {}
	if plate.get("scene", "") == kind and EndingRecord.plate_name() != "":
		_engrave(EndingRecord.plate_name(), plate["at"], corner, zoom)


## The player's name, cut into the blank plate: a light lower edge under dark letters.
func _engrave(text: String, at: Rect2, corner: Vector2, zoom: float) -> void:
	var letters := Ui.font(600)
	var tall := 60
	while tall > 18 and letters.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x > at.size.x - 28.0:
		tall -= 2
	draw_set_transform(corner, 0.0, Vector2.ONE * zoom)
	var base := at.get_center().y + (letters.get_ascent(tall) - letters.get_descent(tall)) * 0.5
	draw_string(letters, Vector2(at.position.x + 1.5, base + 2.0), text, HORIZONTAL_ALIGNMENT_CENTER, at.size.x, tall, Color(1.0, 0.82, 0.68, 0.4))
	draw_string(letters, Vector2(at.position.x, base), text, HORIZONTAL_ALIGNMENT_CENTER, at.size.x, tall, Color(0.09, 0.04, 0.03, 0.94))
