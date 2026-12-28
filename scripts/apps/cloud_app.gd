class_name CloudApp
extends AppView

const SIZES := {"note": "텍스트 · 1KB", "places": "텍스트 · 4KB", "vault": "잠긴 백업 · 3.1MB"}

var _open := false


func build() -> void:
	var made := list_page("클라우드", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var y := group(content, 160, [{"icon": "cloud", "tint": Ui.BLUE, "title": CaseData.OWNER_NAME, "sub": "5GB 중 4.8GB 사용 · 마지막 백업 12월 27일 22:49"}])
	Ui.label(content, "백업된 파일", Rect2(30, y, 200, 28), 17, Ui.INK, 700)
	var rows := []
	for item in CaseData.cloud_files():
		rows.append({
			"icon": "lock" if item["locked"] else "file", "tint": Color("8e8e93") if item["locked"] else Color("4a90e8"),
			"title": item["title"], "sub": SIZES[item["id"]], "action": _show.bind(item),
		})
	group(content, y + 34, rows)
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])


func _show(item: Dictionary) -> void:
	if item["locked"] and not _open:
		push(lock_page(item["title"], "보안 질문\n이 주소에 처음 머문 날의 월과 일", CaseData.CLOUD_PASSCODE, "답이 틀렸습니다.\n이 주소에 처음 머문 날의 월과 일", "클라우드", Ui.BLUE, func() -> void:
			_open = true
			replace_top(_file_page(item))))
		return
	push(_file_page(item))


func _file_page(item: Dictionary) -> TouchArea:
	var node := page(Color.WHITE)
	back_button(node, "클라우드")
	Ui.label(node, item["title"], Rect2(20, 108, Ui.W - 40, 40), 25, Ui.INK, 700)
	var y := 158.0
	if item["locked"]:
		PhotoScene.make(node, "inside", Rect2(20, y, 120, 160)).radius = 10.0
		Ui.label(node, "IMG_1805.JPG", Rect2(154, y + 4, 210, 24), 15, Ui.INK, 600)
		Ui.para(node, "12월 25일 01:14\n원본에서 삭제됨", Vector2(154, y + 30), 210, 14, Ui.GRAY)
		y += 180.0
	Ui.para(node, item["body"], Vector2(20, y), Ui.W - 40, 17, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 5)
	if item["locked"]:
		os.director.cloud_opened()
	return node
