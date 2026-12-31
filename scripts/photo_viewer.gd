class_name PhotoViewer
extends TouchArea
## Full-screen photos: swipe between them, spread two fingers or double tap to zoom, pull down to close.
## Only the place and the time stay on screen, as in a real photo app. The rest waits behind the ⓘ button.

signal pulled(distance: float)
signal let_go(distance: float, speed: float)

const SHOT := Rect2(0, 108, 390, 520)
const THUMB := Vector2(32, 44)
const THUMB_STEP := 35.0


## One photo in the viewer. Two fingers or a double tap zoom it; while zoomed a drag moves the photo.
class Slot:
	extends TouchArea

	signal single
	signal zoom_changed(on: bool)
	## 0 while the photo fills its place, up to 1 as two fingers squeeze it smaller.
	signal squeezed(amount: float)
	signal dropped

	const MOST := 4.0

	var scene: PhotoScene
	var zoom := 1.0
	var zoomed := false
	## What the fingers ask for. The photo resists past its limits.
	var _wish := 1.0
	var _last := 0
	var _glide: Tween

	func _init() -> void:
		super()
		feedback = Feedback.NONE
		pinchable = true
		tapped_at.connect(_on_tap)

	func _on_tap(pos: Vector2) -> void:
		var now := Time.get_ticks_msec()
		if now - _last < 320:
			_last = 0
			_settle(1.0, SHOT.position) if zoomed else _settle(2.4, pos - (pos - scene.position) * 2.4)
			return
		_last = now
		await get_tree().create_timer(0.3).timeout
		if _last == now:
			single.emit()

	## At an edge, a push further out turns the page instead.
	func wants(move: Vector2) -> bool:
		if not zoomed:
			return false
		if absf(move.x) > absf(move.y) * 1.5:
			var stop := scene.position.x >= -0.5 if move.x > 0.0 else scene.position.x + scene.size.x <= size.x + 0.5
			return not stop
		return true

	func drag_begin(_pos: Vector2) -> void:
		if _glide:
			_glide.kill()

	func drag(_total: Vector2, step: Vector2) -> void:
		var held := _fit(Rect2(scene.position, scene.size)).position
		if absf(held.x - scene.position.x) > 0.5:
			step.x *= 0.4
		if absf(held.y - scene.position.y) > 0.5:
			step.y *= 0.4
		scene.position += step

	func drag_end(_total: Vector2, velocity: Vector2) -> void:
		_settle(zoom, scene.position + velocity * 0.16, 0.5)

	func pinch_begin() -> void:
		super()
		if _glide:
			_glide.kill()
		_last = 0
		zoom = scene.size.x / SHOT.size.x
		_wish = zoom

	func pinch_move(focus: Vector2, last: Vector2, factor: float) -> void:
		_wish *= factor
		var shown := _wish
		if _wish > MOST:
			shown = MOST * pow(_wish / MOST, 0.35)
		elif _wish < 1.0:
			shown = pow(maxf(_wish, 0.05), 0.7)
		var grown := shown / zoom
		zoom = shown
		scene.position = focus - (last - scene.position) * grown
		scene.size = SHOT.size * zoom
		if zoom > 1.02:
			_mark(true)
		squeezed.emit(clampf((1.0 - zoom) / 0.5, 0.0, 1.0))

	func pinch_end() -> void:
		if _wish < 0.62:
			dropped.emit()
			return
		var goal := clampf(zoom, 1.0, MOST)
		if goal < 1.04:
			_settle(1.0, SHOT.position)
			return
		## Past the limit the photo shrinks back around the middle of the screen.
		var middle := size * 0.5
		_settle(goal, middle - (middle - scene.position) * goal / zoom)

	## Back to its own size without a movement, for a photo that has been swiped away.
	func reset() -> void:
		if zoom == 1.0:
			return
		if _glide:
			_glide.kill()
		zoom = 1.0
		scene.position = SHOT.position
		scene.size = SHOT.size
		_mark(false)

	func _settle(to: float, at: Vector2, seconds := 0.32) -> void:
		if _glide:
			_glide.kill()
		zoom = to
		var goal := _fit(Rect2(at, SHOT.size * to)) if to > 1.0 else SHOT
		_mark(to > 1.0)
		squeezed.emit(0.0)
		_glide = create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		_glide.tween_property(scene, "position", goal.position, seconds)
		_glide.tween_property(scene, "size", goal.size, seconds)

	func _mark(on: bool) -> void:
		if on == zoomed:
			return
		zoomed = on
		claims = Claims.BOTH if on else Claims.NONE
		zoom_changed.emit(on)

	## Keeps the photo over the whole screen, or in the middle of it while it is still shorter than the screen.
	func _fit(rect: Rect2) -> Rect2:
		rect.position.x = clampf(rect.position.x, size.x - rect.size.x, 0.0)
		if rect.size.y >= size.y:
			rect.position.y = clampf(rect.position.y, size.y - rect.size.y, 0.0)
		else:
			var share := (rect.size.y - SHOT.size.y) / (size.y - SHOT.size.y)
			rect.position.y = lerpf(SHOT.get_center().y, size.y * 0.5, share) - rect.size.y * 0.5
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
	var strip := Ui.layer(chrome)
	var sheet := Ui.panel(chrome, Rect2(0, 0, Ui.W, 0), Color("f4f4f6"))
	sheet.clip_contents = true
	sheet.visible = false
	var details := Ui.layer(sheet)
	var reveal := func(on: bool) -> void:
		node.set_meta("info", on)
		sheet.visible = true
		var slide := node.create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		slide.tween_property(sheet, "position:y", 772.0 - details.size.y if on else 772.0, 0.32)
		slide.tween_property(sheet, "size:y", details.size.y if on else 0.0, 0.32)
		slide.chain().tween_callback(func() -> void: sheet.visible = node.get_meta("info", false))
	sheet.position.y = 772.0
	var bar := Ui.panel(chrome, Rect2(0, 772, Ui.W, Ui.H - 772), Color.WHITE)
	Ui.panel(bar, Rect2(0, 0, Ui.W, 0.7), Ui.LINE)
	var info := Ui.touch(bar, Rect2(Ui.W * 0.5 - 26, 4, 52, 46), func() -> void: reveal.call(not bool(node.get_meta("info", false))))
	info.name = "Info"
	Ui.symbol(info, "info", Rect2(13, 10, 26, 26), Ui.BLUE)
	var slots: Array[Slot] = []
	var compare_label := Ui.label(bar, "이 폰과 비교", Rect2(Ui.W - 150, 4, 134, 46), 14, Ui.BLUE, 600, HORIZONTAL_ALIGNMENT_CENTER)
	var compare := Ui.touch(bar, Rect2(Ui.W - 150, 4, 134, 46), func() -> void:
		var index := int(node.get_meta("photo_index", start))
		var photo: Dictionary = photos[index]
		var scene := slots[index].scene
		var showing: bool = scene.kind == photo["compare_scene"]
		scene.kind = photo["scene"] if showing else photo["compare_scene"]
		compare_label.text = "이 폰과 비교" if showing else "원본 보기")
	compare_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var show := func(index: int) -> void:
		var photo: Dictionary = photos[clampi(index, 0, photos.size() - 1)]
		node.set_meta("photo_index", index)
		compare.visible = photo.has("compare_scene")
		compare_label.visible = compare.visible
		compare_label.text = "원본 보기" if compare.visible and slots[index].scene.kind == photo["compare_scene"] else "이 폰과 비교"
		place.text = photo["place"]
		date.text = photo["taken"]
		_fill_details(details, photo)
		if node.get_meta("info", false):
			reveal.call(true)
		_fill_strip(strip, photos, clampi(index, 0, photos.size() - 1), func(to: int) -> void: pan.glide_to(to * pan.page_length))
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
		slots.append(slot)
		pan.content.add_child(slot)
		slot.position.x = i * (Ui.W + 16.0)
		slot.size = Vector2(Ui.W, Ui.H)
		slot.clip_contents = true
		slot.scene = PhotoScene.make(slot, photos[i]["scene"], SHOT)
		slot.scene.whole = photos[i].has("compare_scene")
		slot.single.connect(func() -> void: dim.call(not bool(node.get_meta("dark", false))))
		slot.zoom_changed.connect(dim)
	pan.settled.connect(func(index: int) -> void:
		for i in slots.size():
			if i != index:
				slots[i].reset()
		show.call(index))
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
	for slot in slots:
		slot.squeezed.connect(func(amount: float) -> void:
			paper.modulate.a = 1.0 - amount * 0.8
			if not bool(node.get_meta("dark", false)):
				chrome.modulate.a = 1.0 - minf(amount * 3.0, 1.0))
		slot.dropped.connect(func() -> void: close.call(0.0))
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


