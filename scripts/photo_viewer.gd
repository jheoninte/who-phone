class_name PhotoViewer
extends TouchArea
## Full-screen photos: swipe between them, double tap to zoom, pull down to close.

signal pulled(distance: float)
signal let_go(distance: float, speed: float)

const SHOT := Rect2(0, 108, 390, 520)


## One photo in the viewer. Double tap zooms; while zoomed a drag moves the photo.
class Slot:
	extends TouchArea

	signal single
	signal zoom_changed(on: bool)
	var scene: PhotoScene
	var zoomed := false
	var _last := 0

	func _init() -> void:
		super()
		feedback = Feedback.NONE
		tapped_at.connect(_on_tap)

	func _on_tap(pos: Vector2) -> void:
		var now := Time.get_ticks_msec()
		if now - _last < 320:
			_last = 0
			_zoom(pos)
			return
		_last = now
		await get_tree().create_timer(0.3).timeout
		if _last == now:
			single.emit()

	func _zoom(pos: Vector2) -> void:
		zoomed = not zoomed
		zoom_changed.emit(zoomed)
		claims = Claims.BOTH if zoomed else Claims.NONE
		var goal := SHOT
		if zoomed:
			var grown := SHOT.size * 2.4
			goal = _fit(Rect2(pos - (pos - SHOT.position) * 2.4, grown))
		var move := create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		move.tween_property(scene, "position", goal.position, 0.32)
		move.tween_property(scene, "size", goal.size, 0.32)

	func drag(_total: Vector2, step: Vector2) -> void:
		scene.position = _fit(Rect2(scene.position + step, scene.size)).position

	func _fit(rect: Rect2) -> Rect2:
		rect.position.x = clampf(rect.position.x, size.x - rect.size.x, 0.0)
		rect.position.y = clampf(rect.position.y, size.y - rect.size.y, 0.0)
		return rect


func drag(total: Vector2, _step: Vector2) -> void:
	pulled.emit(maxf(total.y, 0.0))


func drag_end(total: Vector2, velocity: Vector2) -> void:
	let_go.emit(total.y, velocity.y)


## Opens on top of the app's current page. Photo keys: place, taken, caption, file, scene, id, and camera when another phone took it.
static func open(app: AppView, photos: Array, start: int, from: Rect2) -> void:
	app._finish_slide()
	var node := PhotoViewer.new()
	node.feedback = TouchArea.Feedback.NONE
	node.claims = TouchArea.Claims.VERTICAL
	node.size = Vector2(Ui.W, Ui.H)
	var paper := Ui.panel(node, Rect2(0, 0, Ui.W, Ui.H), Color.WHITE)
	var pan := Pan.make(node, Rect2(0, 0, Ui.W, Ui.H), true, Ui.W + 16.0)
	pan.set_extent(photos.size() * (Ui.W + 16.0) - 16.0)
	var chrome := Ui.layer(node)
	var place := Ui.label(chrome, "", Rect2(90, 54, Ui.W - 180, 24), 15, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	var date := Ui.label(chrome, "", Rect2(90, 76, Ui.W - 180, 20), 12, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_CENTER)
	var caption := Ui.para(chrome, "", Vector2(20, 644), Ui.W - 40, 16, Ui.INK)
	var facts := Ui.label(chrome, "", Rect2(20, 706, Ui.W - 40, 22), 13, Ui.GRAY)
	Ui.panel(chrome, Rect2(20, 700, Ui.W - 40, 0.7), Ui.LINE)
	var show := func(index: int) -> void:
		var photo: Dictionary = photos[clampi(index, 0, photos.size() - 1)]
		place.text = photo["place"]
		date.text = photo["taken"]
		caption.text = photo["caption"]
		facts.text = "%s  ·  %s  ·  12MP" % [photo["file"], photo.get("camera", "iPhone 15")]
		app.os.director.photo_seen(photo["id"])
	var dim := func(dark: bool) -> void:
		node.set_meta("dark", dark)
		var fade := node.create_tween().set_parallel()
		fade.tween_property(paper, "self_modulate", Color.BLACK if dark else Color.WHITE, 0.2)
		fade.tween_property(chrome, "modulate:a", 0.0 if dark else 1.0, 0.2)
		chrome.visible = true
		fade.chain().tween_callback(func() -> void: chrome.visible = not dark)
	for i in photos.size():
		var slot := Slot.new()
		pan.content.add_child(slot)
		slot.position.x = i * (Ui.W + 16.0)
		slot.size = Vector2(Ui.W, Ui.H)
		slot.clip_contents = true
		slot.scene = PhotoScene.make(slot, photos[i]["scene"], SHOT)
		slot.single.connect(func() -> void: dim.call(not bool(node.get_meta("dark", false))))
		slot.zoom_changed.connect(dim)
	pan.settled.connect(show)
	pan.jump_to(start * pan.page_length)
	show.call(start)
	app.back_button(chrome, "뒤로")
	var close := func(speed: float) -> void:
		app.pages.pop_back()
		app.pages.back().position.x = 0.0
		app.pages.back().modulate = Color.WHITE
		app.page_popped()
		var gone := node.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		gone.tween_property(node, "modulate:a", 0.0, 0.22)
		gone.tween_property(pan, "position:y", pan.position.y + 80.0 + speed * 0.05, 0.22)
		gone.chain().tween_callback(node.queue_free)
	node.pulled.connect(func(distance: float) -> void:
		var near := clampf(distance / 420.0, 0.0, 1.0)
		pan.pivot_offset = SHOT.get_center()
		pan.position.y = distance
		pan.scale = Vector2.ONE * lerpf(1.0, 0.6, near)
		paper.modulate.a = 1.0 - near
		chrome.modulate.a = 1.0 - near * 3.0)
	node.let_go.connect(func(distance: float, speed: float) -> void:
		if distance > 110.0 or speed > 500.0:
			close.call(speed)
			return
		var back := node.create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		back.tween_property(pan, "position:y", 0.0, 0.3)
		back.tween_property(pan, "scale", Vector2.ONE, 0.3)
		back.tween_property(paper, "modulate:a", 1.0, 0.3)
		back.tween_property(chrome, "modulate:a", 1.0, 0.3))
	app.add_child(node)
	app.pages.append(node)
	_grow(node, paper, chrome, pan, photos[start]["scene"], from)


## The tapped thumbnail grows into place, then hands over to the real page.
static func _grow(node: Control, paper: Control, chrome: Control, pan: Control, scene: String, from: Rect2) -> void:
	paper.modulate.a = 0.0
	chrome.modulate.a = 0.0
	pan.visible = false
	var ghost := PhotoScene.make(node, scene, from)
	var grow := node.create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	grow.tween_property(ghost, "position", SHOT.position, 0.36)
	grow.tween_property(ghost, "size", SHOT.size, 0.36)
	grow.tween_property(paper, "modulate:a", 1.0, 0.25)
	grow.tween_property(chrome, "modulate:a", 1.0, 0.36)
	grow.chain().tween_callback(func() -> void:
		pan.visible = true
		ghost.queue_free())
