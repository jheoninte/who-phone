class_name MapView
extends TouchArea
## The city map: dragged with one finger, zoomed with two or by a double tap. The ground arrives in square tiles that
## are drawn on the phone itself, coarse ones first, so nothing is downloaded. Names come and go with the zoom.

signal place_selected(place_id: String)
signal zoomed(units: float)

const WORLD := Vector2(720, 640)
const LEAST := 0.9
const MOST := 11.0
## Pixels of a tile's side, and how many tiles are kept.
const TILE := 512
const KEPT := 70
## When each kind of thing first appears after the app opens.
const DEBUT := {"area": 0.35, "station": 0.75, "park": 1.0, "road": 1.2, "spot": 1.6}
const PIN_DEBUT := 1.0
const PIN_GAP := 0.2

var places: Array = []
## From the case: image, names as [text, spot, color, size], and the ids the route passes through.
var plan := {}:
	set(value):
		plan = value
		city = CityPlan.new(plan["image"])
		for entry: Array in plan["names"]:
			city.labels.push_front({"text": entry[0], "at": entry[1] * WORLD, "kind": "area", "color": entry[2] if entry.size() > 2 else Color("6f6b62"),
				"from": 0.0, "to": 3.4 if entry.size() < 4 else 99.0, "rank": 0})
var selected := ""
var city: CityPlan
## How much of the bottom is covered by the sheet.
var covered := 0.0
var zoom := 1.4

var _at := Vector2.ZERO
var _velocity := Vector2.ZERO
var _glide: Tween
var _age := 0.0
var _last_tap := 0
var _tiles := {}
var _task := -1
var _job := Vector3i.ZERO
var _made: Image
var _frame := 0
## Labels on screen now, by index, with how visible each one is.
var _seen := {}
var _goal := {}
var _moved := true


func _init() -> void:
	super()
	claims = Claims.BOTH
	feedback = Feedback.NONE
	clip_contents = true
	pinchable = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tapped_at.connect(_tapped)


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


## ---- 움직이기

## Every saved place in view at once.
func show_all() -> void:
	var box := Rect2(_spot(places[0]), Vector2.ZERO)
	for place in places:
		box = box.expand(_spot(place))
	var room := Vector2(size.x - 110.0, size.y - covered - 190.0)
	zoom = clampf(minf(room.x / maxf(box.size.x, 1.0), room.y / maxf(box.size.y, 1.0)), LEAST, 2.4)
	_place(_bound(_middle() + Vector2(0, 14) - box.get_center() * zoom, zoom))


func focus_on(place_id: String, animated := true) -> void:
	selected = place_id
	_moved = true
	queue_redraw()
	for place in places:
		if place["id"] == place_id:
			_fly(_spot(place), maxf(zoom, 3.4), 0.7 if animated else 0.0)


## Where this phone is while it is being carried off, in the city's own units. Empty when it is lying still.
var _here := Vector2.INF


func travel(from: Vector2, to: Vector2, seconds: float) -> void:
	_here = from * WORLD
	selected = ""
	_fly(_here, 2.6, 0.0)
	var go := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.tween_method(func(t: float) -> void:
		_here = (from * WORLD).lerp(to * WORLD, t)
		_place(_bound(_middle() - _here * zoom, zoom)), 0.0, 1.0, seconds).set_delay(1.0)


func _middle() -> Vector2:
	return Vector2(size.x * 0.5, (size.y - covered) * 0.5)


## Brings a point of the city to the middle of what can be seen.
func _fly(spot: Vector2, to: float, seconds: float) -> void:
	_velocity = Vector2.ZERO
	if _glide:
		_glide.kill()
	var middle := _middle()
	if seconds <= 0.0:
		zoom = to
		_place(_bound(middle - spot * zoom, zoom))
		return
	var from_zoom := zoom
	var from_spot := (middle - _at) / zoom
	_glide = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_glide.tween_method(func(t: float) -> void:
		zoom = from_zoom * pow(to / from_zoom, t)
		_place(_bound(middle - from_spot.lerp(spot, t) * zoom, zoom)), 0.0, 1.0, seconds)


func press(_pos: Vector2) -> void:
	_velocity = Vector2.ZERO


func drag(_total: Vector2, step: Vector2) -> void:
	if _glide:
		_glide.kill()
	_place(_bound(_at + step, zoom))


