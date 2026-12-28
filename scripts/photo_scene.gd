class_name PhotoScene
extends Control

var kind := ""
var font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var s := size
	if s.x < 4.0 or s.y < 4.0:
		return
	match kind:
		"window":
			_window(s)
		"door":
			_door(s)
		"cable":
			_cable(s)
		"paper":
			_paper(s)
		"bus":
			_bus(s)
		"room":
			_room(s)
		"inside":
			_inside(s)
		"watch":
			_watch(s)
		_:
			draw_rect(Rect2(Vector2.ZERO, s), Color(0.2, 0.2, 0.22))


func _window(s: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.08, 0.12, 0.2))
	draw_rect(Rect2(0, s.y * 0.62, s.x, s.y * 0.38), Color(0.12, 0.14, 0.16))
	var cols := 3
	var rows := 3
	var gap_x := s.x * 0.08
	var gap_y := s.y * 0.08
	var cell_w := (s.x - gap_x * 4.0) / float(cols)
	var cell_h := (s.y * 0.5 - gap_y * 3.0) / float(rows)
	for row in rows:
		for col in cols:
			var lit := row == 1 and col == 1
			var origin := Vector2(gap_x + col * (cell_w + gap_x), s.y * 0.08 + row * (cell_h + gap_y))
			draw_rect(Rect2(origin, Vector2(cell_w, cell_h)), Color(0.95, 0.78, 0.38) if lit else Color(0.16, 0.2, 0.28))
			if lit:
				_text("302", origin + Vector2(cell_w * 0.18, cell_h * 0.68), maxi(10, int(s.y * 0.08)), Color(0.25, 0.16, 0.05))
	for i in 7:
		var x := s.x * (0.08 + i * 0.13)
		draw_line(Vector2(x, 4), Vector2(x - 8, s.y - 6), Color(0.7, 0.78, 0.9, 0.28), 1.0)


func _door(s: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.18, 0.16, 0.14))
	draw_rect(Rect2(s.x * 0.18, s.y * 0.06, s.x * 0.64, s.y * 0.72), Color(0.32, 0.24, 0.18))
	draw_rect(Rect2(s.x * 0.24, s.y * 0.12, s.x * 0.52, s.y * 0.28), Color(0.42, 0.5, 0.46))
	draw_circle(Vector2(s.x * 0.7, s.y * 0.48), s.x * 0.025, Color(0.75, 0.68, 0.4))
	draw_rect(Rect2(0, s.y * 0.78, s.x, s.y * 0.22), Color(0.28, 0.26, 0.24))
	var phone := Rect2(s.x * 0.38, s.y * 0.8, s.x * 0.22, s.y * 0.12)
	draw_rect(phone, Color(0.08, 0.08, 0.1))
	draw_rect(Rect2(phone.position + Vector2(3, 3), phone.size - Vector2(6, 6)), Color(0.2, 0.28, 0.4))
	_text("302", Vector2(s.x * 0.4, s.y * 0.2), maxi(11, int(s.y * 0.1)), Color(0.9, 0.86, 0.78))


func _cable(s: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.12, 0.12, 0.13))
	draw_rect(Rect2(s.x * 0.28, s.y * 0.18, s.x * 0.44, s.y * 0.64), Color(0.07, 0.07, 0.08))
	draw_rect(Rect2(s.x * 0.32, s.y * 0.24, s.x * 0.36, s.y * 0.48), Color(0.15, 0.2, 0.3))
	var prev := Vector2(s.x * 0.5, s.y * 0.78)
	for i in 8:
		var nxt := Vector2(s.x * (0.18 + i * 0.08), s.y * (0.86 if i % 2 == 0 else 0.92))
		draw_line(prev, nxt, Color(0.85, 0.85, 0.82), 3.0)
		prev = nxt
	draw_circle(Vector2(s.x * 0.82, s.y * 0.9), 5.0, Color(0.75, 0.75, 0.72))


