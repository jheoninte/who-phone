class_name NewsApp
extends ExtraApp
## A news feed with whole articles, comments and a reader poll. Articles with "at" appear once the story clock
## reaches them, and "morning" ones only after the night. A pocket without "articles" falls back to the plain list.

const TINT := Color("d6293e")

var _pocket := {}
var _content: Control
var _pan: Pan
var _tab := 0
var _shown := -1
var _with_ad := false


## Articles out by now, newest first. The home screen counts the unread live ones for its badge.
static func out(run: CaseRuntime) -> Array:
	var all: Array = CaseFile.current.pockets.get("news", {}).get("articles", [])
	return all.filter(func(item: Dictionary) -> bool:
		if item.get("morning", false) and not run.morning:
			return false
		var at: Array = item.get("at", [])
		return at.is_empty() or run.morning or StoryClock.total() >= at[0] * 1440 + at[1] * 60 + at[2])


static func fresh(run: CaseRuntime) -> int:
	return out(run).filter(func(item: Dictionary) -> bool: return item.has("at") and not run.pocket_read.has(item["id"])).size()


func build() -> void:
	_pocket = CaseFile.current.pockets.get(kind, {})
	if not _pocket.has("articles"):
		super.build()
		return
	os.director.pocket_seen(kind)
	var node := page(Ui.PAPER)
	_pan = Pan.make(node, Rect2(0, 0, Ui.W, Ui.H))
	_content = _pan.content
	push(node)
	_front()


func opened(what: Dictionary) -> void:
	if _content:
		_front()
	else:
		super.opened(what)


func page_popped() -> void:
	if _content:
		_front()


func _process(_delta: float) -> void:
	if _content and pages.size() == 1 and is_visible_in_tree() and out(os.run).size() != _shown:
		_front(false)