func drag_end(_total: Vector2, velocity: Vector2) -> void:
	_velocity = velocity


func pinch_begin() -> void:
	super()
	_velocity = Vector2.ZERO
	if _glide:
		_glide.kill()


func pinch_move(focus: Vector2, last: Vector2, factor: float) -> void:
	super(focus, last, factor)
	var to := zoom * factor
	## A little resistance past the closest and the farthest view.
	to = clampf(zoom * pow(factor, 0.35), LEAST * 0.8, MOST * 1.25) if to < LEAST or to > MOST else to
	var spot := (last - _at) / zoom
	zoom = to
	_place(focus - spot * zoom)


func pinch_end() -> void:
	var to := clampf(zoom, LEAST, MOST)
	var middle := _middle()
	var spot := (middle - _at) / zoom
	var goal := _bound(middle - spot * to, to)
	if to != zoom or not goal.is_equal_approx(_at):
		_fly((middle - goal) / to, to, 0.25)


func _tapped(pos: Vector2) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_tap < 320:
		_last_tap = 0
		var to := minf(zoom * 2.0, MOST)
		var spot := (pos - _at) / zoom
		_fly(spot + (_middle() - pos) / to, to, 0.35)
		return
	_last_tap = now
	var best := ""
	var reach := 34.0
	for place in places:
		var away := (_spot(place) * zoom + _at - Vector2(0, 14)).distance_to(pos)
		if away < reach:
			reach = away
			best = place["id"]
	if best != "":
		place_selected.emit(best)


func _bound(value: Vector2, by: float) -> Vector2:
	var low := Vector2(size.x, size.y - covered) - CityPlan.BOUNDS.end * by
	return value.clamp(low, -CityPlan.BOUNDS.position * by)


func _place(value: Vector2) -> void:
	_at = value
	_moved = true
	zoomed.emit(zoom)
	queue_redraw()


func _spot(place: Dictionary) -> Vector2:
	return Vector2(place["x"], place["y"]) * WORLD


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_age += delta
	_frame += 1
	if _velocity.length() > 8.0:
		_place(_bound(_at + _velocity * delta, zoom))
		_velocity *= exp(-3.6 * delta)
	_collect()
	_ask()
	if _moved or _age < 4.0:
		_choose_labels()
		_moved = false
	for index: int in _goal.keys():
		var shown := move_toward(float(_seen.get(index, 0.0)), _goal[index], delta * 4.5)
		if shown != _seen.get(index, 0.0):
			queue_redraw()
		_seen[index] = shown
		if shown <= 0.0 and _goal[index] == 0.0:
			_seen.erase(index)
			_goal.erase(index)
	if _age < 5.0:
		queue_redraw()


## ---- 타일

func _level() -> int:
	return clampi(ceili(log(zoom / LEAST) / log(2.0) - 0.35), 0, 4)


func _raster(level: int) -> float:
	return LEAST * pow(2.0, level) * _density()


func _density() -> float:
	return clampf(snappedf(get_viewport().get_screen_transform().get_scale().x * get_global_transform().get_scale().x, 0.5), 1.0, 3.0)


func _tile_box(key: Vector3i) -> Rect2:
	var side := TILE / _raster(key.x)
	return Rect2(Vector2(key.y, key.z) * side, Vector2.ONE * side)


func _on_screen(box: Rect2) -> bool:
	return Rect2(_at + box.position * zoom, box.size * zoom).intersects(Rect2(Vector2.ZERO, Vector2(size.x, size.y - maxf(covered - 24.0, 0.0))))


## Asks for the next tile that is missing, from the middle of the screen outwards. One at a time.
func _ask() -> void:
	if _task >= 0:
		return
	var level := _level()
	var side := TILE / _raster(level)
	var first := ((-_at / zoom) / side).floor()
	var last := (((size - Vector2(0, covered) - _at) / zoom) / side).floor()
	var middle := (_middle() - _at) / zoom / side - Vector2.ONE * 0.5
	var best := Vector3i.ZERO
	var reach := INF
	for y in range(int(first.y), int(last.y) + 1):
		for x in range(int(first.x), int(last.x) + 1):
			var key := Vector3i(level, x, y)
			if _tiles.has(key):
				_tiles[key]["used"] = _frame
			elif middle.distance_squared_to(Vector2(x, y)) < reach:
				reach = middle.distance_squared_to(Vector2(x, y))
				best = key
	if reach == INF:
		return
	_job = best
	var box := _tile_box(best)
	var detail: int = [0, 1, 2, 3, 3][level]
	_task = WorkerThreadPool.add_task(func() -> void:
		var picture := Image.new()
		picture.load_svg_from_string(city.svg(box, TILE, detail))
		_made = picture)


