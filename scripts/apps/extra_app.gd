class_name ExtraApp
extends AppView

var _watch_pulse_label: Label
var _ad_pan: Pan
var _has_list_ad := false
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


func opened(_what: Dictionary) -> void:
	if kind == "health" and os.run is DormRun:
		refresh()
	if _ad_pan and pages.size() == 1 and _has_list_ad != AdSlot.wanted(os, self):
		var offset := _ad_pan.offset
		var page_to_replace: TouchArea = pages.pop_back()
		remove_child(page_to_replace)
		page_to_replace.queue_free()
		var pocket: Dictionary = CaseFile.current.pockets[kind]
		if kind == "music":
			_music(pocket)
		else:
			_news(pocket)
		_ad_pan.jump_to(offset)


func _list_ad(pan: Pan, y: float, tint: Color) -> float:
	_ad_pan = pan
	_has_list_ad = AdSlot.wanted(os, self)
	return AdSlot.card(pan.content, os, self, y, BAR, tint) if _has_list_ad else y


func refresh() -> void:
	if kind != "health" or not os.run is DormRun:
		return
	for node in pages:
		node.queue_free()
	pages.clear()
	_health(CaseFile.current.pockets["health"])


func _update_watch_pulse(_hour: int, _minute: int) -> void:
	if is_instance_valid(_watch_pulse_label):
		_watch_pulse_label.text = "%d bpm" % (os.run as DormRun).watch_pulse()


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
	y = _list_ad(made["pan"], y, Color("ff5f8f"))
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
	if os.run is DormRun:
		var run := os.run as DormRun
		if run.watch_readings_ready:
			os.director.pocket_seen("health:stairs")
			pocket = {"stats": [["심박", "%d bpm" % run.watch_pulse()], ["걸음", str(run.watch_steps)], ["오른 층", "3 · 내려간 층 0"]],
				"rows": [["시계 연결됨", "신호가 약해 기록만 받을 수 있습니다."]]}
		else:
			pocket = {"rows": [["시계 연결 끊김", "마지막 기록 00:49. 밀린 기록을 기다리는 중."]]}
	var made := list_page(GamePreferences.ui("apps.names.health"), "", Ui.PAPER)
	var content: Control = made["pan"].content
	var stats: Array = pocket.get("stats", [])
	var top := 158.0
	var wide := (Ui.W - 32.0 - 8.0 * maxi(0, stats.size() - 1)) / maxf(1.0, stats.size())
	for i in stats.size():
		var stat: Array = stats[i]
		var card := Ui.panel(content, Rect2(16 + i * (wide + 8.0), top, wide, 70), Color.WHITE, 12)
		Ui.label(card, str(stat[0]), Rect2(10, 8, wide - 20, 22), 13, Ui.GRAY, 600)
		var font_size := 20 if Ui.measure(str(stat[1]), 20, 700).x <= wide - 20 else 15
		var value := Ui.label(card, str(stat[1]), Rect2(10, 33, wide - 20, 26), font_size, Ui.INK, 700)
		if i == 0 and os.run is DormRun:
			_watch_pulse_label = value
			if not StoryClock.minute_changed.is_connected(_update_watch_pulse):
				StoryClock.minute_changed.connect(_update_watch_pulse)
	if not stats.is_empty():
		top += 82.0
	if pocket.has("chart"):
		top = _chart(content, pocket["chart"], top)
	for chart in pocket.get("charts", []):
		top = _chart(content, chart, top)
	var y := group(content, top, _rows(pocket), str(pocket.get("footer", "")))
	made["pan"].set_extent(maxf(y + 36.0, Ui.H + 1.0))
	push(made["page"])