## What the phone itself knows about a photo, and a line on what is in it for anyone who cannot make it out.
static func _fill_details(sheet: Control, photo: Dictionary) -> void:
	Ui.clear(sheet)
	Ui.panel(sheet, Rect2(0, 0, Ui.W, 0.7), Ui.LINE)
	var y := 16.0
	if str(photo["taken"]) != "":
		Ui.label(sheet, photo["taken"], Rect2(20, y, Ui.W - 40, 24), 16, Ui.INK, 600)
		y += 24.0
	Ui.label(sheet, photo["file"], Rect2(20, y, Ui.W - 40, 20), 13, Ui.GRAY)
	y += 30.0
	var card := Ui.panel(sheet, Rect2(16, y, Ui.W - 32, 61), Color.WHITE, 12)
	Ui.panel(card, Rect2(0, 0, Ui.W - 32, 34), Color("e9e9ee"), 12)
	Ui.panel(card, Rect2(0, 20, Ui.W - 32, 14), Color("e9e9ee"))
	Ui.label(card, photo.get("camera", GamePreferences.ui("apps.phoneSettings.modelNumber")), Rect2(14, 0, 240, 34), 14, Ui.INK, 600)
	Ui.label(card, "JPEG", Rect2(Ui.W - 122, 0, 76, 34), 12, Ui.GRAY, 600, HORIZONTAL_ALIGNMENT_RIGHT)
	var file := str(photo["file"])
	var lens: String = photo.get("lens", "26 mm ƒ/1.6" if file.begins_with("IMG_") and not photo.has("camera") else "")
	if not lens.is_empty():
		Ui.label(card, GamePreferences.ui("apps.polish.focalLength") + " · " + lens, Rect2(14, 36, 300, 22), 13, Ui.GRAY)
	else:
		card.size.y = 34.0
	y += card.size.y + 9.0
	var place := str(photo["place"])
	if not place.is_empty():
		var location := Ui.panel(sheet, Rect2(16, y, Ui.W - 32, 58), Color.WHITE, 12)
		Ui.symbol(location, "pin", Rect2(14, 18, 22, 22), Color("586f83"))
		Ui.label(location, GamePreferences.ui("apps.polish.capturePlace"), Rect2(48, 6, location.size.x - 62, 19), 12, Ui.GRAY, 600)
		var name := Ui.para(location, place, Vector2(48, 25), location.size.x - 62, 14, Ui.INK, 600)
		location.size.y = maxf(58.0, name.position.y + name.size.y + 8.0)
		y += location.size.y + 10.0
	Ui.label(sheet, GamePreferences.ui("apps.photos.caption"), Rect2(20, y, Ui.W - 40, 20), 13, Ui.GRAY, 600)
	y += 22.0
	y += Ui.para(sheet, photo["caption"], Vector2(20, y), Ui.W - 40, 15, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 2).size.y + 18.0
	sheet.size = Vector2(Ui.W, y)


## The row of small photos under the big one.
static func _fill_strip(strip: Control, photos: Array, at: int, go: Callable) -> void:
	Ui.clear(strip)
	if photos.size() < 2:
		return
	for i in photos.size():
		var x := Ui.W * 0.5 - THUMB.x * 0.5 + (i - at) * THUMB_STEP + signf(i - at) * 7.0
		if x < -THUMB.x or x > Ui.W:
			continue
		var spot := Rect2(x, 700, THUMB.x, THUMB.y)
		if i == at:
			spot = spot.grow_individual(4, 0, 4, 0)
		var tile := Ui.touch(strip, spot, func() -> void:
			if i != at:
				go.call(i))
		PhotoScene.make(tile, photos[i]["scene"], Rect2(Vector2.ZERO, spot.size)).radius = 3.0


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
