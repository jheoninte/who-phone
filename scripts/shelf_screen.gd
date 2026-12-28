class_name ShelfScreen
extends Control
## The list of cases. Two phones side by side on a wide window, stacked on a tall one.

signal chosen(case: CaseFile)

const TALL := Vector2(390, 844)
const WIDE := Vector2(980, 640)

var _board: Control
var _wide := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	resized.connect(_fit)


func _build() -> void:
	_wide = size.x > size.y
	var space := WIDE if _wide else TALL
	if _board:
		_board.queue_free()
	_board = Ui.blank(self, Rect2(Vector2.ZERO, space))
	var left := 40.0 if _wide else 24.0
	Ui.label(_board, "수신인", Rect2(left, 40, 300, 48), 34, Color.WHITE, 700)
	Ui.label(_board, "주인이 없는 폰을 열고, 무슨 일이 있었는지 맞춥니다.", Rect2(left, 88, space.x - left * 2.0, 26), 15, Color(1, 1, 1, 0.6))
	var cases := CaseShelf.cases()
	for i in cases.size():
		var spot := Rect2(left + i * 456.0, 148, 444, 400) if _wide else Rect2(left, 134 + i * 326.0, space.x - left * 2.0, 312)
		_card(cases[i], spot)
	Ui.label(_board, "다음 폰은 아직 도착하지 않았습니다.", Rect2(left, 572 if _wide else 790, space.x - left * 2.0, 26), 14, Color(1, 1, 1, 0.45), 400, HORIZONTAL_ALIGNMENT_LEFT if _wide else HORIZONTAL_ALIGNMENT_CENTER)
	if Analytics.collecting:
		Ui.label(_board, "Google Analytics로 이용 통계를 수집합니다.", Rect2(left, 598 if _wide else 814, space.x - left * 2.0, 20), 12, Color(1, 1, 1, 0.45), 400, HORIZONTAL_ALIGNMENT_LEFT if _wide else HORIZONTAL_ALIGNMENT_CENTER)
	_fit()


func _fit() -> void:
	if (size.x > size.y) != _wide:
		_build()
		return
	var space := _board.size
	var zoom := minf(minf(size.x / space.x, size.y / space.y), 1.5)
	_board.scale = Vector2.ONE * zoom
	_board.position = (size - space * zoom) * 0.5


func _card(case: CaseFile, spot: Rect2) -> void:
	var saved := AutoSave.read(case)
	var paper := Ui.panel(_board, spot, Color("171a21"), 24)
	var tall := spot.size.y - 40.0
	var phone := Rect2(20, 20, roundf(tall * Ui.W / Ui.H), tall)
	_phone(paper, case, phone, saved)
	var x := phone.end.x + 20.0
	var width := spot.size.x - x - 20.0
	var y := 22.0
	Ui.label(paper, case.title, Rect2(x, y, width, 34), 24, Color.WHITE, 700)
	y += 40.0
	var blurb := Ui.para(paper, case.blurb, Vector2(x, y), width, 15 if _wide else 14, Color(1, 1, 1, 0.74), 400, HORIZONTAL_ALIGNMENT_LEFT, 3)
	y += blurb.size.y + 10.0
	if case.notice != "":
		Ui.para(paper, case.notice, Vector2(x, y), width, 13, Color("e0a880"))
	var low := spot.size.y - 20.0
	var facts: Array[String] = [case.price]
	var seen := EndingRecord.seen_in(case).size()
	if seen > 0:
		facts.append("결말 %d/%d" % [seen, case.ending_ids().size()])
	Ui.label(paper, " · ".join(facts), Rect2(x, low - 76, width, 22), 13, Color(1, 1, 1, 0.55))
	_open_button(paper, "이어하기" if not saved.is_empty() else "폰 열기", Rect2(x, low - 46, width, 46), case)


## The lock screen as it was left, so a started case shows its own time.
func _phone(parent: Control, case: CaseFile, spot: Rect2, saved: Dictionary) -> void:
	Ui.panel(parent, spot.grow(4), Color("4a4d55"), 24)
	Ui.panel(parent, spot.grow(3), Color("050506"), 23)
	PhotoScene.make(parent, case.wallpaper, spot).radius = 20.0
	var clock: Dictionary = saved.get("clock", {"day": case.clock[0], "hour": case.clock[1], "minute": case.clock[2]})
	var zoom := spot.size.x / Ui.W
	Ui.label(parent, StoryClock.date_of(clock["day"]), Rect2(spot.position + Vector2(0, 66) * zoom, Vector2(spot.size.x, 40 * zoom)), 10, Color(1, 1, 1, 0.9), 600, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(parent, "%d:%02d" % [clock["hour"], clock["minute"]], Rect2(spot.position + Vector2(0, 100) * zoom, Vector2(spot.size.x, 110 * zoom)), int(88 * zoom), Color(1, 1, 1, 0.95), 500, HORIZONTAL_ALIGNMENT_CENTER)


func _open_button(parent: Control, text: String, spot: Rect2, case: CaseFile) -> void:
	var button := Button.new()
	button.text = text
	button.add_theme_font_override("font", Ui.font(600))
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_stylebox_override("normal", Ui.box(Ui.BLUE, 12))
	button.add_theme_stylebox_override("hover", Ui.box(Ui.BLUE.lightened(0.12), 12))
	button.add_theme_stylebox_override("pressed", Ui.box(Ui.BLUE.darkened(0.2), 12))
	var ring := Ui.box(Color.TRANSPARENT, 14)
	ring.border_color = Color.WHITE
	ring.set_border_width_all(2)
	ring.set_expand_margin_all(3)
	button.add_theme_stylebox_override("focus", ring)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(func() -> void: chosen.emit(case))
	parent.add_child(button)
	button.position = spot.position
	button.size = spot.size
