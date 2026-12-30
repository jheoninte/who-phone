class_name MusicApp
extends ExtraApp
## Playlists whose songs open and play. A song plays only when its file is in assets/music; the rest of the list
## is shown as not downloaded. A pocket without "songs" falls back to the plain list.
## The song itself lives in PhoneSound, so it goes on after the app is left.

const PINK := Color("ff5f8f")

var _pocket := {}
var _now := {}
var _deck := {}
## [title, playlist] of what the open player page shows.
var _shown: Array = []


## The file for a title, or an empty string while there is none.
static func path_of(pocket: Dictionary, title: String) -> String:
	var file := str(pocket.get("songs", {}).get(title, ""))
	for ending: String in [".ogg", ".mp3"]:
		if file != "" and ResourceLoader.exists("res://assets/music/" + file + ending):
			return "res://assets/music/" + file + ending
	return ""


func build() -> void:
	_pocket = CaseFile.current.pockets.get(kind, {})
	if not _pocket.has("songs"):
		super.build()
		return
	os.director.pocket_seen(kind)
	var made := list_page("음악", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.touch(content, Rect2(16, 158, Ui.W - 32, 148), _open_current)
	Ui.panel(card, Rect2(0, 0, Ui.W - 32, 148), Color("1c1c1e"), 18)
	_now = _transport(card, 18.0, 116.0, Ui.W - 68.0, Color.WHITE)
	_now["state"] = Ui.label(card, "", Rect2(18, 14, 200, 20), 13, PINK, 600)
	_now["title"] = Ui.label(card, "", Rect2(18, 38, 250, 34), 24, Color.WHITE, 700)
	_now["detail"] = Ui.label(card, "", Rect2(18, 74, 260, 22), 14, Color(1, 1, 1, 0.62))
	_now["button"] = _round(card, Vector2(Ui.W - 90, 52), 44.0, Color(1, 1, 1, 0.14), Color.WHITE)
	var y := 330.0
	for list: Array in _pocket["rows"]:
		var row := Ui.touch(content, Rect2(16, y, Ui.W - 32, 84), _playlist.bind(list), TouchArea.Feedback.SHADE)
		row.shade_radius = 14.0
		row.move_child(Ui.panel(row, Rect2(0, 0, Ui.W - 32, 84), Color.WHITE, 14), 0)
		PhotoScene.make(row, str(_pocket["covers"][list[0]]), Rect2(10, 10, 64, 64)).radius = 10.0
		Ui.label(row, str(list[0]), Rect2(88, 18, 220, 26), 17, Ui.INK, 600)
		Ui.label(row, str(list[1]), Rect2(88, 44, 220, 20), 13, Ui.GRAY)
		Ui.symbol(row, "forward", Rect2(Ui.W - 62, 34, 16, 16), Color("c4c4c8"))
		y += 94.0
	y += Ui.para(content, str(_pocket["footer"]), Vector2(32, y + 4), Ui.W - 64, 13, Ui.GRAY).size.y
	made["pan"].set_extent(maxf(y + 44.0, Ui.H + 1.0))
	push(made["page"])
	_refresh()


func _process(_delta: float) -> void:
	if not _now.is_empty() and is_visible_in_tree():
		_refresh()


func page_popped() -> void:
	_deck = {}


func _playlist(list: Array) -> void:
	var made := list_page(str(list[0]), "음악", Ui.PAPER)
	var content: Control = made["pan"].content
	var titles := str(list[2]).split("\n")
	var card := Ui.panel(content, Rect2(16, 160, Ui.W - 32, titles.size() * 56.0), Color.WHITE, 14)
	for i in titles.size():
		var title := titles[i]
		var kept := path_of(_pocket, title) != ""
		var row := Ui.touch(card, Rect2(0, i * 56.0, card.size.x, 56), _play.bind(title, str(list[0])), TouchArea.Feedback.SHADE)
		Ui.label(row, str(i + 1), Rect2(16, 0, 24, 56), 15, PINK if kept else Color("b4b4ba"), 600)
		Ui.label(row, title, Rect2(48, 0, 200, 56), 17, Ui.INK if kept else Color("9a9aa0"), 500)
		Ui.label(row, "저장됨" if kept else "", Rect2(card.size.x - 96, 0, 80, 56), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		if i > 0:
			Ui.panel(card, Rect2(48, i * 56.0, card.size.x - 48, 0.7), Ui.LINE)
	made["pan"].set_extent(maxf(card.size.y + 210.0, Ui.H + 1.0))
	push(made["page"])


func _play(title: String, list: String) -> void:
	var path := path_of(_pocket, title)
	if path == "":
		os.alert.present(title, "이 휴대폰에 저장하지 않은 곡입니다.", [["확인", Callable()]])
		return
	if os.sound.song != title:
		os.sound.play_song(title, load(path))
	_player(title, list)


func _open_current() -> void:
	if os.sound.song == "":
		## Picks up the song the owner stopped, at the second where it was stopped.
		var title := str(_pocket["now"])
		if path_of(_pocket, title) == "":
			os.alert.present(title, "이 휴대폰에 저장하지 않은 곡입니다.", [["확인", Callable()]])
			return
		os.sound.play_song(title, load(path_of(_pocket, title)), _seconds(str(_pocket["elapsed"])))
	for list: Array in _pocket["rows"]:
		if os.sound.song in str(list[2]).split("\n"):
			_player(os.sound.song, str(list[0]))
			return


func _player(title: String, list: String) -> void:
	_shown = [title, list]
	var node := page(Color("1c1c1e"), true)
	back_button(node, "음악" if pages.size() < 2 else list, Color.WHITE)
	PhotoScene.make(node, str(_pocket["covers"][list]), Rect2(45, 130, 300, 300)).radius = 18.0
	Ui.label(node, title, Rect2(30, 462, Ui.W - 60, 36), 25, Color.WHITE, 700)
	Ui.label(node, "재생 목록 · " + list, Rect2(30, 498, Ui.W - 60, 24), 15, Color(1, 1, 1, 0.6))
	_deck = _transport(node, 30.0, 552.0, Ui.W - 60.0, Color.WHITE)
	_deck["button"] = _round(node, Vector2(Ui.W * 0.5 - 36, 616), 72.0, Color.WHITE, Color("1c1c1e"))
	push(node)
	_refresh()


## A progress line with the time so far and the whole length.
func _transport(parent: Control, x: float, y: float, span: float, tone: Color) -> Dictionary:
	var bar := Ui.panel(parent, Rect2(x, y, span, 4), Color(tone, 0.18), 2)
	return {"span": span, "fill": Ui.panel(bar, Rect2(0, 0, 4, 4), PINK, 2),
		"at": Ui.label(parent, "", Rect2(x, y + 7, 80, 20), 12, Color(tone, 0.55)),
		"length": Ui.label(parent, "", Rect2(x + span - 80, y + 7, 80, 20), 12, Color(tone, 0.55), 400, HORIZONTAL_ALIGNMENT_RIGHT)}


func _round(parent: Control, pos: Vector2, extent: float, color: Color, ink: Color) -> Control:
	var node := Ui.touch(parent, Rect2(pos, Vector2.ONE * extent), _toggle_song)
	Ui.panel(node, Rect2(Vector2.ZERO, node.size), color, extent * 0.5)
	var sign := Ui.blank(node, Rect2(Vector2.ZERO, node.size))
	sign.draw.connect(func() -> void:
		var c := node.size * 0.5
		var r := extent * 0.18
		if os.sound.song_on():
			sign.draw_rect(Rect2(c + Vector2(-r, -r * 1.2), Vector2(r * 0.65, r * 2.4)), ink)
			sign.draw_rect(Rect2(c + Vector2(r * 0.35, -r * 1.2), Vector2(r * 0.65, r * 2.4)), ink)
		else:
			sign.draw_colored_polygon([c + Vector2(-r * 0.8, -r * 1.3), c + Vector2(r * 1.4, 0), c + Vector2(-r * 0.8, r * 1.3)], ink))
	return sign


func _toggle_song() -> void:
	if os.sound.song != "":
		os.sound.toggle_song()
	elif not _shown.is_empty() and not _deck.is_empty():
		os.sound.play_song(_shown[0], load(path_of(_pocket, _shown[0])))
	else:
		_open_current()
	_refresh()


func _refresh() -> void:
	var song := os.sound.song
	var idle := song == ""
	_now["title"].text = str(_pocket["now"]) if idle else song
	_now["state"].text = "지금 재생" if os.sound.song_on() else "일시 정지"
	_now["detail"].text = str(_pocket["detail"]) if idle else "이 휴대폰에 저장된 곡"
	_mark(_now, _seconds(str(_pocket["elapsed"])) if idle else os.sound.song_at(), _seconds(str(_pocket["length"])) if idle else os.sound.song_length())
	if not _deck.is_empty():
		_mark(_deck, 0.0 if song != _shown[0] else os.sound.song_at(), (load(path_of(_pocket, _shown[0])) as AudioStream).get_length())


func _mark(bar: Dictionary, at: float, length: float) -> void:
	bar["fill"].size.x = maxf(bar["span"] * clampf(at / maxf(length, 1.0), 0.0, 1.0), 4.0)
	bar["at"].text = _clock_text(at)
	bar["length"].text = _clock_text(length)
	bar["button"].queue_redraw()


func _clock_text(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]
