class_name PhotoScene
extends Control
## Shows one photo, cropped to fill whatever rect it is given.

const GRAIN := preload("res://assets/shaders/photo.gdshader")

var kind := "":
	set(value):
		kind = value
		var path := asset_path(value, CaseFile.current)
		_texture = load(path) if not path.is_empty() else null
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
var covers := false

## Documents must keep every line visible before zooming.
var whole := false:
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


static func asset_path(scene: String, case: CaseFile) -> String:
	if scene.is_empty() or scene == "taxi_sister_capture":
		return ""
	var asset: String = {"room_front_note": "room_desk", "dorm_duty_log": "dorm_office", "dorm_button_done": "dorm_button"}.get(scene, scene)
	if case != null:
		asset = case.photo_assets.get(asset, asset)
	return "res://assets/photos/%s.jpg" % asset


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
	if kind == "taxi_sister_capture":
		draw_rect(Rect2(Vector2.ZERO, size), Color("f3f3f8"))
		var font_size := maxi(5, int(size.x / 22.0))
		draw_multiline_string(Ui.font(500), Vector2(font_size, font_size * 2), TaxiCase.SISTER_CAPTURE,
			HORIZONTAL_ALIGNMENT_LEFT, size.x - font_size * 2, font_size, -1, Ui.INK)
		return
	if _texture == null or size.x < 1.0 or size.y < 1.0:
		return
	var full := _texture.get_size()
	# Wide photos stay whole, so a room number at the edge is not cropped away.
	var zoom := minf(size.x / full.x, size.y / full.y) if whole or (full.x / full.y > size.x / size.y and not covers) else maxf(size.x / full.x, size.y / full.y)
	var shown := full * zoom
	var corner := (size - shown) * 0.5
	if kind == "dorm_button_done":
		var crop := Rect2(full * Vector2(0.13, 0.14), full * Vector2(0.76, 0.76))
		draw_texture_rect_region(_texture, Rect2(corner, shown), crop, Color(1.2, 1.2, 1.2))
	else:
		draw_texture_rect(_texture, Rect2(corner, shown), false)
	if kind == "room_front_note":
		var note := Rect2(size * Vector2(0.14, 0.58), size * Vector2(0.72, 0.24))
		draw_rect(note, Color("f6e9b7"))
		var text_size := maxi(4, int(note.size.x * 0.052))
		draw_multiline_string(Ui.font(600), note.position + Vector2(text_size, text_size * 1.45), tr(str(CaseFile.current.camera.get("caption", "")), "camera evidence caption"), HORIZONTAL_ALIGNMENT_LEFT, note.size.x - text_size * 2, text_size, -1, Color("343021"), TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
	if kind == "dorm_duty_log":
		_draw_duty_log(corner, shown / Vector2(720, 1280))
	if CaseFile.current is AddresseeCase and CaseFile.current.edition_id == "jp":
		_draw_addressee_ink(corner, zoom)
	var plate := CaseFile.current.plate if CaseFile.current else {}
	if not plate.is_empty() and plate["scene"] == kind and EndingRecord.plate_name(CaseFile.current.edition_id) != "":
		_engrave(EndingRecord.plate_name(CaseFile.current.edition_id), plate["at"], corner, zoom)


func _draw_addressee_ink(corner: Vector2, zoom: float) -> void:
	var lines := (CaseFile.current as AddresseeCase).photo_ink(kind)
	if lines.is_empty():
		return
	if kind == "paper":
		draw_set_transform(corner + Vector2(160, 441) * zoom, -0.227, Vector2.ONE * zoom)
		for i in lines.size():
			draw_string(Ui.font(500), Vector2(0, i * 44), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("484237"))
	else:
		draw_set_transform(corner + Vector2(157, 263) * zoom, -0.02, Vector2.ONE * zoom)
		draw_rect(Rect2(1, 3, 151, 41), Color(0.05, 0.05, 0.04, 0.22))
		draw_rect(Rect2(0, 0, 151, 41), Color("cec5ab"))
		draw_string(Ui.font(600), Vector2(10, 28), lines[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("423e33"))
	draw_set_transform(Vector2.ZERO)


func _draw_duty_log(corner: Vector2, scale_to_photo: Vector2) -> void:
	draw_set_transform(corner + Vector2(535, 816) * scale_to_photo, 0.25, scale_to_photo)
	var lines := ["12월 22일 (화)", "00:57  518호 재실 2", "문밖에서 대답 확인", "01:00  전원 재실 · 순찰 생략",
		"정문 · 세탁실 · 옥상 잠금", "01:24  주방에서 폰 습득", "특이 사항: 이상 없음"]
	for i in lines.size():
		draw_string(Ui.font(500), Vector2(0, i * 15), lines[i], HORIZONTAL_ALIGNMENT_LEFT, 146, 10, Color("3e342c"))
	draw_set_transform(Vector2.ZERO)


## The player's name, cut into the blank plate: a light lower edge under dark letters.
func _engrave(text: String, at: Rect2, corner: Vector2, zoom: float) -> void:
	var letters := Ui.font(600)
	var tall := mini(60, int(at.size.y * 0.72))
	while tall > 18 and letters.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x > at.size.x - 28.0:
		tall -= 2
	draw_set_transform(corner, 0.0, Vector2.ONE * zoom)
	var base := at.get_center().y + (letters.get_ascent(tall) - letters.get_descent(tall)) * 0.5
	draw_string(letters, Vector2(at.position.x + 1.5, base + 2.0), text, HORIZONTAL_ALIGNMENT_CENTER, at.size.x, tall, Color(1.0, 0.82, 0.68, 0.4))
	draw_string(letters, Vector2(at.position.x, base), text, HORIZONTAL_ALIGNMENT_CENTER, at.size.x, tall, Color(0.09, 0.04, 0.03, 0.94))
	draw_set_transform(Vector2.ZERO)
