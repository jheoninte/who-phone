class_name HomeScreen
extends Control

const NAMES := {
	"messages": "메시지", "phone": "전화", "photos": "사진", "camera": "카메라", "notes": "메모", "settings": "설정",
	"map": "지도", "mail": "메일", "cloud": "클라우드", "weather": "날씨", "calculator": "계산기",
}
const GRID := ["photos", "map", "notes", "cloud", "settings", "weather", "calculator"]
const DOCK := ["phone", "messages", "mail", "camera"]

var os: PhoneShell
var pan: Pan
var badges := {}

var _icons := {}
var _dots: Control
var _day: Label
var _weekday: Label
var _battery: Label
var _sky: TextureRect


func setup(shell: PhoneShell) -> void:
	os = shell
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(Ui.W, Ui.H)
	pivot_offset = size * 0.5
	pan = Pan.make(self, Rect2(0, 0, Ui.W, 716), true, Ui.W)
	pan.set_extent(Ui.W * 2.0)
	pan.moved.connect(func(_offset: float) -> void: _dots.queue_redraw())
	_first_page()
	_second_page()
	for i in GRID.size():
		_icon(pan.content, GRID[i], Vector2(27 + (i % 4) * 92, 268 + (i / 4) * 98), true)
	_dots = Ui.blank(self, Rect2(0, 704, Ui.W, 12))
	_dots.draw.connect(func() -> void:
		for i in 2:
			var near := clampf(1.0 - absf(pan.offset / Ui.W - i), 0.0, 1.0)
			_dots.draw_circle(Vector2(Ui.W * 0.5 - 8 + i * 16, 6), 3.6, Color(1, 1, 1, lerpf(0.4, 1.0, near)), true, -1.0, true))
	var leave := Ui.panel(self, Rect2(Ui.W - 122, 52, 108, 26), Color(0, 0, 0, 0.38), 13)
	Ui.text_button(self, "사건 목록", Rect2(Ui.W - 122, 52, 108, 26), Color.WHITE, os.put_down, 14, 600)
	leave.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Ui.panel(self, Rect2(13, 728, Ui.W - 26, 90), Color(1, 1, 1, 0.24), 32)
	for i in DOCK.size():
		_icon(self, DOCK[i], Vector2(27 + i * 92, 743), false)
	StoryClock.minute_changed.connect(func(_h: int, _m: int) -> void: refresh())
	refresh()


func refresh() -> void:
	_badge("messages", os.run.unread_count())
	_badge("phone", os.run.missed)
	_badge("mail", os.run.unread_mail())
	_day.text = str(StoryClock.day)
	_weekday.text = StoryClock.weekday() + "요일"
	_battery.text = "%d%%" % StoryClock.battery
	_sky.texture = load("res://assets/symbols/%s.svg" % WeatherApp.icon_at(StoryClock.hour))


## Where the icon sits on screen, or an empty rect when it is on the other page.
func icon_frame(app_id: String) -> Rect2:
	if not _icons.has(app_id):
		return Rect2()
	var icon: Control = _icons[app_id]
	if DOCK.has(app_id):
		return Rect2(icon.position, icon.size)
	if pan.page() != 0:
		return Rect2()
	return Rect2(icon.position - Vector2(pan.offset, 0), icon.size)


func set_icon_visible(app_id: String, on: bool) -> void:
	if _icons.has(app_id):
		_icons[app_id].modulate.a = 1.0 if on else 0.0


func _icon(parent: Control, app_id: String, pos: Vector2, named: bool) -> void:
	var node := Ui.touch(parent, Rect2(pos, Vector2(60, 60)), func() -> void: os.open_app(app_id), TouchArea.Feedback.SHADE)
	node.shade_radius = 14.0
	node.shade_color = Color(0, 0, 0, 0.42)
	Ui.image(node, "icons/" + app_id, Rect2(0, 0, 60, 60)).show_behind_parent = true
	if named:
		var under := Ui.touch(parent, Rect2(pos + Vector2(-14, 60), Vector2(88, 24)), func() -> void: os.open_app(app_id), TouchArea.Feedback.NONE)
		var name_label := Ui.label(under, NAMES[app_id], Rect2(0, 2, 88, 20), 12, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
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


func _second_page() -> void:
	var calendar := Ui.blank(pan.content, Rect2(Ui.W + 27, 78, 336, 158))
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
		ring.draw_arc(Vector2(32, 32), 30, -PI / 2, -PI / 2 + TAU * StoryClock.battery / 100.0, 64, Ui.GREEN if StoryClock.battery > 20 else Ui.RED, 7, true))
	StoryClock.minute_changed.connect(ring.queue_redraw.unbind(2))
	_battery = Ui.label(power, "", Rect2(0, 104, 158, 34), 24, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
