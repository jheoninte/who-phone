class_name Pan
extends TouchArea
## Finger scrolling with inertia, rubber band and optional paging.

signal moved(offset: float)
signal settled(page: int)

var content: Control
var horizontal := false
var page_length := 0.0
var extent := 0.0
var offset := 0.0
var velocity := 0.0

var _held := false
var _target := -1.0
var _bar := 0.0


func _init() -> void:
	super()
	feedback = Feedback.NONE
	clip_contents = true
	claims = Claims.VERTICAL
	content = Control.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(content)


static func make(parent: Node, rect: Rect2, sideways := false, page := 0.0) -> Pan:
	var pan := Pan.new()
	pan.horizontal = sideways
	pan.page_length = page
	if sideways:
		pan.claims = Claims.HORIZONTAL
	parent.add_child(pan)
	pan.position = rect.position
	pan.size = rect.size
	pan.content.size = rect.size
	return pan


func span() -> float:
	return size.x if horizontal else size.y


func limit() -> float:
	return maxf(extent - span(), 0.0)


func set_extent(value: float) -> void:
	extent = value
	if horizontal:
		content.size = Vector2(value, size.y)
	else:
		content.size = Vector2(size.x, value)
	if not _held and _target < 0.0:
		_set_offset(clampf(offset, 0.0, limit()))


## Also true while it is still gliding there, so a second change does not leave the last line hidden.
func at_end() -> bool:
	return maxf(offset, _target) >= limit() - 4.0


func jump_to(value: float) -> void:
	velocity = 0.0
	_target = -1.0
	_set_offset(value)


func glide_to(value: float) -> void:
	velocity = 0.0
	_target = clampf(value, 0.0, limit())
	set_process(true)


func to_end(animated: bool) -> void:
	if animated:
		glide_to(limit())
	else:
		jump_to(limit())


func page() -> int:
	return int(roundf(offset / maxf(page_length, 1.0)))


func press(_pos: Vector2) -> void:
	velocity = 0.0


func drag_begin(_pos: Vector2) -> void:
	_held = true
	_target = -1.0
	_bar = 1.0


func drag(_total: Vector2, step: Vector2) -> void:
	var move := step.x if horizontal else step.y
	if offset < 0.0 or offset > limit():
		move *= 0.42
	_set_offset(offset - move)


func drag_end(_total: Vector2, speed: Vector2) -> void:
	_held = false
	velocity = -(speed.x if horizontal else speed.y)
	if page_length > 0.0:
		var goal := roundf((offset + clampf(velocity * 0.22, -page_length * 0.6, page_length * 0.6)) / page_length)
		glide_to(goal * page_length)
	set_process(true)


func wheel(amount: float) -> void:
	if page_length > 0.0:
		return
	_target = -1.0
	velocity = 0.0
	_bar = 1.0
	_set_offset(clampf(offset + amount, 0.0, limit()))
	set_process(true)


func _process(delta: float) -> void:
	var before := _bar
	if _held:
		return
	if _target >= 0.0:
		_set_offset(lerpf(offset, _target, 1.0 - exp(-13.0 * delta)))
		if absf(offset - _target) < 0.4:
			_set_offset(_target)
			_target = -1.0
			settled.emit(page())
	elif offset < 0.0 or offset > limit():
		var edge := clampf(offset, 0.0, limit())
		velocity *= exp(-18.0 * delta)
		_set_offset(lerpf(offset + velocity * delta, edge, 1.0 - exp(-11.0 * delta)))
		if absf(offset - edge) < 0.4 and absf(velocity) < 20.0:
			_set_offset(edge)
			velocity = 0.0
	elif absf(velocity) > 6.0:
		_set_offset(offset + velocity * delta)
		velocity *= exp(-2.4 * delta)
	else:
		velocity = 0.0
		_bar = maxf(_bar - delta * 2.0, 0.0)
		if _bar <= 0.0:
			set_process(false)
	if before != _bar:
		queue_redraw()


func _set_offset(value: float) -> void:
	offset = value
	if horizontal:
		content.position.x = -value
	else:
		content.position.y = -value
	moved.emit(value)
	queue_redraw()
