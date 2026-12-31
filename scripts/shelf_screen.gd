class_name ShelfScreen
extends Control
## The list of cases. Phones side by side on a wide window, stacked on a tall one.

signal chosen(case: CaseFile)
signal locale_changed

const TALL := Vector2(390, 844)
const WIDE := Vector2(980, 640)

## Shown wherever a case is sold, so nobody learns it only after paying.
const AD_NOTE := "힌트를 볼 때는 광고가 나옵니다."

var _board: Control
var _wide := false
var _pan: Pan
var _held := false
var _dragging := false
var _from := Vector2.ZERO
var _at := Vector2.ZERO
var _speed := Vector2.ZERO
var _moved_at := 0
var _note := ""
var _veil: Control
var _sheet_case: CaseFile
var _status: Label
var _ad_privacy := false
## The case an epilogue just led to, while its own page is open.
var _rack_id := ""
var _finale: TouchArea
var _settings: GameSettingsScreen
var _settings_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	CaseStore.changed.connect(_store_changed)
	CaseStore.notice.connect(_store_notice)
	Ads.changed.connect(_ads_changed)
	CaseStore.refresh()
	_build()
	resized.connect(_fit)
	var cases := CaseShelf.cases()
	if EndingRecord.series_finale_waiting(cases):
		_show_series_finale(cases)
	else:
		_follow_epilogue()


func _follow_epilogue() -> void:
	if CaseShelf.next_up != "":
		GamePreferences.vibrate(35)
		_open_rack(CaseShelf.next_up)
		CaseShelf.next_up = ""


func _show_series_finale(cases: Array[CaseFile]) -> void:
	var messages := [
		["한서윤", "이제 불 끄고 자도 되는 집이 됐어요. 문패는 그대로 두셔도 돼요."],
		["문가영", "이제 밤에도 창밖을 볼 수 있어요. 콩이 액자도 창가에 뒀어요."],
		["문채원", "빠진 줄, 다 채웠어요. 그날 프런트에 불이 켜져 있어서 다행이었어요."],
		["윤새봄", "오늘 점호 받았어요. 본인이요."],
		["임지안", "트리 불 켰어요. 이번엔 제 손으로요. 이서가 기사님도 오래요."],
	]
	_finale = TouchArea.new()
	_finale.feedback = TouchArea.Feedback.NONE
	add_child(_finale)
	_finale.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_finale.mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.color = Color("08090d")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finale.add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var stage := Ui.panel(_finale, Rect2(Vector2.ZERO, TALL), Color("08090d"))
	var fit := func() -> void:
		var zoom := minf(size.x / TALL.x, size.y / TALL.y)
		stage.scale = Vector2.ONE * zoom
		stage.position = (size - TALL * zoom) * 0.5
	fit.call()
	resized.connect(fit)
	Ui.label(stage, GamePreferences.text("받는 사람"), Rect2(24, 72, 342, 48), 31, Color.WHITE, 700)
	var sequence := create_tween()
	var screens: Array[Control] = []
	for i in cases.size():
		var phone := Ui.panel(stage, Rect2(24 + i * 70, 142, 62, 104), Color("20242c"), 10)
		var current := cases[i]
		var screen: Control
		if OsThemeManager.android(current.device_visual):
			screen = _android_preview(phone, current, Rect2(4, 5, 54, 94))
		else:
			var photo := PhotoScene.make(phone, current.wallpaper, Rect2(4, 5, 54, 94))
			photo.radius = 7
			screen = photo
		screen.modulate.a = 0.0
		screens.append(screen)
		var crack := ScreenCrackOverlay.mount(phone, cases[i].device_visual, Rect2(screen.position, screen.size), "screen_off", 7.0)
		var y := 268 + i * 66
		var entry := Ui.layer(stage)
		Ui.label(entry, messages[i][0], Rect2(24, y, 342, 20), 14, Color("a8bbdc"), 600)
		Ui.para(entry, messages[i][1], Vector2(24, y + 22), 342, 15, Color.WHITE)
		entry.modulate.a = 0.0
		sequence.tween_property(screen, "modulate:a", 1.0, 0.4)
		sequence.parallel().tween_property(entry, "modulate:a", 1.0, 0.4)
		if crack.enabled():
			sequence.parallel().tween_callback(func() -> void:
				crack.set_visual_mode("dark_screen")
				crack.pulse_glint()).set_delay(0.27)
		sequence.tween_interval(0.3)
	var finale := Ui.layer(stage)
	Ui.para(finale, "편지는 이름을 아는 사람에게 가는 게 아니라,\n읽은 사람에게 가는 거라고 생각해요.", Vector2(24, 619), 342, 16, Color("c8d6ef"))
	Ui.label(finale, "받는 사람: 당신", Rect2(24, 682, 342, 24), 17, Color.WHITE, 500)
	Ui.label(finale, GamePreferences.ui("meta.appTitle"), Rect2(24, 708, 342, 38), 28, Color.WHITE, 700)
	finale.modulate.a = 0.0
	sequence.tween_property(finale, "modulate:a", 1.0, 1.1)
	sequence.finished.connect(func() -> void:
		_text_button(finale, "사건 목록", Rect2(24, 768, 342, 48), func() -> void:
			EndingRecord.finish_series_finale()
			resized.disconnect(fit)
			_finale.queue_free()
			_finale = null
			_build()
			_follow_epilogue()))


