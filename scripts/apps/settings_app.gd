class_name SettingsApp
extends AppView

var _pan: Pan


func build() -> void:
	var made := list_page("설정", "", Ui.PAPER)
	_pan = made["pan"]
	push(made["page"])
	refresh()


func opened(_what: Dictionary) -> void:
	refresh()


func page_popped() -> void:
	refresh()


func refresh() -> void:
	var content := _pan.content
	for child in content.get_children().slice(1):
		child.queue_free()
	var profile := Ui.panel(content, Rect2(16, 156, Ui.W - 32, 80), Color.WHITE, 12)
	Ui.avatar(profile, CaseFile.current.owner_short, Vector2(46, 40), 56)
	Ui.label(profile, CaseFile.current.owner, Rect2(86, 14, 240, 30), 20, Ui.INK, 600)
	Ui.label(profile, "Apple 계정, iCloud", Rect2(86, 42, 240, 22), 13, Ui.GRAY)
	var y := group(content, 262, [
		{"icon": "wifi", "tint": Ui.BLUE, "title": "Wi-Fi", "value": CaseFile.current.wifi["name"] if os.status.wifi_on else "끔", "action": _wifi},
		{"icon": "bluetooth", "tint": Ui.BLUE, "title": "Bluetooth", "toggle": os.bluetooth_on, "change": func(on: bool) -> bool:
			os.bluetooth_on = on
			return true},
	])
	y = group(content, y, [
		{"icon": "speaker", "tint": Color("ff2d55"), "title": "무음 모드", "toggle": os.sound.silent, "change": func(_on: bool) -> bool:
			os.toggle_silent()
			return true},
		{"icon": "battery", "tint": Ui.GREEN, "title": "배터리", "value": "%d%%" % StoryClock.battery, "action": _battery},
	])
	y = group(content, y, [
		{"icon": "location", "tint": Ui.BLUE, "title": "위치 서비스", "value": "켬" if CaseFile.current.location["on"] else "끔", "action": _location},
		{"icon": "heart", "tint": Ui.RED, "title": "의료 정보", "action": _medical},
		{"icon": "info", "tint": Color("8e8e93"), "title": "이 iPhone에 관하여", "action": _about},
	])
	_pan.set_extent(maxf(y + 50.0, Ui.H + 1.0))


func _wifi() -> void:
	var made := list_page("Wi-Fi", "설정", Ui.PAPER)
	var content: Control = made["pan"].content
	var y := group(content, 160, [{"title": "Wi-Fi", "toggle": os.status.wifi_on, "change": func(on: bool) -> bool:
		os.status.wifi_on = on
		os.status.queue_redraw()
		return true}])
	group(content, y, CaseFile.current.wifi["rows"], CaseFile.current.wifi["footer"])
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])


func _battery() -> void:
	var made := list_page("배터리", "설정", Ui.PAPER)
	var content: Control = made["pan"].content
	var y := group(content, 160, [
		{"title": "배터리 잔량", "value": "%d%%" % StoryClock.battery},
		{"title": "저전력 모드", "toggle": os.status.low_power, "change": func(on: bool) -> bool:
			os.status.low_power = on
			os.status.queue_redraw()
			return true},
	])
	group(content, y, [{"title": "마지막 충전", "value": CaseFile.current.charged}], "이 iPhone은 충전 중이 아닙니다.")
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])


func _location() -> void:
	var made := list_page("위치 서비스", "설정", Ui.PAPER)
	var rows: Array = CaseFile.current.location["rows"].duplicate(true)
	rows[0].merge({"toggle": CaseFile.current.location["on"], "change": func(_on: bool) -> bool:
		os.sound.play("error", -14.0)
		os.alert.present("변경할 수 없음", "화면 시간 암호로 잠겨 있습니다.", [["확인", Callable()]])
		return false})
	group(made["pan"].content, 160, rows, CaseFile.current.location["footer"])
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])


func _medical() -> void:
	var node := page(Ui.PAPER)
	back_button(node, "설정")
	Ui.label(node, "의료 정보", Rect2(100, 58, Ui.W - 200, 32), 17, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	MedicalCard.build(node, 112)
	push(node)


func _about() -> void:
	var made := list_page("정보", "설정", Ui.PAPER)
	group(made["pan"].content, 160, [
		{"title": "이름", "value": "%s의 iPhone" % CaseFile.current.owner},
		{"title": "모델명", "value": "iPhone 15"},
		{"title": "사진", "value": "%d" % os.run.library().size()},
		{"title": "저장 공간", "value": "128GB 중 101GB 사용"},
	])
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])
