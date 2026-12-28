class_name WeatherApp
extends AppView


func build() -> void:
	var node := page(Color("22345f"), true)
	Ui.gradient(node, Rect2(0, 0, Ui.W, Ui.H), Color("18264a"), Color("566a94"))
	push(node)
	opened({})


func opened(_what: Dictionary) -> void:
	var node := pages[0]
	for child in node.get_children().slice(2):
		child.queue_free()
	var pan := Pan.make(node, Rect2(0, 54, Ui.W, Ui.H - 54))
	var base := pan.content
	Ui.label(base, "마포구", Rect2(0, 36, Ui.W, 40), 30, Color.WHITE, 400, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(base, "2°", Rect2(12, 68, Ui.W, 110), 84, Color.WHITE, 200, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(base, "비 그친 뒤 흐림", Rect2(0, 176, Ui.W, 28), 18, Color(1, 1, 1, 0.85), 500, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(base, "최고 6°  최저 -1°", Rect2(0, 202, Ui.W, 26), 17, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.panel(base, Rect2(16, 262, Ui.W - 32, 138), Color(1, 1, 1, 0.13), 16)
	Ui.label(base, "비는 22시 50분경 그쳤습니다.", Rect2(32, 272, 320, 24), 14, Color.WHITE)
	Ui.panel(base, Rect2(32, 302, Ui.W - 48, 0.7), Color(1, 1, 1, 0.25))
	var hours := Pan.make(base, Rect2(16, 306, Ui.W - 32, 92), true)
	for i in 14:
		var x := 8.0 + i * 58
		Ui.label(hours.content, "지금" if i == 0 else "%d시" % ((StoryClock.hour + i) % 24), Rect2(x, 4, 56, 22), 14, Color.WHITE, 600, HORIZONTAL_ALIGNMENT_CENTER)
		Ui.symbol(hours.content, "cloud", Rect2(x + 15, 28, 26, 26))
		Ui.label(hours.content, "%d°" % [2, 2, 1, 1, 0, 0, -1, -1, 0, 1, 3, 4, 5, 6][i], Rect2(x, 58, 56, 26), 18, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	hours.set_extent(14 * 58 + 16)
	var names := StoryClock.WEEKDAYS
	Ui.panel(base, Rect2(16, 414, Ui.W - 32, 46 * 6 + 8), Color(1, 1, 1, 0.13), 16)
	for i in 6:
		var y := 418.0 + i * 46
		Ui.label(base, "오늘" if i == 0 else names[posmod(StoryClock.day - 27 + i, 7)], Rect2(32, y, 80, 46), 17, Color.WHITE, 600)
		Ui.symbol(base, "sun" if i in [2, 3] else "cloud", Rect2(120, y + 11, 24, 24), Color("ffd84d") if i in [2, 3] else Color.WHITE)
		Ui.label(base, "%d°" % [-1, -3, -5, -4, -2, 0][i], Rect2(180, y, 60, 46), 17, Color(1, 1, 1, 0.6), 500, HORIZONTAL_ALIGNMENT_RIGHT)
		Ui.panel(base, Rect2(254, y + 21, 50, 4), Color("8fd0e8"), 2)
		Ui.label(base, "%d°" % [6, 3, 2, 3, 5, 7][i], Rect2(306, y, 52, 46), 17, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_RIGHT)
	pan.set_extent(760)
