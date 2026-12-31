class_name MusicApp
extends ExtraApp
## Playlists whose songs open and play. A song plays only when its file is in assets/music; the rest of the list
## is shown as not downloaded. A pocket without "songs" falls back to the plain list.
## The song itself lives in PhoneSound, so it goes on after the app is left.

const PINK := Color("ff5f8f")

## The line of a song. A finger anywhere near it takes the knob along; the song moves when the finger is lifted.
class Scrubber:
	extends TouchArea

	signal moved(share: float)
	signal chosen(share: float)

	const REACH := 20.0

	var tone := Color.WHITE
	var share := 0.0:
		set(value):
			if share != value:
				share = value
				queue_redraw()
	var held := false
	## Drags arrive in the phone's own space.
	var phone: Control
	var _finger := 0.0
	var _swell := 0.0:
		set(value):
			_swell = value
			queue_redraw()
	var _motion: Tween

	func _init() -> void:
		super()
		feedback = Feedback.NONE
		claims = Claims.HORIZONTAL

	func press(_pos: Vector2) -> void:
		_swell_to(1.0)

	func cancel() -> void:
		if not held:
			_swell_to(0.0)

	func tap(pos: Vector2) -> void:
		share = _share_at(pos.x)
		chosen.emit(share)
		_swell_to(0.0)

	func drag_begin(pos: Vector2) -> void:
		_finger = (get_global_transform().affine_inverse() * (phone.get_global_transform() * pos)).x
		held = true
		_swell_to(1.0)
		GamePreferences.vibrate(10)

	func drag(_total: Vector2, step: Vector2) -> void:
		_finger += step.x
		share = _share_at(_finger)
		moved.emit(share)

	func drag_end(_total: Vector2, _velocity: Vector2) -> void:
		held = false
		chosen.emit(share)
		_swell_to(0.0)

	func _share_at(x: float) -> float:
		return clampf((x - REACH) / (size.x - REACH * 2.0), 0.0, 1.0)

	func _swell_to(value: float) -> void:
		if _motion:
			_motion.kill()
		_motion = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		_motion.tween_property(self, "_swell", value, 0.22)

	func _draw() -> void:
		var thick := lerpf(4.0, 9.0, _swell)
		var line := Rect2(REACH, size.y * 0.5 - thick * 0.5, size.x - REACH * 2.0, thick)
		draw_style_box(Ui.box(Color(tone, 0.18), int(thick * 0.5)), line)
		draw_style_box(Ui.box(PINK, int(thick * 0.5)), Rect2(line.position, Vector2(maxf(line.size.x * share, thick), thick)))
		draw_circle(Vector2(line.position.x + line.size.x * share, size.y * 0.5), lerpf(5.0, 9.0, _swell), tone, true, -1.0, true)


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


func _music(pocket: Dictionary) -> void:
	_pocket = pocket
	if not pocket.has("songs"):
		super._music(pocket)
		return
	var made := list_page(GamePreferences.ui("apps.names.music"), "", Ui.PAPER)
	var pan: Pan = made["pan"]
	pan.size.y -= 132.0
	var content := pan.content
	var card := Ui.touch(made["page"], Rect2(16, Ui.H - 124, Ui.W - 32, 101), _open_current)
	Ui.panel(card, Rect2(Vector2.ZERO, card.size), Color("25232d"), 16)
	_now = _transport(card, 16.0, 73.0, Ui.W - 64.0, Color.WHITE, _seek_now)
	_now["state"] = Ui.label(card, "", Rect2(16, 7, 235, 17), 12, PINK, 600)
	_now["title"] = Ui.label(card, "", Rect2(16, 24, 253, 25), 17, Color.WHITE, 700)
	_now["detail"] = Ui.label(card, "", Rect2(16, 47, 253, 16), 12, Color(1, 1, 1, 0.72))
	_now["button"] = _round(card, Vector2(card.size.x - 54, 16), 39.0, Color(1, 1, 1, 0.14), Color.WHITE)
	Ui.label(content, GamePreferences.ui("apps.polish.savedPlaylists"), Rect2(20, 150, Ui.W - 40, 24), 14, Ui.GRAY, 700)
	var y := 181.0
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
	y = _list_ad(made["pan"], y + 12.0, PINK)
	pan.set_extent(maxf(y + 24.0, pan.span()))
	push(made["page"])
	_refresh()


