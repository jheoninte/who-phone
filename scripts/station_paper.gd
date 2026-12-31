class_name StationPaper
extends TouchArea
## A sheet of paper laid over the phone: a register, a receipt, a list of what is handed over. It shows what the
## phone itself could not know, and is filled in line by line while the player looks on.
##
## sheet: title, office, rows [[label, value, mark]], stamp, sign, foot, field, button.
## field: a line for the player's own name. It is kept on this device only.
## mark: "" is print, "check" a tick, "stamp" a red stamp, "blank" grey for what was never found.

const WIDTH := 326.0
const INK := Color("22252b")
const RED := Color("b3261e")
const STEP := 0.5

signal pressed_button

var showing := false

var _sheet: Control


func setup() -> void:
	feedback = Feedback.NONE
	size = Vector2(Ui.W, Ui.H)
	visible = false


## Seconds until the last line is on the sheet.
static func time_for(sheet: Dictionary) -> float:
	var marks: Array = sheet.get("rows", []).filter(func(row: Array) -> bool: return row.size() > 2 and row[2] != "")
	return 0.9 + marks.size() * STEP + (0.9 if sheet.has("sign") else 0.0) + (0.6 if sheet.has("stamp") else 0.0)


func lay(sheet: Dictionary) -> void:
	Ui.clear(self)
	showing = true
	visible = true
	modulate.a = 1.0
	var shade := Ui.panel(self, Rect2(0, 0, Ui.W, Ui.H), Color(0, 0, 0, 0.42))
	_sheet = Ui.blank(self, Rect2((Ui.W - WIDTH) * 0.5, 0, WIDTH, 10))
	var shadow := Ui.panel(_sheet, Rect2(3, 7, WIDTH, 10), Color(0, 0, 0, 0.3), 5)
	var back := Ui.panel(_sheet, Rect2(0, 0, WIDTH, 10), Color("f6f3ea"), 3)
	Ui.label(_sheet, sheet["title"], Rect2(20, 20, WIDTH - 40, 28), 20, INK, 700, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(_sheet, sheet.get("office", ""), Rect2(20, 48, WIDTH - 40, 20), 13, Color("6d6a62"), 400, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 80.0
	var due := 0.7
	for row: Array in sheet.get("rows", []):
		y = _row(row, y, due)
		if row.size() > 2 and row[2] != "":
			due += STEP
	_line(y)
	if sheet.has("sign"):
		Ui.label(_sheet, sheet["sign"], Rect2(20, y + 14, 110, 44), 14, Color("6d6a62"))
		_scribble(Rect2(130, y + 8, 150, 54), due)
		due += 0.9
		y += 70.0
		_line(y)
	if sheet.get("foot", "") != "":
		var foot := Ui.para(_sheet, whole(sheet["foot"]), Vector2(20, y + 12), WIDTH - 40, 13, Color("8b887f"), 400, HORIZONTAL_ALIGNMENT_LEFT, 2)
		y += foot.size.y + 18.0
	if sheet.has("stamp"):
		_stamp(sheet["stamp"], Rect2(WIDTH - 178, y + (10.0 if sheet.has("foot") else -26.0), 158, 44), 22, due)
		y += 50.0 if sheet.has("foot") else 20.0
		due += 0.6
	y += 20.0
	var field: LineEdit
	if sheet.has("field"):
		field = _name_field(sheet["field"], y)
		y += 92.0
	if sheet.has("button"):
		var button := Ui.fill_button(_sheet, sheet["button"], Rect2(20, y, WIDTH - 40, 48), INK, func() -> void:
			if modulate.a > 0.9:
				if field:
					field.release_focus()
					if field.text.strip_edges() != "":
						EndingRecord.keep_plate(field.text.strip_edges(), CaseFile.current.edition_id)
				pressed_button.emit())
		button.modulate.a = 0.0
		button.create_tween().tween_property(button, "modulate:a", 1.0, 0.3).set_delay(due)
		y += 66.0
	back.size.y = y
	shadow.size.y = y
	_sheet.size.y = y
	_sheet.pivot_offset = _sheet.size * 0.5
	var rest := maxf((Ui.H - y) * 0.5, 60.0)
	shade.modulate.a = 0.0
	_sheet.position.y = Ui.H
	_sheet.rotation = 0.05
	var arrive := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	arrive.tween_property(shade, "modulate:a", 1.0, 0.4)
	arrive.tween_property(_sheet, "position:y", rest, 0.5)
	arrive.tween_property(_sheet, "rotation", -0.012, 0.5)


## The name someone already put on a nameplate is waiting here.
func _name_field(title: String, y: float) -> LineEdit:
	Ui.label(_sheet, title, Rect2(20, y, WIDTH - 40, 20), 14, Color("6d6a62"))
	var field := LineEdit.new()
	field.max_length = 8
	field.text = EndingRecord.plate_name(CaseFile.current.edition_id)
	field.placeholder_text = "名前・ニックネーム" if CaseFile.current.edition_id == "jp" else "이름 또는 별명"
	field.context_menu_enabled = false
	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_theme_font_override("font", Ui.font(600))
	field.add_theme_font_size_override("font_size", 19)
	field.add_theme_color_override("font_color", Color("1f4fa3"))
	field.add_theme_color_override("font_placeholder_color", Color("b5b2a8"))
	field.add_theme_color_override("caret_color", INK)
	for look in ["normal", "focus"]:
		var line := Ui.box(Color(0.13, 0.14, 0.17, 0.05), 4)
		line.content_margin_left = 12
		field.add_theme_stylebox_override(look, line)
	var row := Ui.touch(_sheet, Rect2(20, y + 24, WIDTH - 40, 42), func() -> void:
		field.grab_focus()
		field.edit())
	row.add_child(field)
	field.size = row.size
	## The device's own keyboard covers the lower part of the screen.
	field.focus_entered.connect(func() -> void: create_tween().tween_property(_sheet, "position:y", 60.0, 0.25))
	Ui.label(_sheet, "이름은 이 기기에만 저장됩니다.", Rect2(20, y + 68, WIDTH - 40, 18), 12, Color("8b887f"))
	return field


func take_away() -> void:
	if not showing:
		return
	showing = false
	var leave := create_tween()
	leave.tween_property(self, "modulate:a", 0.0, 0.35)
	leave.tween_callback(func() -> void:
		if not showing:
			visible = false)


func _line(y: float) -> void:
	var rule := Ui.blank(_sheet, Rect2(20, y, WIDTH - 40, 2))
	rule.draw.connect(func() -> void: rule.draw_line(Vector2(0, 0.5), Vector2(rule.size.x, 0.5), Color(0.13, 0.14, 0.17, 0.3), 1.0, true))


## Korean words stay whole at the end of a line.
static func whole(text: String) -> String:
	var words := []
	for word in text.split(" "):
		words.append("\u2060".join(word.split("")))
	return " ".join(words)


func _row(row: Array, y: float, due: float) -> float:
	var mark: String = row[2] if row.size() > 2 else ""
	_line(y)
	var grey := mark == "blank"
	var ink := Color("a5a298") if grey else INK
	if mark in ["", "strike"]:
		Ui.label(_sheet, row[0], Rect2(20, y + 10, 100, 22), 14, Color("6d6a62"))
		var value := Ui.para(_sheet, whole(row[1]), Vector2(116, y + 10), WIDTH - 136, 15, ink, 600)
		if mark == "strike":
			var wide := minf(Ui.measure(row[1], 15, 600).x, WIDTH - 136.0)
			Ui.panel(_sheet, Rect2(116, y + 20, wide, 1.4), Color("756354"))
		return y + maxf(value.size.y + 20.0, 42.0)
	var words := Ui.para(_sheet, whole(row[0]), Vector2(20, y + 11), WIDTH - 118, 14, ink, 500, HORIZONTAL_ALIGNMENT_LEFT, 1)
	var tall := maxf(words.size.y + 22.0, 44.0)
	var spot := Rect2(WIDTH - 88, y + (tall - 28.0) * 0.5, 68, 28)
	match mark:
		"stamp":
			_stamp(row[1], spot, 15, due)
		"check":
			_tick(row[1], spot, due)
		_:
			var none := Ui.label(_sheet, row[1], spot, 13, ink, 400, HORIZONTAL_ALIGNMENT_CENTER)
			none.modulate.a = 0.0
			none.create_tween().tween_property(none, "modulate:a", 1.0, 0.2).set_delay(due)
	return y + tall


func _tick(text: String, spot: Rect2, due: float) -> void:
	Ui.label(_sheet, text, Rect2(spot.position.x - 70, spot.position.y, 104, spot.size.y), 14, INK, 600, HORIZONTAL_ALIGNMENT_RIGHT)
	var box := Ui.blank(_sheet, Rect2(spot.end.x - 24, spot.position.y + 3, 22, 22))
	var drawn := [0.0]
	box.draw.connect(func() -> void:
		box.draw_rect(Rect2(0, 0, 22, 22), Color("8b887f"), false, 1.2)
		_stroke(box, PackedVector2Array([Vector2(4, 11), Vector2(9, 17), Vector2(21, -2)]), drawn[0], Color("1f4fa3"), 2.6))
	_draw_over(box, drawn, due, 0.24)


func _scribble(spot: Rect2, due: float) -> void:
	var pen := Ui.blank(_sheet, spot)
	var way := PackedVector2Array()
	for i in 34:
		var t := i / 33.0
		way.append(Vector2(8 + t * 118 + sin(t * 19.0) * 9.0, 28 + cos(t * 15.0) * (20.0 - t * 14.0)))
	way.append(Vector2(spot.size.x, 22))
	var drawn := [0.0]
	pen.draw.connect(func() -> void: _stroke(pen, way, drawn[0], Color("1c1d22"), 2.2))
	_draw_over(pen, drawn, due, 0.6)


func _draw_over(node: Control, drawn: Array, due: float, seconds: float) -> void:
	node.create_tween().tween_method(func(part: float) -> void:
		drawn[0] = part
		node.queue_redraw(), 0.0, 1.0, seconds).set_delay(due)


## The first part of a line, as far as the pen has come.
static func _stroke(node: Control, way: PackedVector2Array, part: float, ink: Color, wide: float) -> void:
	var whole := 0.0
	for i in way.size() - 1:
		whole += way[i].distance_to(way[i + 1])
	var left := whole * part
	for i in way.size() - 1:
		if left <= 0.0:
			return
		var length := way[i].distance_to(way[i + 1])
		node.draw_line(way[i], way[i].lerp(way[i + 1], minf(left / maxf(length, 0.01), 1.0)), ink, wide, true)
		left -= length


func _stamp(text: String, spot: Rect2, font_size: int, due: float) -> void:
	var mark := Ui.blank(_sheet, spot)
	mark.pivot_offset = spot.size * 0.5
	mark.rotation = -0.09
	var frame := Ui.panel(mark, Rect2(Vector2.ZERO, spot.size), Color.TRANSPARENT, 5)
	var edge := StyleBoxFlat.new()
	edge.bg_color = Color.TRANSPARENT
	edge.border_color = RED
	edge.set_border_width_all(2)
	edge.set_corner_radius_all(5)
	frame.add_theme_stylebox_override("panel", edge)
	Ui.label(mark, text, Rect2(Vector2.ZERO, spot.size), font_size, RED, 700, HORIZONTAL_ALIGNMENT_CENTER)
	mark.modulate.a = 0.0
	mark.scale = Vector2.ONE * 1.7
	var hit := mark.create_tween().set_parallel()
	hit.tween_property(mark, "modulate:a", 0.86, 0.1).set_delay(due)
	hit.tween_property(mark, "scale", Vector2.ONE, 0.13).set_delay(due).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	hit.chain().tween_callback(func() -> void:
		if showing:
			GamePreferences.vibrate(35))
