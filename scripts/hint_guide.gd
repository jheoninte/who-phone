class_name HintGuide
extends Control
## Notices a player who is stuck and points at the clock, where the hints are.
## Stuck means nothing new has been opened, answered or received for a while. Tapping around does not count.

## Seconds without progress before the first guide, then before each one after it.
const FIRST := 60.0
const AGAIN := 90.0
const STAYS := 12.0
const TEXT := "막히셨나요?\n이 시계를 길게 누르면 힌트를 볼 수 있습니다."

var os: PhoneShell

var _still := 0.0
var _limit := FIRST
var _mark := ""
var _shown_for := 0.0
var _body: Control


func setup(shell: PhoneShell) -> void:
	os = shell
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(Ui.W, Ui.H)


func showing() -> bool:
	return _body != null


func hide_guide() -> void:
	if _body == null:
		return
	var gone := _body
	_body = null
	_still = 0.0
	for area in gone.find_children("*", "TouchArea", true, false):
		area.tappable = false
	var fade := gone.create_tween()
	fade.tween_property(gone, "modulate:a", 0.0, 0.2)
	fade.tween_callback(gone.queue_free)


func _process(delta: float) -> void:
	if _busy():
		hide_guide()
		return
	var mark := os.run.progress_mark() + str(os.locked)
	if mark != _mark:
		_mark = mark
		_still = 0.0
		_limit = FIRST
		hide_guide()
		return
	if showing():
		_shown_for += delta
		if _shown_for >= STAYS:
			hide_guide()
		return
	## Something is on its way, so the player is waiting, not stuck.
	if not os.run.beats.is_empty():
		_still = 0.0
		return
	_still += delta
	if _still >= _limit and os.can_guide():
		_limit = AGAIN
		_show()


## Watching, talking or reading a card. The wait starts over afterwards.
func _busy() -> bool:
	return os.run.is_over() or os.phone_call.visible or os.ending.visible or os.alert.visible or os.hint_ad.visible


func _show() -> void:
	_shown_for = 0.0
	Analytics.track("hint_guide", CaseFile.current.id)
	_body = Ui.blank(self, Rect2(0, 0, Ui.W, Ui.H))
	var ring := Panel.new()
	var line := Ui.box(Color.TRANSPARENT, 16)
	line.border_color = Ui.BLUE
	line.set_border_width_all(3)
	ring.add_theme_stylebox_override("panel", line)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.add_child(ring)
	ring.position = Vector2(29, 12)
	ring.size = Vector2(74, 34)
	var tip := Polygon2D.new()
	tip.color = Ui.BLUE
	tip.polygon = PackedVector2Array([Vector2(56, 63), Vector2(66, 51), Vector2(76, 63)])
	_body.add_child(tip)
	var card := Ui.touch(_body, Rect2(14, 62, 314, 66), hide_guide, TouchArea.Feedback.NONE)
	Ui.panel(card, Rect2(Vector2.ZERO, card.size), Ui.BLUE, 16)
	var text := TEXT
	if CaseFile.current is AddresseeCase:
		text = (CaseFile.current as AddresseeCase).pilot_text("clock_guide", TEXT)
	Ui.para(card, text, Vector2(14, 12), card.size.x - 20, 14, Color.WHITE, 600)
	_body.modulate.a = 0.0
	create_tween().tween_property(_body, "modulate:a", 1.0, 0.25)
	var beat := ring.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	beat.tween_property(ring, "modulate:a", 0.25, 0.6)
	beat.tween_property(ring, "modulate:a", 1.0, 0.6)
