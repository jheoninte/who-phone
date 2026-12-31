class_name HomeScreen
extends Control

const NAMES := {
	"lighting": "조명 타이머",
	"messages": "메시지", "voicemail": "음성 메시지", "phone": "전화", "photos": "사진", "camera": "카메라", "notes": "메모", "settings": "설정",
	"map": "지도", "mail": "메일", "cloud": "클라우드", "weather": "날씨", "calculator": "계산기",
	"music": "음악", "calendar": "캘린더", "health": "건강", "bank": "은행", "transit": "교통", "delivery": "배달", "news": "뉴스",
	"residence": "생활관", "observatory": "관측함", "shared_wallet": "같이 쓰는 지갑", "lodging": "숙박 예약", "private_chat": "비밀 메신저", "securities": "증권", "navigation": "내비게이션", "property": "부동산",
	"browser": "브라우저", "clock": "시계", "feed": "피드", "voice": "음성 메모", "market": "중고마켓", "contacts": "연락처", "store": "스토어", "home": "스마트홈",
}
const POCKET_ICONS := {"lighting": "clock", "voicemail": "voice", "residence": "home", "observatory": "weather", "shared_wallet": "transit", "lodging": "market", "private_chat": "feed", "securities": "calculator", "navigation": "transit", "property": "home"}
const GRID := ["photos", "map", "notes", "cloud", "settings", "weather", "calculator"]
const DOCK := ["phone", "messages", "mail", "camera"]
const CATALOG_NAMES := {"voice": "voice_memo", "home": "smarthome", "market": "fleamarket"}

var os: PhoneShell
var pan: Pan
var badges := {}

var _icons := {}
var _dots: Control
var _day: Label
var _glance: Label
var _weekday: Label
var _battery: Label
var _sky: TextureRect
var _pages := 2
var _dock: Array[Control] = []
var _arrival: Tween


func setup(shell: PhoneShell) -> void:
	os = shell
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(Ui.W, Ui.H)
	pivot_offset = size * 0.5
	pan = Pan.make(self, Rect2(0, 0, Ui.W, 716), true, Ui.W)
	var pages := CaseFile.current.home_pages
	if pages.is_empty():
		_pages = 2 if CaseFile.current.everyday.is_empty() else 3
		pan.set_extent(Ui.W * _pages)
		pan.moved.connect(func(_offset: float) -> void: _dots.queue_redraw())
		_first_page()
		_second_page()
		for i in GRID.size():
			_icon(pan.content, GRID[i], Vector2(27 + (i % 4) * 92, 268 + (i / 4) * 98), true)
		## With a third page, the apps that hold clues follow the shared ones without a gap.
		var start := 8 if _pages == 2 else GRID.size()
		for i in CaseFile.current.extras.size():
			var slot := start + i
			_icon(pan.content, CaseFile.current.extras[i], Vector2(27 + (slot % 4) * 92, 268 + (slot / 4) * 98), true)
		for i in CaseFile.current.everyday.size():
			_icon(pan.content, CaseFile.current.everyday[i], Vector2(Ui.W * 2.0 + 27 + (i % 4) * 92, 112 + (i / 4) * 98), true)
	else:
		_pages = pages.size()
		pan.set_extent(Ui.W * _pages)
		pan.moved.connect(func(_offset: float) -> void: _dots.queue_redraw())
		if os.android_theme:
			var widget := _widget(Vector2(27, 86), Vector2(336, 42), "weather")
			_glance = Ui.label(widget, "", Rect2(30, 0, 306, 42), 19, Color.WHITE, 600)
			_sky = Ui.symbol(widget, "cloud", Rect2(0, 10, 22, 22))
		else:
			_first_page()
		for page in pages.size():
			var top := (182.0 if os.android_theme else 268.0) if page == 0 else 112.0
			for i in pages[page].size():
				_icon(pan.content, pages[page][i], Vector2(Ui.W * page + 27 + (i % 4) * 92, top + (i / 4) * 98), true)
	_dots = Ui.blank(self, Rect2(0, 625 if os.android_theme else 704, Ui.W, 12))
	_dots.draw.connect(func() -> void:
		for i in _pages:
			var near := clampf(1.0 - absf(pan.offset / Ui.W - i), 0.0, 1.0)
			_dots.draw_circle(Vector2(Ui.W * 0.5 - (_pages - 1) * 8 + i * 16, 6), 3.6, Color(1, 1, 1, lerpf(0.4, 1.0, near)), true, -1.0, true))
	if os.android_theme:
		var search := Ui.touch(self, Rect2(27, 736, Ui.W - 54, 48), os.open_app.bind("browser"))
		Ui.panel(search, Rect2(Vector2.ZERO, search.size), OsThemeManager.CONTAINER, 24)
		Ui.symbol(search, "search", Rect2(19, 13, 22, 22), OsThemeManager.ON_PRIMARY)
	else:
		_dock.append(Ui.panel(self, Rect2(13, 728, Ui.W - 26, 90), Color(1, 1, 1, 0.24), 32))
	for i in DOCK.size():
		_icon(self, DOCK[i], Vector2(27 + i * 92, 655 if os.android_theme else 743), false)
		_dock.append(_icons[DOCK[i]])
	StoryClock.minute_changed.connect(func(_h: int, _m: int) -> void: refresh())
	refresh()