func _collect() -> void:
	if _task < 0 or not WorkerThreadPool.is_task_completed(_task):
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_tiles[_job] = {"face": ImageTexture.create_from_image(_made), "born": _age, "used": _frame, "box": _tile_box(_job)}
	_made = null
	queue_redraw()
	if _tiles.size() > KEPT:
		var oldest: Vector3i = _tiles.keys().reduce(func(a: Vector3i, b: Vector3i) -> Vector3i: return a if _tiles[a]["used"] <= _tiles[b]["used"] else b)
		_tiles.erase(oldest)


## ---- 이름 고르기

## Which names fit. Those already up keep their place, so nothing flickers while the map moves.
func _choose_labels() -> void:
	var taken: Array[Rect2] = []
	for i in places.size():
		if _pin_age(i) > 0.0:
			var spot := _spot(places[i]) * zoom + _at
			taken.append(Rect2(spot - Vector2(12, 40 if places[i]["id"] == selected else 12), Vector2(24, 52 if places[i]["id"] == selected else 24)))
			taken.append(_name_box(i))
	var room := Rect2(-40, 40, size.x + 80, size.y - covered + 10.0)
	var ready := []
	for i in city.labels.size():
		var label: Dictionary = city.labels[i]
		if zoom < label["from"] or zoom > label["to"] or _age < DEBUT[label["kind"]]:
			continue
		if room.has_point(label["at"] * zoom + _at):
			ready.append([label["rank"] * 2 - (3 if _goal.get(i, 0.0) > 0.0 else 0), i])
	ready.sort()
	for index: int in _goal:
		_goal[index] = 0.0
	var count := 0
	for pair: Array in ready:
		var box := _label_box(city.labels[pair[1]])
		if taken.any(func(other: Rect2) -> bool: return other.intersects(box)):
			continue
		taken.append(box)
		## On opening they come one after another.
		if _age < 4.0 and _age < DEBUT[city.labels[pair[1]]["kind"]] + count * 0.05:
			continue
		_goal[pair[1]] = 1.0
		count += 1
		if count > 46:
			break


static func _wide(text: String, font_size: int, weight := 600) -> float:
	return Ui.font(weight).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


func _label_box(label: Dictionary) -> Rect2:
	var spot: Vector2 = label["at"] * zoom + _at
	match label["kind"]:
		"road":
			var wide := _wide(label["text"], 11)
			var turn: Vector2 = Vector2.from_angle(label["angle"]).abs()
			var extent := Vector2(wide * turn.x + 14.0 * turn.y, wide * turn.y + 14.0 * turn.x)
			return Rect2(spot - extent * 0.5, extent).grow(5.0)
		"spot", "station":
			var wide := maxf(_wide(label["text"], 11), 20.0)
			return Rect2(spot - Vector2(wide * 0.5, 11), Vector2(wide, 38)).grow(3.0)
	var wide := _wide(label["text"], 15 if label["kind"] == "area" else 11)
	return Rect2(spot - Vector2(wide * 0.5, 12), Vector2(wide, 20)).grow(4.0)


func _pin_age(index: int) -> float:
	return _age - PIN_DEBUT - index * PIN_GAP


func _name_box(index: int) -> Rect2:
	var on: bool = places[index]["id"] == selected
	var wide := _wide(places[index]["name"], 13 if on else 11)
	return Rect2(_spot(places[index]) * zoom + _at + Vector2(-wide * 0.5, 9), Vector2(wide, 18))


## ---- 그리기

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("f1eee7"))
	_draw_ground()
	var order := _seen.keys()
	order.sort()
	for index: int in order:
		_draw_label(city.labels[index], ease(_seen[index], 0.6))
	_draw_route()
	for i in places.size():
		if places[i]["id"] != selected:
			_pin(i, false)
	for i in places.size():
		if places[i]["id"] == selected:
			_pin(i, true)
	if _here != Vector2.INF:
		var dot := _here * zoom + _at
		draw_circle(dot, 26.0, Color(0.04, 0.48, 1.0, 0.16), true, -1.0, true)
		draw_circle(dot, 11.0, Color.WHITE, true, -1.0, true)
		draw_circle(dot, 8.0, Ui.BLUE, true, -1.0, true)
	_draw_scale()


