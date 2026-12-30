class_name ExtraApp
extends AppView
## An app this phone's owner actually used. Each kind has its own layout; the rows come from the case.


func build() -> void:
	var pocket: Dictionary = CaseFile.current.pockets.get(kind, {"title": HomeScreen.NAMES.get(kind, kind), "rows": []})
	os.director.pocket_seen(kind)
	match kind:
		"music":
			_music(pocket)
		"calendar":
			_calendar(pocket)
		"health":
			_health(pocket)
		"bank":
			_bank(pocket)
		"transit":
			_transit(pocket)
		"delivery":
			_delivery(pocket)
		"news":
			_news(pocket)
		_:
			_list(pocket)


func _list(pocket: Dictionary) -> void:
	var made := list_page(str(pocket["title"]), "", Ui.PAPER)
	var y := group(made["pan"].content, 160, _rows(pocket), str(pocket.get("footer", "")))
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _music(pocket: Dictionary) -> void:
	var made := list_page("음악", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var now := Ui.panel(content, Rect2(16, 158, Ui.W - 32, 168), Color("1c1c1e"), 18)
	Ui.label(now, "지금 재생", Rect2(18, 16, 200, 20), 13, Color("ff5f8f"), 600)
	Ui.label(now, str(pocket.get("now", "")), Rect2(18, 42, 300, 34), 24, Color.WHITE, 700)
	Ui.label(now, str(pocket.get("detail", "")), Rect2(18, 78, 300, 22), 14, Color(1, 1, 1, 0.62))
	var span := Ui.W - 68.0
	var bar := Ui.panel(now, Rect2(18, 118, span, 4), Color(1, 1, 1, 0.16), 2)
	Ui.panel(bar, Rect2(0, 0, span * _played(pocket), 4), Color("ff5f8f"), 2)
	Ui.label(now, str(pocket.get("elapsed", "1:48")), Rect2(18, 128, 80, 20), 12, Color(1, 1, 1, 0.5))
	Ui.label(now, str(pocket.get("length", "3:42")), Rect2(Ui.W - 140, 128, 80, 20), 12, Color(1, 1, 1, 0.5), 400, HORIZONTAL_ALIGNMENT_RIGHT)
	var y := group(content, 346, _rows(pocket), str(pocket.get("footer", "")))
	made["pan"].set_extent(maxf(y + 36.0, Ui.H + 1.0))
	push(made["page"])


func _calendar(pocket: Dictionary) -> void:
	var made := list_page("캘린더", "", Ui.PAPER)
	var content: Control = made["pan"].content
	Ui.label(content, "12월", Rect2(20, 150, 160, 28), 15, Ui.RED, 700)
	Ui.label(content, str(StoryClock.day), Rect2(18, 174, 120, 52), 42, Ui.INK, 400)
	Ui.label(content, StoryClock.weekday() + "요일", Rect2(92, 196, 140, 24), 16, Ui.GRAY, 500)
	var names := ["일", "월", "화", "수", "목", "금", "토"]
	for i in names.size():
		Ui.label(content, names[i], Rect2(18 + i * 50, 236, 46, 20), 12, Ui.RED if i == 0 else Ui.GRAY, 600, HORIZONTAL_ALIGNMENT_CENTER)
	## 2026년 12월 1일은 화요일. 이야기 날짜는 12월 1일부터 셉니다.
	var lead := 2
	for day in range(1, 32):
		var slot := lead + day - 1
		var cell := Ui.panel(content, Rect2(18 + (slot % 7) * 50, 260 + (slot / 7) * 36, 46, 30), Color("ffe8e6") if day == StoryClock.day else Color(0, 0, 0, 0), 8)
		Ui.label(cell, str(day), Rect2(0, 0, 46, 30), 14, Ui.RED if day == StoryClock.day else Ui.INK, 600 if day == StoryClock.day else 400, HORIZONTAL_ALIGNMENT_CENTER)
	var y := group(content, 456, _rows(pocket), str(pocket.get("footer", "")))
	made["pan"].set_extent(maxf(y + 36.0, Ui.H + 1.0))
	push(made["page"])


func _health(pocket: Dictionary) -> void:
	var made := list_page("건강", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var stats: Array = pocket.get("stats", [])
	for i in stats.size():
		var stat: Array = stats[i]
		var card := Ui.panel(content, Rect2(16, 158 + i * 78, Ui.W - 32, 70), Color.WHITE, 14)
		Ui.label(card, str(stat[0]), Rect2(16, 10, 160, 22), 13, Ui.GRAY, 600)
		Ui.label(card, str(stat[1]), Rect2(16, 32, 300, 28), 22, Ui.INK, 700)
	var top := 158.0 + stats.size() * 78.0 + 8.0
	var y := group(content, top, _rows(pocket), str(pocket.get("footer", "")))
	made["pan"].set_extent(maxf(y + 36.0, Ui.H + 1.0))
	push(made["page"])


func _bank(pocket: Dictionary) -> void:
	var made := list_page("은행", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.panel(content, Rect2(16, 158, Ui.W - 32, 132), Color("1c2740"), 18)
	Ui.label(card, "입출금", Rect2(18, 16, 160, 20), 13, Color(1, 1, 1, 0.62), 600)
	Ui.label(card, str(pocket.get("balance", "")), Rect2(18, 42, 310, 40), 28, Color.WHITE, 700)
	Ui.label(card, str(pocket.get("account", "주거래")), Rect2(18, 92, 310, 22), 13, Color(1, 1, 1, 0.55))
	var y := group(content, 310, _rows(pocket), str(pocket.get("footer", "")))
	made["pan"].set_extent(maxf(y + 36.0, Ui.H + 1.0))
	push(made["page"])


func _transit(pocket: Dictionary) -> void:
	var made := list_page("교통", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.panel(content, Rect2(16, 158, Ui.W - 32, 118), Color("2f6fed"), 18)
	Ui.label(card, "교통카드", Rect2(18, 16, 160, 20), 13, Color(1, 1, 1, 0.72), 600)
	Ui.label(card, str(pocket.get("balance", "")), Rect2(18, 42, 310, 36), 28, Color.WHITE, 700)
	Ui.label(card, str(pocket.get("detail", "")), Rect2(18, 82, 310, 20), 13, Color(1, 1, 1, 0.72))
	var y := group(content, 296, _rows(pocket), str(pocket.get("footer", "")))
	made["pan"].set_extent(maxf(y + 36.0, Ui.H + 1.0))
	push(made["page"])


func _delivery(pocket: Dictionary) -> void:
	var made := list_page("배달", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var rows: Array = pocket.get("rows", [])
	var card := Ui.panel(content, Rect2(16, 158, Ui.W - 32, 108), Color("ff8a1f"), 18)
	Ui.label(card, "최근 주문", Rect2(18, 14, 200, 20), 13, Color(1, 1, 1, 0.78), 600)
	Ui.label(card, str(rows[0][1]) if not rows.is_empty() else "주문 없음", Rect2(18, 38, 310, 30), 22, Color.WHITE, 700)
	Ui.label(card, str(pocket.get("address", "")), Rect2(18, 72, 310, 20), 13, Color(1, 1, 1, 0.78))
	var y := group(content, 286, _rows(pocket), str(pocket.get("footer", "")))
	made["pan"].set_extent(maxf(y + 36.0, Ui.H + 1.0))
	push(made["page"])


func _news(pocket: Dictionary) -> void:
	var made := list_page("뉴스", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var y := 156.0
	for row in pocket.get("rows", []):
		var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 86), Color.WHITE, 14)
		Ui.label(card, str(row[0]), Rect2(16, 12, 200, 20), 12, Ui.RED, 700)
		Ui.para(card, str(row[1]), Vector2(16, 34), Ui.W - 64, 16, Ui.INK, 600)
		y += 96.0
	if str(pocket.get("footer", "")) != "":
		y += Ui.para(content, str(pocket["footer"]), Vector2(32, y + 4), Ui.W - 64, 13, Ui.GRAY).size.y + 8.0
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _played(pocket: Dictionary) -> float:
	var done := _seconds(str(pocket.get("elapsed", "0:00")))
	var total := _seconds(str(pocket.get("length", "1:00")))
	return clampf(done / maxf(total, 1.0), 0.08, 0.96)


func _seconds(stamp: String) -> float:
	var parts := stamp.split(":")
	if parts.size() < 2:
		return 0.0
	return float(parts[0]) * 60.0 + float(parts[1])


func _rows(pocket: Dictionary) -> Array:
	var rows: Array = []
	for row in pocket.get("rows", []):
		rows.append({"title": str(row[0]), "sub": str(row[1])})
	return rows