func _process(_delta: float) -> void:
	if not _now.is_empty() and is_visible_in_tree():
		_refresh()


func page_popped() -> void:
	_deck = {}


func _playlist(list: Array) -> void:
	var made := list_page(str(list[0]), GamePreferences.ui("apps.names.music"), Ui.PAPER)
	var content: Control = made["pan"].content
	var titles := str(list[2]).split("\n")
	var cover := PhotoScene.make(content, str(_pocket["covers"][list[0]]), Rect2(16, 158, 69, 69))
	cover.radius = 10.0
	Ui.label(content, str(list[1]), Rect2(98, 161, Ui.W - 114, 25), 15, Ui.INK, 700)
	var last: String = _pocket.get("played_at", {}).get(list[0], "")
	if not last.is_empty():
		Ui.label(content, GamePreferences.ui("apps.polish.recentTrack") + " · " + last, Rect2(98, 189, Ui.W - 114, 27), 13, Ui.GRAY)
	var card := Ui.panel(content, Rect2(16, 241, Ui.W - 32, titles.size() * 56.0), Color.WHITE, 14)
	for i in titles.size():
		var title := titles[i]
		var kept := path_of(_pocket, title) != ""
		var row := Ui.touch(card, Rect2(0, i * 56.0, card.size.x, 56), _play.bind(title, str(list[0])), TouchArea.Feedback.SHADE)
		Ui.label(row, str(i + 1), Rect2(16, 0, 24, 56), 15, PINK if kept else Color("b4b4ba"), 600)
		Ui.label(row, title, Rect2(48, 0, 189, 56), 16, Ui.INK if kept else Color("62626b"), 500)
		Ui.label(row, "" if kept else GamePreferences.ui("apps.polish.offlineTrack"), Rect2(card.size.x - 107, 0, 94, 56), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		if i > 0:
			Ui.panel(card, Rect2(48, i * 56.0, card.size.x - 48, 0.7), Ui.LINE)
	made["pan"].set_extent(maxf(card.size.y + 275.0, Ui.H))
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
	_deck = _transport(node, 30.0, 552.0, Ui.W - 60.0, Color.WHITE, _seek_deck)
	_deck["button"] = _round(node, Vector2(Ui.W * 0.5 - 36, 616), 72.0, Color.WHITE, Color("1c1c1e"))
	push(node)
	_refresh()


## A progress line with the time so far and the whole length.
func _transport(parent: Control, x: float, y: float, span: float, tone: Color, seek: Callable) -> Dictionary:
	var line := Scrubber.new()
	line.tone = tone
	line.phone = os
	parent.add_child(line)
	line.position = Vector2(x - Scrubber.REACH, y - 18)
	line.size = Vector2(span + Scrubber.REACH * 2.0, 40)
	line.chosen.connect(seek)
	return {"line": line,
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


## The song on the front card, or the owner's stopped one.
func _seek_now(share: float) -> void:
	if os.sound.song != "":
		os.sound.seek_song(share * os.sound.song_length())
	else:
		_play_from(str(_pocket["now"]), share)
	_refresh()


func _seek_deck(share: float) -> void:
	if os.sound.song == _shown[0]:
		os.sound.seek_song(share * os.sound.song_length())
	else:
		_play_from(_shown[0], share)
	_refresh()


func _play_from(title: String, share: float) -> void:
	var path := path_of(_pocket, title)
	if path == "":
		os.alert.present(title, "이 휴대폰에 저장하지 않은 곡입니다.", [["확인", Callable()]])
		return
	var stream: AudioStream = load(path)
	os.sound.play_song(title, stream, share * maxf(stream.get_length() - 0.5, 0.0))


## While the line is held it shows where the finger is, not where the song is.
func _mark(bar: Dictionary, at: float, length: float) -> void:
	var line: Scrubber = bar["line"]
	if line.held:
		at = line.share * length
	else:
		line.share = clampf(at / maxf(length, 1.0), 0.0, 1.0)
	bar["at"].add_theme_color_override("font_color", Color.WHITE if line.held else Color(1, 1, 1, 0.55))
	bar["at"].text = _clock_text(at)
	bar["length"].text = _clock_text(length)
	bar["button"].queue_redraw()


func _clock_text(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]
