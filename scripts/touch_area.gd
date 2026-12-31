class_name TouchArea
extends Control
## One finger target. PhoneShell hit-tests these itself, so a swipe that starts on a
## button still scrolls the list and the button never fires.

signal tapped
signal tapped_at(pos: Vector2)
## How much two fingers have spread since they came down. 1 means not at all.
signal pinched(spread: float)

enum Claims { NONE, HORIZONTAL, VERTICAL, BOTH }
enum Feedback { NONE, FADE, SHADE }

var claims := Claims.NONE
var tappable := true
var sealed := false
## Two fingers on this target belong to it instead of to the page.
var pinchable := false
var feedback := Feedback.FADE
## Passcode keys take the digit on touch-down and keep it if the finger drifts.
var commits_on_press := false
var shade_radius := 0.0
var shade_color := Color(0, 0, 0, 0.09)
## Drawn highlight. Empty uses the whole target, so a larger hit box can keep a round key.
var shade_box := Rect2()

var _shade := 0.0:
	set(value):
		_shade = value
		queue_redraw()
var _feel: Tween
var _spread := 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func wants(move: Vector2) -> bool:
	match claims:
		Claims.HORIZONTAL:
			return absf(move.x) > absf(move.y)
		Claims.VERTICAL:
			return absf(move.y) >= absf(move.x)
		Claims.BOTH:
			return true
	return false


func press(_pos: Vector2) -> void:
	_feel_to(1.0, 0.0 if commits_on_press else 0.04)


func cancel() -> void:
	_feel_to(0.0, 0.12 if commits_on_press else 0.18)


func commit(pos: Vector2) -> void:
	tapped_at.emit(pos)
	tapped.emit()


func tap(pos: Vector2) -> void:
	_feel_to(0.0, 0.16 if commits_on_press else 0.28)
	if commits_on_press:
		return
	commit(pos)


func drag_begin(_pos: Vector2) -> void:
	pass


func drag(_total: Vector2, _step: Vector2) -> void:
	pass


func drag_end(_total: Vector2, _velocity: Vector2) -> void:
	pass


func pinch_begin() -> void:
	_spread = 1.0
	pinched.emit(1.0)


## focus is the point between the fingers in this target's own space, last is where it was before.
func pinch_move(_focus: Vector2, _last: Vector2, factor: float) -> void:
	_spread *= factor
	pinched.emit(_spread)


func pinch_end() -> void:
	pass


func _feel_to(value: float, seconds: float) -> void:
	if feedback == Feedback.NONE or not is_inside_tree():
		return
	if _feel:
		_feel.kill()
		_feel = null
	if feedback == Feedback.SHADE and seconds <= 0.0:
		_shade = value
		return
	_feel = create_tween()
	if feedback == Feedback.FADE:
		_feel.tween_property(self, "modulate:a", lerpf(1.0, 0.35, value), seconds)
	else:
		_feel.tween_property(self, "_shade", value, seconds)


func _draw() -> void:
	if _shade > 0.0:
		var tone := shade_color
		tone.a *= _shade
		var box := shade_box if shade_box.size.x > 0.0 else Rect2(Vector2.ZERO, size)
		draw_style_box(Ui.box(tone, shade_radius), box)


## Deepest target first, then every target that contains it.
static func chain_at(node: Control, global_pos: Vector2) -> Array[TouchArea]:
	var found: Array[TouchArea] = []
	if not node.visible:
		return found
	var local := node.get_global_transform().affine_inverse() * global_pos
	var inside := Rect2(Vector2.ZERO, node.size).has_point(local)
	if node.clip_contents and not inside:
		return found
	var target := node as TouchArea
	if target == null or not target.sealed:
		for i in range(node.get_child_count() - 1, -1, -1):
			var child := node.get_child(i) as Control
			if child:
				found = chain_at(child, global_pos)
				if not found.is_empty():
					break
	if target and inside:
		found.append(target)
	return found