func _build() -> void:
	_wide = size.x > size.y
	var space := WIDE if _wide else TALL
	if _board:
		_board.queue_free()
	_pan = null
	_held = false
	_dragging = false
	_board = Ui.blank(self, Rect2(Vector2.ZERO, space))
	var left := 40.0 if _wide else 24.0
	Ui.label(_board, GamePreferences.ui("meta.appTitle"), Rect2(left, 40, space.x - left * 2.0 - 98.0, 48), 34, Color.WHITE, 700)
	Ui.label(_board, GamePreferences.ui("meta.appSubtitle"), Rect2(left, 88, space.x - left * 2.0, 26), 15, Color(1, 1, 1, 0.6))
	_settings_button = _text_button(_board, GamePreferences.ui("lobby.settingsButton"), Rect2(space.x - left - 78, 42, 78, 44), _open_settings)
	var cases := CaseShelf.cases()
	_ad_privacy = Ads.needs_privacy_options()
	var extra_footer := 26.0 if _ad_privacy and Analytics.collecting else 0.0
	var many := cases.size() > 2
	var host: Control = _board
	var origin := 0.0
	if cases.size() > 3:
		var pan := Pan.make(_board, Rect2(0, 118, space.x, space.y - 118))
		_pan = pan
		host = pan.content
		origin = 8.0
		var rows := cases.size() if not _wide else ceili(cases.size() / 3.0)
		var row_h := 268.0 if _wide else 248.0
		pan.content.size = Vector2(space.x, origin + rows * row_h + 124.0 + extra_footer)
		pan.set_extent(pan.content.size.y)
	for i in cases.size():
		var spot: Rect2
		if _wide and cases.size() > 3:
			var width := 292.0
			spot = Rect2(28.0 + (i % 3) * (width + 14.0), origin + floori(i / 3.0) * 268.0, width, 256)
		elif _wide:
			var width := 292.0 if many else 444.0
			spot = Rect2(28.0 + i * (width + 14.0), 148, width, 400)
		elif many:
			spot = Rect2(left, origin + (4.0 if cases.size() > 3 else 122.0) + i * 248.0, space.x - left * 2.0, 238)
		else:
			spot = Rect2(left, 134 + i * 326.0, space.x - left * 2.0, 312)
		_card(host, cases[i], spot)
	var foot := 572.0 if _wide else (768.0 if many else 790.0)
	if cases.size() > 3:
		foot = host.size.y - 100.0 - extra_footer
	if _note == "" and GamePreferences.edition == "kr" and EndingRecord.series_finale_seen():
		_text_button(host, GamePreferences.ui("lobby.metaReplayButton"), Rect2(left, foot - 6.0, space.x - left * 2.0, 34), _show_series_finale.bind(cases))
	else:
		var foot_text := _note if _note != "" else "다음 폰은 아직 도착하지 않았습니다."
		Ui.label(host, GamePreferences.text(foot_text), Rect2(left, foot, space.x - left * 2.0, 26), 14, Color("e0a880") if _note != "" else Color(1, 1, 1, 0.45), 400, HORIZONTAL_ALIGNMENT_LEFT if _wide else HORIZONTAL_ALIGNMENT_CENTER)
	_text_button(host, GamePreferences.ui("store.restorePurchases"), Rect2(left, foot + 28.0, space.x - left * 2.0, 32), func() -> void: CaseStore.restore())
	if _ad_privacy:
		_text_button(host, "광고 개인정보 설정", Rect2(left, foot + 66.0, space.x - left * 2.0, 32), Ads.show_privacy_options)
	if Analytics.collecting:
		Ui.label(host, GamePreferences.text("Google Analytics로 이용 통계를 수집합니다."), Rect2(left, foot + (102.0 if _ad_privacy else 62.0), space.x - left * 2.0, 20), 12, Color(1, 1, 1, 0.45), 400, HORIZONTAL_ALIGNMENT_LEFT if _wide else HORIZONTAL_ALIGNMENT_CENTER)
	if _veil != null:
		move_child(_veil, -1)
	if _finale != null:
		move_child(_finale, -1)
	if _settings != null:
		_board.hide()
		move_child(_settings, -1)
	_fit()


