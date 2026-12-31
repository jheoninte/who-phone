class_name SettingsApp
extends AppView

const GUIDE := "잠금 화면을 위로 쓸어 올린 뒤\n네 자리 암호를 넣으면 열립니다.\n\n화면 아래쪽을 위로 쓸면\n홈으로 갑니다.\n천천히 끌어 올리다 멈추면\n앱 전환이 열리고,\n카드를 위로 던지면\n그 앱이 닫힙니다.\n\n홈 화면은 좌우로 넘깁니다.\n왼쪽 가장자리를 오른쪽으로 밀면\n뒤로 갑니다.\n위 왼쪽을 끌어 내리면 알림,\n위 오른쪽을 끌어 내리면\n제어 센터입니다.\n\n사진은 좌우로 넘기고,\n두 번 눌러 확대하고,\n아래로 당겨 닫습니다.\n답장은 제안을 고른 뒤\n보내기를 눌러야 전송됩니다.\n대화의 ＋ 에서는\n열어 본 기록을 보낼 수 있습니다.\n\n사건 목록은 잠금 화면과\n홈 화면의 버튼으로 엽니다.\n상태바 왼쪽 시계를 길게 누르면\n수사 메뉴가 열립니다.\n키보드에서는 Esc가 홈입니다.\n\n네 자리 암호 화면 오른쪽 위의\nAD를 누르고 광고를 끝까지 보면,\n그 화면의 암호를 알려 줍니다.\n광고를 중간에 닫으면\n암호는 나오지 않습니다.\n\n연락이 한동안 없으면\n아직 열지 않은 기록을\n알림으로 알려 줍니다."

var _pan: Pan
var _guide_pan: Pan


func build() -> void:
	var made := list_page(GamePreferences.ui("apps.phoneSettings.title"), "", Ui.PAPER)
	_pan = made["pan"]
	push(made["page"])
	refresh()


func opened(what: Dictionary) -> void:
	refresh()
	if what.get("page", "") == "location":
		pop_all()
		_location()
	elif what.get("page", "") == "screen_wake" and os.run is TaxiRun:
		pop_all()
		_screen_wake()


func page_popped() -> void:
	refresh()


