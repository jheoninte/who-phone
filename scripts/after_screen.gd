class_name AfterScreen
extends Control
## What reaches a finished phone later on, read by its owner. It opens from the list of cases.
## The case says who writes and what: see CaseFile.after().

signal closed

const FILE := "after.save"
const BUBBLE_WIDTH := 272.0

var _case: CaseFile
var _story: Dictionary
var _board: Control
var _page: Control
var _flow: ScrollContainer
var _y := 0.0
var _name: Label
var _picks: Control


static func ready_for(case: CaseFile) -> bool:
	var story := case.after()
	if story.is_empty():
		return false
	var seen := EndingRecord.seen(case.edition_id)
	return story["needs"].all(func(id: String) -> bool: return seen.has(id))


static func waiting(case: CaseFile) -> bool:
	return ready_for(case) and answer_to(case) < 0


## Which of the owner's answers was sent, or -1.
static func answer_to(case: CaseFile) -> int:
	return int(_kept(case.edition_id).get(case.id, -1))


static func _kept(edition: String) -> Dictionary:
	var file := EndingRecord.path(FILE, edition)
	if FileAccess.file_exists(file):
		var bytes := FileAccess.get_file_as_bytes(file)
		var saved: Variant = bytes_to_var(bytes) if bytes.size() >= 8 else null
		if saved is Dictionary:
			return saved
	return {}


static func _keep(case: CaseFile, picked: int) -> void:
	var all := _kept(case.edition_id)
	all[case.id] = picked
	AutoSave.store(EndingRecord.path(FILE, case.edition_id), var_to_bytes(all))


static func make(parent: Node, case: CaseFile, spot: Rect2, zoom: float) -> AfterScreen:
	var node := AfterScreen.new()
	node._case = case
	node._story = case.after()
	parent.add_child(node)
	node.position = spot.position
	node.size = spot.size
	node.scale = Vector2.ONE * zoom
	node._open_list()
	return node


func _fresh() -> void:
	if _board != null:
		_board.queue_free()
	_picks = null
	_board = Ui.panel(self, Rect2(Vector2.ZERO, size), Ui.PAPER, 34)
	_board.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_clock()


func _clock() -> void:
	Ui.label(_board, _story["clock"], Rect2(34, 16, 80, 24), 16, Ui.INK, 600)
	Ui.label(_board, _story["date"], Rect2(size.x - 194, 16, 160, 24), 13, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_RIGHT)