func _open_settings() -> void:
	if _settings != null:
		return
	_board.hide()
	_settings = GameSettingsScreen.new()
	add_child(_settings)
	_settings.language_changed.connect(_build)
	_settings.language_changed.connect(locale_changed.emit)
	_settings.edition_changed.connect(_build)
	_settings.closed.connect(_close_settings, CONNECT_ONE_SHOT)


func _close_settings() -> void:
	_settings.hide()
	_settings.queue_free()
	_settings = null
	_board.show()
	_settings_button.grab_focus()


func _store_changed() -> void:
	var asked := _sheet_case
	var rack := _rack_id
	_close_sheet()
	if not visible:
		return
	_build()
	# The sheet may show an old price.
	if asked != null and not CaseShelf.can_open(asked):
		_open_sheet(asked)
	elif rack != "":
		_open_rack(rack)


func _ads_changed() -> void:
	if visible and _ad_privacy != Ads.needs_privacy_options():
		_build()


func _store_notice(text: String) -> void:
	_note = text
	if _status != null:
		_status.text = GamePreferences.text(text)
	elif visible:
		_build()


## The list sits outside the phone, so it has to scroll itself. A drag that starts
## on a button still moves the list, and the button does not fire.
func _input(event: InputEvent) -> void:
	if _settings != null or _finale != null or _veil != null or _pan == null or not visible:
		return
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if event.pressed and _over_pan(event.position):
			var way := -1.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0
			_pan.wheel(way * 46.0 * maxf(event.factor, 0.2))
			get_viewport().set_input_as_handled()
	elif event is InputEventPanGesture and _over_pan(event.position):
		_pan.wheel(event.delta.y * 24.0)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _over_pan(event.position):
			_held = true
			_dragging = false
			_from = _pan_local(event.position)
			_at = _from
			_speed = Vector2.ZERO
			_moved_at = Time.get_ticks_usec()
			_pan.press(_from)
		elif not event.pressed and _held:
			if _dragging:
				_pan.drag_end(_at - _from, _speed)
				get_viewport().set_input_as_handled()
			_held = false
			_dragging = false
	elif event is InputEventMouseMotion and _held:
		var pos := _pan_local(event.position)
		var step := pos - _at
		if not _dragging and (pos - _from).length() > 10.0 and absf(pos.y - _from.y) >= absf(pos.x - _from.x):
			_dragging = true
			_pan.drag_begin(_from)
		if _dragging:
			var now := Time.get_ticks_usec()
			_speed = step / maxf((now - _moved_at) / 1000000.0, 0.001)
			_moved_at = now
			_pan.drag(pos - _from, step)
			_at = pos
			get_viewport().set_input_as_handled()