func refresh() -> void:
	var content := _pan.content
	for child in content.get_children().slice(1):
		child.queue_free()
	var profile := Ui.touch(content, Rect2(16, 156, Ui.W - 32, 88), _profile, TouchArea.Feedback.SHADE)
	profile.shade_radius = 12.0
	var card := Ui.panel(profile, Rect2(0, 0, Ui.W - 32, 88), Color.WHITE, 12)
	profile.move_child(card, 0)
	Ui.avatar(profile, CaseFile.current.owner_short, Vector2(46, 44), 56)
	Ui.label(profile, CaseFile.current.owner, Rect2(86, 16, 220, 28), 20, Ui.INK, 600)
	Ui.label(profile, CaseFile.current.account, Rect2(86, 44, 220, 22), 13, Ui.GRAY)
	Ui.symbol(profile, "forward", Rect2(Ui.W - 62, 36, 16, 16), Color("c4c4c8"))
	var y := group(content, 262, [
		{"icon": "wifi", "tint": Ui.BLUE, "title": "Wi-Fi", "value": CaseFile.current.wifi.get("value", CaseFile.current.wifi["name"]) if os.status.wifi_on else GamePreferences.ui("apps.phoneSettings.disabled"), "action": _wifi},
		{"icon": "bluetooth", "tint": Ui.BLUE, "title": "Bluetooth", "toggle": os.bluetooth_on, "change": func(on: bool) -> bool:
			os.bluetooth_on = on
			return true},
	])
	y = group(content, y, [
		{"icon": "bell_off", "tint": Ui.RED, "title": GamePreferences.ui("apps.phoneSettings.rows.notifications"), "value": GamePreferences.ui("apps.phoneSettings.banner"), "action": _notifications},
		{"icon": "speaker", "tint": Color("ff2d55"), "title": GamePreferences.ui("apps.phoneSettings.sound"), "value": GamePreferences.ui("apps.phoneSettings.silent") if os.sound.silent else GamePreferences.ui("apps.phoneSettings.enabled"), "action": _sound},
		{"icon": "moon", "tint": Color("5856d6"), "title": GamePreferences.ui("apps.phoneSettings.focus"), "value": GamePreferences.ui("apps.phoneSettings.disabled"), "action": _focus},
	])
	y = group(content, y, [
		{"icon": "sun", "tint": Ui.BLUE, "title": GamePreferences.ui("apps.phoneSettings.display"), "action": _display},
	] + ([{"icon": "clock", "tint": Ui.BLUE, "title": GamePreferences.ui("apps.phoneSettings.screenWake"), "action": _screen_wake}] if os.run is TaxiRun else []) + ([] if CaseFile.current.wall_notes.is_empty() else [{"icon": "sun", "tint": Color("30b0c7"), "title": GamePreferences.ui("apps.phoneSettings.wallpaper"), "action": _walls}]) + [
		{"icon": "speaker", "tint": Color("ff2d55"), "title": GamePreferences.ui("apps.phoneSettings.silentMode"), "toggle": os.sound.silent, "change": func(_on: bool) -> bool:
			os.toggle_silent()
			return true},
		{"icon": "battery", "tint": Ui.GREEN, "title": GamePreferences.ui("apps.phoneSettings.battery"), "value": "%d%%" % StoryClock.battery, "action": _battery},
	])
	y = group(content, y, [
		{"icon": "location", "tint": Ui.BLUE, "title": GamePreferences.ui("apps.phoneSettings.rows.location_services"), "value": GamePreferences.ui("apps.phoneSettings.enabled") if CaseFile.current.location["on"] else GamePreferences.ui("apps.phoneSettings.disabled"), "action": _location},
	] + ([{"icon": "phone", "tint": Ui.RED, "title": GamePreferences.ui("apps.phoneSettings.rows.blocked_numbers"),
		"value": str(os.run.blocked_contacts().size()), "action": func() -> void: os.open_app("phone", {"page": "blocked"})}]
		if os.director is RoomStory or not os.run.blocked_contacts().is_empty() else []) + [
		{"icon": "heart", "tint": Ui.RED, "title": GamePreferences.ui("passcode.medicalIdButton"), "action": _medical},
		{"icon": "info", "tint": Color("8e8e93"), "title": GamePreferences.ui("apps.phoneSettings.general"), "action": _general},
		{"icon": "info", "tint": Color("8e8e93"), "title": GamePreferences.ui("apps.phoneSettings.about"), "action": _about},
	])
	y = group(content, y, [
		{"icon": "info", "tint": Ui.BLUE, "title": GamePreferences.ui("common.help"), "action": _guide},
	])
	_pan.set_extent(maxf(y + 50.0, Ui.H + 1.0))


func _screen_wake() -> void:
	os.director.pocket_seen("phone:wake")
	var made := list_page(GamePreferences.ui("apps.phoneSettings.screenWake"), GamePreferences.ui("apps.phoneSettings.title"), Ui.PAPER)
	var content: Control = made["pan"].content
	var rows: Array = []
	for entry: Dictionary in TaxiCase.SCREEN_WAKE:
		rows.append({"title": entry["time"], "sub": entry["cause"]})
	var y := group(content, 160, rows)
	var run := os.run as TaxiRun
	if run.morning and run.engine_off:
		y = group(content, y + 16.0, [{"title": "기사석에서 실내 영상 보기", "action": _go_to_cabin}])
	made["pan"].set_extent(maxf(y + 44.0, Ui.H))
	push(made["page"])


func _go_to_cabin() -> void:
	os.open_driver()
	if os.driver_seat.visible:
		os.driver_seat.show_interior()