func _open_list() -> void:
	_fresh()
	Ui.label(_board, _story.get("title", "메시지"), Rect2(18, 66, size.x - 140, 46),
		19 if _story.has("title") else 32, Ui.INK, 700)
	_button(_board, "사건 목록", Rect2(size.x - 118, 72, 100, 36), func() -> void: closed.emit(), Ui.BLUE, Color(Ui.BLUE, 0.1))
	var picked := answer_to(_case)
	var y := 128.0
	for tid: String in ["person", "office"]:
		var thread: Dictionary = _story[tid]
		var who := _who(tid)
		var last: Array = thread["messages"].back()
		var preview: String = last[1]
		if tid == "person" and picked >= 0:
			preview = thread["answers"][picked][1]
		var row := Ui.blank(_board, Rect2(0, y, size.x, 84))
		if picked < 0:
			Ui.panel(row, Rect2(7, 34, 9, 9), Ui.BLUE, 5)
		var known: bool = who == str(thread.get("known", thread["name"]))
		var face := Ui.panel(row, Rect2(24, 18, 46, 46), Color("6d8fd6") if known else Color("a5aab8"), 23)
		if known:
			Ui.label(face, who.substr(0, 1), Rect2(0, 0, 46, 46), 20, Color.WHITE, 600, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			Ui.symbol(face, "person", Rect2(8, 8, 30, 30))
		Ui.label(row, who, Rect2(80, 12, 220, 24), 16, Ui.INK, 600)
		Ui.label(row, last[0], Rect2(size.x - 100, 12, 82, 22), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		var line := Ui.label(row, preview.replace("\n", " "), Rect2(80, 38, size.x - 110, 24), 14, Ui.GRAY)
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		line.clip_text = true
		Ui.panel(row, Rect2(80, 83, size.x - 80, 1), Color(0, 0, 0, 0.12))
		_button(row, "", Rect2(0, 0, size.x, 84), _open_thread.bind(tid), Ui.INK, Color.TRANSPARENT).name = tid
		y += 84.0


func _who(tid: String) -> String:
	return _story[tid].get("known", "") if tid == "person" and answer_to(_case) >= 0 else str(_story[tid]["name"])


func _open_thread(tid: String) -> void:
	_fresh()
	Ui.panel(_board, Rect2(Vector2.ZERO, size), Color.WHITE)
	_clock()
	var thread: Dictionary = _story[tid]
	Ui.panel(_board, Rect2(0, 44, size.x, 62), Color("f7f7f9"))
	Ui.panel(_board, Rect2(0, 106, size.x, 1), Color(0, 0, 0, 0.14))
	_button(_board, "뒤로", Rect2(10, 58, 66, 36), _open_list, Ui.BLUE, Color.TRANSPARENT)
	_name = Ui.label(_board, _who(tid), Rect2(78, 54, size.x - 156, 26), 16, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(_board, thread.get("number", ""), Rect2(78, 78, size.x - 156, 20), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
	_flow = ScrollContainer.new()
	_flow.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_flow.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_board.add_child(_flow)
	_flow.position = Vector2(0, 107)
	_flow.size = Vector2(size.x, size.y - 107)
	_page = Control.new()
	_page.mouse_filter = Control.MOUSE_FILTER_PASS
	_page.custom_minimum_size = Vector2(size.x, 10)
	_flow.add_child(_page)
	_y = 12.0
	Ui.label(_page, "오늘 " + str(thread["messages"][0][0]), Rect2(0, _y, size.x, 20), 12, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_CENTER)
	_y += 30.0
	var here := _board
	var picked := answer_to(_case)
	for i in thread["messages"].size():
		var fresh: bool = tid == "person" and picked < 0 and i > 0
		if fresh and not await _writing(here, 1.0 + thread["messages"][i][1].length() * 0.022):
			return
		_say(thread["messages"][i][1], false, fresh)
	if tid != "person":
		return
	if picked >= 0:
		_say(thread["answers"][picked][0], true, false)
		_say(thread["answers"][picked][1], false, false)
		_seal()
		return
	if await _pause(here, 0.8):
		_offer(here)


## Their dots. False when the page was left meanwhile.
func _writing(here: Control, seconds: float) -> bool:
	if not await _pause(here, 0.7):
		return false
	var dots := TypingBubble.make(_page, Vector2(16, _y))
	dots.appear()
	_grow(_y + dots.size.y + 10.0)
	if not await _pause(here, seconds):
		return false
	dots.queue_free()
	return true


func _pause(here: Control, seconds: float) -> bool:
	await get_tree().create_timer(seconds).timeout
	return is_instance_valid(here) and here == _board and not here.is_queued_for_deletion()


func _say(text: String, mine: bool, moves: bool) -> void:
	var words := Ui.measure(text, 16, 400, BUBBLE_WIDTH - 28)
	var extent := Vector2(ceilf(words.x) + 29.0, words.y + 13.0)
	var node := Ui.blank(_page, Rect2(Vector2(size.x - 16 - extent.x if mine else 16.0, _y), extent))
	Ui.panel(node, Rect2(Vector2.ZERO, extent), Ui.BLUE if mine else Ui.BUBBLE, 18)
	Ui.para(node, text, Vector2(14, 6), extent.x - 27, 16, Color.WHITE if mine else Ui.INK)
	_y += extent.y + 8.0
	_grow(_y + 16.0)
	if moves:
		GamePreferences.vibrate(20)
		node.modulate.a = 0.0
		node.create_tween().tween_property(node, "modulate:a", 1.0, 0.2)


func _grow(tall: float) -> void:
	_page.custom_minimum_size.y = tall
	_follow.call_deferred()


func _follow() -> void:
	if is_instance_valid(_flow):
		await get_tree().process_frame
		if is_instance_valid(_flow):
			_flow.scroll_vertical = int(_page.custom_minimum_size.y)


func _offer(here: Control) -> void:
	var answers: Array = _story["person"]["answers"]
	_picks = Ui.blank(_page, Rect2(0, _y + 6.0, size.x, answers.size() * 48.0))
	for i in answers.size():
		var text: String = answers[i][0]
		var wide := Ui.measure(text, 16).x + 36.0
		var button := _button(_picks, text, Rect2(size.x - 16 - wide, i * 48.0, wide, 40), _answer.bind(here, i), Ui.BLUE, Color.WHITE)
		var edge := Ui.box(Color.WHITE, 20)
		edge.border_color = Ui.BLUE
		edge.set_border_width_all(1)
		button.add_theme_stylebox_override("normal", edge)
	_grow(_y + answers.size() * 48.0 + 24.0)


func _answer(here: Control, picked: int) -> void:
	if answer_to(_case) >= 0:
		return
	_picks.queue_free()
	_picks = null
	_keep(_case, picked)
	var line: Array = _story["person"]["answers"][picked]
	_say(line[0], true, true)
	if not await _writing(here, 1.4 + line[1].length() * 0.022):
		return
	_say(line[1], false, true)
	if not await _pause(here, 1.4):
		return
	## Now she knows who this is.
	_name.text = _story["person"]["known"]
	if await _pause(here, 1.2):
		_seal()


func _seal() -> void:
	var text: String = _story["seal"]
	var wide := Ui.measure(text, 13, 600).x + 40.0
	_y += 12.0
	var node := Ui.panel(_page, Rect2((size.x - wide) * 0.5, _y, wide, 32), Color("eef0f4"), 16)
	Ui.label(node, text, Rect2(0, 0, wide, 32), 13, Color("4a5060"), 600, HORIZONTAL_ALIGNMENT_CENTER)
	_y += 44.0
	_grow(_y + 16.0)


func _button(parent: Control, text: String, spot: Rect2, action: Callable, ink: Color, fill: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_override("font", Ui.font(500))
	button.add_theme_font_size_override("font_size", 16)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, ink)
	button.add_theme_stylebox_override("normal", Ui.box(fill, 18))
	button.add_theme_stylebox_override("hover", Ui.box(fill if fill.a > 0.0 else Color(0, 0, 0, 0.03), 18))
	button.add_theme_stylebox_override("pressed", Ui.box(Color(0, 0, 0, 0.08), 18))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	button.pressed.connect(action)
	parent.add_child(button)
	button.position = spot.position
	button.size = spot.size
	return button