func _over_pan(global_pos: Vector2) -> bool:
	return _pan.get_global_rect().has_point(global_pos)


func _pan_local(global_pos: Vector2) -> Vector2:
	return _pan.get_global_transform().affine_inverse() * global_pos


func _fit() -> void:
	if (size.x > size.y) != _wide:
		_build()
		return
	var space := _board.size
	var zoom := minf(minf(size.x / space.x, size.y / space.y), 1.5)
	_board.scale = Vector2.ONE * zoom
	_board.position = (size - space * zoom) * 0.5


static func _localized_catalog(case: CaseFile) -> String:
	return " · ".join(Array(case.catalog_line().split(" · ", false)).map(GamePreferences.text))


func _card(host: Control, case: CaseFile, spot: Rect2) -> void:
	var saved := AutoSave.read(case)
	var paper := Ui.panel(host, spot, Color("171a21"), 24)
	var compact := spot.size.y < 270.0 or spot.size.x < 340.0
	var tall := spot.size.y - (24.0 if compact else 40.0)
	var inset := 12.0 if compact else 20.0
	var phone_w := roundf(tall * Ui.W / Ui.H)
	if phone_w > spot.size.x * 0.36:
		phone_w = roundf(spot.size.x * 0.36)
		tall = phone_w * Ui.H / Ui.W
	var phone := Rect2(inset, inset, phone_w, tall)
	_phone(paper, case, phone, saved)
	var x := phone.end.x + (12.0 if compact else 20.0)
	var width := spot.size.x - x - inset
	var y := 14.0 if compact else 22.0
	Ui.label(paper, GamePreferences.text(case.title), Rect2(x, y, width, 28 if compact else 34), 20 if compact else 24, Color.WHITE, 700)
	y += 30.0 if compact else 40.0
	var catalog := (GamePreferences.text(case.subtitle) + " · " if case.subtitle != "" else "") + _localized_catalog(case)
	if catalog != "":
		Ui.label(paper, catalog, Rect2(x, y, width, 18), 11 if compact else 12, Color(1, 1, 1, 0.52))
		y += 20.0
	var blurb := Ui.para(paper, GamePreferences.text(case.blurb), Vector2(x, y), width, 13 if compact else (15 if _wide else 14), Color(1, 1, 1, 0.74), 400, HORIZONTAL_ALIGNMENT_LEFT, 2 if compact else 3)
	if compact:
		blurb.max_lines_visible = 3
		blurb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		blurb.size.y = minf(blurb.size.y, blurb.get_line_height() * 3.0 + 4.0)
	y += blurb.size.y + 6.0
	if case.notice != "" and not compact:
		Ui.para(paper, GamePreferences.text(case.notice), Vector2(x, y), width, 13, Color("e0a880"))
	elif case.notice != "":
		Ui.label(paper, GamePreferences.text(case.notice), Rect2(x, y, width, 18), 11, Color("e0a880"))
	var low := spot.size.y - (12.0 if compact else 20.0)
	var facts: Array[String] = [CaseShelf.price_label(case)]
	var reached := CaseShelf.progress(case, saved)
	facts.append(reached["text"])
	if EndingRecord.letter_waiting(case):
		facts.append(GamePreferences.text("읽지 않은 편지 1통"))
	if AfterScreen.ready_for(case):
		facts.pop_front()
		facts.append(GamePreferences.text("새 문자") if AfterScreen.waiting(case) else case.after()["seal"])
		_after_button(paper, case, phone)
	Ui.label(paper, " · ".join(facts), Rect2(x, low - (67.0 if compact else 85.0), width, 20), 12 if compact else 13, Color(1, 1, 1, 0.55))
	var rail := Rect2(x, low - (45.0 if compact else 59.0), width, 3)
	Ui.panel(paper, rail, Color(1, 1, 1, 0.13), 2)
	if reached["share"] > 0.0:
		Ui.panel(paper, Rect2(rail.position, Vector2(maxf(width * reached["share"], 6.0), 3)), Color("e8b45a"), 2)
	var action := GamePreferences.ui("lobby.caseLocked")
	if CaseShelf.can_open(case):
		action = GamePreferences.ui("lobby.caseContinue" if not saved.is_empty() else "lobby.casePlay")
	var button_h := 36.0 if compact else 46.0
	var people_w := 74.0 if PeopleCards.ready(case) else 0.0
	_open_button(paper, action, Rect2(x, low - button_h, width - people_w - (8.0 if people_w > 0.0 else 0.0), button_h), case)
	if people_w > 0.0:
		_text_button(paper, "인물", Rect2(x + width - people_w, low - button_h, people_w, button_h), _open_people.bind(case))


