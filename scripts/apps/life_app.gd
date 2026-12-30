class_name LifeApp
extends ExtraApp
## The owner's bank, delivery, transit and second-hand market, each with entries that open.
## A pocket without "days" or "items" falls back to the plain list. Rows marked "morning" arrive only after the night.

const GOLD := Color("c79a45")

var _pocket := {}


func build() -> void:
	_pocket = CaseFile.current.pockets.get(kind, {})
	if not _pocket.has("days") and not _pocket.has("items"):
		super.build()
		return
	os.director.pocket_seen(kind)
	match kind:
		"bank":
			_ledger()
		"delivery":
			_orders()
		"transit":
			_rides()
		"market":
			_shop()


## [day, entries] pairs that may be shown now.
func _days() -> Array:
	return _pocket["days"].map(func(day: Dictionary) -> Dictionary:
		return day.merged({"entries": day["entries"].filter(func(entry: Dictionary) -> bool: return not entry.get("morning", false) or os.run.morning)}, true)
	).filter(func(day: Dictionary) -> bool: return not day["entries"].is_empty() or day.has("empty"))


func _opened(entry: Dictionary) -> void:
	if entry.has("id"):
		os.director.pocket_seen(str(entry["id"]))


static func won(amount: int, signed := false) -> String:
	var digits := str(absi(amount))
	var text := ""
	while digits.length() > 3:
		text = "," + digits.right(3) + text
		digits = digits.left(-3)
	var mark := "-" if amount < 0 else ("+" if signed else "")
	return mark + digits + text + "원"


func _finish(made: Dictionary, y: float) -> void:
	made["pan"].set_extent(maxf(y + 44.0, Ui.H + 1.0))
	push(made["page"])


## A white card of tappable rows: tile or none, title, sub, and something on the right.
func _card(content: Control, y: float, rows: Array) -> float:
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, rows.size() * 66.0), Color.WHITE, 14)
	for i in rows.size():
		var row: Dictionary = rows[i]
		var node := Ui.touch(card, Rect2(0, i * 66.0, card.size.x, 66), row.get("action", Callable()), TouchArea.Feedback.SHADE)
		var x := 16.0
		if row.has("tile"):
			_tile(node, Rect2(12, 11, 44, 44), row["tile"])
			x = 68.0
		var side := str(row.get("side", ""))
		var wide := Ui.measure(side, 16, 600).x + 4.0
		Ui.label(node, str(row["title"]), Rect2(x, 11, card.size.x - x - wide - 24, 24), 16, Ui.INK, 600)
		Ui.label(node, str(row["sub"]), Rect2(x, 35, card.size.x - x - 16, 20), 13, Ui.GRAY)
		Ui.label(node, side, Rect2(card.size.x - wide - 14, 11, wide, 24), 16, row.get("tone", Ui.INK), 600, HORIZONTAL_ALIGNMENT_RIGHT)
		if i > 0:
			Ui.panel(card, Rect2(x, i * 66.0, card.size.x - x, 0.7), Ui.LINE)
	return y + card.size.y


func _heading(content: Control, y: float, text: String) -> float:
	Ui.label(content, text, Rect2(24, y, Ui.W - 48, 20), 13, Ui.GRAY, 600)
	return y + 26.0


func _note(content: Control, y: float, text: String) -> float:
	return y + Ui.para(content, text, Vector2(28, y), Ui.W - 56, 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER, 2).size.y


## A small brass plate with a word on it, a photo from the case, or a coloured letter.
func _tile(parent: Node, rect: Rect2, tile: Array) -> void:
	match str(tile[0]):
		"plate":
			var plate := Ui.panel(parent, rect, GOLD, rect.size.y * 0.14)
			Ui.panel(plate, Rect2(2, 2, rect.size.x - 4, rect.size.y - 4), Color("d9b266"), rect.size.y * 0.1)
			Ui.label(plate, str(tile[1]), Rect2(0, 0, rect.size.x, rect.size.y), int(minf(rect.size.y * 0.36, rect.size.x * 0.27)), Color("4b3512"), 700, HORIZONTAL_ALIGNMENT_CENTER)
		"scene":
			PhotoScene.make(parent, str(tile[1]), rect).radius = 10.0
		"icon":
			var chip := Ui.panel(parent, rect, Color(str(tile[2])), rect.size.y * 0.2)
			var half := minf(rect.size.y, rect.size.x) * 0.26
			Ui.symbol(chip, str(tile[1]), Rect2(rect.size * 0.5 - Vector2.ONE * half, Vector2.ONE * half * 2.0))
		_:
			var chip := Ui.panel(parent, rect, Color(str(tile[2])), rect.size.y * 0.5)
			Ui.label(chip, str(tile[1]), Rect2(Vector2.ZERO, rect.size), int(rect.size.y * 0.42), Color.WHITE, 700, HORIZONTAL_ALIGNMENT_CENTER)


