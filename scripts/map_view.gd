class_name MapView
extends TouchArea
## Draggable city map with the saved location history.

signal place_selected(place_id: String)

const EXTENT := Vector2(936, 832)

var places: Array = []
## From the case: image, names as [text, spot, color, size], and the ids the route passes through.
var plan := {}:
	set(value):
		plan = value
		_image = load("res://assets/photos/%s.svg" % plan["image"])
var selected := ""

var _image: Texture2D
var _at := Vector2.ZERO
var _velocity := Vector2.ZERO
var _glide: Tween


func _init() -> void:
	super()
	claims = Claims.BOTH
	feedback = Feedback.NONE
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tapped_at.connect(_pick)


func focus_on(place_id: String, animated := true) -> void:
	selected = place_id
	for place in places:
		if place["id"] == place_id:
			var goal := _bound(size * Vector2(0.5, 0.42) - _spot(place))
			_velocity = Vector2.ZERO
			if _glide:
				_glide.kill()
			if not animated:
				_move_to(goal)
				return
			_glide = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_glide.tween_method(_move_to, _at, goal, 0.55)
	queue_redraw()


func press(_pos: Vector2) -> void:
	_velocity = Vector2.ZERO


func drag(_total: Vector2, step: Vector2) -> void:
	if _glide:
		_glide.kill()
	_move_to(_bound(_at + step))


func drag_end(_total: Vector2, velocity: Vector2) -> void:
	_velocity = velocity


func _process(delta: float) -> void:
	if _velocity.length() > 8.0:
		_move_to(_bound(_at + _velocity * delta))
		_velocity *= exp(-3.6 * delta)


func _move_to(value: Vector2) -> void:
	_at = value
	queue_redraw()


func _bound(value: Vector2) -> Vector2:
	return value.clamp(size - EXTENT, Vector2.ZERO)


func _spot(place: Dictionary) -> Vector2:
	return Vector2(place["x"], place["y"]) * EXTENT


func _pick(pos: Vector2) -> void:
	var best := ""
	var reach := 34.0
	for place in places:
		var away := (_spot(place) + _at - Vector2(0, 14)).distance_to(pos)
		if away < reach:
			reach = away
			best = place["id"]
	if best != "":
		place_selected.emit(best)


func _draw() -> void:
	draw_texture_rect(_image, Rect2(_at, EXTENT), false)
	for entry in plan["names"]:
		_outlined(entry[0], _at + entry[1] * EXTENT, entry[3] if entry.size() > 3 else 14, entry[2] if entry.size() > 2 else Color("77746c"))
	var route := PackedVector2Array()
	for id in plan["route"]:
		for place in places:
			if place["id"] == id:
				route.append(_spot(place) + _at)
	for i in route.size() - 1:
		draw_dashed_line(route[i], route[i + 1], Color(Ui.BLUE, 0.75), 4.0, 9.0, true, true)
	for place in places:
		if place["id"] != selected:
			_pin(_spot(place) + _at, false)
	for place in places:
		if place["id"] == selected:
			_pin(_spot(place) + _at, true)
			_outlined(place["name"], _spot(place) + _at + Vector2(0, 20), 13, Ui.INK)


func _pin(point: Vector2, on: bool) -> void:
	if not on:
		draw_circle(point, 9.0, Color.WHITE, true, -1.0, true)
		draw_circle(point, 6.5, Ui.RED, true, -1.0, true)
		return
	draw_circle(point, 4.0, Color(0, 0, 0, 0.3), true, -1.0, true)
	draw_texture_rect(preload("res://assets/symbols/pin.svg"), Rect2(point - Vector2(24, 44), Vector2(48, 48)), false, Ui.RED)
	draw_circle(point - Vector2(0, 25), 6.0, Color.WHITE, true, -1.0, true)


func _outlined(text: String, center: Vector2, font_size: int, color: Color) -> void:
	var face := Ui.font(600)
	var wide := face.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var origin := center - Vector2(wide * 0.5, 0)
	draw_string_outline(face, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 5, Color(1, 1, 1, 0.9))
	draw_string(face, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