## A later message shows on the drawn phone itself, with a red dot until it is answered.
func _after_button(paper: Control, case: CaseFile, phone: Rect2) -> void:
	var news := AfterScreen.waiting(case)
	var spot := Rect2(phone.position.x + 6.0, phone.end.y - 52.0, phone.size.x - 12.0, 36.0)
	var button := _text_button(paper, "새 문자" if news else "문자", spot, _open_after.bind(case))
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", Ui.box(Color(0.2, 0.22, 0.28, 0.94), 12))
	button.add_theme_stylebox_override("hover", Ui.box(Color(0.28, 0.31, 0.38, 0.96), 12))
	if news:
		var dot := Ui.panel(paper, Rect2(spot.end.x - 9.0, spot.position.y - 5.0, 14, 14), Ui.RED, 7)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _open_after(case: CaseFile) -> void:
	_close_sheet()
	_make_veil(1.0)
	var room := size if size.x > 1.0 else get_viewport_rect().size
	var zoom := minf(minf(room.x / TALL.x, room.y / TALL.y), 1.5)
	AfterScreen.make(_veil, case, Rect2((room - TALL * zoom) * 0.5, TALL), zoom).closed.connect(func() -> void:
		_close_sheet()
		_build())


## The lock screen as it was left, so a started case shows its own time.
func _phone(parent: Control, case: CaseFile, spot: Rect2, saved: Dictionary) -> void:
	Ui.panel(parent, spot.grow(4), Color("4a4d55"), 24)
	Ui.panel(parent, spot.grow(3), Color("050506"), 23)
	if OsThemeManager.android(case.device_visual):
		_android_preview(parent, case, spot, saved.get("clock", {}))
		return
	var wall := PhotoScene.make(parent, case.wallpaper, spot)
	wall.radius = 20.0
	wall.covers = true
	var clock: Dictionary = saved.get("clock", {"day": case.clock[0], "hour": case.clock[1], "minute": case.clock[2]})
	var zoom := spot.size.x / Ui.W
	Ui.label(parent, StoryClock.date_of(clock["day"]), Rect2(spot.position + Vector2(0, 66) * zoom, Vector2(spot.size.x, 40 * zoom)), 10, Color(1, 1, 1, 0.9), 600, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(parent, "%d:%02d" % [clock["hour"], clock["minute"]], Rect2(spot.position + Vector2(0, 100) * zoom, Vector2(spot.size.x, 110 * zoom)), int(88 * zoom), Color(1, 1, 1, 0.95), 500, HORIZONTAL_ALIGNMENT_CENTER)
	if not case.device_visual.is_empty():
		ScreenCrackOverlay.mount(parent, case.device_visual, spot, "dark_screen", wall.radius)


func _android_preview(parent: Control, case: CaseFile, spot: Rect2, clock := {}) -> Control:
	var time: Dictionary = clock if not clock.is_empty() else {"hour": case.clock[1], "minute": case.clock[2]}
	return OsThemeManager.preview(parent, spot, time, case.device_visual.get("accentSeed", ""))


func _open_button(parent: Control, text: String, spot: Rect2, case: CaseFile) -> void:
	var button := Button.new()
	button.text = GamePreferences.text(text)
	button.add_theme_font_override("font", Ui.font(600))
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_stylebox_override("normal", Ui.box(Ui.BLUE, 12))
	button.add_theme_stylebox_override("hover", Ui.box(Ui.BLUE.lightened(0.12), 12))
	button.add_theme_stylebox_override("pressed", Ui.box(Ui.BLUE.darkened(0.2), 12))
	var ring := Ui.box(Color.TRANSPARENT, 14)
	ring.border_color = Color.WHITE
	ring.set_border_width_all(2)
	ring.set_expand_margin_all(3)
	button.add_theme_stylebox_override("focus", ring)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(func() -> void:
		if CaseShelf.can_open(case):
			chosen.emit(case)
		else:
			_open_sheet(case))
	parent.add_child(button)
	button.position = spot.position
	button.size = spot.size


func _text_button(parent: Control, text: String, spot: Rect2, action: Callable) -> Button:
	var button := Button.new()
	button.text = GamePreferences.text(text)
	button.add_theme_font_override("font", Ui.font(500))
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color(1, 1, 1, 0.72))
	button.add_theme_stylebox_override("normal", Ui.box(Color(1, 1, 1, 0.06), 10))
	button.add_theme_stylebox_override("hover", Ui.box(Color(1, 1, 1, 0.12), 10))
	button.add_theme_stylebox_override("pressed", Ui.box(Color(1, 1, 1, 0.16), 10))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	parent.add_child(button)
	button.position = spot.position
	button.size = spot.size
	return button


