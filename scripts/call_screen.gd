class_name CallScreen
extends TouchArea

signal answered(accepted: bool)
signal closed

var os: PhoneShell
var who := ""

## What has really been said in this call, up to the moment someone hung up.
var said := []
var heard_beats: Array[int] = []
var _next_beat := 0

var _name: Label
var _state: Label
var _caption: Label
var _avatar: Control
var _buttons: Control
var _grid: Control
var _script: Tween
var _started := 0
var _talking := false
var _incoming := false
var _compact: Control
var _compact_caption: Label
var _interactive := Callable()
const CALL_RESULTS := {"busy": "connected", "no_answer": "noAnswer", "powered_off": "unavailable"}


func setup(shell: PhoneShell) -> void:
	os = shell
	feedback = Feedback.NONE
	visible = false
	clip_contents = true
	size = Vector2(Ui.W, Ui.H)
	Ui.blurred_wall(self, 0.6)
	_state = Ui.label(self, "", Rect2(0, 92, Ui.W, 26), 18, Color(1, 1, 1, 0.72), 400, HORIZONTAL_ALIGNMENT_CENTER)
	_name = Ui.label(self, "", Rect2(20, 116, Ui.W - 40, 52), 36, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	_avatar = Ui.layer(self)
	_caption = Ui.para(self, "", Vector2(36, 372), Ui.W - 72, 21, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	_grid = Ui.layer(self)
	_buttons = Ui.layer(self)
	_compact = Ui.layer(os)
	_compact.z_index = 8
	_compact.visible = false
	var button := Ui.fill_button(_compact, "", Rect2(94, 36, Ui.W - 188, 34), Color("176244"), show_interactive)
	_compact_caption = button.get_child(button.get_child_count() - 1) as Label


func ringing(caller: String) -> void:
	_open(caller, GamePreferences.ui("common.mobilePhone"))
	_incoming = true
	_round("hangup", GamePreferences.ui("apps.phone.actions.decline"), Vector2(56, 676), Ui.RED, func() -> void:
		os.sound.play("hang", -9.0)
		_reply(false))
	_round("phone", GamePreferences.ui("apps.phone.actions.accept"), Vector2(Ui.W - 56 - 76, 676), Ui.GREEN, func() -> void:
		_reply(true)
		os.sound.play("connect", -8.0))
	os.sound.start_loop("buzzloop" if os.sound.silent else "ring")
	_script = create_tween()
	for i in 5:
		## Two pulses and a rest, like a real incoming call.
		for pulse in 2:
			_script.tween_callback(func() -> void: os.sound.haptic("hap_alarm_flutter"))
			_script.tween_interval(1.0)
		_script.tween_interval(2.4)
	_script.tween_callback(func() -> void: _reply(false))


## Lines appear as live captions, then the other side hangs up. With a choice, they wait until the player says it.
func talk(lines: Array, choice := "", after: Array = []) -> void:
	_connected()
	_script = create_tween()
	_script.tween_interval(1.0)
	for line in lines:
		_script.tween_callback(_say_beat.bind(line, _next_beat))
		_next_beat += 1
		_script.tween_interval(1.5 + str(line).length() * 0.09)
	if choice != "":
		_script.tween_callback(func() -> void:
			var button := Ui.fill_button(_grid, choice, Rect2(48, 466, Ui.W - 96, 50), Color(1, 1, 1, 0.94), Callable(), Color("16181d"))
			button.tapped.connect(func() -> void:
				os.sound.key()
				talk(after)))
		return
	_script.tween_callback(_say.bind(""))
	_script.tween_interval(0.5)
	_script.tween_callback(hang_up.bind("end"))


func active() -> bool:
	return visible or _compact.visible


func begin_interactive(update: Callable) -> void:
	_interactive = update
	_connected()
	update.call()


func show_interactive() -> void:
	if not _interactive.is_valid():
		return
	_compact.visible = false
	visible = true
	os.clear_notices("messages")
	_interactive.call()


func show_call_options(caption: String, options: Array, choose: Callable) -> void:
	Ui.clear(_grid)
	_say(caption)
	var y := 450.0
	for index in options.size():
		Ui.fill_button(_grid, options[index]["label"], Rect2(30, y, Ui.W - 60, 48), Color("f5f5f7"), choose.bind(index), Color("16181d"))
		y += 54.0
	_browse_button()


func show_call_records(caption: String, records: Array, choose: Callable) -> void:
	Ui.clear(_grid)
	_say(caption)
	var list := Pan.make(_grid, Rect2(22, 426, Ui.W - 44, 220))
	var y := 0.0
	for record: Dictionary in records:
		Ui.fill_button(list.content, record["title"], Rect2(0, y, list.size.x, 44), Color("f5f5f7"), choose.bind(record["id"]), Color("16181d"))
		y += 49.0
	list.set_extent(maxf(y, list.size.y))
	_browse_button()


func _browse_button() -> void:
	Ui.fill_button(_grid, GamePreferences.ui("apps.phone.otherApps"), Rect2(Ui.W - 126, 690, 110, 42), Color("176244"), _compact_call)


func _compact_call() -> void:
	visible = false
	_compact_caption.text = GamePreferences.ui("apps.phone.callBack", {"name": who})
	_compact.visible = true

func dial(target: String, label: String, result: String, person_id := "") -> void:
	_open(target, (label + " " if label != "" else "") + GamePreferences.ui("apps.phone.callResult.calling"), person_id)
	_end_button()
	_talk_grid()
	os.sound.start_loop("ringback")
	var result_id: String = CALL_RESULTS.get(result, result)
	_script = create_tween()
	_script.tween_interval(8.6)
	_script.tween_callback(func() -> void:
		os.sound.stop_loop()
		os.sound.play("busy" if result_id == "connected" else "announce", -8.0)
		_state.text = GamePreferences.ui("apps.phone.callResult." + result_id, {}, result))
	_script.tween_interval(2.6)
	_script.tween_callback(hang_up.bind(""))


## Calls someone who picks up after two rings.
func speak_to(target: String, lines: Array) -> void:
	_open(target, GamePreferences.ui("apps.phone.callResult.calling"))
	_end_button()
	_talk_grid()
	os.sound.start_loop("ringback")
	_script = create_tween()
	_script.tween_interval(3.4)
	_script.tween_callback(func() -> void:
		os.sound.stop_loop()
		os.sound.play("connect", -8.0)
		talk(lines))


## The other side stops ringing.
func give_up() -> void:
	_reply(false)


## The tone says who ended it: "end" when the other side did.
func hang_up(tone := "hang") -> void:
	if not active() or _incoming:
		return
	_stop()
	if _talking:
		_state.text = GamePreferences.ui("apps.phone.callResult.ended")
	if tone != "":
		os.sound.play(tone, -7.0)
	_talking = false
	_shut()


func _reply(accepted: bool) -> void:
	os.sound.stop_haptic()
	if not _incoming:
		return
	_incoming = false
	_stop()
	if not accepted:
		_shut()
	answered.emit(accepted)


func _process(_delta: float) -> void:
	if _talking:
		var seconds := (Time.get_ticks_msec() - _started) / 1000
		_state.text = "%02d:%02d" % [seconds / 60, seconds % 60]


func _open(caller: String, state: String, person_id := "") -> void:
	_interactive = Callable()
	_compact.visible = false
	who = caller
	said = []
	heard_beats.clear()
	_next_beat = 0
	_stop()
	_talking = false
	_incoming = false
	Ui.clear(_buttons)
	Ui.clear(_grid)
	Ui.clear(_avatar)
	_name.text = caller
	_state.text = state
	_caption.text = ""
	Ui.avatar(_avatar, caller, Vector2(Ui.W * 0.5, 264), 124, person_id)
	visible = true
	modulate.a = 0.0
	position.y = 0.0
	scale = Vector2.ONE * 1.06
	pivot_offset = size * 0.5
	var show := create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	show.tween_property(self, "modulate:a", 1.0, 0.3)
	show.tween_property(self, "scale", Vector2.ONE, 0.4)


func _connected() -> void:
	if not _talking:
		_started = Time.get_ticks_msec()
	_talking = true
	Ui.clear(_buttons)
	_end_button()
	_talk_grid()


func _say_beat(line: String, beat: int) -> void:
	heard_beats.append(beat)
	_say(line)


func _say(line: String) -> void:
	if line != "":
		said.append(line)
	_caption.text = line
	_caption.modulate.a = 0.0
	create_tween().tween_property(_caption, "modulate:a", 1.0, 0.18)


func _end_button() -> void:
	_round("hangup", GamePreferences.ui("apps.phone.actions.endCall"), Vector2(Ui.W * 0.5 - 38, 676), Ui.RED, hang_up.bind("hang"))


func _talk_grid() -> void:
	Ui.clear(_grid)
	var items := [["speaker", GamePreferences.ui("apps.phone.actions.speaker")], ["mic", GamePreferences.ui("apps.phone.actions.mute")], ["keypad", GamePreferences.ui("apps.phone.tabKeypad")]]
	for i in items.size():
		var node := Ui.touch(_grid, Rect2(Ui.W * 0.5 - 38 + (i - 1) * 106, 530, 76, 104))
		var face := Ui.panel(node, Rect2(0, 0, 76, 76), Color(1, 1, 1, 0.18), 38)
		var icon := Ui.symbol(node, items[i][0], Rect2(22, 22, 32, 32))
		Ui.label(node, items[i][1], Rect2(-20, 80, 116, 22), 14, Color.WHITE, 400, HORIZONTAL_ALIGNMENT_CENTER)
		node.tapped.connect(func() -> void:
			os.sound.key()
			var on := not bool(node.get_meta("on", false))
			node.set_meta("on", on)
			face.add_theme_stylebox_override("panel", Ui.box(Color.WHITE if on else Color(1, 1, 1, 0.18), 38))
			icon.modulate = Color("222226") if on else Color.WHITE)


func _round(icon: String, text: String, pos: Vector2, tint: Color, action: Callable) -> void:
	var node := Ui.touch(_buttons, Rect2(pos, Vector2(76, 108)), action)
	Ui.panel(node, Rect2(0, 0, 76, 76), tint, 38)
	Ui.symbol(node, icon, Rect2(20, 20, 36, 36))
	Ui.label(node, text, Rect2(-20, 82, 116, 24), 15, Color.WHITE, 400, HORIZONTAL_ALIGNMENT_CENTER)


func _stop() -> void:
	os.sound.stop_loop()
	if _script:
		_script.kill()
		_script = null


func _shut() -> void:
	_interactive = Callable()
	_compact.visible = false
	Ui.clear(_buttons)
	var hide_away := create_tween()
	hide_away.tween_interval(0.5)
	hide_away.tween_property(self, "modulate:a", 0.0, 0.28)
	hide_away.tween_callback(func() -> void:
		visible = false
		closed.emit())