## Label and value lines inside one white card.
func _facts(content: Control, y: float, lines: Array, head := 96.0) -> float:
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 20), Color.WHITE, 14)
	var top := 14.0
	for line: Array in lines:
		Ui.label(card, str(line[0]), Rect2(16, top, head, 22), 14, Ui.GRAY)
		top += maxf(Ui.para(card, str(line[1]), Vector2(20 + head, top), card.size.x - 36 - head, 15, Ui.INK, 500, HORIZONTAL_ALIGNMENT_RIGHT, 2).size.y, 22.0) + 10.0
	card.size.y = top + 4.0
	return y + card.size.y


## Something a person wrote: a memo, a request or a review.
func _words(content: Control, y: float, head: String, text: String, color := Color.WHITE) -> float:
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 20), color, 14)
	Ui.label(card, head, Rect2(16, 12, card.size.x - 32, 20), 13, Ui.GRAY, 600)
	card.size.y = 38.0 + Ui.para(card, text, Vector2(16, 38), card.size.x - 32, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 4).size.y + 16.0
	return y + card.size.y


## ---- 은행

func _ledger() -> void:
	var days := _days()
	var left := int(_pocket["opening"])
	for day in days:
		for entry in day["entries"]:
			left += int(entry["amount"])
	var made := list_page("은행", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.gradient(content, Rect2(16, 158, Ui.W - 32, 128), Color("27375a"), Color("151d33"), 18)
	Ui.label(card, str(_pocket["account"]), Rect2(18, 16, 310, 20), 13, Color(1, 1, 1, 0.65), 600)
	Ui.label(card, won(left), Rect2(18, 42, 310, 40), 29, Color.WHITE, 700)
	Ui.label(card, str(_pocket["synced_morning" if os.run.morning else "synced"]), Rect2(18, 92, 310, 20), 12, Color(1, 1, 1, 0.5))
	var jar: Dictionary = _pocket["jar"]
	var box := Ui.panel(content, Rect2(16, 298, Ui.W - 32, 88), Color.WHITE, 14)
	Ui.label(box, str(jar["title"]), Rect2(16, 12, 220, 22), 15, Ui.INK, 600)
	var share := float(jar["saved"]) / float(jar["goal"])
	Ui.label(box, "%d%%" % int(share * 100.0), Rect2(box.size.x - 96, 12, 80, 22), 15, GOLD, 700, HORIZONTAL_ALIGNMENT_RIGHT)
	var bar := Ui.panel(box, Rect2(16, 42, box.size.x - 32, 8), Color("ececf0"), 4)
	Ui.panel(bar, Rect2(0, 0, bar.size.x * share, 8), GOLD, 4)
	Ui.label(box, "%s / %s" % [won(jar["saved"]), won(jar["goal"])], Rect2(16, 58, 300, 20), 12, Ui.GRAY)
	var y := 406.0
	for day in days:
		y = _heading(content, y, str(day["day"]))
		var rows: Array = []
		for entry in day["entries"]:
			var amount := int(entry["amount"])
			rows.append({"title": entry["title"], "sub": " · ".join([entry["time"], entry["memo"]].filter(func(part: String) -> bool: return part != "")),
				"side": won(amount, true), "tone": Color("2563eb") if amount > 0 else Ui.INK, "action": _payment.bind(entry, day["day"], left)})
			left -= amount
		y = _card(content, y, rows) + 20.0
	_finish(made, _note(content, y, str(_pocket["note"])))


func _payment(entry: Dictionary, day: String, left: int) -> void:
	_opened(entry)
	var amount := int(entry["amount"])
	var made := list_page("거래 내역", "은행", Ui.PAPER)
	var content: Control = made["pan"].content
	Ui.label(content, str(entry["title"]), Rect2(20, 158, Ui.W - 40, 24), 16, Ui.GRAY, 600)
	Ui.label(content, won(amount, true), Rect2(20, 184, Ui.W - 40, 44), 32, Color("2563eb") if amount > 0 else Ui.INK, 700)
	var lines := [["일시", "%s %s" % [day, entry["time"]]], ["거래", entry["how"]]]
	if entry["memo"] != "":
		lines.append(["받는 메모" if amount > 0 else "표시", entry["memo"]])
	lines.append(["거래 후 잔액", won(left)])
	var y := _facts(content, 246, lines) + 14.0
	if entry.has("mine"):
		y = _words(content, y, "내가 적은 메모", str(entry["mine"]), Color("fff8e2"))
	_finish(made, y)


## ---- 배달

func _orders() -> void:
	var made := list_page("배달", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.gradient(content, Rect2(16, 158, Ui.W - 32, 92), Color("ff9a3c"), Color("f4702a"), 18)
	Ui.symbol(card, "pin", Rect2(16, 18, 20, 20))
	Ui.label(card, str(_pocket["address"]), Rect2(42, 16, 290, 24), 17, Color.WHITE, 700)
	Ui.label(card, str(_pocket["others"]), Rect2(18, 52, 320, 20), 13, Color(1, 1, 1, 0.82))
	var y := 270.0
	for day in _days():
		y = _heading(content, y, str(day["day"]))
		y = _card(content, y, day["entries"].map(func(entry: Dictionary) -> Dictionary:
			return {"tile": entry["tile"], "title": entry["title"], "sub": "%s · %s" % [entry["menu"], entry["state"]], "side": won(entry["total"]),
				"tone": Color("b4b4ba") if entry.has("cancelled") else Ui.INK, "action": _order.bind(entry, day["day"])})) + 20.0
	_finish(made, _note(content, y, str(_pocket["note"])))


func _order(entry: Dictionary, day: String) -> void:
	_opened(entry)
	var made := list_page(str(entry["title"]), "배달", Ui.PAPER)
	var content: Control = made["pan"].content
	Ui.label(content, "%s %s" % [day, entry["state"]], Rect2(20, 148, Ui.W - 40, 22), 14, Ui.RED if entry.has("cancelled") else Color("e2641f"), 600)
	var lines: Array = entry["items"].map(func(item: Array) -> Array: return [item[0], won(item[1]) if item[1] > 0 else "무료"])
	lines.append(["합계", won(entry["total"])])
	lines.append(["받는 곳", entry["to"]])
	lines.append(["주문 시각", entry["time"]])
	var y := _facts(content, 182, lines, 150.0) + 14.0
	if entry.has("ask"):
		y = _words(content, y, "요청 사항", str(entry["ask"])) + 14.0
	if entry.has("cancelled"):
		y = _words(content, y, "취소", str(entry["cancelled"])) + 14.0
	if entry.has("review"):
		y = _words(content, y, "내가 쓴 리뷰 · 별점 %d점" % int(entry["stars"]), str(entry["review"]), Color("fff8e2")) + 14.0
	if entry.has("answer"):
		y = _words(content, y, "사장님 답글", str(entry["answer"])) + 14.0
	_finish(made, y)


## ---- 교통

func _rides() -> void:
	var days := _days()
	var left := int(_pocket["charged"])
	for day in days:
		for entry in day["entries"]:
			left -= int(entry["fare"])
	var made := list_page("교통", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.gradient(content, Rect2(16, 158, Ui.W - 32, 112), Color("3b7cf5"), Color("1f4fc4"), 18)
	Ui.label(card, "교통카드 잔액", Rect2(18, 14, 200, 20), 13, Color(1, 1, 1, 0.75), 600)
	Ui.label(card, won(left), Rect2(18, 38, 310, 36), 28, Color.WHITE, 700)
	Ui.label(card, str(_pocket["last"]), Rect2(18, 80, 320, 20), 13, Color(1, 1, 1, 0.8))
	var ticket: Dictionary = _pocket["ticket"]
	var y := _heading(content, 288, "고속버스 예매")
	y = _card(content, y, [{"tile": ["icon", "clock", "#8c8c94"], "title": ticket["title"], "sub": ticket["sub"], "side": ticket["state"], "tone": Ui.RED, "action": _ticket.bind(ticket)}]) + 20.0
	for day in days:
		y = _heading(content, y, str(day["day"]))
		if day["entries"].is_empty():
			var none := Ui.panel(content, Rect2(16, y, Ui.W - 32, 48), Color.WHITE, 14)
			Ui.label(none, str(day["empty"]), Rect2(16, 0, 320, 48), 15, Ui.GRAY)
			y += 68.0
			continue
		for entry in day["entries"]:
			y = _ride(content, y, entry) + 10.0
		y += 10.0
	_finish(made, _note(content, y, str(_pocket["note"])))


## One trip drawn as a line between two stops.
func _ride(content: Control, y: float, entry: Dictionary) -> float:
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 104), Color.WHITE, 14)
	var tone := Color(str(entry["color"]))
	Ui.panel(card, Rect2(22, 24, 3, 38), tone, 1.5)
	for i in 2:
		var stop := Ui.panel(card, Rect2(17, 17 + i * 38, 13, 13), tone, 6.5)
		Ui.panel(stop, Rect2(3.5, 3.5, 6, 6), Color.WHITE, 3)
		Ui.label(card, str(entry["from"] if i == 0 else entry["to"]), Rect2(42, 12 + i * 38, 210, 24), 16, Ui.INK, 600)
		Ui.label(card, "%s %s" % [entry["on"] if i == 0 else entry["off"], "승차" if i == 0 else "하차"], Rect2(card.size.x - 116, 12 + i * 38, 100, 24), 14, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	Ui.label(card, str(entry["line"]), Rect2(42, 76, 210, 20), 12, tone, 600)
	Ui.label(card, won(entry["fare"]), Rect2(card.size.x - 116, 76, 100, 20), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	return y + 104.0


func _ticket(ticket: Dictionary) -> void:
	var made := list_page("승차권", "교통", Ui.PAPER)
	_finish(made, _facts(made["pan"].content, 160, ticket["lines"]))


## ---- 중고마켓

func _shop() -> void:
	var made := list_page("중고마켓", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.panel(content, Rect2(16, 158, Ui.W - 32, 78), Color.WHITE, 14)
	_tile(card, Rect2(14, 15, 48, 48), ["plate", "문패"])
	Ui.label(card, str(_pocket["name"]), Rect2(76, 16, 260, 24), 17, Ui.INK, 700)
	Ui.label(card, str(_pocket["about"]), Rect2(76, 42, 270, 20), 13, Ui.GRAY)
	var y := _heading(content, 254, "거래와 대화")
	y = _card(content, y, _pocket["items"].map(func(item: Dictionary) -> Dictionary:
		return {"tile": item["tile"], "title": item["title"], "sub": "%s · %s" % [item["price"], item["chat"].back()[1]], "side": item["state"], "tone": Color("e2641f") if item.get("live", false) else Ui.GRAY, "action": _deal.bind(item)})) + 20.0
	y = _heading(content, y, "알림을 켠 말")
	var x := 16.0
	for word: String in _pocket["words"]:
		var wide := Ui.measure(word, 14, 500).x + 28.0
		Ui.label(Ui.panel(content, Rect2(x, y, wide, 34), Color.WHITE, 17), word, Rect2(0, 0, wide, 34), 14, Ui.INK, 500, HORIZONTAL_ALIGNMENT_CENTER)
		x += wide + 8.0
	y = _heading(content, y + 54.0, "계정")
	var other: Array = _pocket["other"]
	y = _card(content, y, [{"tile": ["icon", "lock", "#8c8c94"], "title": other[0], "sub": other[1], "action": func() -> void: os.alert.present(other[0], other[2], [["확인", Callable()]])}])
	_finish(made, y)


func _deal(item: Dictionary) -> void:
	_opened(item)
	var made := list_page("대화", "중고마켓", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.panel(content, Rect2(16, 154, Ui.W - 32, 20), Color.WHITE, 14)
	_tile(card, Rect2(14, 14, 64, 64), item["tile"])
	Ui.label(card, str(item["title"]), Rect2(92, 14, 252, 24), 16, Ui.INK, 700)
	Ui.label(card, "%s · %s" % [item["price"], item["state"]], Rect2(92, 38, 252, 20), 14, Ui.INK, 500)
	Ui.label(card, str(item["when"]), Rect2(92, 60, 252, 18), 12, Ui.GRAY)
	var tall := Ui.para(card, str(item["text"]), Vector2(16, 92), card.size.x - 32, 15, Color("4a4a50"), 400, HORIZONTAL_ALIGNMENT_LEFT, 3).size.y
	card.size.y = tall + 108.0
	var y := 154.0 + card.size.y + 18.0
	Ui.label(content, str(item["with"]), Rect2(24, y, 300, 20), 13, Ui.GRAY, 600)
	y += 26.0
	var day := ""
	for line: Array in item["chat"]:
		var stamp: PackedStringArray = str(line[2]).rsplit(" ", true, 1)
		if stamp[0] != day:
			day = stamp[0]
			Ui.label(content, day, Rect2(0, y, Ui.W, 20), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
			y += 28.0
		y = _bubble(content, y, line[0] == "me", str(line[1]), stamp[1])
	_finish(made, y)


func _bubble(content: Control, y: float, mine: bool, text: String, time: String) -> float:
	var wide := minf(Ui.measure(text, 16).x + 2.0, 220.0)
	var node := Ui.panel(content, Rect2(0, y, wide + 28, 20), Color("ffd9b8") if mine else Color.WHITE, 18)
	node.size.y = Ui.para(node, text, Vector2(14, 9), wide, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 2).size.y + 18.0
	node.position.x = Ui.W - 16.0 - node.size.x if mine else 16.0
	var side := node.position.x - 50.0 if mine else node.position.x + node.size.x + 6.0
	Ui.label(content, time, Rect2(side, y + node.size.y - 20, 44, 18), 11, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT if mine else HORIZONTAL_ALIGNMENT_LEFT)
	return y + node.size.y + 8.0
