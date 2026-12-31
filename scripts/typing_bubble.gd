class_name TypingBubble
extends Control
## The grey bubble that breathes while someone is writing. Everything is drawn from one centre line,
## so the three dots stay level and evenly spaced at any size.

const EXTENT := Vector2(66, 38)
const DOT := 4.4
const GAP := 14.0
const CYCLE := 1.25
const QUIET := Color("b4b4ba")
const LOUD := Color("77777d")

var _age := 0.0


static func make(parent: Node, at: Vector2) -> TypingBubble:
	var node := TypingBubble.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = at
	node.size = EXTENT
	node.pivot_offset = Vector2(0, EXTENT.y)
	parent.add_child(node)
	return node


func appear() -> void:
	scale = Vector2.ONE * 0.4
	modulate.a = 0.0
	var show := create_tween().set_parallel().set_ease(Tween.EASE_OUT)
	show.tween_property(self, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_BACK)
	show.tween_property(self, "modulate:a", 1.0, 0.16)


## They stopped writing and nothing came.
func fade_out() -> void:
	var hide := create_tween().set_parallel().set_ease(Tween.EASE_IN)
	hide.tween_property(self, "scale", Vector2.ONE * 0.6, 0.26).set_trans(Tween.TRANS_CUBIC)
	hide.tween_property(self, "modulate:a", 0.0, 0.26)
	hide.chain().tween_callback(queue_free)


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()


func _draw() -> void:
	## Two small puffs instead of a tail: nothing has been said yet.
	draw_circle(Vector2(5.5, EXTENT.y - 4.5), 5.5, Ui.BUBBLE, true, -1.0, true)
	draw_circle(Vector2(-3.5, EXTENT.y + 2.0), 2.6, Ui.BUBBLE, true, -1.0, true)
	var round_box := Ui.box(Ui.BUBBLE, EXTENT.y * 0.5)
	round_box.anti_aliasing_size = 0.8
	draw_style_box(round_box, Rect2(Vector2.ZERO, EXTENT))
	var middle := EXTENT * 0.5
	for i in 3:
		var turn := fposmod(_age / CYCLE - i * 0.16, 1.0)
		var swell := pow(maxf(sin(turn * TAU), 0.0), 1.5)
		draw_circle(middle + Vector2((i - 1) * GAP, -swell * 1.6), DOT * lerpf(0.88, 1.08, swell), QUIET.lerp(LOUD, swell), true, -1.0, true)
