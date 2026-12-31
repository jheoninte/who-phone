class_name BankApp
extends LifeApp
## A bank that opens on its splash and stops at its login, as it would for anyone but the owner.
## Nothing behind the login exists. The owner's payments are read in the bank's text messages.
## A pocket without "login" falls back to the plain list.

const NAVY := Color("1f3560")
const DEEP := Color("131f3b")
const CHECKS := ["security1", "security2", "security3"]
const TRIES := 5

## The ring around the face: turning while it looks, still and red when it does not know the face.
class FaceRing:
	extends Control

	var turn := 0.0
	var refused := false

	func _process(delta: float) -> void:
		turn += delta * 4.2
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var r := size.x * 0.5 - 4.0
		var tone := Ui.RED if refused else NAVY
		draw_arc(c, r, 0.0, TAU, 64, Color(tone, 1.0 if refused else 0.14), 4.0, true)
		if not refused:
			draw_arc(c, r, turn, turn + 1.7, 32, tone, 4.0, true)
		draw_circle(c + Vector2(-r * 0.3, -r * 0.16), 4.0, tone, true, -1.0, true)
		draw_circle(c + Vector2(r * 0.3, -r * 0.16), 4.0, tone, true, -1.0, true)
		if refused:
			draw_line(c + Vector2(-r * 0.26, r * 0.36), c + Vector2(r * 0.26, r * 0.36), tone, 3.5, true)
		else:
			draw_arc(c + Vector2(0, r * 0.1), r * 0.34, 0.5, PI - 0.5, 24, tone, 3.5, true)


var _faces := 0
var _intro := false
var _digits := ""
var _dots: Control
var _said: Label
var _judging := false


func build() -> void:
	_pocket = CaseFile.current.pockets.get(kind, {})
	if not _pocket.has("login"):
		super.build()
		return
	os.director.pocket_seen(kind)
	push(_login())
	_splash()


func is_dark() -> bool:
	return _intro or super.is_dark()


## ---- 인트로

