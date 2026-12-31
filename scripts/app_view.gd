class_name AppView
extends Control
## A running app: a stack of pages with push, pop and edge-swipe back.

const BAR := 98.0

var os: PhoneShell
var pages: Array[TouchArea] = []
## App id, set before the card calls setup.
var kind := ""

var _slide: Tween
var _leaving: TouchArea


func setup(shell: PhoneShell) -> void:
	os = shell
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	size = Vector2(Ui.W, Ui.H)
	build()


func build() -> void:
	pass


## Called when the app comes to the front, with optional details such as a thread id.
func opened(_what: Dictionary) -> void:
	pass


func left() -> void:
	pass


func page_popped() -> void:
	pass


func is_dark() -> bool:
	return not pages.is_empty() and bool(pages.back().get_meta("dark", false))


func page(color := Color.WHITE, dark := false) -> TouchArea:
	var node := TouchArea.new()
	node.feedback = TouchArea.Feedback.NONE
	node.size = Vector2(Ui.W, Ui.H)
	node.set_meta("dark", dark)
	Ui.panel(node, Rect2(0, 0, Ui.W, Ui.H), color)
	return node


func push(node: TouchArea) -> void:
	_finish_slide()
	add_child(node)
	pages.append(node)
	if pages.size() == 1:
		return
	node.position.x = Ui.W
	_slide = create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_slide.tween_property(node, "position:x", 0.0, 0.42)
	_shift_under(pages[-2], _slide, 1.0, 0.42)


func pop() -> void:
	if pages.size() < 2:
		return
	_finish_slide()
	_leaving = pages.pop_back()
	var seconds := 0.34
	_slide = create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_slide.tween_property(_leaving, "position:x", Ui.W, seconds)
	_shift_under(pages.back(), _slide, 0.0, seconds)
	_slide.chain().tween_callback(_finish_slide)
	page_popped()


func pop_all() -> void:
	_finish_slide()
	while pages.size() > 1:
		pages.pop_back().queue_free()
	if not pages.is_empty():
		pages[0].position.x = 0.0
		pages[0].modulate = Color.WHITE


func swipe_back(distance: float) -> void:
	if pages.size() < 2:
		return
	_finish_slide()
	var x := clampf(distance, 0.0, Ui.W)
	pages.back().position.x = x
	var under := pages[-2]
	under.position.x = -110.0 * (1.0 - x / Ui.W)
	under.modulate = Color.WHITE.lerp(Color(0.86, 0.86, 0.88), 1.0 - x / Ui.W)


func swipe_back_end(distance: float, speed: float) -> void:
	if pages.size() < 2:
		return
	if distance > Ui.W * 0.38 or speed > 480.0:
		pop()
		return
	_slide = create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_slide.tween_property(pages.back(), "position:x", 0.0, 0.25)
	_shift_under(pages[-2], _slide, 1.0, 0.25)


## How much of the first page shows, from the left, while another page slides over it or away.
func uncovered() -> float:
	var edge := Ui.W
	for node: Control in pages.slice(1) + ([_leaving] if _leaving else []):
		edge = minf(edge, node.position.x)
	return edge


func _shift_under(under: Control, tween: Tween, covered: float, seconds: float) -> void:
	tween.tween_property(under, "position:x", -110.0 * covered, seconds)
	tween.tween_property(under, "modulate", Color(0.86, 0.86, 0.88) if covered > 0.0 else Color.WHITE, seconds)


func _finish_slide() -> void:
	if _slide:
		_slide.kill()
		_slide = null
	if _leaving:
		_leaving.queue_free()
		_leaving = null
	for i in pages.size():
		pages[i].position.x = 0.0
		pages[i].modulate = Color.WHITE


