class_name MapView
extends Control

signal place_selected(place_id: String)

var font: Font
var places: Array = []
var selected := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var hit := _hit(event.position)
		if hit != "":
			selected = hit
			place_selected.emit(hit)
			queue_redraw()
	elif event is InputEventScreenTouch and event.pressed:
		var hit := _hit(event.position)
		if hit != "":
			selected = hit
			place_selected.emit(hit)
			queue_redraw()


func select_place(place_id: String) -> void:
	selected = place_id
	queue_redraw()


func _hit(pos: Vector2) -> String:
	var best := ""
	var best_dist := 22.0
	for place in places:
		var point := _point(place)
		var dist := point.distance_to(pos)
		if dist <= best_dist:
			best_dist = dist
			best = str(place["id"])
	return best


func _point(place: Dictionary) -> Vector2:
	return Vector2(float(place["x"]) * size.x, float(place["y"]) * size.y)


func _draw() -> void:
	var s := size
	if s.x < 4.0 or s.y < 4.0:
		return
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.10, 0.14, 0.18))
	draw_rect(Rect2(0, s.y * 0.78, s.x, s.y * 0.22), Color(0.12, 0.22, 0.30))
	_street(Vector2(0, s.y * 0.34), Vector2(s.x, s.y * 0.30), 10.0)
	_street(Vector2(0, s.y * 0.58), Vector2(s.x, s.y * 0.64), 8.0)
	_street(Vector2(s.x * 0.28, 0), Vector2(s.x * 0.36, s.y), 8.0)
	_street(Vector2(s.x * 0.62, 0), Vector2(s.x * 0.58, s.y), 12.0)
	_block(Rect2(s.x * 0.08, s.y * 0.08, s.x * 0.16, s.y * 0.16))
	_block(Rect2(s.x * 0.40, s.y * 0.10, s.x * 0.14, s.y * 0.14))
	_block(Rect2(s.x * 0.70, s.y * 0.12, s.x * 0.20, s.y * 0.18))
	_block(Rect2(s.x * 0.10, s.y * 0.42, s.x * 0.14, s.y * 0.12))
	_block(Rect2(s.x * 0.40, s.y * 0.46, s.x * 0.12, s.y * 0.10))
	_block(Rect2(s.x * 0.72, s.y * 0.42, s.x * 0.16, s.y * 0.14))
	if font:
		draw_string(font, Vector2(12, s.y - 14), "한강", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.72, 0.82, 0.90, 0.8))
		draw_string(font, Vector2(s.x * 0.60, 22), "성미산로", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.86, 0.88, 0.92, 0.85))
	for place in places:
		var point := _point(place)
		var on := str(place["id"]) == selected
		draw_circle(point, 11.0 if on else 8.0, Color(0.95, 0.42, 0.28) if on else Color(0.98, 0.78, 0.32))
		draw_circle(point, 3.5, Color(0.12, 0.10, 0.08))


func _street(a: Vector2, b: Vector2, width: float) -> void:
	draw_line(a, b, Color(0.28, 0.32, 0.36), width)


func _block(rect: Rect2) -> void:
	draw_rect(rect, Color(0.18, 0.22, 0.26))
