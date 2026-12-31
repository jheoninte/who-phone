class_name LockScreen
extends TouchArea

enum Stage { COVER, PASSCODE, EMERGENCY, MEDICAL }

var os: PhoneShell
var stage := Stage.COVER
var asleep := true
var pad: LockPad

var _cover: Control
var _wall: Control
var _clock: Label
var _date: Label
var _hint: Label
var _list: Control
var _tools: Control
var _torch: Panel
var _torch_icon: TextureRect
var _pass: Control
var _sheet: TouchArea
var _dim: ColorRect
var _motion: Tween
var _padlock: Control
## 0 shut, 1 swung open.
var _open := 0.0:
	set(value):
		_open = value
		_padlock.queue_redraw()


func setup(shell: PhoneShell) -> void:
	os = shell
	feedback = Feedback.NONE
	clip_contents = true
	size = Vector2(Ui.W, Ui.H)
	pivot_offset = size * 0.5
	_wall = Ui.wallpaper(self)
	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0.0)
	_dim.size = size
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	_cover = Ui.layer(self)
	_date = Ui.label(_cover, "", Rect2(0, 76, Ui.W, 30), 20, Color(1, 1, 1, 0.92), 600, HORIZONTAL_ALIGNMENT_CENTER)
	_clock = Ui.label(_cover, "", Rect2(0, 92, Ui.W, 116), 88, Color(1, 1, 1, 0.94), 500, HORIZONTAL_ALIGNMENT_CENTER)
	_list = Ui.blank(_cover, Rect2(12, 0, Ui.W - 24, 0))
	_tools = Ui.layer(_cover)
	_torch = _round_tool("torch", 46, os.toggle_torch)
	_torch_icon = _torch.get_child(0)
	_round_tool("camera", Ui.W - 46 - 52, func() -> void: ask_passcode({"app": "camera"}))
	_hint = Ui.label(_cover, "위로 쓸어올려 열기", Rect2(0, 786, Ui.W, 24), 15, Color(1, 1, 1, 0.9), 500, HORIZONTAL_ALIGNMENT_CENTER)
	_hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	_pass = Ui.layer(self)
	_pass.visible = false
	_padlock = Ui.blank(self, Rect2(Ui.W * 0.5 - 12, 46, 24, 26))
	_padlock.pivot_offset = Vector2(12, 14)
	_padlock.draw.connect(_draw_padlock)
	tapped.connect(func() -> void:
		if asleep:
			wake())
	StoryClock.minute_changed.connect(func(_h: int, _m: int) -> void: refresh())
	refresh()


func refresh() -> void:
	_clock.text = StoryClock.clock_text()
	_date.text = StoryClock.date_text()
	_torch.add_theme_stylebox_override("panel", Ui.box(Color.WHITE if os.torch_on else Color(0.42, 0.45, 0.55, 0.5), 26))
	_torch_icon.modulate = Color("2b6cff") if os.torch_on else Color.WHITE
	Ui.clear(_list)
	var shy := CaseFile.current.hide_previews
	var shown: Array = os.notices.slice(0, 2 if shy else 5)
	if shy:
		shown = shown.map(func(notice: Dictionary) -> Dictionary: return notice.merged({"body": "메시지"}, true) if notice["app"] == "messages" and not notice.has("icon") else notice)
	var tall := NoticeList.stack(_list, shown, Ui.W - 24, func(notice: Dictionary) -> void:
		if asleep:
			wake()
			return
		ask_passcode(notice))
	_list.size.y = tall
	_list.position.y = (728.0 if shy else 712.0) - tall


func sleep() -> void:
	show_cover()
	asleep = true
	_animate_light(0.86, 0.0, 0.35)


func wake() -> void:
	asleep = false
	## The picture settles back while the light comes up, and the clock rises into place.
	_wall.pivot_offset = size * 0.5
	_wall.scale = Vector2.ONE * 1.09
	create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).tween_property(_wall, "scale", Vector2.ONE, 0.9)
	for part: Label in [_clock, _date]:
		var home := 92.0 if part == _clock else 76.0
		part.position.y = home + 12.0
		create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).tween_property(part, "position:y", home, 0.6)
	_animate_light(0.0, 1.0, 0.45)


func show_cover() -> void:
	if _motion:
		_motion.kill()
	stage = Stage.COVER
	_close_sheet(false)
	Ui.clear(_pass)
	pad = null
	_pass.visible = false
	_cover.visible = true
	_cover.position = Vector2.ZERO
	_cover.modulate.a = 1.0
	modulate.a = 1.0
	scale = Vector2.ONE
	_wall.scale = Vector2.ONE
	_open = 0.0
	_padlock.modulate.a = 1.0
	refresh()


