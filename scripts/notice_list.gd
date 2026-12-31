class_name NoticeList
extends RefCounted
## Notification cards shared by the lock screen, notification centre and the banner.


static func card(parent: Node, notice: Dictionary, rect: Rect2, action: Callable, tone := Color(0.17, 0.19, 0.27, 0.8)) -> TouchArea:
	var node := Ui.touch(parent, rect, action, TouchArea.Feedback.SHADE)
	node.shade_radius = 22.0
	node.shade_color = Color(1, 1, 1, 0.12)
	Ui.panel(node, Rect2(Vector2.ZERO, rect.size), tone, 22).show_behind_parent = true
	Ui.image(node, "icons/" + str(notice["icon"]) if notice.has("icon") else HomeScreen.icon_asset(notice["app"]), Rect2(13, rect.size.y * 0.5 - 19, 38, 38))
	var status := str(notice.get("status", ""))
	if status in ["normal", "error"]:
		var tone_status := Color("217a4b") if status == "normal" else Color("636870")
		var badge := Ui.panel(node, Rect2(39, rect.size.y * 0.5 + 5, 18, 18), tone_status, 9)
		Ui.label(badge, "✓" if status == "normal" else "!", Rect2(0, 0, 18, 18), 12, Color.WHITE, 700, HORIZONTAL_ALIGNMENT_CENTER)
		badge.set_meta("notice_status", status)
	Ui.label(node, notice["title"], Rect2(63, 11, rect.size.x - 140, 22), 15, Color.WHITE, 600)
	Ui.label(node, notice.get("time", "지금"), Rect2(rect.size.x - 84, 11, 70, 20), 13, Color(1, 1, 1, 0.55), 400, HORIZONTAL_ALIGNMENT_RIGHT)
	var body := Ui.para(node, notice["body"], Vector2(63, 31), rect.size.x - 78, 15, Color(1, 1, 1, 0.92), 400, HORIZONTAL_ALIGNMENT_LEFT, -2)
	body.max_lines_visible = 2
	body.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return node


static func height(notice: Dictionary, width: float) -> float:
	return 66.0 if Ui.measure(notice["body"], 15, 400, width - 78).y < 30.0 else 86.0


## Newest first. Returns the height used.
static func stack(parent: Node, notices: Array, width: float, on_tap: Callable, tone := Color(0.17, 0.19, 0.27, 0.8)) -> float:
	var y := 0.0
	for notice in notices:
		var tall := height(notice, width)
		card(parent, notice, Rect2(0, y, width, tall), on_tap.bind(notice), tone)
		y += tall + 8.0
	return y
