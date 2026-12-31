class_name KeptApp
extends AppView
## Browser history, alarms, the shop feed and voice memos. The entries come from the case.
## Opening an entry makes that one entry a record the player can send.

const SIDE := 16.0
const MOMENT := Color("654551")

var _playing := {}
var _elapsed := 0.0
var _wave: Control
var _time: Label
var _lines: Array[Label] = []
var _button: Label
var _caption_at := -1


func build() -> void:
	var pocket: Dictionary = CaseFile.current.pockets.get(kind, {"title": HomeScreen.NAMES.get(kind, kind)})
	match kind:
		"browser":
			_browser(pocket)
		"clock":
			_clock(pocket)
		"feed":
			if pocket.has("requests") and os.run is LostRun:
				push(_moment_page(pocket, 3))
			else:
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
	if not pages.is_empty() and pages.back().has_meta("moment_saved"):
		replace_top(_moment_page(CaseFile.current.pockets["feed"], 1))


func _exit_tree() -> void:
	if not _playing.is_empty():
		os.sound.stop_memo()


func _opened(entry: Dictionary) -> void:
	os.director.pocket_seen(str(entry["id"]))


func _browser(pocket: Dictionary) -> void:
	push(_browser_page(pocket, 1))


func _browser_page(pocket: Dictionary, tab: int) -> TouchArea:
	var flat := {}
	for day: Dictionary in pocket["days"]:
		for entry: Dictionary in day["entries"]:
			flat[entry.get("id", entry["title"])] = entry.merged({"day": day["day"]})
	var tabs: Array = pocket.get("open_tabs", [])
	var saved: Array = pocket.get("bookmarks", [])
	var titles := [GamePreferences.ui("apps.polish.tabs", {"count": tabs.size()}), GamePreferences.ui("apps.polish.history"),
		GamePreferences.ui("apps.polish.bookmarks")]
	var made := list_page(GamePreferences.ui("apps.names.browser"), "", Ui.PAPER)
	var content: Control = made["pan"].content
	var width := (Ui.W - 32.0) / 3.0
	var bar := Ui.panel(content, Rect2(16, 151, Ui.W - 32, 44), Color("e9edf4"), 11)
	for i in titles.size():
		var button := Ui.touch(bar, Rect2(i * width, 0, width, 44), func() -> void: replace_top(_browser_page(pocket, i)))
		if i == tab:
			Ui.panel(button, Rect2(3, 3, width - 6, 38), Color.WHITE, 8)
		Ui.label(button, titles[i], Rect2(4, 0, width - 8, 44), 13, Ui.INK if i == tab else Ui.GRAY, 600, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 207.0
	if tab == 1:
		for day: Dictionary in pocket["days"]:
			Ui.label(content, day["day"], Rect2(28, y, Ui.W - 56, 20), 13, Ui.GRAY, 600)
			var rows: Array = []
			for entry: Dictionary in day["entries"]:
				rows.append({"title": entry["title"], "sub": entry["time"], "action": _web_page.bind(entry, day["day"])})
			if rows.is_empty():
				rows.append({"title": GamePreferences.ui("apps.polish.noData")})
			y = group(content, y + 24.0, rows)
	else:
		if tab == 0 and pocket.has("draft_query"):
			var search := Ui.panel(content, Rect2(16, y, Ui.W - 32, 46), Color.WHITE, 12)
			Ui.symbol(search, "search", Rect2(12, 12, 22, 22), Ui.GRAY)
			Ui.label(search, pocket["draft_query"], Rect2(44, 0, search.size.x - 58, 46), 15, Ui.GRAY)
			y += 57.0
		for key in tabs if tab == 0 else saved:
			var entry: Dictionary = key if key is Dictionary else flat.get(key, {})
			if not entry.is_empty():
				y = _browser_tile(content, y, entry)
		if tab == 2 and saved.is_empty():
			Ui.para(content, GamePreferences.ui("apps.polish.noPages"), Vector2(24, y), Ui.W - 48, 15, Ui.GRAY)
			y += 34.0
	made["pan"].set_extent(maxf(y + 28.0, Ui.H))
	return made["page"]


func _browser_tile(content: Control, y: float, entry: Dictionary) -> float:
	var tile := Ui.touch(content, Rect2(16, y, Ui.W - 32, 0), _web_page.bind(entry, entry.get("day", "")), TouchArea.Feedback.SHADE)
	var card := Ui.panel(tile, Rect2(), Color.WHITE, 14)
	var title := Ui.para(tile, entry["title"], Vector2(16, 12), tile.size.x - 32, 17, Ui.INK, 700)
	var source := Ui.para(tile, entry["hits"][0][0], Vector2(16, 47), tile.size.x - 32, 14, Ui.BLUE, 600)
	source.position.y = title.position.y + title.size.y + 8.0
	var preview := Ui.para(tile, entry["hits"][0][1], Vector2(16, source.position.y + source.size.y + 5), tile.size.x - 32, 13, Ui.GRAY)
	tile.size.y = preview.position.y + preview.size.y + 14.0
	card.size = tile.size
	return y + tile.size.y + 8.0


func _web_page(entry: Dictionary, day: String) -> void:
	if entry.has("id") and entry.get("shareable", true):
		_opened(entry)
	var made := list_page(GamePreferences.ui("apps.polish.results"), GamePreferences.ui("apps.names.browser"))
	var content: Control = made["pan"].content
	var bar := Ui.panel(content, Rect2(SIDE, 154, Ui.W - 32, 42), Color("eeeef1"), 12)
	Ui.label(bar, str(entry["title"]), Rect2(14, 0, Ui.W - 60, 42), 16, Ui.INK, 500)
	var tip := GamePreferences.ui("apps.polish.cached") if day.is_empty() else GamePreferences.ui("apps.polish.searchSeen", {"date": day, "time": entry.get("time", "")})
	Ui.label(content, tip, Rect2(20, 204, Ui.W - 40, 20), 13, Ui.GRAY)
	var y := 240.0
	for hit in entry["hits"]:
		y += Ui.para(content, str(hit[0]), Vector2(20, y), Ui.W - 40, 17, Color("1a4fb4"), 600).size.y + 4.0
		y += Ui.para(content, str(hit[1]), Vector2(20, y), Ui.W - 40, 14, Color("4a4a50"), 400, HORIZONTAL_ALIGNMENT_LEFT, 3).size.y + 24.0
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _clock(pocket: Dictionary) -> void:
	os.director.pocket_seen(kind)
	var made := list_page(GamePreferences.ui("apps.names.alarm"), "", Ui.PAPER)
	var content: Control = made["pan"].content
	var alarms: Array = pocket["alarms"]
	var active := alarms.filter(func(alarm: Dictionary) -> bool: return alarm["on"])
	var inactive := alarms.filter(func(alarm: Dictionary) -> bool: return not alarm["on"])
	var y := 155.0
	var summary := Ui.panel(content, Rect2(16, y, Ui.W - 32, 62), Color("e6edf7"), 14)
	Ui.symbol(summary, "clock", Rect2(15, 17, 27, 27), Ui.BLUE)
	var message := GamePreferences.ui("apps.polish.activeAlarmCount", {"count": active.size()}) if not active.is_empty() else GamePreferences.ui("apps.polish.noAlarm")
	Ui.label(summary, message, Rect2(56, 0, summary.size.x - 68, 62), 16, Ui.INK, 600)
	y += 73.0
	if not active.is_empty():
		y = _alarm_group(content, y, GamePreferences.ui("apps.polish.nextAlarm"), active)
	if not inactive.is_empty():
		y = _alarm_group(content, y, GamePreferences.ui("apps.polish.pastAlarms"), inactive)
	y += Ui.para(content, str(pocket["footer"]), Vector2(32, y + 8), Ui.W - 64, 13, Ui.GRAY).size.y
	made["pan"].set_extent(maxf(y + 42.0, Ui.H + 1.0))
	push(made["page"])


func _alarm_group(content: Control, y: float, heading: String, alarms: Array) -> float:
	Ui.label(content, heading, Rect2(24, y, Ui.W - 48, 23), 13, Ui.GRAY, 700)
	y += 29.0
	var card := Ui.panel(content, Rect2(SIDE, y, Ui.W - 32, alarms.size() * 88.0), Color.WHITE, 12)
	for i in alarms.size():
		var alarm: Dictionary = alarms[i]
		var tone := Ui.INK if alarm["on"] else Color("686b74")
		if i > 0:
			Ui.panel(card, Rect2(16, i * 88.0, card.size.x - 16, 0.7), Ui.LINE)
		var half := Ui.measure(str(alarm["half"]), 16).x
		Ui.label(card, str(alarm["half"]), Rect2(16, i * 88.0 + 22, 60, 24), 16, tone)
		Ui.label(card, str(alarm["time"]), Rect2(20 + half, i * 88.0 + 6, 180, 46), 36, tone, 300)
		Ui.label(card, "%s · %s" % [alarm["name"], alarm["when"]], Rect2(16, i * 88.0 + 54, 260, 22), 14, tone)
		_toggle(card, Vector2(card.size.x - 66, i * 88.0 + 28), {"toggle": alarm["on"], "change": func(_on: bool) -> bool:
			os.sound.play("error", -14.0)
			os.alert.present("변경할 수 없음", "화면 시간 암호로 잠겨 있습니다.", [["확인", Callable()]])
			return false})
	return y + card.size.y + 16.0


func _moment_page(pocket: Dictionary, tab: int) -> TouchArea:
	var titles := ["모멘트", "저장됨", "활동", pocket["name"]]
	var made := list_page(titles[tab])
	var pan: Pan = made["pan"]
	pan.size.y -= 72.0
	var content := pan.content
	var run := os.run as LostRun
	var posts: Array = pocket["posts"]
	var y := 156.0
	match tab:
		0:
			var profile := Ui.touch(content, Rect2(16, y, Ui.W - 32, 54),
				func() -> void: replace_top(_moment_page(pocket, 3)))
			_moment_avatar(profile, pocket, Rect2(0, 0, 44, 44))
			Ui.label(profile, pocket["name"], Rect2(56, 0, 200, 25), 17, MOMENT, 700)
			Ui.label(profile, "비공개 계정", Rect2(56, 25, 200, 20), 13, Ui.GRAY)
			y += 60.0
			for post in posts:
				var card := Ui.touch(content, Rect2(16, y, Ui.W - 32, 258), _post_page.bind(post, pocket))
				Ui.panel(card, Rect2(0, 0, card.size.x, card.size.y), Color("f7f2ee"), 15)
				PhotoScene.make(card, post["scene"], Rect2(10, 10, card.size.x - 20, 174)).radius = 10
				Ui.para(card, post["text"], Vector2(12, 191), card.size.x - 24, 14, Ui.INK)
				Ui.label(card, "%s · 댓글 %d개" % [post["when"], post["comments"].size()],
					Rect2(12, 225, card.size.x - 24, 24), 12, MOMENT)
				y += 270.0
		1:
			made["page"].set_meta("moment_saved", true)
			var saved := posts.filter(func(post: Dictionary) -> bool: return run.feed_bookmarks.has(post["id"]))
			if saved.is_empty():
				Ui.label(content, "저장한 게시물이 없습니다.", Rect2(20, y, Ui.W - 40, 34), 15, Ui.GRAY)
				y += 38.0
			y = _moment_grid(content, saved, y, pocket)
		2:
			Ui.label(content, "팔로우 요청 %d건" % pocket["requests"].size(), Rect2(20, y, Ui.W - 40, 30), 18, MOMENT, 700)
			y += 42.0
			var rows: Array = []
			for request in pocket["requests"]:
				rows.append({"title": request[0], "sub": request[1], "value": "요청 보기", "action": _moment_request.bind(request[0])})
			y = group(content, y, rows)
			Ui.label(content, "최근 활동", Rect2(20, y, Ui.W - 40, 30), 17, MOMENT, 700)
			var activity: Array = []
			for event in pocket["activity"]:
				activity.append({"title": event[0], "sub": event[1]})
			y = group(content, y + 36.0, activity)
		3:
			_moment_avatar(content, pocket, Rect2(20, y, 66, 66))
			Ui.label(content, pocket["handle"] + " · 비공개 계정", Rect2(103, y, Ui.W - 122, 25), 15, MOMENT, 600)
			Ui.label(content, "게시물 %d   팔로워 %d   팔로잉 %d" % [posts.size(), pocket["followers"], pocket["following"]],
				Rect2(103, y + 30, Ui.W - 122, 25), 14, Ui.INK)
			y += 76.0
			y += Ui.para(content, pocket["about"], Vector2(20, y), Ui.W - 40, 15, Ui.INK).size.y + 22.0
			y = _moment_grid(content, posts, y, pocket)
	var bar := Ui.panel(made["page"], Rect2(0, Ui.H - 72, Ui.W, 72), Color("faf4ef"))
	Ui.panel(bar, Rect2(0, 0, Ui.W, 1), Color("e5d7d4"))
	var tabs := [GamePreferences.ui("apps.lifeCommon.tabFeedHome"), GamePreferences.ui("apps.lifeCommon.tabSaved"),
		GamePreferences.ui("apps.lifeCommon.tabActivity"), GamePreferences.ui("apps.lifeCommon.tabProfile")]
	for i in tabs.size():
		var width := Ui.W / 4.0
		var button := Ui.text_button(bar, tabs[i], Rect2(i * width, 0, width, 54), MOMENT if i == tab else Ui.GRAY,
			func() -> void: replace_top(_moment_page(pocket, i)), 15, 700 if i == tab else 400)
		button.set_meta("moment_tab", i)
		if i == tab:
			Ui.panel(bar, Rect2(i * width + (width - 24) * 0.5, 49, 24, 2), MOMENT, 1)
	pan.set_extent(maxf(y + 24.0, pan.size.y + 1.0))
	return made["page"]


func _moment_avatar(parent: Control, pocket: Dictionary, rect: Rect2) -> void:
	var avatar := PhotoScene.make(parent, pocket["avatar"], rect)
	avatar.covers = true
	avatar.radius = rect.size.x * 0.5


func _moment_grid(content: Control, posts: Array, y: float, pocket: Dictionary) -> float:
	var size := (Ui.W - 44.0) / 3.0
	for i in posts.size():
		var post: Dictionary = posts[i]
		var tile := Ui.touch(content, Rect2(16 + (i % 3) * (size + 6.0), y + floori(i / 3.0) * (size + 6.0), size, size),
			_post_page.bind(post, pocket))
		tile.set_meta("moment_post", post["id"])
		var image := PhotoScene.make(tile, post["scene"], Rect2(0, 0, size, size))
		image.covers = true
		image.radius = 8.0
	return y + ceilf(posts.size() / 3.0) * (size + 6.0)


func _moment_request(name: String) -> void:
	os.alert.present(name, "팔로우 요청을 처리하려면 계정을 확인해야 해요.", [["확인", Callable()]])


func _feed(pocket: Dictionary) -> void:
	var made := list_page(pocket.get("title", "피드"))
	var content: Control = made["pan"].content
	Ui.avatar(content, str(pocket["short"]), Vector2(52, 192), 68)
	Ui.label(content, str(pocket["name"]), Rect2(100, 160, 270, 28), 19, Ui.INK, 700)
	Ui.para(content, str(pocket["about"]), Vector2(100, 190), Ui.W - 118, 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_LEFT, 2)
	var y := 250.0
	if pocket.has("handle"):
		var stats := "投稿 %d / フォロワー %d / フォロー中 %d" % [pocket["posts"].size(), pocket["followers"], pocket["following"]]
		for line: String in [pocket["handle"], stats]:
			var detail := Ui.para(content, line, Vector2(SIDE, y), Ui.W - 32, 13, Ui.GRAY)
			y += detail.size.y + 8.0
	for post in pocket["posts"]:
		Ui.panel(content, Rect2(0, y, Ui.W, 0.7), Ui.LINE)
		var node := Ui.touch(content, Rect2(0, y, Ui.W, 312), _post_page.bind(post, pocket))
		var photo := Ui.blank(node, Rect2(SIDE, 14, Ui.W - 32, 210))
		photo.clip_contents = true
		PhotoScene.make(photo, post["scene"], Rect2(0, -120, Ui.W - 32, (Ui.W - 32) * 4.0 / 3.0))
		var copy := Ui.para(node, str(post["text"]), Vector2(SIDE, 234), Ui.W - 32, 16, Ui.INK, 500)
		var caption := "コメント%d件 · %s" if pocket.get("locale_id") == "ja" else "댓글 %d개 · %s"
		var meta_y := maxf(260.0, copy.position.y + copy.size.y + 5.0)
		Ui.label(node, caption % [post["comments"].size(), post["when"]], Rect2(SIDE, meta_y, Ui.W - 32, 22), 13, Ui.GRAY)
		node.size.y = meta_y + 44.0
		y += node.size.y
	if pocket.has("handle"):
		Ui.label(content, "アクティビティ", Rect2(SIDE, y, Ui.W - 32, 24), 15, Ui.INK, 600)
		y += 30.0
		for event: Dictionary in pocket.get("activity", []):
			var activity := Ui.para(content, "%s\n%s" % [event["text"], event["when"]], Vector2(SIDE, y), Ui.W - 32, 13, Ui.GRAY)
			y += activity.size.y + 12.0
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _post_page(post: Dictionary, pocket: Dictionary) -> void:
	if post.has("evidence"):
		os.director.pocket_seen(post["evidence"]["evidenceId"])
	else:
		_opened(post)
	var made := list_page(GamePreferences.ui("apps.lifeCommon.feedPost"), pocket.get("title", GamePreferences.ui("apps.names.feed")))
	var content: Control = made["pan"].content
	Ui.clear(content)
	PhotoScene.make(content, post["scene"], Rect2(0, 104, Ui.W, Ui.W * 4.0 / 3.0))
	var y := 104.0 + Ui.W * 4.0 / 3.0 + 14.0
	if pocket.has("requests") and os.run is LostRun:
		var run := os.run as LostRun
		_moment_toggle(content, Rect2(16, y, 106, 40), "좋아요", "좋아요 취소", post["id"], run.feed_likes)
		_moment_toggle(content, Rect2(Ui.W - 122, y, 106, 40), "저장", "저장 취소", post["id"], run.feed_bookmarks)
		y += 48.0
	y = _said(content, y, str(pocket["name"]), str(post["text"]), str(post["when"]))
	if post.has("place"):
		Ui.label(content, post["place"], Rect2(SIDE, y, Ui.W - 32, 22), 13, MOMENT)
		y += 30.0
	for comment in post["comments"]:
		y = _said(content, y, str(comment[0]), str(comment[1]), str(comment[2]))
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _moment_toggle(parent: Control, spot: Rect2, idle: String, active: String, id: String, flags: Dictionary) -> void:
	var row := Ui.touch(parent, spot, Callable(), TouchArea.Feedback.SHADE)
	Ui.panel(row, Rect2(Vector2.ZERO, spot.size), Color("f7f2ee"), 10)
	var title := Ui.label(row, active if flags.has(id) else idle, Rect2(Vector2.ZERO, spot.size), 14, MOMENT, 600, HORIZONTAL_ALIGNMENT_CENTER)
	row.tapped.connect(func() -> void:
		if flags.has(id):
			flags.erase(id)
		else:
			flags[id] = true
		title.text = active if flags.has(id) else idle)


func _said(content: Control, y: float, who: String, text: String, when: String) -> float:
	Ui.label(content, who, Rect2(SIDE, y, 240, 22), 15, Ui.INK, 700)
	Ui.label(content, when, Rect2(Ui.W - 176, y, 160, 22), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	return y + 24.0 + Ui.para(content, text, Vector2(SIDE, y + 24), Ui.W - 32, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 3).size.y + 18.0


func _voice(pocket: Dictionary) -> void:
	var made := list_page(GamePreferences.ui("apps.names.voice_memo"), "", Ui.PAPER)
	var rows: Array = []
	for memo in pocket["memos"]:
		rows.append({"title": memo["title"], "sub": "%s · %s" % [memo["when"], _stamp(memo["seconds"])], "action": _memo_page.bind(memo)})
	var y := group(made["pan"].content, 160, rows, str(pocket["footer"]))
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _memo_page(memo: Dictionary) -> void:
	_stop()
	var made := list_page(str(memo["title"]), GamePreferences.ui("apps.names.voice_memo"))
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
			wave.draw_rect(Rect2(i * gap, 55 - tall * 0.5, gap - 2.4, tall), Ui.RED if float(i) / peaks.size() < played else Color("c9c9ce"))
		for line in memo["lines"]:
			var x := wave.size.x * float(line[0]) / float(memo["seconds"])
			wave.draw_circle(Vector2(x, 106), 2.5, Ui.RED if x < played * wave.size.x else Ui.GRAY))
	_time = Ui.label(content, "0:00 / " + _stamp(memo["seconds"]), Rect2(20, 300, Ui.W - 40, 22), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
	var press := Ui.fill_button(content, GamePreferences.ui("apps.polish.play"), Rect2(Ui.W * 0.5 - 70, 334, 140, 46), Ui.INK, func() -> void:
		if _playing.is_empty():
			_play(memo)
		else:
			_stop())
	_button = press.find_children("*", "Label", true, false)[0]
	Ui.label(content, GamePreferences.ui("apps.polish.transcript"), Rect2(20, 408, 200, 22), 13, Ui.GRAY, 700)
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
	_caption_at = -1
	for line in _lines:
		line.modulate.a = 0.0
	os.sound.play_memo(str(memo["sound"]))
	_button.text = GamePreferences.ui("apps.polish.stop")
	_show_time()


## Leaves the words on screen, so stopping early never hides what was said.
func _stop() -> void:
	if _playing.is_empty():
		return
	os.sound.stop_memo()
	for line in _lines:
		if is_instance_valid(line):
			line.modulate.a = 1.0
			line.add_theme_color_override("font_color", Ui.INK)
			line.add_theme_font_override("font", Ui.font(500))
	_elapsed = 0.0
	if is_instance_valid(_button):
		_time.text = "0:00 / " + _stamp(_playing["seconds"])
		_wave.queue_redraw()
		_button.text = GamePreferences.ui("apps.polish.replay")
	_playing = {}


func _show_time() -> void:
	_time.text = "%s / %s" % [_stamp(int(_elapsed)), _stamp(_playing["seconds"])]
	_wave.queue_redraw()
	var active := _caption_at
	for i in range(_caption_at + 1, _lines.size()):
		if _elapsed < float(_lines[i].get_meta("at")):
			break
		active = i
	if active == _caption_at:
		return
	_caption_at = active
	for i in _lines.size():
		var line := _lines[i]
		line.modulate.a = 1.0 if i <= active else 0.0
		line.add_theme_color_override("font_color", Ui.RED if i == active else Ui.INK)
		line.add_theme_font_override("font", Ui.font(700 if i == active else 500))


func _stamp(seconds: int) -> String:
	return "%d:%02d" % [seconds / 60, seconds % 60]