## Who everyone was, for a case that already has an ending.
func _open_people(case: CaseFile) -> void:
	_close_sheet()
	_make_veil(1.0)
	var space := WIDE if _wide else TALL
	var zoom := minf(minf(size.x / space.x, size.y / space.y), 1.5)
	var sheet := Ui.blank(_veil, Rect2((size - space * zoom) * 0.5, space))
	sheet.scale = Vector2.ONE * zoom
	var left := 40.0 if _wide else 24.0
	Ui.label(sheet, GamePreferences.text("인물 정리"), Rect2(left, 40, 400, 44), 28, Color.WHITE, 700)
	Ui.label(sheet, case.title, Rect2(left, 82, 400, 22), 14, Color(1, 1, 1, 0.6))
	PeopleCards.build(sheet, case, Vector2(left, 120), space.x - left * 2.0, 2 if _wide else 1, 190.0 if _wide else 140.0, func(card: Control, text: String, spot: Rect2, id: String) -> void:
		_text_button(card, text, spot, _open_by_id.bind(id)))
	_sheet_button(sheet, "닫기", Rect2(left, space.y - 86.0, space.x - left * 2.0, 46), false, _close_sheet)


## After the last card: five phones in a row, the next one lit, and what it costs to open it.
func _open_rack(id: String) -> void:
	_close_sheet()
	_rack_id = id
	_make_veil(1.0)
	var zoom_room := size if size.x > 1.0 else get_viewport_rect().size
	var zoom := minf(minf(zoom_room.x / TALL.x, zoom_room.y / TALL.y), 1.5)
	var sheet := Ui.blank(_veil, Rect2((zoom_room - TALL * zoom) * 0.5, TALL))
	sheet.scale = Vector2.ONE * zoom
	Ui.label(sheet, GamePreferences.text("다음 폰"), Rect2(24, 56, 342, 44), 30, Color.WHITE, 700)
	var cases := CaseShelf.cases()
	var next: CaseFile
	var step := 342.0 / cases.size()
	for i in cases.size():
		var lit := cases[i].id == id
		if lit:
			next = cases[i]
		var wide := step - 12.0
		var tall := wide * Ui.H / Ui.W
		var holder := Ui.blank(sheet, Rect2(24 + i * step + 6.0, 140.0 - (14.0 if lit else 0.0), wide, tall))
		var wall := PhotoScene.make(holder, cases[i].wallpaper, Rect2(Vector2.ZERO, holder.size))
		wall.radius = 9.0
		wall.covers = true
		if OsThemeManager.android(cases[i].device_visual):
			wall.hide()
			_android_preview(holder, cases[i], Rect2(Vector2.ZERO, holder.size))
		if cases[i].device_visual.has("screenCrackPreset"):
			ScreenCrackOverlay.mount(holder, cases[i].device_visual, Rect2(Vector2.ZERO, holder.size), "dark_screen", wall.radius)
		if lit:
			var ring := Ui.box(Color.TRANSPARENT, 12)
			ring.border_color = Color.WHITE
			ring.set_border_width_all(2)
			Ui.panel(holder, Rect2(Vector2.ZERO, holder.size).grow(4), Color.TRANSPARENT).add_theme_stylebox_override("panel", ring)
		else:
			holder.modulate = Color(1, 1, 1, 0.34)
	var y := 292.0
	Ui.label(sheet, next.title, Rect2(24, y, 342, 40), 28, Color.WHITE, 700)
	y += 44.0
	Ui.label(sheet, next.catalog_line(), Rect2(24, y, 342, 20), 13, Color(1, 1, 1, 0.55))
	y += 30.0
	y += Ui.para(sheet, next.blurb, Vector2(24, y), 342, 16, Color(1, 1, 1, 0.84), 400, HORIZONTAL_ALIGNMENT_LEFT, 4).size.y + 10.0
	Ui.para(sheet, next.notice, Vector2(24, y), 342, 13, Color("e0a880"))
	if CaseShelf.can_open(next):
		_open_button(sheet, GamePreferences.ui("lobby.casePlay"), Rect2(24, 616, 342, 50), next)
	else:
		Ui.label(sheet, AD_NOTE, Rect2(24, 530, 342, 20), 13, Color(1, 1, 1, 0.62), 400, HORIZONTAL_ALIGNMENT_CENTER)
		_sheet_button(sheet, GamePreferences.text("「%s」만 열기 · %s") % [GamePreferences.text(next.title), CaseStore.price_of(CaseShelf.product_of(next))], Rect2(24, 560, 342, 50), true, func() -> void:
			CaseStore.buy(CaseShelf.product_of(next)))
		_sheet_button(sheet, GamePreferences.ui("store.buyBundle", {"price": CaseStore.price_of(CaseShelf.PACK_ID)}), Rect2(24, 620, 342, 50), true, func() -> void:
			CaseStore.buy(CaseShelf.PACK_ID))
	_sheet_button(sheet, "사건 목록", Rect2(24, 682, 342, 46), false, _close_sheet)
	_status = Ui.para(sheet, _note, Vector2(24, 744), 342, 13, Color(1, 1, 1, 0.62), 400, HORIZONTAL_ALIGNMENT_CENTER)