func _walls() -> void:
	var made := list_page(GamePreferences.ui("apps.phoneSettings.wallpaper"), GamePreferences.ui("apps.phoneSettings.title"), Ui.PAPER)
	var names := [CaseFile.current.wallpaper, CaseFile.current.home_wallpaper]
	for i in 2:
		var x := 28.0 + i * 174.0
		PhotoScene.make(made["pan"].content, names[i], Rect2(x, 166, 160, 346)).radius = 20.0
		for line: Array in [[GamePreferences.ui("apps.phoneSettings.lockScreen") if i == 0 else GamePreferences.ui("apps.phoneSettings.homeScreen"), 524, 13, Ui.GRAY], [CaseFile.current.wall_notes[i][0], 546, 16, Ui.INK], [CaseFile.current.wall_notes[i][1], 570, 13, Ui.GRAY]]:
			Ui.label(made["pan"].content, line[0], Rect2(x, line[1], 160, 22), line[2], line[3], 600 if line[2] == 16 else 400, HORIZONTAL_ALIGNMENT_CENTER)
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])


func _wifi() -> void:
	var made := list_page("Wi-Fi", GamePreferences.ui("apps.phoneSettings.title"), Ui.PAPER)
	var content: Control = made["pan"].content
	var y := group(content, 160, [{"title": "Wi-Fi", "toggle": os.status.wifi_on, "change": func(on: bool) -> bool:
		os.status.wifi_on = on
		os.status.queue_redraw()
		return true}])
	group(content, y, CaseFile.current.wifi["rows"], CaseFile.current.wifi["footer"])
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])


func _battery() -> void:
	var made := list_page(GamePreferences.ui("apps.phoneSettings.battery"), GamePreferences.ui("apps.phoneSettings.title"), Ui.PAPER)
	var content: Control = made["pan"].content
	var y := group(content, 160, [
		{"title": GamePreferences.ui("apps.phoneSettings.batteryLevel"), "value": "%d%%" % StoryClock.battery},
		{"title": GamePreferences.ui("apps.phoneSettings.lowPower"), "toggle": os.status.low_power, "change": func(on: bool) -> bool:
			os.status.low_power = on
			os.status.queue_redraw()
			return true},
	])
	var fed := StoryClock.charging()
	group(content, y, [{"title": GamePreferences.ui("apps.phoneSettings.chargeState") if fed else GamePreferences.ui("apps.phoneSettings.lastCharge"), "value": GamePreferences.ui("apps.phoneSettings.charging") if fed else CaseFile.current.charged}], "" if fed else GamePreferences.ui("apps.phoneSettings.notCharging"))
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])


func _location() -> void:
	var made := list_page(GamePreferences.ui("apps.phoneSettings.rows.location_services"), GamePreferences.ui("apps.phoneSettings.title"), Ui.PAPER)
	var rows: Array = CaseFile.current.location["rows"].duplicate(true)
	for row: Dictionary in rows:
		if row.get("id", "") == "location_sharing":
			row["title"] = GamePreferences.ui("apps.phoneSettings.rows.location_sharing")
			if os.run.get("share_off"):
				row["value"] = GamePreferences.ui("common.off")
			elif GamePreferences.language == "ja":
				row["value"] = GamePreferences.ui("common.on")
	if os.run.get("share_off"):
		rows = rows.filter(func(row: Dictionary) -> bool: return not row.get("requires_sharing", false))
	rows[0].merge({"toggle": CaseFile.current.location["on"], "change": func(_on: bool) -> bool:
		os.sound.play("error", -14.0)
		os.alert.present(GamePreferences.ui("apps.phoneSettings.lockedTitle"), GamePreferences.ui("apps.phoneSettings.screenTimeLock"), [[GamePreferences.ui("common.confirm"), Callable()]])
		return false})
	if os.director is RoomStory:
		rows.append({"title": GamePreferences.ui("apps.phoneSettings.findDevice"), "action": _room_devices})
	group(made["pan"].content, 160, rows, CaseFile.current.location["footer"])
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])