func light_text() -> bool:
	return stage != Stage.MEDICAL


## The cover follows the finger and the pad fades in behind it.
func lift(distance: float) -> void:
	if asleep:
		wake()
	if pad == null:
		_build_pass()
	_pass.visible = true
	_set_lift(maxf(distance, 0.0))


func lift_end(distance: float, speed: float) -> void:
	if distance > 110.0 or speed < -420.0:
		ask_passcode({})
	else:
		_glide(distance, 0.0, func() -> void:
			if stage == Stage.COVER:
				show_cover())


func ask_passcode(what: Dictionary) -> void:
	os.after_unlock = what
	if CaseFile.current.passcode == "":
		os.unlock()
		return
	if asleep:
		wake()
	if pad == null:
		_build_pass()
	stage = Stage.PASSCODE
	_pass.visible = true
	_glide(-_cover.position.y, 420.0, func() -> void: _cover.visible = false)


func back() -> void:
	if stage == Stage.MEDICAL or stage == Stage.EMERGENCY:
		_close_sheet(true)
		stage = Stage.PASSCODE
		return
	stage = Stage.COVER
	_cover.visible = true
	_glide(420.0, 0.0, show_cover)


## The padlock swings open, the keys drop away towards the viewer, and the home screen comes through the blur.
const SWING := 0.17

func leave() -> void:
	if _motion:
		_motion.kill()
	_motion = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_motion.tween_property(self, "_open", 1.0, SWING + 0.05).set_trans(Tween.TRANS_BACK)
	_motion.tween_property(_padlock, "modulate:a", 0.0, 0.2).set_delay(SWING + 0.12)
	if pad != null:
		pad.pivot_offset = Vector2(Ui.W * 0.5, pad.size.y * 0.45)
		_motion.tween_property(pad, "scale", Vector2.ONE * 1.16, 0.3).set_delay(SWING * 0.6)
		_motion.tween_property(pad, "modulate:a", 0.0, 0.18).set_delay(SWING * 0.6)
	_motion.tween_property(self, "modulate:a", 0.0, 0.34).set_delay(SWING)
	_motion.tween_property(self, "scale", Vector2.ONE * 1.05, 0.34).set_delay(SWING)
	_motion.chain().tween_callback(func() -> void:
		visible = false
		show_cover())


func _round_tool(icon: String, x: float, action: Callable) -> Panel:
	var node := Ui.touch(_tools, Rect2(x, 746, 52, 52), func() -> void:
		if asleep:
			wake()
			return
		action.call())
	var face := Ui.panel(node, Rect2(0, 0, 52, 52), Color(0.42, 0.45, 0.55, 0.5), 26)
	Ui.symbol(face, icon, Rect2(13, 13, 26, 26))
	return face


func _animate_light(dark: float, extras: float, seconds: float) -> void:
	var fade := create_tween().set_parallel()
	fade.tween_property(_dim, "color:a", dark, seconds)
	fade.tween_property(_tools, "modulate:a", extras, seconds)
	fade.tween_property(_hint, "modulate:a", extras, seconds)
	fade.tween_property(_list, "modulate:a", maxf(extras, 0.25), seconds)


func _draw_padlock() -> void:
	var ink := Color(1, 1, 1, 0.95)
	_padlock.draw_style_box(Ui.box(ink, 3), Rect2(5, 12, 14, 11))
	## The shackle lifts and turns around its right leg.
	var foot := Vector2(16, 13 - _open * 2.5)
	_padlock.draw_set_transform(foot, _open * 0.55)
	_padlock.draw_arc(Vector2(-4, -4), 4.0, PI, TAU, 16, ink, 2.0, true)
	_padlock.draw_line(Vector2(0, -4), Vector2(0, 1), ink, 2.0, true)
	_padlock.draw_line(Vector2(-8, -4), Vector2(-8, 0), ink, 2.0, true)
	_padlock.draw_set_transform(Vector2.ZERO)


func _set_lift(distance: float) -> void:
	var share := ease(clampf(distance / 320.0, 0.0, 1.0), 0.6)
	if pad != null:
		## The keys come up from a little further away, behind the leaving clock.
		pad.pivot_offset = Vector2(Ui.W * 0.5, pad.size.y * 0.5)
		pad.scale = Vector2.ONE * lerpf(0.9, 1.0, share)
		pad.position.y = 150.0 + lerpf(46.0, 0.0, share)
	_cover.position.y = -distance
	_cover.modulate.a = clampf(1.0 - distance / 300.0, 0.0, 1.0)
	_pass.modulate.a = clampf(distance / 220.0, 0.0, 1.0)


