extends LifeApp

const TEMPERATURES := ["2.4", "2.3", "2.2", "2.1", "2.1", "2.0", "2.0", "7.6", "13.2", "16.9"]
const GREEN := Color("287557")
const AMBER := Color("955522")

var _readings: Control
var _pan: Pan
var _latest := -1


func build() -> void:
	if kind == "observatory":
		_build_observatory()
		return
	var made := list_page("생활관", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var header := Ui.gradient(content, Rect2(16, 158, Ui.W - 32, 101), Color("284750"), Color("183039"), 18)
	Ui.label(header, "12월 22일 화요일", Rect2(16, 13, 300, 22), 14, Color("c4d9d9"))
	Ui.label(header, "518호", Rect2(16, 41, 230, 42), 30, Color.WHITE, 700)
	var rows: Array = []
	for id: String in CaseFile.current.pockets["residence"]["records"]:
		var entry := CaseFile.current.pocket_entry(id)
		rows.append({"title": entry["title"], "sub": entry["summary"], "side": "›", "action": _open_record.bind(id)})
	_finish(made, _card(content, 279, rows))


func _open_record(id: String) -> void:
	os.director.pocket_seen(id)
	var entry := CaseFile.current.pocket_entry(id)
	var run := os.run as DormRun
	if id == "residence:roll_call" and run.final_roll_call:
		entry["status"] = "✓ 점호는 끝났습니다. 전원 확인"
		entry["record"] = "송수아 · 확인\n윤새봄 · 확인\n당직 · 확인"
	elif id == "residence:roll_call" and run.roll_call_corrected:
		entry["status"] = "윤새봄 · 확인 중"
		entry["record"] += "\n\n당직실 수정: 윤새봄 재실 → 확인 중"
	elif id == "residence:reports" and run.report_filed_again:
		entry["status"] = "네 번째 신고 · 확인 중"
		entry["record"] += "\n옥상 비상 버튼이 고장 나 있습니다. 어젯밤 제가 갇혔습니다. · 접수"
	elif id == "residence:reports" and run.completion_reopened:
		entry["status"] = "조치 여부 재확인 중"
	elif id == "residence:reports" and run.revised_log_signed:
		entry["status"] = "✓ 정상 처리로 종결"
		entry["record"] += "\n운영팀에서 정상 처리로 종결했습니다."
		entry.erase("scene")
	elif id == "residence:reports" and run.manager_took_phone:
		entry["status"] = "✓ 12월 22일 02:38 조치 완료"
		entry["record"] += "\n12월 22일 02:38 조치 완료"
		entry.erase("scene")
	var made := list_page(entry["title"], "생활관", Ui.PAPER)
	var content: Control = made["pan"].content
	var y := 158.0
	if entry.has("status"):
		Ui.label(content, entry["status"], Rect2(24, y, Ui.W - 48, 24), 15, GREEN, 700)
		y += 33.0
	if entry.has("scene"):
		PhotoScene.make(content, entry["scene"], Rect2(16, y, Ui.W - 32, 180)).radius = 14.0
		y += 194.0
	_finish(made, _words(content, y, entry["summary"], entry["record"]))


func _build_observatory() -> void:
	var made := list_page("관측함", "", Ui.PAPER)
	_pan = made["pan"]
	var content := _pan.content
	PhotoScene.make(content, "dorm_station", Rect2(16, 158, Ui.W - 32, 170)).radius = 14.0
	var y := _words(content, 340, "옥상 관측함 · 봄이", "10분 간격으로 기온을 기록합니다. 센서 분리 가능(교정용).\n갑자기 5도 넘게 오르면 알림. 햇빛이거나, 고장이거나, 누가 손으로 잡은 것.")
	y = _heading(content, y + 16, "12월 22일 관측 기록")
	_readings = Ui.layer(content)
	_readings.position.y = y
	_finish(made, y)
	StoryClock.minute_changed.connect(_clock_changed)
	_update_readings()


func opened(_what: Dictionary) -> void:
	if kind == "observatory":
		_update_readings()


func _clock_changed(_hour: int, _minute: int) -> void:
	_update_readings()


func _update_readings() -> void:
	var minutes_since_first := StoryClock.total() - (22 * 1440 + 30)
	var latest := clampi(minutes_since_first / 10, 0, TEMPERATURES.size() - 1)
	if latest != _latest:
		_latest = latest
		Ui.clear(_readings)
		var rows: Array = []
		for step in range(latest, -1, -1):
			var minute := 30 + step * 10
			var abnormal := minute >= 100
			rows.append({"title": "%02d:%02d" % [minute / 60, minute % 60], "sub": "이상값" if abnormal else "정상",
				"side": TEMPERATURES[step] + " °C", "tone": AMBER if abnormal else GREEN})
		var end := _card(_readings, 0.0, rows)
		end = _words(_readings, end + 14.0, "손으로 잰 값", "12월 20일  ·  —\n비 많이 와서 못 올라감. 하루 더 재기.\n\n12월 22일  ·  —")
		_pan.set_extent(maxf(_readings.position.y + end + 44.0, Ui.H + 1.0))
	if os.front == kind and not os.locked and StoryClock.total() >= DormCase.ANOMALY_AT:
		os.director.pocket_seen("observatory:anomaly")
