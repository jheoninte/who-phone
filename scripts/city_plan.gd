class_name CityPlan
extends RefCounted
## Turns a handful of roads from MapPlans into a whole district: side streets, lanes, building plots, trees and
## shops, the same every time. A square of it can be written as SVG at one of four levels of detail.

const BOUNDS := Rect2(-180, -160, 1080, 980)
const CELL := 27.0
const SHOPS := {
	"cafe": ["모퉁이커피", "카페 낮은창", "커피 두 스푼", "느린 원두"], "food": ["할매국수집", "골목포차", "삼거리 분식", "연탄 갈비", "늦은 백반"],
	"shop": ["골목마트", "동네 꽃집", "한올 세탁소", "모퉁이 편의점", "헌책방 책갈피", "우리 철물점"], "care": ["푸른숲약국", "온기 한의원", "든든 의원"],
	"school": ["해솔 어린이집", "새싹 공부방"], "home": ["햇살빌라", "성진빌라", "은하맨션", "다온빌라", "늘봄연립"],
}
## Colour and letter of each kind of place.
const KINDS := {
	"cafe": Color("a9744f"), "food": Color("ef8a3c"), "shop": Color("3f8fd8"), "care": Color("e2626b"),
	"school": Color("8a78c9"), "park": Color("6c7a89"), "home": Color("9aa0a8"),
}

var plan := {}
var roads: Array[Dictionary] = []
var greens: Array[PackedVector2Array] = []
var waters: Array[PackedVector2Array] = []
var yards: Array[PackedVector2Array] = []
var rails: Array[PackedVector2Array] = []
## Each label: text, at, kind, from and to (the zooms between which it may show), rank, and angle for roads.
var labels: Array[Dictionary] = []

var _nodes: Array[PackedVector2Array] = []
var _across := 0
var _down := 0
var _lots := {}


func _init(name: String) -> void:
	plan = MapPlans.PLANS[name]
	for water: Array in plan["water"]:
		waters.append(_smooth(water, true))
	if plan.has("river"):
		waters.append(_band(_smooth(plan["river"][1]), float(plan["stream"]) * 0.5))
	for park: Array in plan["parks"]:
		greens.append(_smooth(park[1], true))
	for yard: Array in plan.get("campus", []):
		yards.append(_points(yard[1]))
	for rail: Array in plan.get("rails", []):
		rails.append(_smooth(rail[1]))
	for road: Array in plan["roads"]:
		roads.append({"name": road[0], "kind": road[1], "wide": float(road[2]), "line": _smooth(road[3])})
	_lay_lattice()
	_name_everything()


static func _points(raw: Array) -> PackedVector2Array:
	var line := PackedVector2Array()
	for spot: Array in raw:
		line.append(Vector2(spot[0], spot[1]))
	return line


## A curve through every point.
static func _smooth(raw: Array, closed := false) -> PackedVector2Array:
	var spots := _points(raw)
	var count := spots.size()
	var line := PackedVector2Array()
	for i in (count if closed else count - 1):
		var a := spots[(i - 1 + count) % count] if closed or i > 0 else spots[i]
		var b := spots[i]
		var c := spots[(i + 1) % count]
		var d := spots[(i + 2) % count] if closed or i + 2 < count else c
		for step in 7:
			line.append(b.cubic_interpolate(c, a, d, step / 7.0))
	if not closed:
		line.append(spots[count - 1])
	return line


static func _band(line: PackedVector2Array, half: float) -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in line.size():
		var along := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized().orthogonal() * half
		left.append(line[i] + along)
		right.append(line[i] - along)
	right.reverse()
	left.append_array(right)
	return left


## ---- 골목과 건물

## Crossings of the side streets: a grid that has been pushed around until it no longer looks like one.
func _lay_lattice() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = plan["seed"]
	noise.frequency = 0.0042
	var rnd := RandomNumberGenerator.new()
	rnd.seed = plan["seed"]
	_across = int(BOUNDS.size.x / CELL) + 5
	_down = int(BOUNDS.size.y / CELL) + 5
	for y in _down:
		var row := PackedVector2Array()
		for x in _across:
			var spot := BOUNDS.position + Vector2(x - 2, y - 2) * CELL
			spot += Vector2(noise.get_noise_2d(spot.x, spot.y), noise.get_noise_2d(spot.x + 900.0, spot.y - 400.0)) * 46.0
			row.append(spot + Vector2(rnd.randf_range(-3.2, 3.2), rnd.randf_range(-3.2, 3.2)))
		_nodes.append(row)