## Scrolling page whose large title collapses into the bar, as in the stock apps.
func list_page(title: String, back := "", color := Color.WHITE, accent := Ui.BLUE) -> Dictionary:
	var node := page(color)
	var pan := Pan.make(node, Rect2(0, 0, Ui.W, OsThemeManager.NAV_TOP if os.three_button_nav else Ui.H))
	Ui.label(pan.content, title, Rect2(18, 98, Ui.W - 36, 46), 31, Ui.INK, 700)
	var bar := Ui.panel(node, Rect2(0, 0, Ui.W, BAR), Color(color, 0.96))
	Ui.panel(bar, Rect2(0, BAR - 0.6, Ui.W, 0.6), Ui.LINE)
	Ui.label(bar, title, Rect2(90, 58, Ui.W - 180, 32), 17, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	bar.modulate.a = 0.0
	pan.moved.connect(func(offset: float) -> void:
		bar.modulate.a = clampf((offset - 14.0) / 26.0, 0.0, 1.0))
	if back != "":
		back_button(node, back, accent)
	return {"page": node, "pan": pan, "y": 154.0}


func back_button(parent: Node, text: String, color := Ui.BLUE) -> TouchArea:
	var node := Ui.touch(parent, Rect2(4, 56, 34 + Ui.measure(text, 17).x + 8, 38), pop)
	Ui.symbol(node, "back", Rect2(2, 6, 26, 26), color)
	Ui.label(node, text, Rect2(26, 0, node.size.x - 24, 38), 17, color)
	return node


## Inset grouped list. Row keys: icon, tint, title, sub, value, action, toggle, danger.
func group(parent: Node, y: float, rows: Array, footer := "") -> float:
	var heights: Array = rows.map(func(row: Dictionary) -> float: return 62.0 if row.has("sub") else 48.0)
	var total: float = heights.reduce(func(sum: float, h: float) -> float: return sum + h, 0.0)
	var card := Ui.panel(parent, Rect2(16, y, Ui.W - 32, total), Color.WHITE, 12)
	var top := 0.0
	for i in rows.size():
		var row: Dictionary = rows[i]
		var height: float = heights[i]
		var action: Callable = row.get("action", Callable())
		var node := Ui.touch(card, Rect2(0, top, card.size.x, height), action, TouchArea.Feedback.SHADE if action.is_valid() else TouchArea.Feedback.NONE)
		node.shade_radius = 12.0 if rows.size() == 1 else 0.0
		var x := 16.0
		if row.has("icon"):
			var chip := Ui.panel(node, Rect2(14, height * 0.5 - 15, 30, 30), row["tint"], 7)
			Ui.symbol(chip, row["icon"], Rect2(5, 5, 20, 20))
			x = 58.0
		var right := card.size.x - 14.0
		if row.has("toggle"):
			_toggle(node, Vector2(right - 50, height * 0.5 - 15), row)
			right -= 60.0
		elif action.is_valid() and not row.get("danger", false):
			Ui.symbol(node, "forward", Rect2(right - 14, height * 0.5 - 8, 16, 16), Color("c4c4c8"))
			right -= 20.0
		var tone: Color = Ui.RED if row.get("danger", false) else Ui.INK
		if row.has("sub"):
			Ui.label(node, row["title"], Rect2(x, 8, right - x, 26), 17, tone)
			Ui.label(node, row["sub"], Rect2(x, 32, right - x, 20), 13, Ui.GRAY)
		else:
			Ui.label(node, row["title"], Rect2(x, 0, right - x, height), 17, tone)
			if row.has("value"):
				var start := x + Ui.measure(row["title"], 17).x + 10.0
				Ui.label(node, row["value"], Rect2(start, 0, right - start, height), 16, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		if i > 0:
			Ui.panel(card, Rect2(x, top, card.size.x - x, 0.7), Ui.LINE)
		top += height
	y += total
	if footer != "":
		y += Ui.para(parent, footer, Vector2(32, y + 7), Ui.W - 64, 13, Ui.GRAY).size.y + 8.0
	return y + 26.0


func _toggle(parent: Control, pos: Vector2, row: Dictionary) -> void:
	var on: bool = row["toggle"]
	var node := Ui.touch(parent, Rect2(pos, Vector2(51, 31)), Callable(), TouchArea.Feedback.NONE)
	var track := Ui.panel(node, Rect2(0, 0, 51, 31), Ui.GREEN if on else Color("e3e3e6"), 16)
	var knob := Ui.panel(node, Rect2(22 if on else 2, 2, 27, 27), Color.WHITE, 14)
	node.tapped.connect(func() -> void:
		var change: Callable = row["change"]
		var next := not bool(node.get_meta("on", on))
		if not change.call(next):
			return
		node.set_meta("on", next)
		os.sound.key()
		var move := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		move.tween_property(knob, "position:x", 22.0 if next else 2.0, 0.22)
		move.tween_property(track.get_theme_stylebox("panel"), "bg_color", Ui.GREEN if next else Color("e3e3e6"), 0.22))


## Full-page passcode for locked items. on_open runs once the right code is in.
func lock_page(title: String, message: String, code: String, wrong: String, back: String, accent: Color, on_open: Callable) -> TouchArea:
	var node := page(Color.WHITE)
	back_button(node, back, accent)
	Ui.label(node, title, Rect2(100, 58, Ui.W - 200, 32), 17, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.symbol(node, "lock", Rect2(Ui.W * 0.5 - 21, 128, 42, 42), accent)
	var pad := LockPad.new()
	node.add_child(pad)
	pad.build(message, code, wrong, false, os.sound)
	pad.decoys = CaseFile.current.decoys.get(kind, {})
	pad.position.y = 194
	node.set_meta("pad", pad)
	pad.accepted.connect(func() -> void:
		os.sound.play("unlock")
		on_open.call())
	os.passcode_ad(node, false, 104.0, code)
	return node


## Swaps the top page in place, used when a locked item opens.
func replace_top(node: TouchArea) -> void:
	_finish_slide()
	var old: TouchArea = pages.pop_back()
	add_child(node)
	pages.append(node)
	node.modulate.a = 0.0
	var fade := create_tween()
	fade.tween_property(node, "modulate:a", 1.0, 0.25)
	fade.tween_callback(old.queue_free)
