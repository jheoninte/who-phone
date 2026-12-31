extends Control
## The case list, or the open phone in its body. On a real phone screen the body disappears and the OS fills the display.

const BODY := Color("050506")

var _phone: PhoneShell
var _shelf: ShelfScreen
var _prologue: PrologueScreen
var _intro: IntroScreen
var _body: Control
var _paused_for_background := false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and not _paused_for_background and not get_tree().paused:
		GamePreferences.save()
		get_tree().call_group("autosave", "save")
		_paused_for_background = true
		get_tree().paused = true
	elif what == NOTIFICATION_APPLICATION_RESUMED and _paused_for_background:
		_paused_for_background = false
		get_tree().paused = false


func _ready() -> void:
	GamePreferences.load_from_disk()
	theme = Theme.new()
	_apply_locale_font()
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_fit)
	if IntroScreen.wanted():
		_intro = IntroScreen.new()
		add_child(_intro)
		_intro.finished.connect(_after_intro, CONNECT_ONE_SHOT)
		return
	_open_start()


func _after_intro() -> void:
	_intro.queue_free()
	_intro = null
	_open_start()


func _open_start() -> void:
	Analytics.snapshot_profile()
	var case := CaseShelf.open_case()
	if case:
		_begin(case)
		return
	StoryClock.running = false
	_shelf = ShelfScreen.new()
	add_child(_shelf)
	_shelf.locale_changed.connect(_apply_locale_font)
	_shelf.chosen.connect(func(picked: CaseFile) -> void:
		if CaseShelf.can_open(picked):
			_leave_shelf(picked), CONNECT_ONE_SHOT)


func _apply_locale_font() -> void:
	theme.default_font = Ui.font()


func _leave_shelf(case: CaseFile) -> void:
	CaseShelf.remember(case.id)
	Analytics.track("case_open", case.id, "fresh" if AutoSave.read(case).is_empty() else "continue")
	var fade := create_tween()
	fade.tween_property(_shelf, "modulate:a", 0.0, 0.25)
	fade.tween_callback(func() -> void:
		_shelf.queue_free()
		_shelf = null
		_begin(case))


## A fresh phone with a prologue waits there. A saved phone opens where it was left.
func _begin(case: CaseFile) -> void:
	_apply_locale_font()
	case.locale_id = GamePreferences.language
	CaseFile.current = case
	if not case.prologue.is_empty() and AutoSave.read(case).is_empty():
		StoryClock.running = false
		_prologue = PrologueScreen.new()
		_prologue.heading = case.title
		_prologue.pages = case.prologue
		add_child(_prologue)
		_prologue.finished.connect(_after_prologue, CONNECT_ONE_SHOT)
		_prologue.left.connect(_leave_prologue, CONNECT_ONE_SHOT)
		return
	_pick_up(case)
	if _shelf == null:
		_body.modulate.a = 0.0
		create_tween().tween_property(_body, "modulate:a", 1.0, 0.35)


func _after_prologue() -> void:
	_prologue.queue_free()
	_prologue = null
	_pick_up(CaseFile.current)


## The prologue has not opened the phone yet, so leaving only puts the case down.
func _leave_prologue() -> void:
	CaseShelf.remember("")
	get_tree().reload_current_scene()


func _pick_up(case: CaseFile) -> void:
	CaseFile.current = case
	_body = Ui.blank(self, Rect2(0, 0, Ui.W, Ui.H))
	_side_key(Rect2(Ui.W + 11, 236, 5, 92), func() -> void: _phone.side_button())
	_side_key(Rect2(-16, 214, 5, 56), func() -> void: _phone.nudge_volume(0.1))
	_side_key(Rect2(-16, 282, 5, 56), func() -> void: _phone.nudge_volume(-0.1))
	_side_key(Rect2(-16, 156, 5, 30), func() -> void: _phone.toggle_silent())
	Ui.panel(_body, Rect2(-14, -14, Ui.W + 28, Ui.H + 28), Color("4a4d55"), 68)
	Ui.panel(_body, Rect2(-12, -12, Ui.W + 24, Ui.H + 24), BODY, 66)
	_phone = PhoneShell.new()
	_body.add_child(_phone)
	for i in 4:
		var spot := Vector2(-2 if i % 2 == 0 else Ui.W - 54, -2 if i < 2 else Ui.H - 54)
		var corner := Ui.symbol(_body, "corner", Rect2(spot, Vector2(56, 56)))
		corner.name = "Corner%d" % i
		corner.flip_h = i % 2 == 1
		corner.flip_v = i >= 2
	_fit()


func _fit() -> void:
	if _body == null:
		return
	var room := get_viewport_rect().size
	var full := room.x / room.y < 0.62 and DisplayServer.is_touchscreen_available()
	var safe_origin := Vector2.ZERO
	if full and _phone.three_button_nav and OS.get_name() in ["Android", "iOS"]:
		var display := Vector2(DisplayServer.screen_get_size())
		var safe := DisplayServer.get_display_safe_area()
		if display.x > 0 and display.y > 0 and safe.has_area():
			var to_canvas := room / display
			safe_origin = Vector2(safe.position) * to_canvas
			room = Vector2(safe.size) * to_canvas
	var edge := 0.0 if full else 22.0
	var zoom := minf(room.x / (Ui.W + edge * 2.0), room.y / (Ui.H + edge * 2.0))
	_body.scale = Vector2.ONE * zoom
	_body.position = safe_origin + (room - Vector2(Ui.W, Ui.H) * zoom) * 0.5
	for child in _body.get_children():
		if child != _phone:
			child.visible = not full


func _side_key(rect: Rect2, action: Callable) -> void:
	var key := Ui.panel(_body, rect, Color("5c6069"), 2)
	key.mouse_filter = Control.MOUSE_FILTER_STOP
	var reach := Control.new()
	reach.position = Vector2(-10, 0)
	reach.size = rect.size + Vector2(20, 0)
	reach.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	key.add_child(reach)
	reach.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			action.call()
			key.modulate = Color(0.6, 0.6, 0.6)
			create_tween().tween_property(key, "modulate", Color.WHITE, 0.2))