func _paper(s: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.28, 0.24, 0.2))
	draw_rect(Rect2(s.x * 0.12, s.y * 0.1, s.x * 0.76, s.y * 0.8), Color(0.93, 0.9, 0.82))
	_text("전원을 끄지 말 것", Vector2(s.x * 0.18, s.y * 0.32), maxi(10, int(s.y * 0.08)), Color(0.2, 0.16, 0.12))
	_text("긴급 연락처는", Vector2(s.x * 0.18, s.y * 0.48), maxi(10, int(s.y * 0.07)), Color(0.25, 0.2, 0.16))
	_text("이 주소", Vector2(s.x * 0.18, s.y * 0.62), maxi(10, int(s.y * 0.07)), Color(0.25, 0.2, 0.16))


func _bus(s: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.1, 0.16, 0.2))
	draw_rect(Rect2(s.x * 0.08, s.y * 0.12, s.x * 0.84, s.y * 0.62), Color(0.18, 0.28, 0.34))
	draw_rect(Rect2(s.x * 0.14, s.y * 0.18, s.x * 0.72, s.y * 0.42), Color(0.08, 0.12, 0.16))
	draw_circle(Vector2(s.x * 0.55, s.y * 0.4), s.y * 0.1, Color(0.35, 0.32, 0.3))
	draw_rect(Rect2(0, s.y * 0.78, s.x, s.y * 0.22), Color(0.16, 0.16, 0.18))
	_text("마포", Vector2(s.x * 0.12, s.y * 0.92), maxi(10, int(s.y * 0.08)), Color(0.85, 0.85, 0.8))


func _room(s: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.16, 0.15, 0.18))
	draw_rect(Rect2(0, s.y * 0.7, s.x, s.y * 0.3), Color(0.22, 0.2, 0.2))
	draw_rect(Rect2(s.x * 0.62, s.y * 0.18, s.x * 0.22, s.y * 0.34), Color(0.1, 0.12, 0.16))
	draw_rect(Rect2(s.x * 0.64, s.y * 0.2, s.x * 0.18, s.y * 0.14), Color(0.9, 0.74, 0.36))
	draw_rect(Rect2(s.x * 0.12, s.y * 0.42, s.x * 0.08, s.y * 0.16), Color(0.7, 0.68, 0.62))


func _inside(s: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.14, 0.13, 0.15))
	draw_rect(Rect2(0, s.y * 0.72, s.x, s.y * 0.28), Color(0.22, 0.2, 0.18))
	draw_rect(Rect2(s.x * 0.28, s.y * 0.08, s.x * 0.44, s.y * 0.64), Color(0.32, 0.26, 0.22))
	draw_rect(Rect2(s.x * 0.34, s.y * 0.14, s.x * 0.32, s.y * 0.22), Color(0.18, 0.22, 0.28))
	draw_circle(Vector2(s.x * 0.64, s.y * 0.42), s.x * 0.02, Color(0.78, 0.7, 0.42))
	draw_rect(Rect2(s.x * 0.08, s.y * 0.46, s.x * 0.12, s.y * 0.26), Color(0.55, 0.5, 0.42))
	_text("302", Vector2(s.x * 0.4, s.y * 0.52), maxi(12, int(s.y * 0.1)), Color(0.92, 0.88, 0.8))


func _watch(s: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.42, 0.5, 0.58))
	draw_rect(Rect2(0, s.y * 0.68, s.x, s.y * 0.32), Color(0.28, 0.3, 0.32))
	draw_rect(Rect2(s.x * 0.18, s.y * 0.12, s.x * 0.64, s.y * 0.5), Color(0.22, 0.26, 0.32))
	draw_rect(Rect2(s.x * 0.4, s.y * 0.22, s.x * 0.2, s.y * 0.18), Color(0.95, 0.78, 0.38))
	_text("302", Vector2(s.x * 0.43, s.y * 0.35), maxi(10, int(s.y * 0.07)), Color(0.25, 0.16, 0.05))
	draw_circle(Vector2(s.x * 0.5, s.y * 0.62), s.y * 0.045, Color(0.16, 0.14, 0.14))
	draw_rect(Rect2(s.x * 0.46, s.y * 0.66, s.x * 0.08, s.y * 0.16), Color(0.12, 0.12, 0.14))


func _text(text: String, pos: Vector2, size_px: int, color: Color) -> void:
	if font == null:
		return
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, color)