## Missing samples stay blank. Tapping a sample reads the original number.
func _chart(content: Control, chart: Dictionary, top: float) -> float:
	var card := Ui.panel(content, Rect2(16, top, Ui.W - 32, 185), Color.WHITE, 14)
	Ui.label(card, str(chart["title"]), Rect2(16, 12, card.size.x - 32, 22), 14, Ui.INK, 700)
	var bars: Array = chart["bars"]
	var names: Array = chart.get("labels", [])
	var tallest := 1.0
	for value in bars:
		if value != null:
			tallest = maxf(tallest, float(value))
	var gap := (card.size.x - 32.0) / bars.size()
	var active := int(chart.get("mark", 0))
	var plot := Ui.blank(card, Rect2(16, 45, card.size.x - 32, 90))
	var selection := [active]
	var tone := Color(str(chart.get("tint", "ba4e35")))
	var note := Ui.label(card, "", Rect2(16, 153, card.size.x - 32, 25), 13, Ui.INK, 600)
	var show := func(i: int) -> void:
		selection[0] = i
		var label := str(names[i]) if i < names.size() else "%02d:00" % i
		var value := GamePreferences.ui("apps.polish.noData") if bars[i] == null else "%d%s" % [int(bars[i]), chart.get("unit", "")]
		var details: Array = chart.get("sample_notes", [])
		if i < details.size() and not str(details[i]).is_empty():
			value += " · " + str(details[i])
		note.text = GamePreferences.ui("apps.polish.healthDetails", {"label": label, "value": value})
		plot.queue_redraw()
	plot.draw.connect(func() -> void:
		for ratio in [0.0, 0.5, 1.0]:
			plot.draw_line(Vector2(0, 89 * ratio), Vector2(plot.size.x, 89 * ratio), Ui.LINE)
		for i in bars.size():
			var mid := (i + 0.5) * gap
			if i == selection[0]:
				plot.draw_rect(Rect2(i * gap, 0, gap, 90), Color(tone, 0.12))
			if bars[i] == null:
				continue
			var tall := float(bars[i]) / tallest * 78.0
			if chart.get("line", false):
				var point := Vector2(mid, 87 - tall)
				plot.draw_circle(point, 4, tone)
				if i > 0 and bars[i - 1] != null:
					plot.draw_line(Vector2(mid - gap, 87 - float(bars[i - 1]) / tallest * 78.0), point, tone, 2.0)
			else:
				var width := clampf(gap * 0.55, 3.0, 38.0)
				plot.draw_rect(Rect2(mid - width * 0.5, 88 - tall, width, maxf(2.0, tall)), tone if i == selection[0] else Color(tone, 0.45)))
	for i in bars.size():
		Ui.touch(card, Rect2(16 + i * gap, 44, gap, 106), show.bind(i)).set_meta("health_sample", i)
		if i < names.size():
			Ui.label(card, names[i], Rect2(16 + i * gap, 136, gap, 16), 10, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
		elif i % 6 == 0:
			Ui.label(card, "%02d:00" % i, Rect2(16 + i * gap, 136, 42, 16), 10, Ui.GRAY)
	show.call(active)
	return top + 197.0


## One row opened: an article, a playlist or a calendar entry.
func _detail(row: Array, back: String) -> void:
	var node := page(Color.WHITE)
	var pan := Pan.make(node, Rect2(0, 98, Ui.W, Ui.H - 98))
	back_button(node, back)
	var y := 14.0
	Ui.label(pan.content, str(row[0]), Rect2(20, y, Ui.W - 40, 22), 14, Ui.RED, 700)
	y += 28.0
	y += Ui.para(pan.content, str(row[1]), Vector2(20, y), Ui.W - 40, 23, Ui.INK, 700, HORIZONTAL_ALIGNMENT_LEFT, 3).size.y + 18.0
	y += Ui.para(pan.content, str(row[2]), Vector2(20, y), Ui.W - 40, 17, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 7).size.y
	pan.set_extent(maxf(y + 60.0, pan.size.y + 1.0))
	push(node)


func _bank(pocket: Dictionary) -> void:
	var made := list_page(GamePreferences.ui("apps.names.bank"), "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.panel(content, Rect2(16, 158, Ui.W - 32, 132), Color("1c2740"), 18)
	Ui.label(card, GamePreferences.ui("apps.bank.accountLabel"), Rect2(18, 16, 160, 20), 13, Color(1, 1, 1, 0.62), 600)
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
	var title := GamePreferences.ui("apps.names.news")
	var made := list_page(title, "", Ui.PAPER)
	var content: Control = made["pan"].content
	var y := 156.0
	var rows: Array = pocket.get("rows", [])
	var ad_after := mini(3, rows.size())
	for i in rows.size():
		var row: Array = rows[i]
		var node := Ui.touch(content, Rect2(16, y, Ui.W - 32, 86), _detail.bind(row, title) if row.size() > 2 else Callable())
		var card := Ui.panel(node, Rect2(0, 0, Ui.W - 32, 86), Color.WHITE, 14)
		Ui.label(card, str(row[0]), Rect2(16, 12, 200, 20), 12, Ui.RED, 700)
		Ui.para(card, str(row[1]), Vector2(16, 34), Ui.W - 64, 16, Ui.INK, 600)
		y += 96.0
		if i + 1 == ad_after:
			y = _list_ad(made["pan"], y, Ui.RED)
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
		var line := {"title": str(row[0]), "sub": str(row[1])}
		if row.size() > 2:
			line["action"] = _detail.bind(row, str(pocket["title"]))
		rows.append(line)
	return rows