func _corners(x: int, y: int) -> PackedVector2Array:
	return PackedVector2Array([_nodes[y][x], _nodes[y][x + 1], _nodes[y + 1][x + 1], _nodes[y + 1][x]])


static func _box(line: PackedVector2Array) -> Rect2:
	var box := Rect2(line[0], Vector2.ZERO)
	for spot in line:
		box = box.expand(spot)
	return box


func _taken(spot: Vector2, near: Array) -> bool:
	for shape: Array[PackedVector2Array] in [waters, greens, yards]:
		for area in shape:
			if Geometry2D.is_point_in_polygon(spot, area):
				return true
	for piece: Array in near:
		if Geometry2D.get_closest_point_to_segment(spot, piece[0], piece[1]).distance_to(spot) < piece[2]:
			return true
	return false


## The plots of one block: a lane through the middle and two rows of houses on each side of it.
## Each plot is [corners, storeys].
func lots(x: int, y: int) -> Array:
	var key := Vector2i(x, y)
	if _lots.has(key):
		return _lots[key]
	var found := []
	var c := _corners(x, y)
	var box := _box(c).grow(3.0)
	var near := []
	for road in roads:
		var line: PackedVector2Array = road["line"]
		for i in line.size() - 1:
			if Rect2(line[i], Vector2.ZERO).expand(line[i + 1]).grow(road["wide"]).intersects(box):
				near.append([line[i], line[i + 1], road["wide"] * 0.5 + 2.4])
	var rnd := RandomNumberGenerator.new()
	rnd.seed = hash(key) + int(plan["seed"])
	var turned := lane_turned(x, y)
	var big := rnd.randf() < 0.12
	var place := func(u: float, v: float) -> Vector2:
		var p := v if turned else u
		var q := u if turned else v
		return c[0].lerp(c[1], p).lerp(c[3].lerp(c[2], p), q)
	for side in 2:
		for row in (1 if big else 2):
			var top := 0.075 + side * 0.455 + row * 0.2
			var tall := 0.39 if big else 0.185
			var u := 0.075
			while u < 0.9:
				var wide := rnd.randf_range(0.26, 0.4) if big else rnd.randf_range(0.115, 0.2)
				if u + wide > 0.86:
					wide = 0.925 - u
				var middle: Vector2 = place.call(u + wide * 0.5, top + tall * 0.5)
				if rnd.randf() < 0.94 and not _taken(middle, near):
					var gap := 0.012
					var cut := rnd.randf_range(0.0, 0.05)
					found.append([PackedVector2Array([place.call(u + gap, top + gap), place.call(u + wide - gap, top + gap + cut * 0.4),
						place.call(u + wide - gap, top + tall - gap), place.call(u + gap, top + tall - gap - cut)]), rnd.randi_range(6, 14) if big else rnd.randi_range(2, 5)])
				u += wide
	_lots[key] = found
	return found


func lane_turned(x: int, y: int) -> bool:
	return hash(Vector2i(x, y) * 7) % 2 == 0


## ---- 그림

static func _d(line: PackedVector2Array, closed := false) -> String:
	var parts := PackedStringArray()
	for spot in line:
		parts.append("%.2f %.2f" % [spot.x, spot.y])
	return "M" + "L".join(parts) + ("Z" if closed else "")


static func _stroke(d: String, color: String, wide: float, more := "") -> String:
	return '<path d="%s" fill="none" stroke="%s" stroke-width="%.2f" stroke-linecap="round" stroke-linejoin="round"%s/>' % [d, color, wide, more]


static func _fill(d: String, color: String, more := "") -> String:
	return '<path d="%s" fill="%s"%s/>' % [d, color, more]


