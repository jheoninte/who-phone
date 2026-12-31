class_name CuePresenter
extends Control
## Environmental captions are optional. Story speech stays readable even with audio off.

var _caption: Panel


func present(cue: Dictionary, text: String, bottom := -1.0) -> void:
	if text.is_empty() or (cue["category"] != "speech" and not GamePreferences.subtitles):
		return
	if is_instance_valid(_caption):
		_caption.hide()
		_caption.queue_free()

	var direction: String = cue["source_direction"]
	var distance: String = cue["distance"]
	var distant := distance == "far"
	var near := distance == "near"
	var points := 20 if GamePreferences.large_subtitles else 15
	var wide := minf(Ui.W - 52.0, maxf(130.0, Ui.measure(text, points, 500).x + 32.0))
	var x := (Ui.W - wide) * 0.5
	if direction == "door":
		x = Ui.W - wide - 22.0
	elif direction == "outside":
		x = 22.0

	_caption = Ui.panel(self, Rect2(x, 0, wide, 0), Color("171c25") if distant else Color("0d1016"), 16)
	var badge := GamePreferences.ui("cueDirection." + direction)
	if distant:
		badge += " · " + GamePreferences.ui("cueDirection.far")
	Ui.label(_caption, badge, Rect2(12, 4, wide - 24, 22), 12, Color("a6b9d0"), 600)
	var words := Ui.para(_caption, text, Vector2(12, 27), wide - 24, points,
		Color("d5dde8") if distant else Color.WHITE, 600 if near else 500)
	if distant:
		var italic := FontVariation.new()
		italic.base_font = Ui.font(500)
		italic.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-0.11, 1.0), Vector2.ZERO)
		words.add_theme_font_override("font", italic)
	_caption.size.y = words.size.y + 37.0
	var anchor := bottom if bottom > 0.0 else (169.0 if direction == "system" else 627.0)
	var y := maxf(57.0, anchor - _caption.size.y)
	_caption.position.y = y
	_caption.modulate.a = 0.0
	var motion := _caption.create_tween().set_trans(Tween.TRANS_SINE)
	if near and not GamePreferences.reduced_motion:
		_caption.position.x += 8.0 if direction == "door" else -8.0
		motion.tween_property(_caption, "position:x", x, 0.18)
		motion.parallel().tween_property(_caption, "modulate:a", 1.0, 0.18)
	else:
		motion.tween_property(_caption, "modulate:a", 1.0, 0.30)
	motion.tween_interval(cue["hold_ms"] / 1000.0)
	motion.tween_property(_caption, "modulate:a", 0.0, cue["fade_ms"] / 1000.0)
	motion.tween_callback(_caption.queue_free)


func presenting() -> bool:
	return is_instance_valid(_caption) and _caption.visible
