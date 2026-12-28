class_name EndingScreen
extends TouchArea

var _stack: Control


func setup() -> void:
	feedback = Feedback.NONE
	visible = false
	size = Vector2(Ui.W, Ui.H)
	Ui.panel(self, Rect2(0, 0, Ui.W, Ui.H), Color("08090d"))
	_stack = Ui.layer(self)


func present(card: Dictionary, action_text: String, action: Callable, can_restart := false) -> void:
	Ui.clear(_stack)
	visible = true
	modulate.a = 0.0
	var show := create_tween()
	show.tween_property(self, "modulate:a", 1.0, 1.1)
	var y := 196.0
	var title := Ui.label(_stack, card["title"], Rect2(32, y, Ui.W - 64, 46), 32, Color.WHITE, 600)
	_reveal(show, title)
	y += 66.0
	for part in str(card["body"]).split("\n\n"):
		var text := Ui.para(_stack, part, Vector2(32, y), Ui.W - 64, 17, Color(0.86, 0.88, 0.93), 400, HORIZONTAL_ALIGNMENT_LEFT, 5)
		_reveal(show, text)
		y += text.size.y + 20.0
	var go := Ui.fill_button(_stack, action_text, Rect2(32, 676, Ui.W - 64, 52), Color(1, 1, 1, 0.16), func() -> void: _dismiss(action))
	_reveal(show, go)
	if can_restart:
		_reveal(show, Ui.text_button(_stack, "처음부터 다시", Rect2(32, 738, Ui.W - 64, 44), Color(1, 1, 1, 0.7), PhoneShell.restart.bind(get_tree()), 16))


func _reveal(show: Tween, node: Control) -> void:
	node.modulate.a = 0.0
	show.tween_property(node, "modulate:a", 1.0, 0.7)


func _dismiss(action: Callable) -> void:
	action.call()
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.5)
	fade.tween_callback(func() -> void: visible = false)