func _front(take_ad := true) -> void:
	if take_ad:
		_with_ad = AdSlot.wanted(os, self)
	var items := out(os.run)
	_shown = items.size()
	Ui.clear(_content)
	var title := GamePreferences.ui("apps.names.news")
	Ui.label(_content, title, Rect2(18, 66, 142, 46), 31, Ui.INK, 800)
	var date_x := 30.0 + Ui.measure(title, 31, 800).x
	Ui.label(_content, StoryClock.date_text(), Rect2(date_x, 76, Ui.W - date_x - 20, 30), 15, Ui.GRAY, 600)
	var x := 16.0
	for i in 3:
		var name := GamePreferences.ui("apps.polish." + ["newsTop", "newsNearby", "newsSaved"][i])
		var wide := Ui.measure(name, 15, 600).x + 30.0
		var chip := Ui.touch(_content, Rect2(x, 120, wide, 36), _turn.bind(i))
		Ui.panel(chip, Rect2(0, 0, wide, 36), Ui.INK if i == _tab else Color.WHITE, 18)
		Ui.label(chip, name, Rect2(0, 0, wide, 36), 15, Color.WHITE if i == _tab else Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
		x += wide + 8.0
	var y := 172.0
	match _tab:
		0:
			y = _main_tab(items, y)
		1:
			y = _rows_of(items.filter(func(item: Dictionary) -> bool: return item.get("near", false)), y)
		2:
			y = _rows_of(items.filter(func(item: Dictionary) -> bool: return item.has("saved")), y, "saved")
			if _pocket.has("draft"):
				y = _reading_note(_content, y)
	_pan.set_extent(maxf(y + 44.0, Ui.H + 1.0))


func _turn(tab: int) -> void:
	_tab = tab
	_pan.glide_to(0.0)
	_front()


func _main_tab(items: Array, y: float) -> float:
	for item in items.filter(func(each: Dictionary) -> bool: return each.get("flash", false)).slice(0, 2):
		var band := Ui.touch(_content, Rect2(16, y, Ui.W - 32, 60), _read.bind(item))
		Ui.panel(band, Rect2(0, 0, Ui.W - 32, 60), TINT, 14)
		Ui.label(band, "속보", Rect2(14, 0, 40, 60), 15, Color.WHITE, 800)
		Ui.label(band, str(item["title"]), Rect2(58, 9, Ui.W - 108, 24), 15, Color.WHITE, 600)
		Ui.label(band, str(item["when"]), Rect2(58, 32, 240, 18), 12, Color(1, 1, 1, 0.75))
		if not os.run.pocket_read.has(item["id"]):
			Ui.panel(band, Rect2(Ui.W - 58, 25, 9, 9), Color.WHITE, 4.5)
		y += 70.0
	var plain := items.filter(func(each: Dictionary) -> bool: return not each.get("flash", false))
	if plain.is_empty():
		return y
	y = _hero(plain[0], y)
	if _pocket.get("compact_feed", false):
		y = _rows_of(plain.slice(1, 3), y)
		y = _feed_ad(y)
		return _rows_of(plain.slice(3), y)
	y = _rows_of(plain.slice(1, 5), y)
	y = _luck(y)
	## Between the fortune and the ranking, away from the breaking news and from the stories that lead to other cases.
	y = _feed_ad(y)
	y = _ranking(items, y)
	y = _rows_of(plain.slice(5), y)
	return y


func _feed_ad(y: float) -> float:
	return AdSlot.card(_content, os, self, y, 54.0, TINT) if _with_ad else y

func _hero(item: Dictionary, y: float) -> float:
	var node := Ui.touch(_content, Rect2(16, y, Ui.W - 32, 20), _read.bind(item))
	var top := 16.0
	var card := Ui.panel(node, Rect2(0, 0, Ui.W - 32, 20), Color.WHITE, 16)
	if item.has("scene"):
		_photo(node, str(item["scene"]), Rect2(0, 0, Ui.W - 32, 200), 16.0)
		top = 214.0
	Ui.label(node, "%s · %s" % [item["paper"], item["section"]], Rect2(16, top, 300, 20), 13, TINT, 700)
	top += 24.0
	top += Ui.para(node, str(item["title"]), Vector2(16, top), Ui.W - 64, 21, Ui.INK, 700, HORIZONTAL_ALIGNMENT_LEFT, 2).size.y + 6.0
	top += Ui.para(node, str(item["body"]).get_slice("\n\n", 0), Vector2(16, top), Ui.W - 64, 14, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_LEFT, 2).size.y + 8.0
	Ui.label(node, _meta(item), Rect2(16, top, 320, 18), 12, Ui.GRAY)
	node.size.y = top + 32.0
	card.size.y = node.size.y
	return y + node.size.y + 12.0


func _rows_of(items: Array, y: float, key := "") -> float:
	for item in items:
		var node := Ui.touch(_content, Rect2(16, y, Ui.W - 32, 104), _read.bind(item))
		Ui.panel(node, Rect2(0, 0, Ui.W - 32, 104), Color.WHITE, 16)
		var wide := Ui.W - 64.0
		if item.has("scene"):
			_photo(node, str(item["scene"]), Rect2(Ui.W - 122, 12, 80, 80), 10.0)
			wide -= 94.0
		Ui.label(node, "%s · %s" % [item["paper"], item["section"]], Rect2(16, 10, wide, 18), 12, TINT, 700)
		var seen: bool = os.run.pocket_read.has(item["id"])
		var title := Ui.para(node, str(item["title"]), Vector2(16, 30), wide, 16, Ui.GRAY if seen else Ui.INK, 600)
		title.max_lines_visible = 2
		title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		title.size.y = 48.0
		Ui.label(node, str(item[key]) if key != "" else _meta(item), Rect2(16, 78, wide, 18), 12, Ui.GRAY)
		y += 114.0
	return y


func _meta(item: Dictionary) -> String:
	var talk: Array = item.get("comments", [])
	return str(item["when"]) if talk.is_empty() else "%s · 댓글 %s" % [item["when"], item["talk"]]


func _luck(y: float) -> float:
	var luck: Dictionary = _pocket["luck_morning" if os.run.morning else "luck"]
	var card := Ui.gradient(_content, Rect2(16, y, Ui.W - 32, 20), Color("463a63"), Color("2b2440"), 16)
	Ui.label(card, "오늘의 운세 · " + str(luck.get("sign", "뱀띠")), Rect2(16, 14, 240, 20), 13, Color("e8d9a8"), 700)
	Ui.label(card, str(luck["year"]), Rect2(Ui.W - 148, 14, 100, 20), 12, Color(1, 1, 1, 0.6), 400, HORIZONTAL_ALIGNMENT_RIGHT)
	var tall := Ui.para(card, str(luck["text"]), Vector2(16, 42), Ui.W - 64, 16, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_LEFT, 4).size.y
	Ui.label(card, str(luck["extra"]), Rect2(16, 50 + tall, 320, 20), 12, Color(1, 1, 1, 0.6))
	card.size.y = tall + 82.0
	return y + card.size.y + 12.0


func _ranking(items: Array, y: float) -> float:
	var top := items.filter(func(item: Dictionary) -> bool: return item.has("rank"))
	top.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["rank"] < b["rank"])
	var card := Ui.panel(_content, Rect2(16, y, Ui.W - 32, 50.0 + top.size() * 44.0), Color.WHITE, 16)
	Ui.label(card, "많이 본 뉴스", Rect2(16, 14, 200, 24), 16, Ui.INK, 700)
	for i in top.size():
		var row := Ui.touch(card, Rect2(0, 44 + i * 44.0, card.size.x, 44), _read.bind(top[i]), TouchArea.Feedback.SHADE)
		Ui.label(row, str(i + 1), Rect2(16, 0, 20, 44), 18, TINT if i < 3 else Ui.GRAY, 800)
		Ui.label(row, str(top[i]["short"]), Rect2(46, 0, card.size.x - 62, 44), 15, Ui.INK, 500)
	return y + card.size.y + 12.0


