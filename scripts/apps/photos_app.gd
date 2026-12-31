class_name PhotosApp
extends AppView

## Photos in a row, from close up to far away. Two fingers move between them.
const COLUMNS := [2, 3, 5]

var _grid: Pan
var _columns := 3
## Spread already used by the last change of columns.
var _spent := 1.0


func build() -> void:
	var made := list_page(GamePreferences.ui("apps.photos.library"))
	_grid = made["pan"]
	_grid.pinchable = true
	_grid.pinched.connect(_on_pinch)
	push(made["page"])
	refresh()


## Opens at the newest photos, like a real library, so the night of the story is what the player sees first.
func opened(what: Dictionary) -> void:
	refresh()
	_grid.jump_to(_grid.limit())
	if what.has("album"):
		pop_all()
		match what["album"]:
			"hidden":
				_open_hidden()
			"deleted":
				_open_deleted()


func page_popped() -> void:
	refresh()


func _on_pinch(spread: float) -> void:
	if absf(spread - 1.0) < 0.05:
		_spent = 1.0
	var at := COLUMNS.find(_columns)
	var to := at
	if spread / _spent > 1.35:
		to = maxi(at - 1, 0)
	elif spread / _spent < 0.74:
		to = mini(at + 1, COLUMNS.size() - 1)
	else:
		return
	_spent = spread
	if to == at:
		return
	_columns = COLUMNS[to]
	GamePreferences.vibrate(10)
	refresh()
	for tile: Control in _grid.content.get_children().filter(func(node: Node) -> bool: return node.has_meta("tile") and not node.is_queued_for_deletion()):
		tile.pivot_offset = tile.size * 0.5
		tile.scale = Vector2.ONE * (0.8 if to < at else 1.2)
		tile.create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).tween_property(tile, "scale", Vector2.ONE, 0.3)


func refresh() -> void:
	var content := _grid.content
	for child in content.get_children().slice(1):
		child.queue_free()
	var photos := os.run.library()
	var y := _tiles(content, 154.0, photos, _columns)
	Ui.label(content, "%d장의 사진" % photos.size(), Rect2(0, y + 8, Ui.W, 24), 14, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_CENTER)
	y += 50.0
	Ui.label(content, "유틸리티", Rect2(18, y, 200, 30), 20, Ui.INK, 700)
	var row_y := y + 34.0
	if not os.run.hidden_library().is_empty():
		_album_row(content, row_y, "person", "숨긴 항목", not os.run.hidden_unlocked, _open_hidden)
		row_y += 52.0
	_album_row(content, row_y, "trash", GamePreferences.ui("apps.photos.tabDeleted"), not os.run.deleted_unlocked, _open_deleted)
	_grid.set_extent(row_y + 140.0)


func _album_row(parent: Control, y: float, symbol: String, title: String, locked: bool, action: Callable) -> void:
	var row := Ui.touch(parent, Rect2(0, y, Ui.W, 52), action, TouchArea.Feedback.SHADE)
	Ui.symbol(row, symbol, Rect2(18, 13, 26, 26), Ui.BLUE)
	Ui.label(row, title, Rect2(56, 0, 220, 52), 17, Ui.INK)
	if locked:
		Ui.symbol(row, "lock", Rect2(Ui.W - 62, 17, 18, 18), Ui.GRAY)
	Ui.symbol(row, "forward", Rect2(Ui.W - 34, 18, 16, 16), Color("c4c4c8"))


func _tiles(parent: Control, top: float, photos: Array, columns := 3) -> float:
	var side := (Ui.W - 2.0 * (columns - 1)) / columns
	for i in photos.size():
		var spot := Rect2((i % columns) * (side + 2.0), top + (i / columns) * (side + 2.0), side, side)
		var tile := Ui.touch(parent, spot, func() -> void: PhotoViewer.open(self, photos, i, Rect2(spot.position - Vector2(0, _grid.offset if parent == _grid.content else 0.0), spot.size)))
		tile.set_meta("tile", true)
		PhotoScene.make(tile, photos[i]["scene"], Rect2(0, 0, side, side))
	return top + ceilf(photos.size() / float(columns)) * (side + 2.0)


func _open_hidden() -> void:
	if os.run.hidden_unlocked:
		push(_album_page("숨긴 항목", os.run.hidden_library(), false))
		return
	push(lock_page("숨긴 항목", _album_prompt(), _album_code(), "암호가 틀렸습니다.\n휴대폰 암호를 다시 입력하세요.", "보관함", Ui.BLUE, func() -> void:
		os.run.hidden_unlocked = true
		replace_top(_album_page("숨긴 항목", os.run.hidden_library(), false))))


func _open_deleted() -> void:
	if os.run.deleted_unlocked:
		push(_album_page(GamePreferences.ui("apps.photos.tabDeleted"), os.run.deleted_library(), true))
		return
	push(lock_page(GamePreferences.ui("apps.photos.tabDeleted"), _album_prompt(), _album_code(), "암호가 틀렸습니다.\n휴대폰 암호를 다시 입력하세요.", "보관함", Ui.BLUE, func() -> void:
		os.run.deleted_unlocked = true
		replace_top(_album_page(GamePreferences.ui("apps.photos.tabDeleted"), os.run.deleted_library(), true))))


func _album_code() -> String:
	return CaseFile.current.album_passcode if CaseFile.current.album_passcode != "" else CaseFile.current.passcode


func _album_prompt() -> String:
	return CaseFile.current.album_prompt if CaseFile.current.album_prompt != "" else "휴대폰 암호를 입력하여\n앨범을 여십시오."


func _album_page(title: String, photos: Array, dated: bool) -> TouchArea:
	var node := page(Color.WHITE)
	back_button(node, "보관함")
	Ui.label(node, title, Rect2(70, 58, Ui.W - 140, 32), 17, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	var note := "이 앨범의 사진은 보관함에 보이지 않습니다." if not dated else "사진은 삭제 후 30일 동안 보관됩니다. 그 이후에는 영구적으로 삭제됩니다."
	Ui.para(node, note, Vector2(24, 104), Ui.W - 48, 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
	_tiles(node, 156.0, photos)
	if dated and not photos.is_empty():
		Ui.panel(node, Rect2(6, 262, 40, 20), Color(0, 0, 0, 0.55), 10)
		Ui.label(node, photos[0]["left"], Rect2(6, 262, 40, 20), 12, Color.WHITE, 600, HORIZONTAL_ALIGNMENT_CENTER)
	return node
