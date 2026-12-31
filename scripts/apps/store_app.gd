class_name StoreApp
extends LifeApp
## The phone's app store. Its one product is a real game by the same makers, so the page says it is an advert,
## says it has nothing to do with the case, and leaves for the real App Store only from one labelled button.

const ID := "store:cctv"


## Real artwork dropped into assets/store is used as soon as it is there.
static func art(name: String) -> Texture2D:
	for ending: String in [".png", ".jpg", ".svg"]:
		var path := "res://assets/store/" + name + ending
		if ResourceLoader.exists(path):
			return load(path)
	return null


func build() -> void:
	_pocket = CaseFile.current.pockets.get(kind, {})
	if not _pocket.has("game"):
		super.build()
		return
	os.director.pocket_seen(kind)
	var made := list_page("스토어", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var game: Dictionary = _pocket["game"]
	var y := _heading(content, 156.0, "예약한 앱")
	var row := Ui.touch(content, Rect2(16, y, Ui.W - 32, 92), _product, TouchArea.Feedback.SHADE)
	row.shade_radius = 14.0
	Ui.panel(row, Rect2(0, 0, Ui.W - 32, 92), Color.WHITE, 14).show_behind_parent = true
	_icon(row, Rect2(14, 14, 64, 64))
	Ui.label(row, str(game["name"]), Rect2(92, 18, 190, 24), 17, Ui.INK, 600)
	Ui.label(row, str(game["line"]), Rect2(92, 42, 190, 20), 13, Ui.GRAY)
	_ad_chip(row, Vector2(92, 64))
	_pill(row, Rect2(row.size.x - 78, 30, 64, 32), "보기")
	y = _heading(content, y + 112.0, "최근 업데이트")
	y = _card(content, y, _pocket["updates"].map(func(app: Array) -> Dictionary: return {"title": app[0], "sub": app[1], "side": app[2], "tone": Ui.GRAY, "tile": app[3]})) + 20.0
	_finish(made, _note(content, y, str(_pocket["note"])))


func opened(what: Dictionary) -> void:
	if what.get("product", false) and pages.size() == 1:
		_product()


func _icon(parent: Node, rect: Rect2) -> void:
	var node := TextureRect.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.texture = art("cctv_icon")
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var face := Ui.panel(parent, rect, Color.BLACK, rect.size.x * 0.22)
	face.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	face.add_child(node)
	node.size = rect.size


func _pill(parent: Node, rect: Rect2, text: String) -> void:
	Ui.panel(parent, rect, Color("e9eefb"), rect.size.y * 0.5)
	Ui.label(parent, text, rect, 14, Ui.BLUE, 700, HORIZONTAL_ALIGNMENT_CENTER)


func _ad_chip(parent: Node, pos: Vector2) -> void:
	Ui.panel(parent, Rect2(pos, Vector2(30, 17)), Color("e4e4ea"), 4)
	Ui.label(parent, "광고", Rect2(pos, Vector2(30, 17)), 10, Color("6d6d75"), 700, HORIZONTAL_ALIGNMENT_CENTER)


func _product() -> void:
	os.director.pocket_seen(ID)
	os.run.track_once("promo_open")
	var game: Dictionary = _pocket["game"]
	var made := list_page("", "스토어", Color.WHITE)
	var content: Control = made["pan"].content
	_icon(content, Rect2(20, 112, 112, 112))
	Ui.para(content, str(game["name"]), Vector2(148, 112), Ui.W - 168, 22, Ui.INK, 700)
	Ui.label(content, str(game["maker"]), Rect2(148, 144, Ui.W - 168, 22), 14, Ui.GRAY)
	_ad_chip(content, Vector2(148, 171))
	Ui.label(content, "오늘 출시된 예약 앱" if os.run.promo_told else "예약함", Rect2(184, 169, 180, 20), 13, Ui.GRAY)
	Ui.label(content, "무료", Rect2(148, 198, 100, 24), 16, Ui.INK, 700)
	Ui.panel(content, Rect2(20, 244, Ui.W - 40, 0.7), Ui.LINE)
	var facts: Array = game["facts"]
	var wide := (Ui.W - 40) / facts.size()
	for i in facts.size():
		Ui.label(content, facts[i][0], Rect2(20 + i * wide, 254, wide, 18), 11, Ui.GRAY, 600, HORIZONTAL_ALIGNMENT_CENTER)
		Ui.label(content, facts[i][1], Rect2(20 + i * wide, 273, wide, 26), 18, Color("5a5a62"), 700, HORIZONTAL_ALIGNMENT_CENTER)
		Ui.label(content, facts[i][2], Rect2(20 + i * wide, 299, wide, 18), 11, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
		if i > 0:
			Ui.panel(content, Rect2(20 + i * wide, 262, 1, 48), Ui.LINE)
	var y := 332.0
	var shots: Array = [1, 2, 3].map(func(i: int) -> Texture2D: return art("cctv_shot_%d" % i)).filter(func(shot: Texture2D) -> bool: return shot != null)
	var go := Ui.fill_button(content, "App Store에서 보기", Rect2(20, y, Ui.W - 40, 48), Ui.BLUE, func() -> void:
		Analytics.track("promo_store", CaseFile.current.id)
		OS.shell_open(str(game["link"])))
	go.name = "Leave"
	y += 68.0
	if not shots.is_empty():
		y += _strip(content, y, shots) + 22.0
	y += Ui.para(content, str(game["about"]), Vector2(20, y), Ui.W - 40, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 5).size.y + 26.0
	y += Ui.para(content, "광고 · 이 게임을 만든 INTEREST의 다른 게임입니다.\n버튼을 누르면 실제 App Store가 열립니다.\n지금 풀고 있는 사건과는 관계가 없습니다.", Vector2(24, y), Ui.W - 48, 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER, 3).size.y
	_finish(made, y)


## The game's own screens, swiped sideways like any store page.
func _strip(content: Control, y: float, shots: Array) -> float:
	var tall := 400.0
	var strip := Pan.make(content, Rect2(0, y, Ui.W, tall), true)
	strip.name = "Shots"
	var x := 20.0
	for shot: Texture2D in shots:
		var across := roundf(tall * shot.get_width() / shot.get_height())
		var face := Ui.panel(strip.content, Rect2(x, 0, across, tall), Color.BLACK, 18)
		face.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		Ui.picture(face, shot, Rect2(0, 0, across, tall))
		x += across + 10.0
	strip.set_extent(x + 10.0)
	return tall
