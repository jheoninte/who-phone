class_name AlertBox
extends TouchArea

const WIDTH := 290.0


func setup() -> void:
	feedback = Feedback.NONE
	visible = false
	size = Vector2(Ui.W, Ui.H)


## buttons: [[text, Callable, symbol after the text (optional)], …]. Two short buttons sit side by side, more stack.
func present(title: String, body: String, buttons: Array) -> void:
	Ui.clear(self)
	Ui.panel(self, Rect2(0, 0, Ui.W, Ui.H), Color(0, 0, 0, 0.4))
	var card := Ui.blank(self, Rect2((Ui.W - WIDTH) * 0.5, 0, WIDTH, 10))
	var back := Ui.panel(card, Rect2(0, 0, WIDTH, 10), Color("f4f4f6"), 16)
	Ui.label(card, title, Rect2(16, 18, WIDTH - 32, 26), 17, Ui.INK, 700, HORIZONTAL_ALIGNMENT_CENTER)
	var text := Ui.para(card, body, Vector2(20, 46), WIDTH - 40, 14, Color("3c3c43"), 400, HORIZONTAL_ALIGNMENT_CENTER, 2)
	var y := 46.0 + text.size.y + 18.0
	var wide := buttons.size() == 2
	for i in buttons.size():
		var spot := Rect2(WIDTH * 0.5 * i, y, WIDTH * 0.5, 46) if wide else Rect2(0, y + i * 46, WIDTH, 46)
		Ui.panel(card, Rect2(spot.position, Vector2(spot.size.x, 0.7)), Ui.LINE)
		if wide and i == 1:
			Ui.panel(card, Rect2(spot.position, Vector2(0.7, 46)), Ui.LINE)
		var action: Callable = buttons[i][1]
		var face := Ui.text_button(card, buttons[i][0], spot, Ui.BLUE, func() -> void:
			visible = false
			if action.is_valid():
				action.call(), 17, 600 if i == buttons.size() - 1 else 400)
		if buttons[i].size() > 2 and buttons[i][2] != "":
			var side := spot.size.x * 0.5 + Ui.measure(buttons[i][0], 17, 400).x * 0.5 + 8.0
			Ui.symbol(face, buttons[i][2], Rect2(side, 12, 22, 22), Ui.BLUE)
	y += 46.0 if wide else buttons.size() * 46.0
	back.size.y = y
	card.size.y = y
	card.position.y = (Ui.H - y) * 0.5
	card.pivot_offset = card.size * 0.5
	visible = true
	modulate.a = 0.0
	card.scale = Vector2.ONE * 1.14
	var show := create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	show.tween_property(self, "modulate:a", 1.0, 0.18)
	show.tween_property(card, "scale", Vector2.ONE, 0.28)


## Where the last button is, for a finger that is not the player's.
func last_button() -> float:
	var card: Control = get_child(1)
	return card.position.y + card.size.y - 23.0