func refresh() -> void:
	if _glance:
		_glance.text = OsThemeManager.at_a_glance()
	_badge("messages", os.run.unread_count())
	_badge("phone", os.run.missed)
	_badge("mail", os.run.unread_mail())
	if badges.has("news"):
		_badge("news", NewsApp.fresh(os.run))
	if _day != null:
		_day.text = str(StoryClock.day)
		_weekday.text = StoryClock.weekday()
		_battery.text = "%d%%" % StoryClock.battery
	if _sky:
		_sky.texture = load("res://assets/symbols/%s.svg" % WeatherApp.icon_at(StoryClock.hour))


## Where the icon sits on screen, or an empty rect when it is on the other page.
func icon_frame(app_id: String) -> Rect2:
	if not _icons.has(app_id):
		return Rect2()
	var icon: Control = _icons[app_id]
	if DOCK.has(app_id):
		return Rect2(icon.position, icon.size)
	var page := int(icon.position.x / Ui.W)
	if pan.page() != page:
		return Rect2()
	return Rect2(icon.position - Vector2(pan.offset, 0), icon.size)


## After the lock opens, everything on the page falls into place from in front of the glass: the outer things first,
## the middle last, and the dock from below.
func arrive(wait: float) -> void:
	if _arrival:
		_arrival.custom_step(9.0)
	var parts: Array = []
	var middle := Vector2(Ui.W * 0.5, 400.0)
	for node in pan.content.get_children():
		var part := node as Control
		if part == null or int(part.position.x / Ui.W) != pan.page():
			continue
		var rest := part.position
		var center := rest + part.size * 0.5 - Vector2(pan.offset, 0)
		var far := clampf(center.distance_to(middle) / 420.0, 0.0, 1.0)
		part.pivot_offset = part.size * 0.5
		parts.append([part, rest, center - middle, (1.0 - far) * 0.16])
	var docked: Array = _dock.map(func(part: Control) -> Array: return [part, part.position])
	_arrival = create_tween()
	_arrival.tween_method(func(now: float) -> void:
		for item: Array in parts:
			var near := _spring((now - item[3]) / 0.72)
			var grown := lerpf(1.75, 1.0, near)
			item[0].scale = Vector2.ONE * grown
			item[0].position = item[1] + item[2] * (grown - 1.0)
			item[0].modulate.a = clampf((now - item[3]) / 0.2, 0.0, 1.0)
		for item: Array in docked:
			item[0].position.y = item[1].y + 130.0 * (1.0 - _spring((now - 0.06) / 0.7)), 0.0, 1.0, 1.0).set_delay(wait)
	## Nothing is seen before its turn.
	for item: Array in parts:
		item[0].modulate.a = 0.0
	for item: Array in docked:
		item[0].position.y = item[1].y + 130.0


## A spring that never swings back: quick at first, then a long soft landing.
static func _spring(t: float) -> float:
	if t <= 0.0:
		return 0.0
	return 1.0 if t >= 1.0 else (1.0 - exp(-8.0 * t) * (1.0 + 8.0 * t)) / (1.0 - exp(-8.0) * 9.0)


## Only the app in flight hides its icon. Every other icon comes back at once, so a flight that was
## interrupted before it landed can never leave a gap on the home screen.
func hide_icon(app_id := "") -> void:
	if _arrival and _arrival.is_running():
		_arrival.custom_step(9.0)
	for id: String in _icons:
		_icons[id].modulate.a = 0.0 if id == app_id else 1.0


