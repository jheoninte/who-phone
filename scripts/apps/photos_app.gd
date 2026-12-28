class_name PhotosApp
extends AppView

const SHOT := Rect2(0, 108, 390, 520)

var _grid: Pan
var _deleted_open := false


## One photo in the viewer. Double tap zooms; while zoomed a drag moves the photo.
class Slot:
	extends TouchArea

	signal single
	signal zoom_changed(on: bool)
	var scene: PhotoScene
	var zoomed := false
	var _last := 0

	func _init() -> void:
		super()
		feedback = Feedback.NONE
		tapped_at.connect(_on_tap)

	func _on_tap(pos: Vector2) -> void:
		var now := Time.get_ticks_msec()
		if now - _last < 320:
			_last = 0
			_zoom(pos)
			return
		_last = now
		await get_tree().create_timer(0.3).timeout
		if _last == now:
			single.emit()

	func _zoom(pos: Vector2) -> void:
		zoomed = not zoomed
		zoom_changed.emit(zoomed)
		claims = Claims.BOTH if zoomed else Claims.NONE
		var goal := SHOT
		if zoomed:
			var grown := SHOT.size * 2.4
			goal = _fit(Rect2(pos - (pos - SHOT.position) * 2.4, grown))
		var move := create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		move.tween_property(scene, "position", goal.position, 0.32)
		move.tween_property(scene, "size", goal.size, 0.32)

	func drag(_total: Vector2, step: Vector2) -> void:
		scene.position = _fit(Rect2(scene.position + step, scene.size)).position

	func _fit(rect: Rect2) -> Rect2:
		rect.position.x = clampf(rect.position.x, size.x - rect.size.x, 0.0)
		rect.position.y = clampf(rect.position.y, size.y - rect.size.y, 0.0)
		return rect


class Viewer:
	extends TouchArea

	signal pulled(distance: float)
	signal let_go(distance: float, speed: float)

	func drag(total: Vector2, _step: Vector2) -> void:
		pulled.emit(maxf(total.y, 0.0))

	func drag_end(total: Vector2, velocity: Vector2) -> void:
		let_go.emit(total.y, velocity.y)


func build() -> void:
	var made := list_page("보관함")
	_grid = made["pan"]
	push(made["page"])
	refresh()


func opened(_what: Dictionary) -> void:
	refresh()


func refresh() -> void:
	var content := _grid.content
	for child in content.get_children().slice(1):
		child.queue_free()
	var photos := os.run.library()
	var y := _tiles(content, 154.0, photos)
	Ui.label(content, "%d장의 사진" % photos.size(), Rect2(0, y + 8, Ui.W, 24), 14, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_CENTER)
	y += 50.0
	Ui.label(content, "유틸리티", Rect2(18, y, 200, 30), 20, Ui.INK, 700)
	var row := Ui.touch(content, Rect2(0, y + 34, Ui.W, 52), _open_deleted, TouchArea.Feedback.SHADE)
	Ui.symbol(row, "trash", Rect2(18, 13, 26, 26), Ui.BLUE)
	Ui.label(row, "최근 삭제된 항목", Rect2(56, 0, 220, 52), 17, Ui.INK)
	Ui.symbol(row, "lock", Rect2(Ui.W - 62, 17, 18, 18), Ui.GRAY)
	Ui.symbol(row, "forward", Rect2(Ui.W - 34, 18, 16, 16), Color("c4c4c8"))
	_grid.set_extent(y + 140.0)


func _tiles(parent: Control, top: float, photos: Array) -> float:
	var side := (Ui.W - 4.0) / 3.0
	for i in photos.size():
		var spot := Rect2((i % 3) * (side + 2.0), top + (i / 3) * (side + 2.0), side, side)
		var tile := Ui.touch(parent, spot, func() -> void: _open_photo(photos, i, spot.position - Vector2(0, _grid.offset if parent == _grid.content else 0.0), side))
		PhotoScene.make(tile, photos[i]["scene"], Rect2(0, 0, side, side))
	return top + ceilf(photos.size() / 3.0) * (side + 2.0)