func _room_devices() -> void:
	var story := os.director as RoomStory
	var rows: Array = [{"title": GamePreferences.ui("apps.phoneSettings.thisDevice")}]
	if story.run.linked_phone_rung:
		rows.append({"title": GamePreferences.ui("apps.phoneSettings.newDevice"), "value": GamePreferences.ui("apps.phoneSettings.signedOut")})
	else:
		rows.append({"title": GamePreferences.ui("apps.phoneSettings.newDevice")})
		rows.append({"title": GamePreferences.ui("apps.phoneSettings.ringDevice"), "action": func() -> void:
			story.ring_linked_phone()
			if story.run.linked_phone_rung:
				pop()
				_room_devices()})
	_plain(GamePreferences.ui("apps.phoneSettings.findDevice"), rows)

func _medical() -> void:
	var node := page(Ui.PAPER)
	back_button(node, GamePreferences.ui("apps.phoneSettings.title"))
	Ui.label(node, GamePreferences.ui("passcode.medicalIdButton"), Rect2(100, 58, Ui.W - 200, 32), 17, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	MedicalCard.build(node, 112)
	push(node)


func _about() -> void:
	var made := list_page(GamePreferences.ui("apps.phoneSettings.info"), GamePreferences.ui("apps.phoneSettings.title"), Ui.PAPER)
	group(made["pan"].content, 160, [
		{"title": GamePreferences.ui("apps.phoneSettings.name"), "value": CaseFile.current.device_name if CaseFile.current.device_name != "" else "%s의 휴대폰" % CaseFile.current.owner},
		{"title": GamePreferences.ui("apps.phoneSettings.model"), "value": GamePreferences.ui("apps.phoneSettings.modelNumber")},
		{"title": GamePreferences.ui("apps.names.photos"), "value": "%d" % os.run.library().size()},
		{"title": GamePreferences.ui("apps.phoneSettings.storage"), "value": CaseFile.current.storage},
		{"title": GamePreferences.ui("apps.phoneSettings.system"), "value": "18.2"},
	])
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])


func _profile() -> void:
	var made := list_page(CaseFile.current.owner, GamePreferences.ui("apps.phoneSettings.title"), Ui.PAPER)
	var content: Control = made["pan"].content
	Ui.avatar(content, CaseFile.current.owner_short, Vector2(Ui.W * 0.5, 196), 84)
	Ui.label(content, CaseFile.current.owner, Rect2(20, 250, Ui.W - 40, 32), 24, Ui.INK, 700, HORIZONTAL_ALIGNMENT_CENTER)
	var rows := [
		{"title": GamePreferences.ui("apps.phoneSettings.age"), "value": CaseFile.current.age},
		{"title": GamePreferences.ui("apps.phoneSettings.birthday"), "value": CaseFile.current.birthday},
		{"title": GamePreferences.ui("apps.phoneSettings.account"), "value": CaseFile.current.account.get_slice(" · ", 0)},
		{"title": GamePreferences.ui("apps.names.cloud"), "value": GamePreferences.ui("apps.phoneSettings.enabled")},
	]
	if CaseFile.current.other_devices != "":
		rows.append({"title": GamePreferences.ui("apps.phoneSettings.linkedDevices"), "action": func() -> void:
			os.sound.play("error", -14.0)
			os.alert.present(GamePreferences.ui("apps.phoneSettings.faceMismatch"), CaseFile.current.other_devices, [[GamePreferences.ui("common.confirm"), Callable()]])})
	group(content, 302, rows, GamePreferences.ui("apps.phoneSettings.accountStorage"))
	made["pan"].set_extent(Ui.H + 1.0)
	push(made["page"])


func _notifications() -> void:
	_plain(GamePreferences.ui("apps.phoneSettings.rows.notifications"), [
		{"title": GamePreferences.ui("apps.phoneSettings.allowNotices"), "value": GamePreferences.ui("apps.phoneSettings.enabled")},
		{"title": GamePreferences.ui("common.preview"), "value": CaseFile.current.previews},
		{"title": GamePreferences.ui("apps.names.messages"), "value": GamePreferences.ui("apps.phoneSettings.banner")},
		{"title": GamePreferences.ui("apps.names.phone"), "value": GamePreferences.ui("apps.phoneSettings.banner")},
		{"title": GamePreferences.ui("apps.phoneSettings.lockScreen"), "value": GamePreferences.ui("apps.phoneSettings.disabled")},
	], GamePreferences.ui("apps.phoneSettings.noticeOrigin"))


