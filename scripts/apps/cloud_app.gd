class_name CloudApp
extends AppView

var _list: Pan


func build() -> void:
	var made := list_page("클라우드", "", Ui.PAPER)
	_list = made["pan"]
	push(made["page"])
	refresh()


func opened(_what: Dictionary) -> void:
	refresh()


func page_popped() -> void:
	refresh()


func refresh() -> void:
	var content := _list.content
	for child in content.get_children().slice(1):
		child.queue_free()
	var y := group(content, 160, [{"icon": "cloud", "tint": Ui.BLUE, "title": CaseFile.current.owner, "sub": CaseFile.current.cloud_status}])
	Ui.label(content, "백업된 파일", Rect2(30, y, 200, 28), 17, Ui.INK, 700)
	var rows := []
	for item in os.run.cloud_inventory():
		var sealed: bool = item["locked"] and not os.run.cloud_opened
		rows.append({
			"icon": "lock" if sealed else "file", "tint": Color("8e8e93") if sealed else Color("4a90e8"),
			"title": item["title"], "sub": item["size"], "action": _show.bind(item),
		})
	group(content, y + 34, rows)
	_list.set_extent(Ui.H + 1.0)


func _show(item: Dictionary) -> void:
	if item["locked"] and not os.run.cloud_opened:
		if CaseFile.current.cloud_wait != "" and not os.run.morning:
			os.alert.present("복원 대기 중", CaseFile.current.cloud_wait, [["확인", Callable()]])
			return
		push(lock_page(item["title"], "보안 질문\n" + CaseFile.current.cloud_question, CaseFile.current.cloud_passcode, "답이 틀렸습니다.\n" + CaseFile.current.cloud_question, "클라우드", Ui.BLUE, func() -> void:
			replace_top(_file_page(item))))
		return
	push(_file_page(item))


func _file_page(item: Dictionary) -> TouchArea:
	var node := page(Color.WHITE)
	node.set_meta("reading_record", true)
	back_button(node, "클라우드")
	var pan := Pan.make(node, Rect2(0, 98, Ui.W, Ui.H - 98))
	Ui.label(pan.content, item["title"], Rect2(20, 10, Ui.W - 40, 40), 25, Ui.INK, 700)
	var y := 60.0
	if item.has("photos"):
		var photos: Array = item["photos"]
		var width := (Ui.W - 52.0) / 2.0
		for i in photos.size():
			var photo: Dictionary = photos[i]
			var x := 20.0 + i * (width + 12.0)
			Ui.label(pan.content, photo["title"], Rect2(x, y, width, 24), 14, Ui.INK, 600)
			PhotoScene.make(pan.content, photo["scene"], Rect2(x, y + 30, width, width * 0.75)).radius = 10.0
			Ui.para(pan.content, photo["facts"], Vector2(x, y + 40 + width * 0.75), width, 13, Ui.GRAY)
		y += width * 0.75 + 98.0
	elif item.has("photo"):
		PhotoScene.make(pan.content, item["photo"], Rect2(20, y, 120, 160)).radius = 10.0
		Ui.label(pan.content, item["photo_name"], Rect2(154, y + 4, 210, 24), 15, Ui.INK, 600)
		Ui.para(pan.content, item["photo_facts"], Vector2(154, y + 30), 210, 14, Ui.GRAY)
		y += 180.0
	var body := Ui.para(pan.content, item["body"], Vector2(20, y), Ui.W - 40, 17, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 5)
	pan.set_extent(maxf(y + body.size.y + 60.0, pan.size.y + 1.0))
	os.director.cloud_seen(str(item["id"]))
	if item["locked"]:
		os.director.cloud_opened()
	return node