static func icon_asset(app_id: String) -> String:
	return "icons/" + str(POCKET_ICONS.get(app_id, app_id))


static func app_name(app_id: String, fallback: String) -> String:
	return GamePreferences.ui("apps.names." + str(CATALOG_NAMES.get(app_id, app_id)), {}, fallback)


func _icon(parent: Control, app_id: String, pos: Vector2, named: bool) -> void:
	var node := Ui.touch(parent, Rect2(pos, Vector2(60, 60)), func() -> void: os.open_app(app_id), TouchArea.Feedback.SHADE)
	node.shade_radius = 30.0 if os.android_theme else 14.0
	node.shade_color = Color(0, 0, 0, 0.42)
	var image_host: Control = node
	if os.android_theme:
		image_host = Ui.panel(node, Rect2(0, 0, 60, 60), OsThemeManager.SURFACE, 30)
		image_host.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		image_host.show_behind_parent = true
	Ui.image(image_host, icon_asset(app_id), Rect2(0, 0, 60, 60)).show_behind_parent = not os.android_theme
	if named:
		var under := Ui.touch(parent, Rect2(pos + Vector2(-14, 60), Vector2(88, 24)), func() -> void: os.open_app(app_id), TouchArea.Feedback.NONE)
		var title: String = CaseFile.current.pockets.get(app_id, {}).get("title", NAMES[app_id]) if CaseFile.current.id == "taxi" or CaseFile.current.edition_id == "jp" else NAMES[app_id]
		if GamePreferences.language == "ja" and title == NAMES[app_id]:
			title = app_name(app_id, title)
		var name_label := Ui.label(under, title, Rect2(0, 0, 88, 24), 12, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.max_lines_visible = 2
		name_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
	var badge := Ui.panel(node, Rect2(43, -9, 25, 25), Ui.RED, 13)
	Ui.label(badge, "", Rect2(0, 0, 25, 24), 14, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	badge.visible = false
	badges[app_id] = badge
	_icons[app_id] = node


func _badge(app_id: String, count: int) -> void:
	var badge: Panel = badges[app_id]
	badge.visible = count > 0
	(badge.get_child(0) as Label).text = str(count)


func _widget(pos: Vector2, extent: Vector2, app_id: String) -> TouchArea:
	return Ui.touch(pan.content, Rect2(pos, extent), func() -> void: os.open_app(app_id))


func _first_page() -> void:
	var sky := CaseFile.current.weather
	var weather := _widget(Vector2(27, 78), Vector2(158, 158), "weather")
	Ui.gradient(weather, Rect2(0, 0, 158, 158), Color("22345f"), Color("4a5f8f"), 22)
	Ui.label(weather, sky["place"], Rect2(16, 12, 120, 22), 15, Color.WHITE, 600)
	Ui.label(weather, sky["now"], Rect2(15, 30, 120, 56), 42, Color.WHITE, 300)
	_sky = Ui.symbol(weather, "cloud", Rect2(15, 90, 24, 24))
	Ui.label(weather, sky["sky"], Rect2(16, 111, 130, 20), 13, Color.WHITE, 500)
	Ui.label(weather, sky["range"], Rect2(16, 129, 130, 20), 13, Color.WHITE, 500)
	var memory := _widget(Vector2(205, 78), Vector2(158, 158), "photos")
	var kept := CaseFile.current.memory
	PhotoScene.make(memory, kept["scene"], Rect2(0, 0, 158, 158)).radius = 22.0
	Ui.gradient(memory, Rect2(0, 78, 158, 80), Color(0, 0, 0, 0), Color(0, 0, 0, 0.62), 22)
	Ui.label(memory, kept["over"], Rect2(14, 112, 130, 20), 13, Color(1, 1, 1, 0.85), 600)
	Ui.label(memory, kept["title"], Rect2(14, 128, 130, 22), 15, Color.WHITE, 700)


func _pocket_line(pocket: Dictionary) -> String:
	for key in ["now", "balance", "address", "detail"]:
		if str(pocket.get(key, "")) != "":
			return str(pocket[key])
	var stats: Array = pocket.get("stats", [])
	if not stats.is_empty():
		return "%s %s" % [stats[0][0], stats[0][1]]
	var rows: Array = pocket.get("rows", [])
	if not rows.is_empty():
		return str(rows[0][1])
	return ""


func _pocket_detail(pocket: Dictionary) -> String:
	if str(pocket.get("now", "")) != "" and str(pocket.get("detail", "")) != "":
		return str(pocket["detail"])
	if str(pocket.get("account", "")) != "":
		return str(pocket["account"])
	if str(pocket.get("address", "")) != "":
		return str(pocket["address"])
	var stats: Array = pocket.get("stats", [])
	if stats.size() > 1:
		return "%s %s" % [stats[1][0], stats[1][1]]
	var rows: Array = pocket.get("rows", [])
	if rows.size() > 1:
		return str(rows[1][1])
	return ""


func _second_page() -> void:
	var calendar: Control
	if CaseFile.current.extras.has("calendar") or CaseFile.current.everyday.has("calendar"):
		calendar = _widget(Vector2(Ui.W + 27, 78), Vector2(336, 158), "calendar")
	else:
		calendar = Ui.blank(pan.content, Rect2(Ui.W + 27, 78, 336, 158))
	Ui.panel(calendar, Rect2(0, 0, 336, 158), Color(1, 1, 1, 0.95), 22)
	_weekday = Ui.label(calendar, "", Rect2(18, 14, 120, 20), 13, Ui.RED, 700)
	_day = Ui.label(calendar, "", Rect2(17, 30, 100, 52), 40, Ui.INK, 400)
	Ui.label(calendar, CaseFile.current.agenda, Rect2(18, 118, 280, 24), 14, Ui.GRAY)
	var note := _widget(Vector2(Ui.W + 27, 268), Vector2(158, 158), "notes")
	Ui.panel(note, Rect2(0, 0, 158, 158), Color.WHITE, 22)
	Ui.label(note, "메모", Rect2(16, 12, 120, 22), 13, Ui.YELLOW, 700)
	Ui.label(note, CaseFile.current.note_widget["title"], Rect2(16, 36, 130, 24), 16, Ui.INK, 700)
	Ui.para(note, CaseFile.current.note_widget["body"], Vector2(16, 62), 128, 13, Ui.GRAY)
	var power := _widget(Vector2(Ui.W + 205, 268), Vector2(158, 158), "settings")
	Ui.panel(power, Rect2(0, 0, 158, 158), Color(0.12, 0.12, 0.15, 0.92), 22)
	var ring := Ui.blank(power, Rect2(47, 28, 64, 64))
	ring.draw.connect(func() -> void:
		ring.draw_arc(Vector2(32, 32), 30, 0, TAU, 64, Color(1, 1, 1, 0.16), 7, true)
		ring.draw_arc(Vector2(32, 32), 30, -PI / 2, -PI / 2 + TAU * StoryClock.battery / 100.0, 64, Ui.GREEN if StoryClock.battery > 20 or StoryClock.charging() else Ui.RED, 7, true))
	StoryClock.minute_changed.connect(ring.queue_redraw.unbind(2))
	_battery = Ui.label(power, "", Rect2(0, 104, 158, 34), 24, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	if not CaseFile.current.life.is_empty():
		var kept: Dictionary = CaseFile.current.life[0]
		var recent := _widget(Vector2(Ui.W + 27, 450), Vector2(158, 158), "photos")
		PhotoScene.make(recent, kept["scene"], Rect2(0, 0, 158, 158)).radius = 22.0
		Ui.gradient(recent, Rect2(0, 78, 158, 80), Color(0, 0, 0, 0), Color(0, 0, 0, 0.62), 22)
		Ui.label(recent, "최근", Rect2(14, 112, 130, 20), 13, Color(1, 1, 1, 0.85), 600)
		Ui.label(recent, kept["title"], Rect2(14, 128, 130, 22), 15, Color.WHITE, 700)
	var installed: Array = CaseFile.current.everyday + CaseFile.current.extras
	if not installed.is_empty():
		var app_id: String = installed[0]
		var pocket: Dictionary = CaseFile.current.pockets.get(app_id, {})
		var card := _widget(Vector2(Ui.W + 205, 450), Vector2(158, 158), app_id)
		Ui.panel(card, Rect2(0, 0, 158, 158), Color(1, 1, 1, 0.94), 22)
		Ui.label(card, HomeScreen.NAMES.get(app_id, app_id), Rect2(16, 14, 126, 22), 13, Ui.GRAY, 700)
		Ui.para(card, _pocket_line(pocket), Vector2(16, 42), 126, 18, Ui.INK, 700)
		var detail := _pocket_detail(pocket)
		if detail != "":
			Ui.para(card, detail, Vector2(16, 96), 126, 13, Ui.GRAY)
