class_name DialPad
extends RefCounted


static func build(parent: Node, top: float, dark: bool, pressed: Callable) -> void:
	var keys := "123456789*0#"
	for i in keys.length():
		var digit := keys[i]
		var spot := Rect2(Ui.W * 0.5 - 37 + (i % 3 - 1) * 98, top + (i / 3) * 90, 74, 74)
		var key := Ui.touch(parent, spot, pressed.bind(digit), TouchArea.Feedback.SHADE)
		key.shade_radius = 37.0
		key.shade_color = Color(1, 1, 1, 0.35) if dark else Color(0, 0, 0, 0.2)
		Ui.panel(key, Rect2(0, 0, 74, 74), Color("333336") if dark else Color("e5e5ea"), 37).show_behind_parent = true
		var ink := Color.WHITE if dark else Ui.INK
		var letters: String = LockPad.LETTERS.get(digit, "")
		Ui.label(key, digit, Rect2(0, 5 if letters != "" else 0, 74, 54 if letters != "" else 74), 32, ink, 400, HORIZONTAL_ALIGNMENT_CENTER)
		if letters != "":
			Ui.label(key, letters, Rect2(0, 47, 74, 16), 10, ink, 600, HORIZONTAL_ALIGNMENT_CENTER)