func _focus() -> void:
	_plain(GamePreferences.ui("apps.phoneSettings.focus"), [
		{"title": GamePreferences.ui("apps.phoneSettings.doNotDisturb"), "value": GamePreferences.ui("apps.phoneSettings.disabled")},
		{"title": GamePreferences.ui("apps.phoneSettings.sleep"), "value": GamePreferences.ui("apps.phoneSettings.disabled")},
		{"title": GamePreferences.ui("apps.phoneSettings.work"), "value": GamePreferences.ui("apps.phoneSettings.disabled")},
	], GamePreferences.ui("apps.phoneSettings.focusOff"))


func _sound() -> void:
	_plain(GamePreferences.ui("apps.phoneSettings.sound"), [
		{"title": GamePreferences.ui("apps.phoneSettings.ringtone"), "value": GamePreferences.ui("apps.phoneSettings.standard")},
		{"title": GamePreferences.ui("apps.phoneSettings.messageTone"), "value": GamePreferences.ui("apps.phoneSettings.standard")},
		{"title": GamePreferences.ui("apps.phoneSettings.volume"), "value": "%d%%" % int(os.sound.volume * 100.0)},
		{"title": GamePreferences.ui("apps.phoneSettings.silentMode"), "value": GamePreferences.ui("apps.phoneSettings.enabled") if os.sound.silent else GamePreferences.ui("apps.phoneSettings.disabled")},
	], GamePreferences.ui("apps.phoneSettings.silentSwitch"))


func _display() -> void:
	_plain(GamePreferences.ui("apps.phoneSettings.display"), [
		{"title": GamePreferences.ui("apps.phoneSettings.brightness"), "value": "72%"},
		{"title": GamePreferences.ui("apps.phoneSettings.autoLock"), "value": CaseFile.current.auto_lock},
		{"title": GamePreferences.ui("apps.phoneSettings.textSize"), "value": GamePreferences.ui("apps.phoneSettings.standard")},
		{"title": GamePreferences.ui("apps.phoneSettings.appearance"), "value": GamePreferences.ui("apps.phoneSettings.light")},
		{"title": GamePreferences.ui("apps.phoneSettings.wallpaper"), "value": GamePreferences.ui("apps.names.photos")},
		{"title": "True Tone", "value": GamePreferences.ui("apps.phoneSettings.enabled")},
	])


func _general() -> void:
	_plain(GamePreferences.ui("apps.phoneSettings.general"), [
		{"title": GamePreferences.ui("apps.phoneSettings.info"), "action": _about},
		{"title": GamePreferences.ui("apps.phoneSettings.cellular"), "value": "LTE"},
		{"title": GamePreferences.ui("apps.phoneSettings.dateTime"), "value": GamePreferences.ui("apps.phoneSettings.automatic")},
		{"title": "언어 및 지역", "value": "한국어"},
		{"title": "키보드", "value": "한국어"},
		{"title": GamePreferences.ui("apps.phoneSettings.wallpaper"), "value": GamePreferences.ui("apps.names.photos")},
	])


func _guide() -> void:
	var made := list_page(GamePreferences.ui("common.help"), GamePreferences.ui("apps.phoneSettings.title"), Ui.PAPER)
	_guide_pan = made["pan"]
	var content: Control = made["pan"].content
	var text := Ui.para(content, GUIDE, Vector2(24, 160), Ui.W - 48, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 6)
	made["pan"].set_extent(maxf(180.0 + text.size.y + 40.0, Ui.H + 1.0))
	push(made["page"])


func _plain(title: String, rows: Array, footer := "") -> void:
	var made := list_page(title, GamePreferences.ui("apps.phoneSettings.title"), Ui.PAPER)
	var y := group(made["pan"].content, 160, rows, footer)
	made["pan"].set_extent(maxf(y + 40.0, Ui.H + 1.0))
	push(made["page"])