## detail: 0 a whole district, 1 side streets, 2 lanes and houses, 3 storeys, trees and lane markings.
func svg(area: Rect2, pixels: int, detail: int) -> String:
	var out := PackedStringArray()
	var reach := area.grow(16.0)
	out.append('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="%.3f %.3f %.3f %.3f">' % [pixels, pixels, area.position.x, area.position.y, area.size.x, area.size.y])
	out.append('<rect x="%.2f" y="%.2f" width="%.2f" height="%.2f" fill="%s"/>' % [reach.position.x, reach.position.y, reach.size.x, reach.size.y, "#f3f0ea" if detail < 2 else "#efece5"])
	var streets := PackedStringArray()
	var lanes := PackedStringArray()
	var houses := []
	for y in _down - 1:
		for x in _across - 1:
			if not _box(_corners(x, y)).intersects(reach):
				continue
			var c := _corners(x, y)
			## Now and then a street is missing, so blocks of different lengths appear.
			if hash(Vector2i(x, y)) % 9 != 0:
				streets.append(_d(PackedVector2Array([c[0], c[1]])))
			if hash(Vector2i(y, x + 40)) % 9 != 0:
				streets.append(_d(PackedVector2Array([c[0], c[3]])))
			if detail >= 2:
				var ends := [c[0].lerp(c[3], 0.5), c[1].lerp(c[2], 0.5)] if not lane_turned(x, y) else [c[0].lerp(c[1], 0.5), c[3].lerp(c[2], 0.5)]
				lanes.append(_d(PackedVector2Array(ends)))
				houses.append_array(lots(x, y))
			elif detail == 1 and hash(Vector2i(x * 3, y)) % 4 == 0:
				out.append(_fill(_d(c, true), "#ece7de"))
	for yard in yards:
		out.append(_fill(_d(yard, true), "#e3e6ee"))
	var small := " ".join(streets)
	if detail == 0:
		out.append(_stroke(small, "#ffffff", 1.1))
	else:
		if detail >= 2:
			var narrow := " ".join(lanes)
			if detail == 3:
				out.append(_stroke(narrow, "#dcd6ca", 1.55))
			out.append(_stroke(narrow, "#fbfaf7", 1.3))
		out.append(_stroke(small, "#d9d3c7", 3.1))
		out.append(_stroke(small, "#ffffff", 2.6))
	if not houses.is_empty():
		_draw_houses(out, houses, detail)
	for i in greens.size():
		if _box(greens[i]).intersects(reach):
			out.append(_fill(_d(greens[i], true), "#cbe6b8"))
			if detail >= 1:
				_draw_trees(out, greens[i], reach, i)
	for water in waters:
		if _box(water).intersects(reach):
			out.append(_fill(_d(water, true), "#a9d6f3", ' stroke="#93c6e8" stroke-width="0.8"'))
	_draw_roads(out, reach, detail)
	for rail in rails:
		var d := _d(rail)
		out.append(_stroke(d, "#ffffff", 5.0 if detail < 2 else 3.4))
		out.append(_stroke(d, "#b5651d", 3.0 if detail < 2 else 2.0))
	out.append("</svg>")
	return "".join(out)


func _draw_houses(out: PackedStringArray, houses: Array, detail: int) -> void:
	if detail == 2:
		var low := PackedStringArray()
		var high := PackedStringArray()
		for house: Array in houses:
			(low if house[1] < 6 else high).append(_d(house[0], true))
		out.append(_fill(" ".join(low), "#e2dcd1", ' stroke="#d5cec1" stroke-width="0.16"'))
		out.append(_fill(" ".join(high), "#d9d6d6", ' stroke="#c8c4c4" stroke-width="0.2"'))
		return
	## The side of the house shows below its roof, a little more for every storey.
	var shades := PackedStringArray()
	var sides := PackedStringArray()
	var roofs := {}
	for house: Array in houses:
		var rise: float = 0.16 * float(house[1])
		var foot: PackedVector2Array = house[0]
		var lifted := PackedVector2Array()
		var fallen := PackedVector2Array()
		for spot in foot:
			lifted.append(spot - Vector2(0, rise))
			fallen.append(spot + Vector2(rise * 0.7, rise * 0.35))
		shades.append(_d(Geometry2D.convex_hull(foot + fallen), true))
		sides.append(_d(Geometry2D.convex_hull(foot + lifted), true))
		var tone: String = ["#f3efe7", "#eee8dd", "#f1e6da", "#e9ebee"][int(house[1]) % 4] if house[1] < 6 else "#e6e7eb"
		roofs[tone] = roofs.get(tone, "") + _d(lifted, true)
	out.append(_fill(" ".join(shades), "#d9d4c9"))
	out.append(_fill(" ".join(sides), "#cbc3b5"))
	for tone: String in roofs:
		out.append(_fill(roofs[tone], tone, ' stroke="#c9c1b3" stroke-width="0.12"'))


func _draw_trees(out: PackedStringArray, park: PackedVector2Array, reach: Rect2, index: int) -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = index + int(plan["seed"])
	var box := _box(park)
	for i in int(box.get_area() / 60.0):
		var spot := box.position + Vector2(rnd.randf(), rnd.randf()) * box.size
		var wide := rnd.randf_range(1.2, 2.6)
		if reach.has_point(spot) and Geometry2D.is_point_in_polygon(spot, park):
			out.append('<circle cx="%.2f" cy="%.2f" r="%.2f" fill="%s"/>' % [spot.x, spot.y, wide, ["#b9dba3", "#c0dfac", "#aed398"][i % 3]])


