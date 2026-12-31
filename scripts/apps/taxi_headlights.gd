class_name TaxiHeadlights
extends Control

signal finished

const SECONDS := 4.2
const SCENE_TOP := 112.0
const SCENE_SIZE := Vector2(390, 520)

class BeamHold extends TouchArea:
	signal held_changed(on: bool)

	func press(pos: Vector2) -> void:
		super(pos)
		held_changed.emit(true)

	func tap(pos: Vector2) -> void:
		super(pos)
		held_changed.emit(false)

	func cancel() -> void:
		super()
		held_changed.emit(false)


var _run: TaxiRun
var _plate: PhotoScene
var _silhouette: Control
var _sign: Label
var _button: BeamHold
var _held := false


func setup(run: TaxiRun) -> void:
	_run = run
	size = Vector2(Ui.W, Ui.H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Ui.panel(self, Rect2(Vector2.ZERO, size), Color("101319"))
	_plate = PhotoScene.make(self, "taxi_police_morning", Rect2(Vector2(0, SCENE_TOP), SCENE_SIZE))
	_silhouette = Ui.blank(self, Rect2(Vector2(0, SCENE_TOP), SCENE_SIZE))
	_silhouette.draw.connect(_draw_walker)
	_sign = Ui.label(self, "", Rect2(22, 652, Ui.W - 44, 32), 16, Color("e5dfcf"), 500, HORIZONTAL_ALIGNMENT_CENTER)
	_button = BeamHold.new()
	_button.position = Vector2(32, 715)
	_button.size = Vector2(Ui.W - 64, 54)
	_button.feedback = TouchArea.Feedback.SHADE
	add_child(_button)
	Ui.panel(_button, Rect2(Vector2.ZERO, _button.size), Color("d9ba78"), 14)
	Ui.label(_button, GamePreferences.ui("case5Special.headlightsHold"), Rect2(Vector2.ZERO, _button.size), 18, Color("22201a"), 700, HORIZONTAL_ALIGNMENT_CENTER)
	_button.held_changed.connect(_hold)
	_hold(false)


func _hold(on: bool) -> void:
	if on and not _held and _run.headlights_progress < 1.0:
		GamePreferences.vibrate(15)
	_held = on and _run.headlights_progress < 1.0
	_plate.gain = 1.08 if _held else 0.63
	_sign.text = "지안이 불빛을 따라 걷습니다." if _held else "손을 떼자 지안이 돌아봅니다." if _run.headlights_progress > 0.0 else "문 안으로 들어갈 때까지 눌러 주세요."


func _process(delta: float) -> void:
	if not _held:
		return
	_run.headlights_progress = minf(1.0, _run.headlights_progress + delta / SECONDS)
	_silhouette.queue_redraw()
	if _run.headlights_progress >= 1.0:
		_hold(false)
		_button.visible = false
		_sign.text = "지안이 문 안으로 들어갔습니다."
		create_tween().tween_callback(finished.emit).set_delay(1.2)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_SPACE and not event.echo and _button.visible:
		_hold(event.pressed)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT] and _held:
		_hold(false)


func _draw_walker() -> void:
	var t := _run.headlights_progress
	if t >= 1.0:
		return
	var feet := Vector2(275, 367).lerp(Vector2(153, 292), t)
	var scale_at := lerpf(1.0, 0.50, t)
	var stride := sin(t * TAU * 6.0) * 7.0 if _held else 0.0
	var ink := Color(0.07, 0.075, 0.09, clampf((1.0 - t) * 7.0, 0.0, 0.93))
	_silhouette.draw_set_transform(feet, 0.0, Vector2.ONE * scale_at)
	_silhouette.draw_circle(Vector2(0, -58), 7.2, ink, true, -1, true)
	_silhouette.draw_colored_polygon(PackedVector2Array([Vector2(-7, -51), Vector2(7, -51), Vector2(12, -25),
		Vector2(8, -16), Vector2(-9, -16), Vector2(-12, -29)]), ink)
	_silhouette.draw_line(Vector2(-5, -19), Vector2(-5 + stride, 0), ink, 6.5, true)
	_silhouette.draw_line(Vector2(5, -19), Vector2(5 - stride, -1), ink, 6.5, true)
	_silhouette.draw_set_transform(Vector2.ZERO)