## What the owner did in the app: the comment she wrote and never sent.
func _reading_note(content: Control, y: float) -> float:
	var draft: Dictionary = _pocket["draft"]
	Ui.label(content, GamePreferences.ui("apps.polish.draftComment"), Rect2(24, y + 6, Ui.W - 48, 20), 13, Ui.GRAY, 700)
	var node := Ui.panel(content, Rect2(16, y + 34, Ui.W - 32, 20), Color("f2f4f8"), 12)
	var tall := Ui.para(node, str(draft["text"]), Vector2(16, 14), Ui.W - 64, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 4).size.y
	var meta := Ui.para(node, "%s · %s" % [GamePreferences.ui("apps.polish.draftHeld"), draft["when"]],
		Vector2(16, tall + 23), Ui.W - 64, 12, Ui.GRAY)
	node.size.y = meta.position.y + meta.size.y + 15.0
	return y + 34.0 + node.size.y


func _photo(parent: Node, scene: String, rect: Rect2, radius: float) -> void:
	var frame := Ui.panel(parent, rect, Color.BLACK, radius)
	frame.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var tall := rect.size.x * 4.0 / 3.0
	PhotoScene.make(frame, scene, Rect2(0, (rect.size.y - tall) * 0.6, rect.size.x, tall))


## ---- 기사

func _read(item: Dictionary) -> void:
	os.director.pocket_seen(str(item["id"]))
	os.home.refresh()
	var node := page(Color.WHITE)
	var pan := Pan.make(node, Rect2(0, 98, Ui.W, Ui.H - 98))
	back_button(node, GamePreferences.ui("apps.names.news"), TINT)
	var content := pan.content
	var y := 10.0
	Ui.label(content, "%s · %s" % [item["paper"], item["section"]], Rect2(20, y, 300, 20), 13, TINT, 700)
	y += 28.0
	y += Ui.para(content, str(item["title"]), Vector2(20, y), Ui.W - 40, 25, Ui.INK, 700, HORIZONTAL_ALIGNMENT_LEFT, 3).size.y + 12.0
	Ui.label(content, str(item["by"]), Rect2(20, y, Ui.W - 40, 20), 13, Ui.INK, 600)
	Ui.label(content, "입력 " + str(item["when"]) + (" · 수정 " + str(item["edited"]) if item.has("edited") else ""), Rect2(20, y + 20, Ui.W - 40, 20), 12, Ui.GRAY)
	y += 54.0
	if item.has("scene"):
		_photo(content, str(item["scene"]), Rect2(0, y, Ui.W, 250), 0.0)
		y += 258.0
		y += Ui.para(content, str(item["caption"]), Vector2(20, y), Ui.W - 40, 12, Ui.GRAY).size.y + 18.0
	for part in str(item["body"]).split("\n\n"):
		if part == str(item.get("mark", "")):
			var strip := Ui.panel(content, Rect2(14, y - 4, Ui.W - 28, 20), Color("fff0a8"), 6)
			strip.size.y = Ui.para(content, part, Vector2(20, y), Ui.W - 40, 17, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 7).size.y + 6.0
			y += strip.size.y + 2.0
			Ui.label(content, str(item["marked"]), Rect2(20, y, Ui.W - 40, 18), 12, Color("a5861d"), 600)
			y += 32.0
		else:
			y += Ui.para(content, part, Vector2(20, y), Ui.W - 40, 17, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 7).size.y + 18.0
	if item.has("poll"):
		y = _poll(content, y + 4.0, item)
	y = _reactions(content, y + 4.0, item)
	if _pocket.get("draft", {}).get("article", "") == item["id"]:
		y = _reading_note(content, y + 8.0)
	pan.set_extent(maxf(y + 50.0, pan.size.y + 1.0))
	push(node)


