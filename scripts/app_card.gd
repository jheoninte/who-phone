class_name AppCard
extends TouchArea
## Frames a running app so it can grow from its icon, follow a finger, or sit in the switcher.

signal thrown

const FULL := Rect2(0, 0, Ui.W, Ui.H)

var view: AppView
var app_id := ""
var frame := FULL:
	set(value):
		frame = value
		_apply()
var radius := 0.0:
	set(value):
		radius = value
		_apply()
var icon_mix := 0.0:
	set(value):
		icon_mix = value
		_apply()

var _mask: Panel
var _style: StyleBoxFlat
var _icon: TextureRect
var _motion: Tween
var _fade: Tween


static func make(parent: Node, id: String, app: AppView, shell: PhoneShell) -> AppCard:
	var card := AppCard.new()
	card.app_id = id
	card.view = app
	card.feedback = Feedback.NONE
	card._style = Ui.box(Color.WHITE, 0)
	card._mask = Panel.new()
	card._mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card._mask.add_theme_stylebox_override("panel", card._style)
	card.add_child(card._mask)
	parent.add_child(card)
	card._mask.add_child(app)
	app.setup(shell)
	card._icon = Ui.image(card, HomeScreen.icon_asset(id), Rect2(0, 0, 10, 10))
	card._apply()
	return card


func fly(to: Rect2, to_radius: float, to_mix: float, seconds: float, done := Callable()) -> void:
	if _motion:
		_motion.kill()
	if _fade:
		_fade.kill()
	modulate.a = 1.0
	_motion = create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_motion.tween_property(self, "frame", to, seconds)
	_motion.tween_property(self, "radius", to_radius, seconds)
	_motion.tween_property(self, "icon_mix", to_mix, seconds * (0.45 if to_mix < 0.5 else 0.8))
	if done.is_valid():
		_motion.chain().tween_callback(done)


## Used when the icon is on another home page. The next flight brings the card back at once.
func fade_out() -> void:
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 0.0, 0.25)


func hold() -> void:
	if _motion:
		_motion.kill()


func drag(total: Vector2, step: Vector2) -> void:
	hold()
	var up := total.y < 0.0
	frame = Rect2(frame.position + Vector2(0, step.y if up else step.y * 0.2), frame.size)


func drag_end(total: Vector2, velocity: Vector2) -> void:
	if total.y < -170.0 or velocity.y < -650.0:
		thrown.emit()
	else:
		cancel()
		tapped_at.emit(Vector2(-1, -1))


func _apply() -> void:
	if _mask == null:
		return
	position = frame.position
	size = frame.size
	_mask.size = frame.size
	var whole := frame.is_equal_approx(FULL) and radius <= 0.0
	_mask.clip_children = CanvasItem.CLIP_CHILDREN_DISABLED if whole else CanvasItem.CLIP_CHILDREN_AND_DRAW
	_style.set_corner_radius_all(int(radius))
	view.scale = Vector2.ONE * (frame.size.x / Ui.W)
	if _icon:
		_icon.visible = icon_mix > 0.01
		_icon.modulate.a = icon_mix
		_icon.size = frame.size
