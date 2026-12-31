class_name ScreenCrackOverlay
extends Control
## Hairlines are attached to the glass, in screen-relative coordinates.

const NONE := "none"
const CORNER_HAIRLINE := "corner_hairline_bl"
const CORNER_LINES := [
	[Vector2(0.020, 0.940), Vector2(0.017, 0.919), Vector2(0.028, 0.892), Vector2(0.044, 0.866), Vector2(0.052, 0.836), Vector2(0.059, 0.806)],
	[Vector2(0.020, 0.940), Vector2(0.038, 0.934), Vector2(0.061, 0.917), Vector2(0.076, 0.900), Vector2(0.091, 0.878), Vector2(0.106, 0.851)],
	[Vector2(0.020, 0.940), Vector2(0.039, 0.952), Vector2(0.073, 0.955), Vector2(0.109, 0.970), Vector2(0.141, 0.971), Vector2(0.179, 0.988)],
	[Vector2(0.020, 0.940), Vector2(0.012, 0.954), Vector2(0.018, 0.974), Vector2(0.035, 0.987)],
	[Vector2(0.044, 0.866), Vector2(0.035, 0.880), Vector2(0.012, 0.886)],
	[Vector2(0.061, 0.917), Vector2(0.066, 0.933), Vector2(0.090, 0.942)],
	[Vector2(0.073, 0.955), Vector2(0.061, 0.969), Vector2(0.061, 0.982)],
]

const MODES := {
	"bright_app": Vector2(0.08, 0.06),
	"dark_screen": Vector2(0.14, 0.28),
	"screen_off": Vector2(0.05, 0.16),
}

var preset := NONE
var visual_mode := ""

var _tint := Vector2.ZERO:
	set(value):
		_tint = value
		queue_redraw()
var _glint := 0.0:
	set(value):
		_glint = value
		queue_redraw()
var _fade: Tween
var _pulse: Tween


static func mount(parent: Control, visual: Dictionary, rect: Rect2, mode := "bright_app", corner_radius := 0.0) -> ScreenCrackOverlay:
	var overlay := ScreenCrackOverlay.new()
	overlay.name = "ScreenCrackOverlay"
	overlay.preset = str(visual.get("screenCrackPreset", NONE))
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.position = rect.position
	overlay.size = rect.size
	overlay.visible = overlay.enabled()
	if overlay.enabled() and corner_radius > 0.0:
		var mask := Ui.panel(parent, rect, Color.WHITE, corner_radius)
		mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		mask.add_child(overlay)
		overlay.position = Vector2.ZERO
	else:
		parent.add_child(overlay)
	overlay.set_visual_mode(mode)
	return overlay


func enabled() -> bool:
	return preset == CORNER_HAIRLINE


func set_visual_mode(mode: String) -> void:
	if not enabled() or visual_mode == mode:
		return
	var target: Vector2 = MODES.get(mode, MODES["bright_app"])
	if visual_mode.is_empty():
		_tint = target
	else:
		if _fade:
			_fade.kill()
		_fade = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_fade.tween_property(self, "_tint", target, 0.45 if GamePreferences.reduced_motion else 0.25)
	visual_mode = mode


func pulse_glint(intensity := 1.0) -> void:
	if not enabled() or not is_visible_in_tree() or (_pulse and _pulse.is_running()):
		return
	_pulse = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var reduced := GamePreferences.reduced_motion
	_pulse.tween_property(self, "_glint", (0.045 if reduced else 0.18) * clampf(intensity, 0.0, 1.0), 0.32 if reduced else 0.16)
	_pulse.tween_property(self, "_glint", 0.0, 0.58 if reduced else 0.42)


func _draw() -> void:
	if not enabled():
		return
	var scale_by := size.x / Ui.W
	var width := maxf(0.62, scale_by * 0.8)
	var offset := Vector2(0.66, -0.42) * scale_by
	for i in CORNER_LINES.size():
		var shadow := PackedVector2Array()
		var shine := PackedVector2Array()
		for point: Vector2 in CORNER_LINES[i]:
			shadow.append(point * size)
			shine.append(point * size + offset)
		var weight := 1.0 if i < 4 else 0.55
		draw_polyline(shadow, Color(0.10, 0.13, 0.19, _tint.x * weight), width, true)
		draw_polyline(shine, Color(0.86, 0.92, 1.0, (_tint.y + _glint) * weight), width, true)
