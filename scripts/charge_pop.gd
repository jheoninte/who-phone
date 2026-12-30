class_name ChargePop
extends Control
## The ring that fills for a moment when the phone starts charging.

const SIDE := 176.0

var _fill := 0.0:
	set(value):
		_fill = value
		queue_redraw()


static func show_on(parent: Control) -> void:
	Ui.clear(parent)
	var node := ChargePop.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.size = Vector2(SIDE, SIDE)
	node.position = Vector2((Ui.W - SIDE) * 0.5, 300)
	node.pivot_offset = node.size * 0.5
	parent.add_child(node)
	Ui.label(node, "%d%% 충전됨" % StoryClock.battery, Rect2(0, 108, SIDE, 26), 17, Color.WHITE, 600, HORIZONTAL_ALIGNMENT_CENTER)
	node.modulate.a = 0.0
	node.scale = Vector2.ONE * 0.82
	var show := node.create_tween().set_parallel().set_ease(Tween.EASE_OUT)
	show.tween_property(node, "modulate:a", 1.0, 0.2)
	show.tween_property(node, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK)
	show.tween_property(node, "_fill", StoryClock.battery / 100.0, 0.9).set_trans(Tween.TRANS_CUBIC)
	show.chain().tween_interval(1.0)
	show.chain().tween_property(node, "modulate:a", 0.0, 0.35)
	show.chain().tween_callback(node.queue_free)


## A lightning bolt that fills the rect.
static func bolt(rect: Rect2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for at: Vector2 in [Vector2(0.62, 0), Vector2(0.06, 0.58), Vector2(0.46, 0.58), Vector2(0.36, 1), Vector2(0.94, 0.4), Vector2(0.54, 0.4)]:
		points.append(rect.position + at * rect.size)
	return points


func _draw() -> void:
	var middle := size * 0.5
	draw_circle(middle, SIDE * 0.5, Color(0.05, 0.06, 0.07, 0.86), true, -1.0, true)
	draw_arc(middle, SIDE * 0.5 - 13, 0, TAU, 96, Color(1, 1, 1, 0.14), 9, true)
	if _fill > 0.0:
		draw_arc(middle, SIDE * 0.5 - 13, -PI / 2, -PI / 2 + TAU * _fill, 96, Ui.GREEN, 9, true)
	draw_colored_polygon(bolt(Rect2(middle.x - 17, 48, 34, 52)), Ui.GREEN)
