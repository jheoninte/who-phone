class_name TaxiLightMatch
extends AppView

const PANEL := Color("191d27")
const PAPER := Color("f2ead9")
const PEN := Color("253d60")
const INK := Color("312c26")
const CYAN := Color("9bd9ff")
const START := 21 * 60 + 1


class Tracks extends TouchArea:
	signal moved(minutes: int)
	signal scrubbed(minute: int)

	const LEFT := 18.0
	const SCALE := 13.0
	const END := 24
	const SCREEN_Y := 49.0
	const VIDEO_Y := 114.0

	var shift := 0.0
	var start_shift := 0.0
	var show_gaps := false
	var aligned := false
	var cursor := 4
	var confirmed := 0

	func _init() -> void:
		claims = Claims.HORIZONTAL
		feedback = Feedback.NONE
		tapped_at.connect(func(pos: Vector2) -> void:
			if pos.y > 72.0:
				scrubbed.emit(clampi(roundi((pos.x - LEFT) / SCALE - shift), 0, END)))

	func drag_begin(_pos: Vector2) -> void:
		start_shift = shift

	func drag(total: Vector2, _step: Vector2) -> void:
		if not aligned:
			shift = clampf(start_shift + total.x / SCALE, -7.0, 7.0)
			queue_redraw()

	func drag_end(_total: Vector2, _velocity: Vector2) -> void:
		if not aligned:
			moved.emit(roundi(shift))

	func _draw() -> void:
		draw_style_box(Ui.box(PANEL, 12), Rect2(Vector2.ZERO, size))
		var left := LEFT
		var right := LEFT + END * SCALE
		draw_string(Ui.font(600), Vector2(left, 23), GamePreferences.ui("case5Special.lightMatch.screenOnTrackLabel"), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
		draw_string(Ui.font(600), Vector2(left, 88), GamePreferences.ui("case5Special.lightMatch.cabinLightTrackLabel"), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
		draw_line(Vector2(left, SCREEN_Y), Vector2(right, SCREEN_Y), Color("596171"), 1.0)
		draw_style_box(Ui.box(Color("292f3a"), 8), Rect2(left, VIDEO_Y - 10, right - left, 20))
		if show_gaps and not aligned:
			var times := [1, 4, 9, 14]
			for i in range(1, times.size()):
				var middle: float = (times[i - 1] + times[i]) * 0.5
				draw_string(Ui.font(600), Vector2(left + middle * SCALE - 12, 70), GamePreferences.ui("case5Special.lightMatch.intervalLabel", {"min": times[i] - times[i - 1]}), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CYAN)
		var index := 0
		for event: Dictionary in TaxiCase.SCREEN_WAKE:
			index += 1
			var minute := int(event["minute"])
			var length := int(event.get("length", 0))
			draw_circle(Vector2(left + minute * SCALE, SCREEN_Y), 4.0, CYAN if index <= confirmed else Color.WHITE, true, -1, true)
			if length > 0:
				draw_line(Vector2(left + minute * SCALE, SCREEN_Y), Vector2(left + (minute + length) * SCALE, SCREEN_Y), Color.WHITE, 5.0, true)
			_draw_video_light(minute, length, CYAN, right)
		_draw_video_light(6, 0, Color("eaa268"), right)
		_draw_video_light(12, 0, Color("d2d5df"), right)
		_draw_video_light(20, 0, Color("ffe4a2"), right)
		var marker := left + (cursor + shift) * SCALE
		if marker >= left and marker <= right:
			draw_line(Vector2(marker, VIDEO_Y + 12), Vector2(marker, VIDEO_Y + 25), Color.WHITE, 2.0)
		var key_x := left
		for item: Array in [["● 폰", CYAN], ["◆ 가로등", Color("eaa268")], ["◆ 전조등", Color("d2d5df")], ["◆ 실내등", Color("ffe4a2")]]:
			draw_string(Ui.font(500), Vector2(key_x, 151), item[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, item[1])
			key_x += 78.0

	func _draw_video_light(minute: int, length: int, tone: Color, right: float) -> void:
		var left := LEFT
		var x := left + (minute + shift) * SCALE
		if length > 0:
			var from := maxf(left, x)
			var to := minf(right, x + length * SCALE)
			if from < to:
				draw_line(Vector2(from, VIDEO_Y), Vector2(to, VIDEO_Y), tone, 7.0, true)
		elif x >= left and x <= right:
			if tone == CYAN:
				draw_circle(Vector2(x, VIDEO_Y), 4.2, tone, true, -1, true)
			else:
				draw_colored_polygon(PackedVector2Array([Vector2(x, VIDEO_Y - 5), Vector2(x + 5, VIDEO_Y),
					Vector2(x, VIDEO_Y + 5), Vector2(x - 5, VIDEO_Y)]), tone)


var _run: TaxiRun
var _track: Tracks
var _preview: PhotoScene
var _stamp: Label
var _help: Label
var _result: Label
var _glow: Panel
var _controls: Array[TouchArea] = []
var _send_to_detective: TouchArea
var _crack: ScreenCrackOverlay


func build() -> void:
	_run = os.run as TaxiRun
	var made := list_page(GamePreferences.ui("case5Special.lightMatch.title"), "", PAPER, PEN)
	var content: Control = made["pan"].content
	_preview = PhotoScene.make(content, "taxi_cabin_dark", Rect2(16, 156, Ui.W - 32, 201))
	_preview.radius = 10.0
	_glow = Ui.panel(content, Rect2(16, 156, Ui.W - 32, 201), Color.TRANSPARENT, 10)
	_stamp = Ui.label(content, "", Rect2(20, 363, Ui.W - 40, 25), 15, PEN, 700)
	_result = Ui.label(content, "", Rect2(20, 390, Ui.W - 40, 25), 14, INK, 600)
	_track = Tracks.new()
	_track.position = Vector2(16, 422)
	_track.size = Vector2(Ui.W - 32, 159)
	content.add_child(_track)
	_track.moved.connect(_move_to)
	_track.scrubbed.connect(_scrub)
	_controls = [
		Ui.fill_button(content, GamePreferences.ui("case5Special.lightMatch.stepBack1m"), Rect2(16, 600, 102, 44), PEN, func() -> void: _move_to(_run.cabin_shift - 1)),
		Ui.fill_button(content, GamePreferences.ui("case5Special.lightMatch.stepForward1m"), Rect2(Ui.W - 118, 600, 102, 44), PEN, func() -> void: _move_to(_run.cabin_shift + 1)),
		Ui.fill_button(content, GamePreferences.ui("case5Special.lightMatch.confirmButton"), Rect2(16, 703, Ui.W - 32, 48), PEN, _confirm),
	]
	_send_to_detective = Ui.fill_button(content, GamePreferences.ui("case5Special.lightMatch.openDetective"), Rect2(16, 703, Ui.W - 32, 48), PEN, func() -> void:
		os.open_app("messages", {"thread": "detective"}))
	_help = Ui.label(content, "", Rect2(18, 653, Ui.W - 36, 40), 14, INK)
	_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	made["pan"].set_extent(Ui.H)
	push(made["page"])
	_refresh()
	_crack = ScreenCrackOverlay.mount(made["page"], CaseFile.current.device_visual, Rect2(0, 0, Ui.W, Ui.H))


func _move_to(offset: int) -> void:
	if _run.cabin_aligned:
		return
	_run.cabin_shift = clampi(offset, -7, 7)
	if _run.cabin_attempts >= 6 and absi(_run.cabin_shift) <= 1:
		_run.cabin_shift = 0
	_refresh()


func _scrub(minute: int) -> void:
	if _run.cabin_aligned:
		return
	_track.cursor = minute
	_refresh()


func _confirm() -> void:
	if _run.cabin_aligned:
		return
	if _run.cabin_shift != 0:
		_run.cabin_attempts += 1
		_refresh(true)
		return
	_run.cabin_aligned = true
	_track.cursor = 4
	os.director.pocket_seen("driver:aligned")
	_refresh()
	_crack.pulse_glint()
	for i in TaxiCase.SCREEN_WAKE.size():
		var delay: float = 0.13 * i
		create_tween().tween_callback(func() -> void:
			_track.confirmed = i + 1
			_track.queue_redraw()
			if not GamePreferences.reduced_motion or i == 0:
				os.sound.haptic("hap_double_tick")
			os.sound.play("connect", -18.0)).set_delay(delay)


func _refresh(failed := false) -> void:
	_track.shift = _run.cabin_shift
	_track.aligned = _run.cabin_aligned
	_track.show_gaps = _run.cabin_attempts >= 3
	_track.queue_redraw()
	var minute := _track.cursor
	var phone_is_lit := minute in [1, 4, 9, 14] or minute in range(15, 20)
	var picture := "taxi_cabin_empty" if minute >= 20 else "taxi_cabin_lit" if phone_is_lit else "taxi_cabin_dark"
	if _preview.kind != picture:
		_preview.kind = picture
		if _crack and phone_is_lit:
			_crack.pulse_glint(0.7)
	var color := Color.TRANSPARENT
	if minute == 6:
		color = Color(0.89, 0.46, 0.17, 0.24)
	elif minute == 12:
		color = Color(0.9, 0.93, 1.0, 0.30)
	if GamePreferences.reduced_motion:
		color.a *= 0.4
	_glow.add_theme_stylebox_override("panel", Ui.box(color, 10.0))
	_stamp.text = "2026년 12월 23일 02:24" if _run.cabin_aligned else "2020년 1월 4일 %02d:%02d" % [(START + minute) / 60, (START + minute) % 60]
	_result.text = "하린 · 부재중 전화" if _run.cabin_aligned else GamePreferences.ui("case5Special.lightMatch.timestampUnknown")
	_help.text = GamePreferences.ui("case5Special.lightMatch.canShare") if _run.cabin_aligned else GamePreferences.ui("case5Special.lightMatch.tryAgain") if failed else GamePreferences.ui("case5Special.lightMatch.adjust")
	_send_to_detective.visible = _run.cabin_aligned
	for button in _controls:
		button.visible = not _run.cabin_aligned