func _draw_roads(out: PackedStringArray, reach: Rect2, detail: int) -> void:
	var tones := {"street": ["#d3ccbf", "#ffffff"], "main": ["#e3b64f", "#ffe39a"], "fast": ["#dd9a3a", "#ffc970"], "bridge": ["#b9b3a8", "#fdf6e2"]}
	var shown := roads.filter(func(road: Dictionary) -> bool: return _box(road["line"]).grow(20.0).intersects(reach))
	var lines := shown.map(func(road: Dictionary) -> String: return _d(road["line"]))
	## Close up, a road is drawn at its true width. From far away it is widened so that it can still be seen.
	var swell := 1.0 if detail >= 2 else (1.12 if detail == 1 else 1.3)
	for i in shown.size():
		out.append(_stroke(lines[i], tones[shown[i]["kind"]][0], shown[i]["wide"] * swell + (1.6 if detail < 2 else 0.9)))
	for i in shown.size():
		out.append(_stroke(lines[i], tones[shown[i]["kind"]][1], shown[i]["wide"] * swell))
	if detail < 3:
		return
	for i in shown.size():
		var kind: String = shown[i]["kind"]
		if kind == "street":
			out.append(_stroke(lines[i], "#e6b73e", 0.22, ' stroke-dasharray="2.4 1.8"'))
			continue
		out.append(_stroke(lines[i], "#f0a72e" if kind != "bridge" else "#d9c27a", 0.34))
		var line: PackedVector2Array = shown[i]["line"]
		for side: float in [-1.0, 1.0]:
			var lane := PackedVector2Array()
			for k in line.size():
				lane.append(line[k] + (line[mini(k + 1, line.size() - 1)] - line[maxi(k - 1, 0)]).normalized().orthogonal() * side * shown[i]["wide"] * 0.25)
			out.append(_stroke(_d(lane), "#ffffff", 0.3, ' stroke-dasharray="3 2.6"'))


## ---- 이름

func _name_everything() -> void:
	for station: Array in plan["stations"]:
		labels.append({"text": station[0], "at": Vector2(station[1][0], station[1][1]), "kind": "station", "line": station[2], "from": 0.0, "to": 99.0, "rank": 1})
	for park: Array in plan["parks"]:
		var box := _box(_points(park[1]))
		labels.append({"text": park[0], "at": box.get_center(), "kind": "park", "from": 1.2 if box.get_area() > 9000.0 else 2.2, "to": 99.0, "rank": 3})
	for spot: Array in plan["spots"]:
		labels.append({"text": spot[0], "at": Vector2(spot[1][0], spot[1][1]), "kind": "spot", "sort": spot[2], "from": 2.0, "to": 99.0, "rank": 4})
	for road in roads:
		_name_road(road)
	_open_shops()


## The same name every so often along the road, turned with it.
func _name_road(road: Dictionary) -> void:
	var line: PackedVector2Array = road["line"]
	var gone := 0.0
	var next := 64.0
	var turn := 0
	for i in line.size() - 1:
		var step := line[i].distance_to(line[i + 1])
		while gone + step > next:
			var at := line[i].lerp(line[i + 1], (next - gone) / step)
			var angle := (line[i + 1] - line[i]).angle()
			if absf(angle) > PI * 0.5:
				angle -= signf(angle) * PI
			if BOUNDS.has_point(at):
				var major: bool = road["kind"] != "street"
				## The names in between wait until there is room for them.
				labels.append({"text": road["name"], "at": at, "kind": "road", "angle": angle, "from": (1.15 if major else 1.9) * (1.0 if turn % 4 == 0 else (2.0 if turn % 4 == 2 else 4.0)), "to": 99.0, "rank": 5 if major else 6})
			next += 27.0
			turn += 1
		gone += step


func _open_shops() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = int(plan["seed"]) * 3
	var sorts := ["home", "food", "shop", "home", "cafe", "food", "shop", "care", "home", "school"]
	for y in range(2, _down - 3):
		for x in range(2, _across - 3):
			var plots := lots(x, y)
			if plots.is_empty():
				continue
			for i in 2:
				var sort: String = sorts[rnd.randi() % sorts.size()]
				var names: Array = SHOPS[sort]
				var name: String = names[rnd.randi() % names.size()]
				var plot: PackedVector2Array = plots[rnd.randi() % plots.size()][0]
				labels.append({"text": name, "at": (plot[0] + plot[2]) * 0.5, "kind": "spot", "sort": sort, "from": rnd.randf_range(4.0, 7.5), "to": 99.0, "rank": 8})
