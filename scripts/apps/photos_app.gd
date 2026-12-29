class_name PhotosApp
extends AppView

var _grid: Pan


func build() -> void:
	var made := list_page("보관함")
	_grid = made["pan"]
	push(made["page"])
	refresh()


func opened(_what: Dictionary) -> void:
	refresh()


func page_popped() -> void:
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
	if not os.run.deleted_unlocked:
		Ui.symbol(row, "lock", Rect2(Ui.W - 62, 17, 18, 18), Ui.GRAY)
	Ui.symbol(row, "forward", Rect2(Ui.W - 34, 18, 16, 16), Color("c4c4c8"))
	_grid.set_extent(y + 140.0)


func _tiles(parent: Control, top: float, photos: Array) -> float:
	var side := (Ui.W - 4.0) / 3.0
	for i in photos.size():
		var spot := Rect2((i % 3) * (side + 2.0), top + (i / 3) * (side + 2.0), side, side)
		var tile := Ui.touch(parent, spot, func() -> void: PhotoViewer.open(self, photos, i, Rect2(spot.position - Vector2(0, _grid.offset if parent == _grid.content else 0.0), spot.size)))
		PhotoScene.make(tile, photos[i]["scene"], Rect2(0, 0, side, side))
	return top + ceilf(photos.size() / 3.0) * (side + 2.0)


func _open_deleted() -> void:
	if os.run.deleted_unlocked:
		push(_deleted_page())
		return
	push(lock_page("최근 삭제된 항목", "휴대폰 암호를 입력하여\n앨범을 여십시오.", CaseFile.current.passcode, "암호가 틀렸습니다.\n휴대폰 암호를 다시 입력하세요.", "보관함", Ui.BLUE, func() -> void:
		os.run.deleted_unlocked = true
		replace_top(_deleted_page())))


func _deleted_page() -> TouchArea:
	var node := page(Color.WHITE)
	back_button(node, "보관함")
	Ui.label(node, "최근 삭제된 항목", Rect2(100, 58, Ui.W - 200, 32), 17, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.para(node, "사진은 삭제 후 30일 동안 보관됩니다. 그 이후에는 영구적으로 삭제됩니다.", Vector2(24, 104), Ui.W - 48, 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
	var photos := CaseFile.current.deleted_photos()
	_tiles(node, 156.0, photos)
	Ui.panel(node, Rect2(6, 262, 40, 20), Color(0, 0, 0, 0.55), 10)
	Ui.label(node, photos[0]["left"], Rect2(6, 262, 40, 20), 12, Color.WHITE, 600, HORIZONTAL_ALIGNMENT_CENTER)
	return node