func _draw_ground() -> void:
	## An empty grid shows through until the first tiles come.
	var step := 48.0 * zoom
	var corner := Vector2(fposmod(_at.x, step), fposmod(_at.y, step))
	for i in int(size.x / step) + 2:
		draw_line(Vector2(corner.x + (i - 1) * step, 0), Vector2(corner.x + (i - 1) * step, size.y), Color(0, 0, 0, 0.035), 1.0)
	for i in int(size.y / step) + 2:
		draw_line(Vector2(0, corner.y + (i - 1) * step), Vector2(size.x, corner.y + (i - 1) * step), Color(0, 0, 0, 0.035), 1.0)
	var now := _level()
	var keys := _tiles.keys().filter(func(key: Vector3i) -> bool: return _on_screen(_tiles[key]["box"]))
	## Neighbouring levels stand in while the right one is on its way, and it is laid on top.
	keys.sort_custom(func(a: Vector3i, b: Vector3i) -> bool:
		var far_a := absi(a.x - now)
		var far_b := absi(b.x - now)
		return far_a > far_b if far_a != far_b else a < b)
	for key: Vector3i in keys:
		var tile: Dictionary = _tiles[key]
		var shown := clampf((_age - tile["born"]) / 0.22, 0.0, 1.0)
		if shown < 1.0:
			queue_redraw()
		draw_texture_rect(tile["face"], Rect2(_at + tile["box"].position * zoom, tile["box"].size * zoom), false, Color(1, 1, 1, shown))


func _draw_label(label: Dictionary, shown: float) -> void:
	var spot: Vector2 = label["at"] * zoom + _at
	match label["kind"]:
		"area":
			_outlined(label["text"], spot + Vector2(0, 5), 15 if zoom < 2.2 else 17, Color(label["color"], shown), 700)
		"park":
			_outlined(label["text"], spot + Vector2(0, 4), 11, Color(Color("3f7d3a"), shown))
		"road":
			draw_set_transform(spot, label["angle"])
			_outlined(label["text"], Vector2(0, 4), 11, Color(Color("7a6a45"), shown), 500)
			draw_set_transform(Vector2.ZERO)
		"station":
			var tone: Color = {"2": Color("3cb44a"), "6": Color("b5651d")}.get(label["line"], Color("e6b422"))
			draw_circle(spot, 9.5, Color(1, 1, 1, shown), true, -1.0, true)
			draw_circle(spot, 8.0, Color(tone, shown), true, -1.0, true)
			var mark := str(label["line"]) if str(label["line"]).length() == 1 else "S"
			draw_string(Ui.font(700), spot + Vector2(-_wide(mark, 11, 700) * 0.5, 4), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, shown))
			_outlined(label["text"], spot + Vector2(0, 22), 12, Color(Color("33352f"), shown), 700)
		"spot":
			var tone: Color = CityPlan.KINDS[label["sort"]]
			draw_circle(spot, 7.5, Color(1, 1, 1, shown), true, -1.0, true)
			draw_circle(spot, 6.3, Color(tone, shown), true, -1.0, true)
			_draw_mark(label["sort"], spot, Color(1, 1, 1, shown))
			_outlined(label["text"], spot + Vector2(0, 20), 11, Color(tone.darkened(0.35), shown))


## A tiny sign for each kind of shop.
func _draw_mark(sort: String, c: Vector2, ink: Color) -> void:
	match sort:
		"cafe":
			draw_rect(Rect2(c + Vector2(-2.6, -1.8), Vector2(4.2, 3.8)), ink)
			draw_arc(c + Vector2(1.8, 0), 1.4, -PI * 0.5, PI * 0.5, 8, ink, 0.9, true)
		"food":
			for x: float in [-1.6, 1.6]:
				draw_line(c + Vector2(x, -3.2), c + Vector2(x, 3.2), ink, 1.2, true)
		"shop":
			draw_rect(Rect2(c + Vector2(-2.8, -1), Vector2(5.6, 3.8)), ink)
			draw_arc(c + Vector2(0, -1), 1.6, PI, TAU, 8, ink, 0.9, true)
		"care":
			draw_line(c + Vector2(-3, 0), c + Vector2(3, 0), ink, 1.7, true)
			draw_line(c + Vector2(0, -3), c + Vector2(0, 3), ink, 1.7, true)
		"home":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-3.2, 0), c + Vector2(0, -3.2), c + Vector2(3.2, 0)]), ink)
			draw_rect(Rect2(c + Vector2(-2.1, 0), Vector2(4.2, 2.8)), ink)
		_:
			draw_circle(c, 2.2, ink, true, -1.0, true)


