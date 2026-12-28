class_name MapApp
extends AppView

const SHEET := 452.0

var _map: MapView
var _sheet: Control


func build() -> void:
	var node := page(Color("f2efe9"))
	_map = MapView.new()
	_map.plan = CaseFile.current.map
	_map.places = CaseFile.current.places()
	node.add_child(_map)
	_map.size = Vector2(Ui.W, SHEET + 24)
	_map.place_selected.connect(_select)
	_map.focus_on(CaseFile.current.map["focus"], false)
	_map.selected = ""
	Ui.panel(node, Rect2(0, 0, Ui.W, 52), Color(1, 1, 1, 0.55))
	var paper := TouchArea.new()
	paper.feedback = TouchArea.Feedback.NONE
	node.add_child(paper)
	paper.position.y = SHEET
	paper.size = Vector2(Ui.W, Ui.H - SHEET)
	Ui.panel(paper, Rect2(0, 0, Ui.W, 440), Color("f7f7f9"), 20)
	Ui.panel(paper, Rect2(Ui.W * 0.5 - 18, 7, 36, 5), Color("c5c5ca"), 3)
	_sheet = Ui.blank(paper, Rect2(0, 0, Ui.W, Ui.H - SHEET))
	push(node)
	_history()


func _history() -> void:
	_map.selected = ""
	_map.queue_redraw()
	_swap()
	Ui.label(_sheet, "방문한 장소", Rect2(20, 22, 200, 30), 20, Ui.INK, 700)
	Ui.label(_sheet, CaseFile.current.map["status"], Rect2(Ui.W - 180, 24, 160, 26), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	var pan := Pan.make(_sheet, Rect2(0, 60, Ui.W, _sheet.size.y - 60))
	var rows := []
	for place in CaseFile.current.places():
		rows.append({"icon": "pin", "tint": Color("8e8e93"), "title": place["name"], "sub": place["when"], "action": _select.bind(place["id"])})
	pan.set_extent(group(pan.content, 0, rows) + 14.0)


func _select(place_id: String) -> void:
	os.director.place_seen(place_id)
	_map.focus_on(place_id)
	_swap()
	for place in CaseFile.current.places():
		if place["id"] != place_id:
			continue
		Ui.label(_sheet, place["name"], Rect2(20, 22, Ui.W - 90, 34), 23, Ui.INK, 700)
		var shut := Ui.touch(_sheet, Rect2(Ui.W - 54, 20, 36, 36), _history)
		Ui.panel(shut, Rect2(3, 3, 30, 30), Color("e2e2e7"), 15)
		Ui.label(shut, "×", Rect2(3, 1, 30, 30), 21, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_CENTER)
		var card := Ui.panel(_sheet, Rect2(16, 72, Ui.W - 32, 150), Color.WHITE, 12)
		Ui.label(card, "방문 시각", Rect2(16, 12, 200, 20), 13, Ui.GRAY)
		Ui.label(card, place["when"], Rect2(16, 32, 320, 28), 19, Ui.INK, 600)
		Ui.para(card, place["detail"], Vector2(16, 72), Ui.W - 64, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 2)


func _swap() -> void:
	Ui.clear(_sheet)
	_sheet.modulate.a = 0.0
	create_tween().tween_property(_sheet, "modulate:a", 1.0, 0.2)