func _glide(from: float, to: float, done: Callable) -> void:
	if _motion:
		_motion.kill()
	_motion = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_motion.tween_method(_set_lift, from, to, 0.4)
	_motion.tween_callback(done)


func _build_pass() -> void:
	Ui.clear(_pass)
	Ui.blurred_wall(_pass, 0.5)
	pad = LockPad.new()
	_pass.add_child(pad)
	pad.build("암호 입력", CaseFile.current.passcode, "암호가 틀렸습니다", true, os.sound)
	pad.decoys = CaseFile.current.decoys.get("lock", {})
	pad.position.y = 150
	pad.accepted.connect(os.unlock)
	pad.rejected.connect(func(count: int) -> void:
		Analytics.track("unlock_fail", CaseFile.current.id, str(count))
		if count >= 2 and not pad.decoys.has(pad.last_try):
			pad._title.text = "긴급에서 의료 정보를 볼 수 있습니다")
	Ui.text_button(_pass, "긴급", Rect2(34, 752, 90, 40), Color.WHITE, _open_emergency, 17)
	Ui.text_button(_pass, "취소", Rect2(Ui.W - 124, 752, 90, 40), Color.WHITE, back, 17)
	os.passcode_ad(_pass, true, 64.0, CaseFile.current.passcode)


func _open_sheet(color: Color) -> void:
	_close_sheet(false)
	_sheet = TouchArea.new()
	_sheet.feedback = Feedback.NONE
	add_child(_sheet)
	_sheet.size = size
	Ui.panel(_sheet, Rect2(0, 0, Ui.W, Ui.H), color)
	_sheet.modulate.a = 0.0
	create_tween().tween_property(_sheet, "modulate:a", 1.0, 0.22)


func _close_sheet(animated: bool) -> void:
	if _sheet == null:
		return
	var gone := _sheet
	_sheet = null
	if not animated:
		gone.queue_free()
		return
	var fade := create_tween()
	fade.tween_property(gone, "modulate:a", 0.0, 0.2)
	fade.tween_callback(gone.queue_free)


func _open_emergency() -> void:
	stage = Stage.EMERGENCY
	_open_sheet(Color("0b0b0d"))
	Ui.label(_sheet, "긴급 통화", Rect2(0, 66, Ui.W, 34), 20, Color.WHITE, 600, HORIZONTAL_ALIGNMENT_CENTER)
	var line := Ui.label(_sheet, "", Rect2(20, 116, Ui.W - 40, 54), 36, Color.WHITE, 400, HORIZONTAL_ALIGNMENT_CENTER)
	var note := Ui.para(_sheet, "112 또는 119", Vector2(40, 170), Ui.W - 80, 14, Color(1, 1, 1, 0.55), 400, HORIZONTAL_ALIGNMENT_CENTER)
	DialPad.build(_sheet, 206, true, func(digit: String) -> void:
		os.sound.tone(digit)
		if line.text.length() < 11:
			line.text += digit)
	var call_key := Ui.touch(_sheet, Rect2(Ui.W * 0.5 - 37, 590, 74, 74), func() -> void:
		if line.text == "112" or line.text == "119":
			os.call_out(line.text, "긴급 통화", "게임 속 전화라 실제로 걸리지 않습니다")
		elif line.text != "":
			note.text = "긴급 번호만 걸 수 있습니다."
			line.text = "")
	Ui.panel(call_key, Rect2(0, 0, 74, 74), Ui.GREEN, 37)
	Ui.symbol(call_key, "phone", Rect2(20, 20, 34, 34))
	var medical := Ui.touch(_sheet, Rect2(24, 742, 130, 44), _open_medical)
	Ui.panel(medical, Rect2(0, 4, 130, 36), Color("c9302a"), 18)
	Ui.symbol(medical, "heart", Rect2(16, 13, 18, 18))
	Ui.label(medical, "의료 정보", Rect2(40, 4, 84, 36), 15, Color.WHITE, 600)
	Ui.text_button(_sheet, "취소", Rect2(Ui.W - 110, 742, 90, 44), Color.WHITE, back)


func _open_medical() -> void:
	stage = Stage.MEDICAL
	_open_sheet(Ui.PAPER)
	MedicalCard.build(_sheet, 112)
	Ui.label(_sheet, "의료 정보", Rect2(90, 60, Ui.W - 180, 34), 17, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.text_button(_sheet, "완료", Rect2(Ui.W - 84, 58, 72, 38), Ui.BLUE, back, 17, 600)
	os.run.saw_medical = true