func _splash() -> void:
	_intro = true
	var node := TouchArea.new()
	node.feedback = TouchArea.Feedback.NONE
	node.size = Vector2(Ui.W, Ui.H)
	add_child(node)
	Ui.gradient(node, Rect2(0, 0, Ui.W, Ui.H), Color("2c4a82"), DEEP)
	var mark := _mark(node, Vector2(Ui.W * 0.5, 340), 84.0, Color.WHITE, NAVY)
	var name_line := Ui.label(node, str(_pocket["brand"]), Rect2(0, 398, Ui.W, 42), 30, Color.WHITE, 700, HORIZONTAL_ALIGNMENT_CENTER)
	var slogan := Ui.label(node, GamePreferences.ui("apps.bank.slogan"), Rect2(0, 440, Ui.W, 26), 15, Color(1, 1, 1, 0.66), 400, HORIZONTAL_ALIGNMENT_CENTER)
	var line := Ui.panel(node, Rect2(Ui.W * 0.5 - 60, 700, 120, 3), Color(1, 1, 1, 0.18), 2)
	var fill := Ui.panel(line, Rect2(0, 0, 0, 3), Color.WHITE, 2)
	var check := Ui.label(node, GamePreferences.ui("apps.bank." + CHECKS[0]), Rect2(0, 714, Ui.W, 22), 13, Color(1, 1, 1, 0.7), 400, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(node, GamePreferences.ui("apps.bank.version"), Rect2(0, 778, Ui.W, 20), 11, Color(1, 1, 1, 0.4), 400, HORIZONTAL_ALIGNMENT_CENTER)
	mark.pivot_offset = mark.size * 0.5
	mark.scale = Vector2.ONE * 0.7
	for part: Control in [mark, name_line, slogan]:
		part.modulate.a = 0.0
	var show := node.create_tween()
	show.tween_property(mark, "modulate:a", 1.0, 0.25)
	show.parallel().tween_property(mark, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	show.parallel().tween_property(name_line, "modulate:a", 1.0, 0.3).set_delay(0.2)
	show.parallel().tween_property(slogan, "modulate:a", 1.0, 0.3).set_delay(0.4)
	for i in CHECKS.size():
		show.tween_callback(func() -> void: check.text = GamePreferences.ui("apps.bank." + CHECKS[i]))
		show.tween_property(fill, "size:x", 120.0 * (i + 1) / CHECKS.size(), 0.45).set_trans(Tween.TRANS_SINE)
	show.tween_callback(func() -> void: _intro = false)
	show.tween_property(node, "modulate:a", 0.0, 0.25)
	show.tween_callback(node.queue_free)


## A bowl holding a drop: the bank's own mark.
func _mark(parent: Node, center: Vector2, extent: float, back: Color, ink: Color) -> Control:
	var node := Ui.panel(parent, Rect2(center - Vector2.ONE * extent * 0.5, Vector2.ONE * extent), back, extent * 0.3)
	var art := Ui.blank(node, Rect2(Vector2.ZERO, node.size))
	art.draw.connect(func() -> void:
		var c := art.size * 0.5
		var r := extent * 0.27
		art.draw_circle(c + Vector2(0, -r * 0.42), r * 0.4, GOLD, true, -1.0, true)
		art.draw_arc(c + Vector2(0, -r * 0.05), r, 0.0, PI, 40, ink, extent * 0.09, true))
	return node


## ---- 로그인

func _login() -> TouchArea:
	var node := page(Color.WHITE)
	var blocked := os.run.bank_tries >= TRIES
	_mark(node, Vector2(38, 76), 32.0, NAVY, Color.WHITE)
	Ui.label(node, str(_pocket["brand"]), Rect2(62, 60, 200, 32), 19, Ui.INK, 700)
	Ui.para(node, GamePreferences.ui("apps.bank.loginGreeting", {"name": _pocket["login"]}), Vector2(24, 122), Ui.W - 48, 27, Ui.INK, 700, HORIZONTAL_ALIGNMENT_LEFT, 4)
	Ui.label(node, GamePreferences.ui("apps.bank.recentLogin", {"stamp": _pocket["visited"]}), Rect2(24, 210, Ui.W - 48, 22), 14, Ui.GRAY)
	var card := Ui.gradient(node, Rect2(20, 244, Ui.W - 40, 118), Color("2c4a82"), DEEP, 18)
	Ui.label(card, GamePreferences.ui("apps.bank.mainAccount"), Rect2(20, 16, 200, 22), 14, Color(1, 1, 1, 0.7), 600)
	for i in 6:
		Ui.panel(card, Rect2(20 + i * 20 + (10 if i > 2 else 0), 56, 12, 12), Color(1, 1, 1, 0.85), 6)
	Ui.label(card, GamePreferences.ui("apps.bank.yenUnit" if _pocket.get("currencyCode") == "JPY" else "apps.bank.wonUnit"), Rect2(154, 48, 30, 28), 18, Color.WHITE, 600)
	Ui.symbol(card, "lock", Rect2(card.size.x - 42, 16, 20, 20), Color(1, 1, 1, 0.7))
	Ui.label(card, GamePreferences.ui("apps.bank.afterLogin"), Rect2(20, 84, 310, 20), 12, Color(1, 1, 1, 0.55))
	if blocked:
		var box := Ui.panel(node, Rect2(20, 384, Ui.W - 40, 118), Color("fdeeee"), 14)
		Ui.label(box, GamePreferences.ui("apps.bank.locked"), Rect2(18, 16, 310, 24), 17, Color("c22f2f"), 700)
		Ui.para(box, GamePreferences.ui("apps.bank.pinLocked", {"count": TRIES}), Vector2(18, 48), box.size.x - 36, 14, Color("6b3a3a"), 400, HORIZONTAL_ALIGNMENT_LEFT, 2)
	else:
		Ui.fill_button(node, GamePreferences.ui("apps.bank.faceLogin"), Rect2(20, 384, Ui.W - 40, 54), NAVY, _face)
		Ui.fill_button(node, GamePreferences.ui("apps.bank.pinLogin"), Rect2(20, 448, Ui.W - 40, 54), Color("eceff5"), _code, NAVY)
	var half := (Ui.W - 40) * 0.5
	Ui.text_button(node, GamePreferences.ui("apps.bank.cert"), Rect2(20, 514, half, 42), Ui.GRAY, func() -> void:
		os.alert.present(GamePreferences.ui("apps.bank.cert"), GamePreferences.ui("apps.bank.certMissing"), [[GamePreferences.ui("common.confirm"), Callable()]]), 14, 500)
	Ui.text_button(node, GamePreferences.ui("apps.bank.reset"), Rect2(20 + half, 514, half, 42), Ui.GRAY, func() -> void:
		os.alert.present(GamePreferences.ui("apps.bank.verify"), GamePreferences.ui("apps.bank.verifyNote"), [[GamePreferences.ui("common.confirm"), Callable()]]), 14, 500)
	Ui.panel(node, Rect2(20 + half, 527, 1, 16), Ui.LINE)
	var notice := Ui.touch(node, Rect2(20, 584, Ui.W - 40, 76), func() -> void: os.open_app("messages", {"thread": str(_pocket["text"])}), TouchArea.Feedback.SHADE)
	notice.shade_radius = 14.0
	Ui.panel(notice, Rect2(0, 0, Ui.W - 40, 76), Color("f4f5f8"), 14).show_behind_parent = true
	Ui.label(notice, GamePreferences.ui("apps.bank.textAlerts"), Rect2(18, 14, 280, 24), 15, Ui.INK, 600)
	Ui.label(notice, GamePreferences.ui("apps.bank.quietHours"), Rect2(18, 39, 300, 20), 13, Ui.GRAY)
	Ui.symbol(notice, "forward", Rect2(Ui.W - 72, 30, 16, 16), Color("b4b8c2"))
	Ui.para(node, GamePreferences.ui("apps.bank.callWarning", {"bank": _pocket["brand"]}), Vector2(24, 734), Ui.W - 48, 12, Color("a4a7b0"), 400, HORIZONTAL_ALIGNMENT_CENTER, 3)
	return node


## The phone looks at whoever is holding it, and it is not her.
func _face() -> void:
	if _faces >= 2:
		os.alert.present(GamePreferences.ui("apps.bank.faceUnavailable"), GamePreferences.ui("apps.bank.faceRetries"), [[GamePreferences.ui("common.confirm"), _code]])
		return
	var veil := TouchArea.new()
	veil.feedback = TouchArea.Feedback.NONE
	veil.size = Vector2(Ui.W, Ui.H)
	pages.back().add_child(veil)
	Ui.panel(veil, Rect2(0, 0, Ui.W, Ui.H), Color(0, 0, 0, 0.45))
	var sheet := Ui.panel(veil, Rect2(0, Ui.H, Ui.W, 400), Color.WHITE, 26)
	var ring := FaceRing.new()
	sheet.add_child(ring)
	ring.position = Vector2(Ui.W * 0.5 - 55, 44)
	ring.size = Vector2(110, 110)
	var head := Ui.label(sheet, GamePreferences.ui("apps.bank.faceChecking"), Rect2(0, 178, Ui.W, 28), 19, Ui.INK, 700, HORIZONTAL_ALIGNMENT_CENTER)
	var sub := Ui.label(sheet, GamePreferences.ui("apps.bank.faceLook"), Rect2(0, 208, Ui.W, 24), 14, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
	veil.modulate.a = 0.0
	var show := veil.create_tween()
	show.tween_property(veil, "modulate:a", 1.0, 0.2)
	show.parallel().tween_property(sheet, "position:y", Ui.H - 370.0, 0.4).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	show.tween_interval(1.5)
	show.tween_callback(func() -> void:
		_faces += 1
		ring.refused = true
		head.text = GamePreferences.ui("apps.bank.faceWrong")
		sub.text = GamePreferences.ui("apps.bank.ownerOnly", {"name": _pocket["login"]})
		os.sound.play("error", -12.0)
		GamePreferences.vibrate(120)
		Ui.fill_button(sheet, GamePreferences.ui("common.close"), Rect2(20, 268, 110, 52), Color("eceff5"), veil.queue_free, NAVY)
		Ui.fill_button(sheet, GamePreferences.ui("apps.bank.enterPin"), Rect2(140, 268, Ui.W - 160, 52), NAVY, func() -> void:
			veil.queue_free()
			_code()))


## Six digits on a pad that is shuffled every time. There is no right answer in the game, and the page says so early.
func _code() -> void:
	_digits = ""
	_judging = false
	var node := page(Color.WHITE)
	back_button(node, GamePreferences.ui("apps.bank.login"), NAVY)
	Ui.label(node, GamePreferences.ui("apps.bank.pinTitle"), Rect2(0, 164, Ui.W, 34), 24, Ui.INK, 700, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(node, GamePreferences.ui("apps.bank.pinDigits"), Rect2(0, 200, Ui.W, 24), 15, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
	_dots = Ui.blank(node, Rect2(Ui.W * 0.5 - 85, 262, 170, 20))
	_dots.draw.connect(func() -> void:
		for i in 6:
			_dots.draw_circle(Vector2(10 + i * 30, 10), 8.0, NAVY if i < _digits.length() else Color("dfe2ea"), true, -1.0, true))
	_said = Ui.para(node, "", Vector2(24, 306), Ui.W - 48, 14, Ui.RED, 500, HORIZONTAL_ALIGNMENT_CENTER, 3)
	_say()
	var pad := Ui.gradient(node, Rect2(0, 496, Ui.W, Ui.H - 496), Color("2c4a82"), DEEP)
	var faces: Array = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
	faces.shuffle()
	faces.insert(9, "clear")
	faces.append("backspace")
	for i in faces.size():
		var face: String = faces[i]
		var spot := Rect2((i % 3) * Ui.W / 3.0, 10 + (i / 3) * 74.0, Ui.W / 3.0, 74)
		var key := Ui.touch(pad, spot, _type.bind(face), TouchArea.Feedback.SHADE)
		key.commits_on_press = true
		key.shade_color = Color(1, 1, 1, 0.2)
		if face == "backspace":
			key.accessibility_name = GamePreferences.ui("apps.bank.keyActions.backspace")
			Ui.symbol(key, "delete", Rect2(spot.size * 0.5 - Vector2(14, 14), Vector2(28, 28)))
		else:
			Ui.label(key, GamePreferences.ui("apps.bank.keyActions.clear") if face == "clear" else face, Rect2(Vector2.ZERO, spot.size), 26 if face.length() == 1 else 15, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	push(node)


func _say() -> void:
	var missed: int = os.run.bank_tries
	_said.text = "" if missed == 0 else GamePreferences.ui("apps.bank.badPin", {"count": missed, "total": TRIES})


func _type(face: String) -> void:
	if _judging:
		return
	os.sound.key()
	match face:
		"clear":
			_digits = ""
		"backspace":
			_digits = _digits.left(-1)
		_:
			_digits += face
	_dots.queue_redraw()
	if _digits.length() == 6:
		_judging = true
		create_tween().tween_callback(_refuse).set_delay(0.5)


func _refuse() -> void:
	if pages.size() < 2:
		return
	os.run.bank_tries += 1
	os.sound.play("error", -12.0)
	GamePreferences.vibrate(120)
	_digits = ""
	_dots.queue_redraw()
	if os.run.bank_tries >= TRIES:
		os.alert.present(GamePreferences.ui("apps.bank.locked"), GamePreferences.ui("apps.bank.pinVisit", {"count": TRIES}), [[GamePreferences.ui("common.confirm"), func() -> void:
			var under := pages[0]
			pages[0] = _login()
			add_child(pages[0])
			move_child(pages[0], 0)
			under.queue_free()
			pop()]])
		return
	_say()
	var home := Ui.W * 0.5 - 85
	var shake := _dots.create_tween()
	for push_by: float in [16.0, -13.0, 9.0, -6.0, 3.0, 0.0]:
		shake.tween_property(_dots, "position:x", home + push_by, 0.055).set_trans(Tween.TRANS_SINE)
	shake.tween_callback(func() -> void: _judging = false)