func _open_by_id(id: String) -> void:
	_close_sheet()
	for case in CaseShelf.cases():
		if case.id == id:
			if CaseShelf.can_open(case):
				chosen.emit(case)
			else:
				_open_sheet(case)


func _open_sheet(case: CaseFile) -> void:
	_close_sheet()
	_sheet_case = case
	_make_veil(0.64)
	var room := size if size.x > 1.0 else get_viewport_rect().size
	_sheet(case, room)


func _make_veil(shade: float) -> void:
	_veil = Control.new()
	_veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_veil)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, shade)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_veil.add_child(dim)


func _sheet(case: CaseFile, room: Vector2) -> void:
	var card_w := minf(342.0, room.x - 28.0)
	var card_h := 568.0 if OS.is_debug_build() and not CaseStore.store_ready() else 530.0
	var card := Ui.panel(_veil, Rect2((room - Vector2(card_w, card_h)) * 0.5, Vector2(card_w, card_h)), Color("171a21"), 22)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	Ui.label(card, GamePreferences.text(case.title), Rect2(20, 18, card_w - 40.0, 32), 22, Color.WHITE, 700)
	var sheet_y := 52.0
	var catalog := _localized_catalog(case)
	if catalog != "":
		sheet_y += Ui.para(card, catalog, Vector2(20, sheet_y), card_w - 40.0, 13, Color(1, 1, 1, 0.62)).size.y + 6.0
	if case.notice != "":
		sheet_y += Ui.para(card, GamePreferences.text(case.notice), Vector2(20, sheet_y), card_w - 40.0, 13, Color("e0a880")).size.y + 8.0
	sheet_y += Ui.para(card, GamePreferences.ui("store.entitlementNote"), Vector2(20, sheet_y),
		card_w - 40.0, 14, Color(1, 1, 1, 0.72)).size.y + 16.0
	Ui.para(card, GamePreferences.text(AD_NOTE), Vector2(20, sheet_y), card_w - 40.0, 14, Color(1, 1, 1, 0.72))
	var y := sheet_y + 40.0
	_sheet_button(card, GamePreferences.ui("store.buySingle", {"price": CaseStore.price_of(CaseShelf.product_of(case))}), Rect2(20, y, card_w - 40.0, 46), true, func() -> void:
		CaseStore.buy(CaseShelf.product_of(case)))
	y += 56.0
	_sheet_button(card, GamePreferences.ui("store.buyBundle", {"price": CaseStore.price_of(CaseShelf.PACK_ID)}), Rect2(20, y, card_w - 40.0, 46), true, func() -> void:
		CaseStore.buy(CaseShelf.PACK_ID))
	y += 56.0
	_sheet_button(card, GamePreferences.ui("store.restorePurchases"), Rect2(20, y, card_w - 40.0, 42), false, func() -> void: CaseStore.restore())
	y += 50.0
	_sheet_button(card, "닫기", Rect2(20, y, card_w - 40.0, 42), false, _close_sheet)
	y += 52.0
	if OS.is_debug_build() and not CaseStore.store_ready():
		Ui.para(card, GamePreferences.text("테스트 빌드에서는 결제 없이 열립니다."), Vector2(20, y), card_w - 40.0, 13, Color("e0a880"))
		y += 28.0
	_status = Ui.para(card, GamePreferences.text(_note), Vector2(20, y), card_w - 40.0, 13, Color(1, 1, 1, 0.62))


func _sheet_button(parent: Control, text: String, spot: Rect2, primary: bool, action: Callable) -> void:
	var button := Button.new()
	button.text = GamePreferences.text(text)
	button.add_theme_font_override("font", Ui.font(600))
	button.add_theme_font_size_override("font_size", 15)
	var fill := Ui.BLUE if primary else Color(1, 1, 1, 0.08)
	button.add_theme_stylebox_override("normal", Ui.box(fill, 12))
	button.add_theme_stylebox_override("hover", Ui.box(fill.lightened(0.1), 12))
	button.add_theme_stylebox_override("pressed", Ui.box(fill.darkened(0.15), 12))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	parent.add_child(button)
	button.position = spot.position
	button.size = spot.size


func _close_sheet() -> void:
	_sheet_case = null
	_rack_id = ""
	_status = null
	if _veil != null:
		_veil.queue_free()
		_veil = null
