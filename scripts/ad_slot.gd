class_name AdSlot
extends Control
## The place of a native ad between the rows of a list. The ad itself is a system view that iOS draws above the
## game, so this follows the slot every frame and says which part of it may show. While anything of the game
## covers the list, the ad steps aside and the plain card below, already marked as an ad, is what is seen.

const TALL := 150.0

var _os: PhoneShell
var _view: AppView
var _top := 0.0
var _style := {}
var _sent := []


## Rows below move by this much. Without an ad ready there is no slot and nothing moves.
static func enabled_for(case_id: String) -> bool:
	return case_id == CaseShelf.FREE_ID or CaseShelf.PRODUCTS.has(case_id)


static func wanted(shell: PhoneShell, view: AppView) -> bool:
	return enabled_for(CaseFile.current.id) and shell.run.scene == "" and Ads.list_ready(view.kind)


static func card(parent: Node, shell: PhoneShell, view: AppView, y: float, top: float, tint: Color) -> float:
	make(parent, shell, view, Rect2(16, y, Ui.W - 32, TALL), top, 16.0, 16.0, tint)
	return y + TALL + 12.0


## top: where the list's own bar ends.
static func make(parent: Node, shell: PhoneShell, view: AppView, rect: Rect2, top: float, inset: float, radius: float, tint: Color) -> AdSlot:
	var slot := AdSlot.new()
	slot._os = shell
	slot._view = view
	slot._top = top
	var label := GamePreferences.ui("common.adBadge")
	slot._style = {"wide": rect.size.x, "inset": inset, "radius": radius, "tint": tint.to_argb32() & 0xffffff, "label": label}
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.position = rect.position
	slot.size = rect.size
	parent.add_child(slot)
	Ui.panel(slot, Rect2(Vector2.ZERO, rect.size), Color.WHITE, radius)
	var badge := Ui.panel(slot, Rect2(inset, 16, 32, 18), Color("e4e4e9"), 4)
	Ui.label(badge, label, Rect2(0, 0, 32, 18), 11, Color("55555b"), 600, HORIZONTAL_ALIGNMENT_CENTER)
	return slot


func _process(_delta: float) -> void:
	if _os.run.scene != "" or _os.phone_call.active() or not Ads.list_ready(_view.kind):
		_put_away()
		return
	var row := _on_screen(Rect2(Vector2.ZERO, size), get_global_transform_with_canvas())
	var window := _os.list_window(_view.kind)
	if window.has_area():
		var top := maxf(window.position.y, _top)
		window = Rect2(0, top, minf(window.size.x, _view.uncovered()), window.end.y - top)
	window = _on_screen(window, _os.get_global_transform_with_canvas())
	var pan := get_parent().get_parent() as Pan
	if pan:
		window = window.intersection(_on_screen(Rect2(Vector2.ZERO, pan.size), pan.get_global_transform_with_canvas()))
	if not window.has_area() or not window.intersects(row) or not is_visible_in_tree():
		_put_away()
		return
	var next := [row, window]
	if next != _sent and Ads.place_list_ad(_view.kind, self, row, window, _style):
		_sent = next


func _exit_tree() -> void:
	Ads.hide_list_ad(_view.kind, self)


func _put_away() -> void:
	if not _sent.is_empty():
		_sent = []
		Ads.hide_list_ad(_view.kind, self)


## As fractions of the game window, which on a phone is the whole screen.
func _on_screen(rect: Rect2, canvas: Transform2D) -> Rect2:
	var screen := Vector2(get_window().size)
	var drawn := get_viewport().get_final_transform() * canvas * rect
	return Rect2(drawn.position / screen, drawn.size / screen)
