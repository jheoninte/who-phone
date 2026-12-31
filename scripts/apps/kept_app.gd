class_name KeptApp
extends AppView
## Browser history, alarms, the shop feed and voice memos. The entries come from the case.
## Opening an entry makes that one entry a record the player can send.

const SIDE := 16.0

var _playing := {}
var _elapsed := 0.0
var _wave: Control
var _time: Label
var _lines: Array[Label] = []
var _button: Label


func build() -> void:
	var pocket: Dictionary = CaseFile.current.pockets.get(kind, {"title": HomeScreen.NAMES.get(kind, kind)})
	match kind:
		"browser":
			_browser(pocket)
		"clock":
			_clock(pocket)
		"feed":
			_feed(pocket)
		"voice":
			_voice(pocket)


func _process(delta: float) -> void:
	if _playing.is_empty():
		return
	_elapsed += delta
	if _elapsed >= float(_playing["seconds"]):
		_stop()
		return
	_show_time()


func left() -> void:
	_stop()


func page_popped() -> void:
	_stop()


func _exit_tree() -> void:
	if not _playing.is_empty():
		os.sound.stop_memo()


func _opened(entry: Dictionary) -> void:
	os.director.pocket_seen(str(entry["id"]))


func _browser(pocket: Dictionary) -> void:
	var made := list_page("방문 기록", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var y := 160.0
	for day in pocket["days"]:
		Ui.label(content, str(day["day"]), Rect2(32, y, 300, 20), 13, Ui.GRAY, 600)
		var rows: Array = []
		for entry in day["entries"]:
			rows.append({"title": entry["title"], "sub": entry["time"], "action": _web_page.bind(entry, day["day"])})
		if rows.is_empty():
			rows.append({"title": "이 날짜의 기록이 없습니다."})
		y = group(content, y + 24.0, rows)
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _web_page(entry: Dictionary, day: String) -> void:
	_opened(entry)
	var made := list_page("검색", "방문 기록")
	var content: Control = made["pan"].content
	var bar := Ui.panel(content, Rect2(SIDE, 154, Ui.W - 32, 42), Color("eeeef1"), 12)
	Ui.label(bar, str(entry["title"]), Rect2(14, 0, Ui.W - 60, 42), 16, Ui.INK, 500)
	Ui.label(content, "%s %s에 봄" % [day, entry["time"]], Rect2(20, 204, Ui.W - 40, 20), 13, Ui.GRAY)
	var y := 240.0
	for hit in entry["hits"]:
		y += Ui.para(content, str(hit[0]), Vector2(20, y), Ui.W - 40, 17, Color("1a4fb4"), 600).size.y + 4.0
		y += Ui.para(content, str(hit[1]), Vector2(20, y), Ui.W - 40, 14, Color("4a4a50"), 400, HORIZONTAL_ALIGNMENT_LEFT, 3).size.y + 24.0
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _clock(pocket: Dictionary) -> void:
	os.director.pocket_seen(kind)
	var made := list_page("알람", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var alarms: Array = pocket["alarms"]
	var card := Ui.panel(content, Rect2(SIDE, 160, Ui.W - 32, alarms.size() * 88.0), Color.WHITE, 12)
	for i in alarms.size():
		var alarm: Dictionary = alarms[i]
		var tone := Ui.INK if alarm["on"] else Color("a3a3a9")
		if i > 0:
			Ui.panel(card, Rect2(16, i * 88.0, card.size.x - 16, 0.7), Ui.LINE)
		var half := Ui.measure(str(alarm["half"]), 16).x
		Ui.label(card, str(alarm["half"]), Rect2(16, i * 88.0 + 22, 60, 24), 16, tone)
		Ui.label(card, str(alarm["time"]), Rect2(20 + half, i * 88.0 + 6, 180, 46), 36, tone, 300)
		Ui.label(card, "%s, %s" % [alarm["name"], alarm["when"]], Rect2(16, i * 88.0 + 54, 260, 22), 14, tone)
		_toggle(card, Vector2(card.size.x - 66, i * 88.0 + 28), {"toggle": alarm["on"], "change": func(_on: bool) -> bool:
			os.sound.play("error", -14.0)
			os.alert.present("변경할 수 없음", "화면 시간 암호로 잠겨 있습니다.", [["확인", Callable()]])
			return false})
	var y := 160.0 + card.size.y
	y += Ui.para(content, str(pocket["footer"]), Vector2(32, y + 8), Ui.W - 64, 13, Ui.GRAY).size.y
	made["pan"].set_extent(maxf(y + 50.0, Ui.H + 1.0))
	push(made["page"])


func _feed(pocket: Dictionary) -> void:
	var made := list_page("피드")
	var content: Control = made["pan"].content
	Ui.avatar(content, str(pocket["short"]), Vector2(52, 192), 68)
	Ui.label(content, str(pocket["name"]), Rect2(100, 160, 270, 28), 19, Ui.INK, 700)
	Ui.para(content, str(pocket["about"]), Vector2(100, 190), Ui.W - 118, 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_LEFT, 2)
	var y := 250.0
	for post in pocket["posts"]:
		Ui.panel(content, Rect2(0, y, Ui.W, 0.7), Ui.LINE)
		var node := Ui.touch(content, Rect2(0, y, Ui.W, 312), _post_page.bind(post, pocket))
		var photo := Ui.blank(node, Rect2(SIDE, 14, Ui.W - 32, 210))
		photo.clip_contents = true
		PhotoScene.make(photo, post["scene"], Rect2(0, -120, Ui.W - 32, (Ui.W - 32) * 4.0 / 3.0))
		Ui.label(node, str(post["text"]), Rect2(SIDE, 234, Ui.W - 32, 24), 16, Ui.INK, 500)
		Ui.label(node, "댓글 %d개 · %s" % [post["comments"].size(), post["when"]], Rect2(SIDE, 260, Ui.W - 32, 22), 13, Ui.GRAY)
		y += 304.0
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _post_page(post: Dictionary, pocket: Dictionary) -> void:
	_opened(post)
	var made := list_page("게시물", "피드")
	var content: Control = made["pan"].content
	Ui.clear(content)
	PhotoScene.make(content, post["scene"], Rect2(0, 104, Ui.W, Ui.W * 4.0 / 3.0))
	var y := 104.0 + Ui.W * 4.0 / 3.0 + 14.0
	y = _said(content, y, str(pocket["name"]), str(post["text"]), str(post["when"]))
	for comment in post["comments"]:
		y = _said(content, y, str(comment[0]), str(comment[1]), str(comment[2]))
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _said(content: Control, y: float, who: String, text: String, when: String) -> float:
	Ui.label(content, who, Rect2(SIDE, y, 240, 22), 15, Ui.INK, 700)
	Ui.label(content, when, Rect2(Ui.W - 176, y, 160, 22), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	return y + 24.0 + Ui.para(content, text, Vector2(SIDE, y + 24), Ui.W - 32, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 3).size.y + 18.0


func _voice(pocket: Dictionary) -> void:
	var made := list_page("음성 메모", "", Ui.PAPER)
	var rows: Array = []
	for memo in pocket["memos"]:
		rows.append({"title": memo["title"], "sub": "%s · %s" % [memo["when"], _stamp(memo["seconds"])], "action": _memo_page.bind(memo)})
	var y := group(made["pan"].content, 160, rows, str(pocket["footer"]))
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _memo_page(memo: Dictionary) -> void:
	_stop()
	var made := list_page(str(memo["title"]), "음성 메모")
	var content: Control = made["pan"].content
	Ui.label(content, str(memo["when"]), Rect2(20, 146, 300, 22), 14, Ui.GRAY)
	var peaks := os.sound.peaks(str(memo["sound"]), 58, float(memo["seconds"]))
	var loudest := 0.05
	for peak in peaks:
		loudest = maxf(loudest, peak)
	_wave = Ui.blank(content, Rect2(20, 184, Ui.W - 40, 110))
	var wave := _wave
	wave.draw.connect(func() -> void:
		var gap := wave.size.x / peaks.size()
		var played := _elapsed / float(memo["seconds"])
		for i in peaks.size():
			var tall := maxf(peaks[i] / loudest * 100.0, 3.0)
			wave.draw_rect(Rect2(i * gap, 55 - tall * 0.5, gap - 2.4, tall), Ui.RED if float(i) / peaks.size() < played else Color("c9c9ce")))
	_time = Ui.label(content, "0:00 / " + _stamp(memo["seconds"]), Rect2(20, 300, Ui.W - 40, 22), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
	var press := Ui.fill_button(content, "재생", Rect2(Ui.W * 0.5 - 70, 334, 140, 46), Ui.INK, func() -> void:
		if _playing.is_empty():
			_play(memo)
		else:
			_stop())
	_button = press.find_children("*", "Label", true, false)[0]
	Ui.label(content, "받아쓰기", Rect2(20, 408, 200, 22), 13, Ui.GRAY, 700)
	_lines.clear()
	var y := 434.0
	for line in memo["lines"]:
		var row := Ui.para(content, str(line[1]), Vector2(20, y), Ui.W - 40, 17, Ui.INK, 500, HORIZONTAL_ALIGNMENT_LEFT, 3)
		row.set_meta("at", float(line[0]))
		row.modulate.a = 0.0
		_lines.append(row)
		y += row.size.y + 12.0
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _play(memo: Dictionary) -> void:
	_opened(memo)
	_playing = memo
	_elapsed = 0.0
	for line in _lines:
		line.modulate.a = 0.0
	os.sound.play_memo(str(memo["sound"]))
	_button.text = "멈춤"
	_show_time()


## Leaves the words on screen, so stopping early never hides what was said.
func _stop() -> void:
	if _playing.is_empty():
		return
	os.sound.stop_memo()
	for line in _lines:
		if is_instance_valid(line):
			line.modulate.a = 1.0
	_elapsed = 0.0
	if is_instance_valid(_button):
		_show_time()
		_button.text = "다시 듣기"
	_playing = {}


func _show_time() -> void:
	_time.text = "%s / %s" % [_stamp(int(_elapsed)), _stamp(_playing["seconds"])]
	_wave.queue_redraw()
	for line in _lines:
		if _elapsed >= float(line.get_meta("at")):
			line.modulate.a = 1.0


func _stamp(seconds: int) -> String:
	return "%d:%02d" % [seconds / 60, seconds % 60]