## One vote for the reader. The numbers appear only after it, and the choice is kept with the case.
func _poll(content: Control, y: float, item: Dictionary) -> float:
	var poll: Dictionary = item["poll"]
	var key := "poll:" + str(item["id"])
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 96.0 + poll["options"].size() * 52.0), Ui.PAPER, 16)
	Ui.label(card, "독자 투표", Rect2(16, 14, 200, 18), 12, TINT, 700)
	Ui.label(card, str(poll["ask"]), Rect2(16, 32, card.size.x - 32, 26), 16, Ui.INK, 700)
	var foot := Ui.label(card, "", Rect2(16, card.size.y - 32, card.size.x - 32, 20), 12, Ui.GRAY)
	var draw := func(_again: bool) -> void:
		var vote := int(os.run.pocket_read.get(key, -1))
		foot.text = "투표하면 결과가 보입니다." if vote < 0 else str(poll["after"][vote])
		for i in poll["options"].size():
			var row: Control = card.get_node("option%d" % i)
			Ui.clear(row)
			var span := row.size.x
			Ui.panel(row, Rect2(0, 0, span, 44), Color.WHITE, 10)
			if vote >= 0:
				Ui.panel(row, Rect2(0, 0, span * poll["options"][i][1] / 100.0, 44), Color(TINT, 0.24) if i == vote else Color("e2e2e8"), 10)
				Ui.label(row, "%d%%" % poll["options"][i][1], Rect2(span - 70, 0, 56, 44), 15, Ui.INK, 700, HORIZONTAL_ALIGNMENT_RIGHT)
			Ui.label(row, str(poll["options"][i][0]), Rect2(14, 0, span - 90, 44), 15, Ui.INK, 700 if i == vote else 500)
	for i in poll["options"].size():
		var row := Ui.touch(card, Rect2(16, 64 + i * 52.0, card.size.x - 32, 44), func() -> void:
			if not os.run.pocket_read.has(key):
				os.sound.key()
				os.run.pocket_read[key] = i
				draw.call(true))
		row.name = "option%d" % i
	draw.call(false)
	return y + card.size.y + 18.0


func _reactions(content: Control, y: float, item: Dictionary) -> float:
	var talk: Array = item.get("comments", [])
	if talk.is_empty():
		return y
	Ui.panel(content, Rect2(0, y, Ui.W, 8), Ui.PAPER)
	Ui.label(content, "댓글 " + str(item["talk"]), Rect2(20, y + 22, 200, 26), 18, Ui.INK, 700)
	Ui.label(content, "공감순", Rect2(Ui.W - 120, y + 22, 100, 26), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	y += 62.0
	for line: Array in talk:
		var inset := 24.0 if line.size() > 4 else 0.0
		Ui.label(content, ("답글 · " if inset > 0.0 else "") + str(line[0]), Rect2(20 + inset, y, 200, 20), 13, Ui.INK, 600)
		Ui.label(content, str(line[3]), Rect2(Ui.W - 170, y, 150, 20), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 24.0
		y += Ui.para(content, str(line[1]), Vector2(20 + inset, y), Ui.W - 40 - inset, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 4).size.y + 6.0
		Ui.symbol(content, "heart", Rect2(20 + inset, y + 2, 14, 14), TINT)
		Ui.label(content, str(line[2]), Rect2(40 + inset, y, 100, 18), 12, Ui.GRAY)
		y += 28.0
		Ui.panel(content, Rect2(20, y, Ui.W - 40, 0.7), Ui.LINE)
		y += 14.0
	return y
