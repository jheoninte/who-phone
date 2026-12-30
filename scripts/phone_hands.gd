class_name PhoneHands
extends Control
## Whose hands the phone is in while an ending happens on it. The player only watches once it is not theirs:
## "held" by someone else, inside a "bag", sealed as "evidence", or switched "off".

var mode := ""

var _cover: Control
var _night: Control


func setup() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(Ui.W, Ui.H)
	_cover = Ui.layer(self)
	_night = Ui.layer(self)


func holding() -> bool:
	return mode != ""


## Nothing of the phone itself should show through these.
func covers() -> bool:
	return mode in ["bag", "off", "asleep"] or _night.get_child_count() > 0


## pause: how long the finger stops halfway along the power slider.
func set_to(whose: String, pause := 0.0) -> void:
	if whose == mode:
		return
	var before := mode
	mode = whose
	var old := _cover
	_cover = Ui.layer(self)
	move_child(_cover, 0)
	if before in ["", "held"]:
		old.queue_free()
	else:
		var leave := create_tween()
		leave.tween_interval(0.5)
		leave.tween_callback(old.queue_free)
	match whose:
		"held":
			_grab()
		"bag":
			Ui.panel(_cover, Rect2(0, 0, Ui.W, Ui.H), Color(0.015, 0.015, 0.02, 0.9))
			## The zip is not quite shut.
			var seam := Ui.gradient(_cover, Rect2(0, 0, Ui.W, 150), Color(0.62, 0.58, 0.5, 0.3), Color(0.62, 0.58, 0.5, 0.0))
			seam.create_tween().tween_property(seam, "modulate:a", 0.15, 2.6)
			_drop_in()
		"evidence":
			_seal()
			_drop_in()
		"off":
			_switch_off(pause)
		"asleep":
			var black := Ui.panel(_cover, Rect2(0, 0, Ui.W, Ui.H), Color.BLACK)
			black.modulate.a = 0.0
			black.create_tween().tween_property(black, "modulate:a", 1.0, 0.25)


## Words that come back for a moment.
func flash(text: String) -> void:
	var wide := Ui.measure(text, 26, 500).x + 52.0
	var bubble := Ui.panel(self, Rect2((Ui.W - wide) * 0.5, 380, wide, 60), Color("e9e9eb"), 28)
	Ui.label(bubble, text, Rect2(0, 0, wide, 60), 26, Ui.INK, 500, HORIZONTAL_ALIGNMENT_CENTER)
	bubble.modulate.a = 0.0
	var show := bubble.create_tween()
	show.tween_property(bubble, "modulate:a", 1.0, 0.08)
	show.tween_interval(0.64)
	show.tween_property(bubble, "modulate:a", 0.0, 0.08)
	show.tween_callback(bubble.queue_free)


## A touch by someone who is not the player.
func press(at: Vector2) -> void:
	var spot := Ui.panel(self, Rect2(at - Vector2(27, 27), Vector2(54, 54)), Color(1, 1, 1, 0.42), 27)
	spot.pivot_offset = Vector2(27, 27)
	spot.scale = Vector2.ONE * 0.5
	spot.modulate.a = 0.0
	var show := spot.create_tween()
	show.tween_property(spot, "modulate:a", 1.0, 0.1)
	show.parallel().tween_property(spot, "scale", Vector2.ONE, 0.16)
	show.tween_interval(0.16)
	show.tween_property(spot, "modulate:a", 0.0, 0.22)
	show.tween_callback(spot.queue_free)


## Hours go by with the phone lying there.
func pass_time(clock: String) -> void:
	Ui.clear(_night)
	var black := Ui.panel(_night, Rect2(0, 0, Ui.W, Ui.H), Color.BLACK)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var words := Ui.label(black, clock, Rect2(0, 372, Ui.W, 84), 64, Color(1, 1, 1, 0.82), 300, HORIZONTAL_ALIGNMENT_CENTER)
	words.modulate.a = 0.0
	black.modulate.a = 0.0
	var show := black.create_tween()
	show.tween_property(black, "modulate:a", 1.0, 0.7)
	show.tween_property(words, "modulate:a", 1.0, 0.6)
	show.tween_interval(1.5)
	show.tween_property(black, "modulate:a", 0.0, 0.8)
	show.tween_callback(black.queue_free)


## The screen goes dark and the glass shows what is in front of it, while the hours go by.
## dawn: the last of them already has the morning's light on it.
func lie_dark(picture: String, hours: Array, dawn := false) -> void:
	Ui.clear(_night)
	var black := Ui.panel(_night, Rect2(0, 0, Ui.W, Ui.H), Color.BLACK)
	var glass := Ui.picture(black, load("res://assets/photos/%s.jpg" % picture), Rect2(0, 0, Ui.W, Ui.H), Color(0.7, 0.8, 1.0, 0.0))
	glass.flip_h = true
	var light := Ui.gradient(black, Rect2(0, 0, Ui.W, Ui.H), Color(0.96, 0.84, 0.68, 0.5), Color(0.75, 0.78, 0.86, 0.16))
	light.modulate.a = 0.0
	var words := Ui.label(black, "", Rect2(0, 150, Ui.W, 84), 64, Color(1, 1, 1, 0.82), 300, HORIZONTAL_ALIGNMENT_CENTER)
	words.modulate.a = 0.0
	black.modulate.a = 0.0
	var show := black.create_tween()
	show.tween_property(black, "modulate:a", 1.0, 0.25)
	show.tween_interval(0.7)
	show.tween_property(glass, "modulate:a", 0.3, 1.2)
	for i in hours.size():
		show.tween_callback(words.set_text.bind(hours[i]))
		show.tween_property(words, "modulate:a", 1.0, 0.4)
		if dawn and i == hours.size() - 1:
			show.parallel().tween_property(light, "modulate:a", 1.0, 1.0)
			show.parallel().tween_property(glass, "modulate:a", 0.0, 1.0)
		show.tween_interval(1.1)
		show.tween_property(words, "modulate:a", 0.0, 0.3)
	show.tween_property(black, "modulate:a", 0.0, 0.7)
	show.tween_callback(black.queue_free)


