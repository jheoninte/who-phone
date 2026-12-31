class_name MapApp
extends AppView

const SHEET := 452.0

const LOW := 700.0


## The paper under the map. Its top edge can be pulled down to see more of the city.
class Paper:
	extends TouchArea

	signal moved(step: float)
	signal let_go(speed: float)

	func _init() -> void:
		super()
		feedback = Feedback.NONE
		claims = Claims.VERTICAL

	func drag(_total: Vector2, step: Vector2) -> void:
		moved.emit(step.y)

	func drag_end(_total: Vector2, velocity: Vector2) -> void:
		let_go.emit(velocity.y)


var _paper: Paper
var _slide_paper: Tween
var _map: MapView
var _sheet: Control


func build() -> void:
	var node := page(Color("f2efe9"))
	_map = MapView.new()
	_map.plan = CaseFile.current.map
	_map.places = CaseFile.current.places()
	node.add_child(_map)
	_map.size = Vector2(Ui.W, Ui.H)
	_map.covered = Ui.H - SHEET
	_map.place_selected.connect(_select)
	Ui.panel(node, Rect2(0, 0, Ui.W, 52), Color(1, 1, 1, 0.55))
	var here := Ui.touch(node, Rect2(Ui.W - 58, 66, 44, 44), _locate)
	Ui.panel(here, Rect2(0, 1, 44, 44), Color(0, 0, 0, 0.1), 12)
	Ui.panel(here, Rect2(0, 0, 44, 44), Color.WHITE, 12)
	Ui.symbol(here, "location", Rect2(11, 11, 22, 22), Ui.BLUE)
	var paper := Paper.new()
	_paper = paper
	paper.moved.connect(func(step: float) -> void: _set_paper(clampf(_paper.position.y + step, SHEET - 14.0, LOW + 14.0)))
	paper.let_go.connect(func(speed: float) -> void: _rest_paper(LOW if speed > 300.0 or (speed > -300.0 and _paper.position.y > (SHEET + LOW) * 0.5) else SHEET))
	node.add_child(paper)
	paper.position.y = SHEET
	paper.size = Vector2(Ui.W, Ui.H - SHEET)
	Ui.panel(paper, Rect2(0, 0, Ui.W, 440), Color("f7f7f9"), 20)
	Ui.panel(paper, Rect2(Ui.W * 0.5 - 18, 7, 36, 5), Color("c5c5ca"), 3)
	_sheet = Ui.blank(paper, Rect2(0, 0, Ui.W, Ui.H - SHEET))
	push(node)
	_map.show_all()
	_history()


## The phone itself is on the move, and the map follows it.
func opened(what: Dictionary) -> void:
	if not what.has("travel"):
		return
	_history()
	_rest_paper(LOW)
	_map.travel(what["from"], what["travel"], 7.0)


func _set_paper(y: float) -> void:
	_paper.position.y = y
	_map.covered = Ui.H - y
	_map.queue_redraw()


func _rest_paper(y: float) -> void:
	if _slide_paper:
		_slide_paper.kill()
	_slide_paper = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_slide_paper.tween_method(_set_paper, _paper.position.y, y, 0.35)


## Where the phone is now, if it is allowed to know.
func _locate() -> void:
	if not CaseFile.current.location["on"]:
		os.alert.present("위치 서비스가 꺼져 있습니다", "현재 위치는 볼 수 없습니다. 저장된 방문 기록은 그대로 남아 있습니다.", [["확인", Callable()]])
		return
	_map.show_all()


func _history() -> void:
	_map.selected = ""
	_map.queue_redraw()
	_swap()
	Ui.label(_sheet, "방문한 장소", Rect2(20, 22, 200, 30), 20, Ui.INK, 700)
	Ui.label(_sheet, "위치 공유 꺼짐" if os.run.get("share_off") else str(CaseFile.current.map["status"]), Rect2(Ui.W - 180, 24, 160, 26), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	var pan := Pan.make(_sheet, Rect2(0, 60, Ui.W, _sheet.size.y - 60))
	var rows := []
	for place in CaseFile.current.places():
		rows.append({"icon": "pin", "tint": Color("8e8e93"), "title": place["name"], "sub": place["when"], "action": _select.bind(place["id"])})
	pan.set_extent(group(pan.content, 0, rows) + 14.0)


func _select(place_id: String) -> void:
	os.director.place_seen(place_id)
	_paper.position.y = SHEET
	_map.covered = Ui.H - SHEET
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