## The way of the evening draws itself once the pins are down.
func _draw_route() -> void:
	var route := PackedVector2Array()
	for id in plan["route"]:
		for place in places:
			if place["id"] == id:
				route.append(_spot(place) * zoom + _at)
	var done := clampf((_pin_age(places.size()) - 0.1) / 1.1, 0.0, 1.0) * (route.size() - 1)
	for i in route.size() - 1:
		var share := clampf(done - i, 0.0, 1.0)
		if share > 0.0:
			draw_line(route[i], route[i].lerp(route[i + 1], share), Color(1, 1, 1, 0.8), 6.5, true)
			draw_dashed_line(route[i], route[i].lerp(route[i + 1], share), Color(Ui.BLUE, 0.85), 4.0, 9.0, true, true)


func _pin(index: int, on: bool) -> void:
	var age := _pin_age(index)
	if age <= 0.0:
		return
	var point := _spot(places[index]) * zoom + _at
	var drop := clampf(age / 0.32, 0.0, 1.0)
	var lift := (1.0 - ease(drop, 2.2)) * 60.0 + sin(clampf((age - 0.32) / 0.2, 0.0, 1.0) * PI) * 5.0
	var solid := clampf(age / 0.15, 0.0, 1.0)
	var spot := point - Vector2(0, lift)
	if on:
		draw_circle(point, 4.0, Color(0, 0, 0, 0.3), true, -1.0, true)
		draw_texture_rect(preload("res://assets/symbols/pin.svg"), Rect2(spot - Vector2(24, 44), Vector2(48, 48)), false, Ui.RED)
		draw_circle(spot - Vector2(0, 25), 6.0, Color.WHITE, true, -1.0, true)
	else:
		draw_circle(point + Vector2(0, 1.5), 9.5, Color(0, 0, 0, 0.16 * solid), true, -1.0, true)
		draw_circle(spot, 9.0, Color(1, 1, 1, solid), true, -1.0, true)
		draw_circle(spot, 6.5, Color(Ui.RED, solid), true, -1.0, true)
	## Two places in one building would write over each other from far away.
	var clear := range(index).all(func(other: int) -> bool: return not _name_box(other).intersects(_name_box(index)))
	if on or clear:
		_outlined(places[index]["name"], point + Vector2(0, 22), 13 if on else 11, Color(Ui.INK, clampf((age - 0.3) / 0.25, 0.0, 1.0)), 700)


## The bar in the corner, as long as a round number of metres.
func _draw_scale() -> void:
	var metres := 20.0
	for step: float in [50.0, 100.0, 200.0, 500.0]:
		if metres / 3.5 * zoom < 42.0:
			metres = step
	var wide := metres / 3.5 * zoom
	var left := Vector2(16, size.y - covered - 16.0)
	for pass_index in 2:
		var tone := Color(1, 1, 1, 0.9) if pass_index == 0 else Color("55534d")
		var thick := 4.0 if pass_index == 0 else 1.6
		draw_line(left, left + Vector2(wide, 0), tone, thick)
		draw_line(left - Vector2(0, 5), left, tone, thick)
		draw_line(left + Vector2(wide, -5), left + Vector2(wide, 0), tone, thick)
	var text := "%dm" % int(metres)
	_outlined(text, left + Vector2(wide * 0.5, -6), 10, Color("55534d"), 500)


func _outlined(text: String, center: Vector2, font_size: int, color: Color, weight := 600) -> void:
	var face := Ui.font(weight)
	var origin := center - Vector2(_wide(text, font_size, weight) * 0.5, 0)
	draw_string_outline(face, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 5, Color(1, 1, 1, 0.92 * color.a))
	draw_string(face, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
