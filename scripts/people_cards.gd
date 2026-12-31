class_name PeopleCards
extends RefCounted
## Who everyone really was. Opens only after an ending, never while the phone is being solved.

const GAP := 10.0


## True once the player has reached an ending this card waits for.
static func open(case: CaseFile, needs: String) -> bool:
	var seen := EndingRecord.seen_in(case)
	match needs:
		"any":
			return not seen.is_empty()
		"morning":
			return Array(case.moments["morning"]["replies"]).any(func(reply: Dictionary) -> bool: return seen.has(CaseFile.ending_of(reply)))
	return seen.has(needs)


static func ready(case: CaseFile) -> bool:
	return not case.people.is_empty() and open(case, "any")


## Lays the cards in columns and returns the height they took. link(parent, text, spot, case id) draws the button
## to the next case, because the phone and the case list take touches differently.
static func build(parent: Node, case: CaseFile, origin: Vector2, width: float, columns: int, tall: float, link: Callable) -> float:
	var wide := (width - GAP * (columns - 1)) / columns
	for i in case.people.size():
		var spot := Rect2(origin + Vector2((i % columns) * (wide + GAP), (i / columns) * (tall + GAP)), Vector2(wide, tall))
		_card(parent, case, case.people[i], spot, link)
	return ceilf(case.people.size() / float(columns)) * (tall + GAP)


static func _card(parent: Node, case: CaseFile, person: Dictionary, spot: Rect2, link: Callable) -> void:
	var card := Ui.panel(parent, spot, Color(1, 1, 1, 0.07), 16)
	var frame := Rect2(12, 12, (spot.size.y - 24.0) * 0.75, spot.size.y - 24.0)
	var x := frame.end.x + 14.0
	var span := spot.size.x - x - 12.0
	if not open(case, person["needs"]):
		## A closed card names nobody.
		Ui.panel(card, frame, Color(1, 1, 1, 0.05), 10)
		Ui.symbol(card, "lock", Rect2(frame.get_center() - Vector2(13, 13), Vector2(26, 26)), Color(1, 1, 1, 0.3))
		Ui.para(card, "다른 결말에서 열립니다.", Vector2(x, spot.size.y * 0.5 - 12), span, 15, Color(1, 1, 1, 0.42))
		return
	var face := person
	for later: Dictionary in person.get("later", []):
		if open(case, later["needs"]):
			face = face.merged(later, true)
	if str(face.get("scene", "")) == "":
		Ui.panel(card, frame, Color(1, 1, 1, 0.06), 10)
		Ui.symbol(card, "person", Rect2(frame.get_center() - Vector2(28, 28), Vector2(56, 56)), Color(1, 1, 1, 0.32))
	else:
		PhotoScene.make(card, face["scene"], frame).radius = 10.0
	Ui.label(card, face["name"], Rect2(x, 12, span, 26), 18, Color.WHITE, 700)
	Ui.label(card, face["role"], Rect2(x, 37, span, 18), 12, Color(1, 1, 1, 0.55))
	var text := str(face["text"])
	if face.get("tally", false):
		text += "\n" + EndingRecord.tally(case)
	Ui.para(card, text, Vector2(x, 60), span, 14, Color(1, 1, 1, 0.84), 400, HORIZONTAL_ALIGNMENT_LEFT, 2)
	if face.has("next"):
		link.call(card, "다음 폰 보기", Rect2(x, spot.size.y - 44, minf(span, 130.0), 32), face["next"])