func _open_photo(photos: Array, start: int, from: Vector2, side: float) -> void:
	_finish_slide()
	var node := Viewer.new()
	node.feedback = TouchArea.Feedback.NONE
	node.claims = TouchArea.Claims.VERTICAL
	node.size = Vector2(Ui.W, Ui.H)
	var paper := Ui.panel(node, Rect2(0, 0, Ui.W, Ui.H), Color.WHITE)
	var pan := Pan.make(node, Rect2(0, 0, Ui.W, Ui.H), true, Ui.W + 16.0)
	pan.set_extent(photos.size() * (Ui.W + 16.0) - 16.0)
	var chrome := Ui.layer(node)
	var place := Ui.label(chrome, "", Rect2(90, 54, Ui.W - 180, 24), 15, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	var date := Ui.label(chrome, "", Rect2(90, 76, Ui.W - 180, 20), 12, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_CENTER)
	var caption := Ui.para(chrome, "", Vector2(20, 644), Ui.W - 40, 16, Ui.INK)
	var facts := Ui.label(chrome, "", Rect2(20, 706, Ui.W - 40, 22), 13, Ui.GRAY)
	Ui.panel(chrome, Rect2(20, 700, Ui.W - 40, 0.7), Ui.LINE)
	var show := func(index: int) -> void:
		var photo: Dictionary = photos[clampi(index, 0, photos.size() - 1)]
		place.text = photo["place"]
		date.text = photo["taken"]
		caption.text = photo["caption"]
		facts.text = "%s  ·  iPhone 15  ·  12MP" % photo["file"]
		os.director.photo_seen(photo["id"])
	var dim := func(dark: bool) -> void:
		node.set_meta("dark", dark)
		var fade := node.create_tween().set_parallel()
		fade.tween_property(paper, "self_modulate", Color.BLACK if dark else Color.WHITE, 0.2)
		fade.tween_property(chrome, "modulate:a", 0.0 if dark else 1.0, 0.2)
		chrome.visible = true
		fade.chain().tween_callback(func() -> void: chrome.visible = not dark)
	for i in photos.size():
		var slot := Slot.new()
		pan.content.add_child(slot)
		slot.position.x = i * (Ui.W + 16.0)
		slot.size = Vector2(Ui.W, Ui.H)
		slot.clip_contents = true
		slot.scene = PhotoScene.make(slot, photos[i]["scene"], SHOT)
		slot.single.connect(func() -> void: dim.call(not bool(node.get_meta("dark", false))))
		slot.zoom_changed.connect(dim)
	pan.settled.connect(show)
	pan.jump_to(start * pan.page_length)
	show.call(start)
	back_button(chrome, "뒤로")
	var close := func(speed: float) -> void:
		pages.pop_back()
		_reset_under()
		var gone := node.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		gone.tween_property(node, "modulate:a", 0.0, 0.22)
		gone.tween_property(pan, "position:y", pan.position.y + 80.0 + speed * 0.05, 0.22)
		gone.chain().tween_callback(node.queue_free)
	node.pulled.connect(func(distance: float) -> void:
		var near := clampf(distance / 420.0, 0.0, 1.0)
		pan.pivot_offset = SHOT.get_center()
		pan.position.y = distance
		pan.scale = Vector2.ONE * lerpf(1.0, 0.6, near)
		paper.modulate.a = 1.0 - near
		chrome.modulate.a = 1.0 - near * 3.0)
	node.let_go.connect(func(distance: float, speed: float) -> void:
		if distance > 110.0 or speed > 500.0:
			close.call(speed)
			return
		var back := node.create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		back.tween_property(pan, "position:y", 0.0, 0.3)
		back.tween_property(pan, "scale", Vector2.ONE, 0.3)
		back.tween_property(paper, "modulate:a", 1.0, 0.3)
		back.tween_property(chrome, "modulate:a", 1.0, 0.3))
	add_child(node)
	pages.append(node)
	_grow(node, paper, chrome, pan, photos[start]["scene"], Rect2(from, Vector2.ONE * side))


## The tapped thumbnail grows into place, then hands over to the real page.
func _grow(node: Control, paper: Control, chrome: Control, pan: Control, scene: String, from: Rect2) -> void:
	paper.modulate.a = 0.0
	chrome.modulate.a = 0.0
	pan.visible = false
	var ghost := PhotoScene.make(node, scene, from)
	var grow := node.create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	grow.tween_property(ghost, "position", SHOT.position, 0.36)
	grow.tween_property(ghost, "size", SHOT.size, 0.36)
	grow.tween_property(paper, "modulate:a", 1.0, 0.25)
	grow.tween_property(chrome, "modulate:a", 1.0, 0.36)
	grow.chain().tween_callback(func() -> void:
		pan.visible = true
		ghost.queue_free())


func _reset_under() -> void:
	pages.back().position.x = 0.0
	pages.back().modulate = Color.WHITE


func _open_deleted() -> void:
	if _deleted_open:
		push(_deleted_page())
		return
	push(lock_page("최근 삭제된 항목", "휴대폰 암호를 입력하여\n앨범을 여십시오.", CaseData.PASSCODE, "암호가 틀렸습니다.\n휴대폰 암호를 다시 입력하세요.", "보관함", Ui.BLUE, func() -> void:
		_deleted_open = true
		replace_top(_deleted_page())))


func _deleted_page() -> TouchArea:
	var node := page(Color.WHITE)
	back_button(node, "보관함")
	Ui.label(node, "최근 삭제된 항목", Rect2(100, 58, Ui.W - 200, 32), 17, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.para(node, "사진은 삭제 후 30일 동안 보관됩니다. 그 이후에는 영구적으로 삭제됩니다.", Vector2(24, 104), Ui.W - 48, 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
	_tiles(node, 156.0, CaseData.deleted_photos())
	Ui.panel(node, Rect2(6, 262, 40, 20), Color(0, 0, 0, 0.55), 10)
	Ui.label(node, "27일", Rect2(6, 262, 40, 20), 12, Color.WHITE, 600, HORIZONTAL_ALIGNMENT_CENTER)
	return node