static func dark_time(hours: Array) -> float:
	return 2.15 + hours.size() * 1.8 + 1.2 + 0.7


## A shadow passes over the screen as another hand closes around it.
func _grab() -> void:
	var shade := Ui.gradient(_cover, Rect2(0, -Ui.H, Ui.W, Ui.H * 2.0), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.94))
	var pass_over := shade.create_tween().set_trans(Tween.TRANS_SINE)
	pass_over.tween_property(shade, "position:y", -Ui.H * 0.6, 0.34).from(-Ui.H * 2.0)
	pass_over.tween_interval(0.2)
	pass_over.tween_property(shade, "position:y", Ui.H, 0.5)
	pass_over.tween_callback(shade.queue_free)


func _drop_in() -> void:
	_cover.modulate.a = 0.0
	_cover.create_tween().tween_property(_cover, "modulate:a", 1.0, 0.6)


## A clear bag with a zip along the top, a label, and the light of the room on its creases.
func _seal() -> void:
	Ui.panel(_cover, Rect2(0, 0, Ui.W, Ui.H), Color(0.82, 0.87, 0.92, 0.2))
	var film := Ui.blank(_cover, Rect2(0, 0, Ui.W, Ui.H))
	film.draw.connect(func() -> void:
		for i in 2:
			film.draw_rect(Rect2(0, 58 + i * 8, Ui.W, 3), Color(0.2, 0.42, 0.78, 0.75))
		for crease: Array in [[Vector2(-20, 330), Vector2(150, 90), 30.0, 0.16], [Vector2(20, 372), Vector2(190, 122), 5.0, 0.4], [Vector2(230, 860), Vector2(410, 610), 44.0, 0.13], [Vector2(214, 820), Vector2(400, 560), 4.0, 0.36], [Vector2(296, 150), Vector2(400, 84), 9.0, 0.2]]:
			film.draw_line(crease[0], crease[1], Color(1, 1, 1, crease[3]), crease[2], true))
	var note := Ui.panel(_cover, Rect2(34, 500, Ui.W - 68, 132), Color("f6f3ea"), 4)
	note.rotation = -0.022
	Ui.panel(note, Rect2(0, 0, Ui.W - 68, 34), Color("b3261e"), 4)
	Ui.label(note, "증 거 물", Rect2(0, 0, Ui.W - 68, 34), 17, Color.WHITE, 700, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(note, "휴대전화 1대, 전원 켜짐", Rect2(18, 44, 280, 24), 15, Color("22252b"), 600)
	Ui.label(note, CaseFile.current.seal_label if CaseFile.current.seal_label != "" else CaseFile.current.emergency_detail, Rect2(18, 70, 290, 22), 14, Color("22252b"))
	Ui.label(note, StoryClock.date_of(StoryClock.day) + " " + StoryClock.clock_text(), Rect2(18, 94, 280, 22), 14, Color("22252b"))


## Slide to power off, dragged by whoever holds it.
func _switch_off(pause := 0.0) -> void:
	var black := Ui.panel(_cover, Rect2(0, 0, Ui.W, Ui.H), Color.BLACK)
	black.modulate.a = 0.0
	var veil := Ui.panel(_cover, Rect2(0, 0, Ui.W, Ui.H), Color(0, 0, 0, 0.72))
	var track := Ui.panel(veil, Rect2(56, 150, Ui.W - 112, 68), Color(1, 1, 1, 0.2), 34)
	var words := Ui.label(track, "밀어서 전원 끄기", Rect2(40, 0, Ui.W - 152, 68), 18, Color(1, 1, 1, 0.8), 400, HORIZONTAL_ALIGNMENT_CENTER)
	var knob := Ui.panel(track, Rect2(5, 5, 58, 58), Color.WHITE, 29)
	Ui.symbol(knob, "power", Rect2(15, 15, 28, 28), Ui.RED)
	veil.modulate.a = 0.0
	var slide := create_tween()
	slide.tween_property(veil, "modulate:a", 1.0, 0.3)
	slide.tween_interval(0.5)
	if pause > 0.0:
		slide.tween_property(knob, "position:x", track.size.x * 0.46, 0.7).set_trans(Tween.TRANS_SINE)
		slide.tween_interval(pause)
	slide.tween_property(knob, "position:x", track.size.x - 63.0, 0.55).set_trans(Tween.TRANS_SINE)
	slide.parallel().tween_property(words, "modulate:a", 0.0, 0.3)
	slide.tween_property(black, "modulate:a", 1.0, 0.7)
	slide.parallel().tween_property(veil, "modulate:a", 0.0, 0.7)
