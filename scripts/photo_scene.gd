class_name PhotoScene
extends Control
## Draws one photo, cropped to fill whatever rect it is given.

const GRAIN := preload("res://assets/shaders/photo.gdshader")
const NOTE_LINES := ["전원을 끄지 마.", "", "긴급 연락처는", "이 주소로 바꿔 둘 것.", "", "그 사람이 먼저 연다."]

var kind := "":
	set(value):
		kind = value
		_texture = load("res://assets/photos/%s.svg" % value) if value != "" else null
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
	var zoom := maxf(size.x / full.x, size.y / full.y)
	var shown := full * zoom
	var corner := (size - shown) * 0.5
	draw_texture_rect(_texture, Rect2(corner, shown), false)
	if kind == "paper":
		var unit := shown.x / 300.0
		draw_set_transform(corner + Vector2(84, 98) * unit, deg_to_rad(-4.0), Vector2.ONE * unit)
		for i in NOTE_LINES.size():
			draw_string(Ui.PEN_FONT, Vector2(0, 26 + i * 30), NOTE_LINES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("1d2b55"))
		draw_set_transform(Vector2.ZERO)
