class_name TaxiRun
extends CaseRuntime

var driver_lines: Array = []
var engine_off := false
var rear_seat_answers: Array[String] = []
var report_made := false
var cabin_shift := -4
var cabin_attempts := 0
var cabin_aligned := false
var voicemail_heard := false
var voicemail_clear := false
var reservation_delivered := false
var correction_received := false
var bank_return_read := false
var headlights_progress := 0.0
var voicemail_erased := false
var restored_chat_erased := false
var footage_overwritten := false


func restore(saved: Dictionary) -> void:
	super(saved)
	# The original episode saved two sample calls at the bottom of the log.
	if calls.size() >= 2 and calls[-2].get("day") == 22 and calls[-2].get("time") == "23:40" and calls[-1].get("day") == 22 and calls[-1].get("time") == "22:36":
		calls.resize(calls.size() - 2)
		calls.append_array(CaseFile.current.calls())


func deleted_library() -> Array:
	var photos := super()
	return photos.filter(func(photo: Dictionary) -> bool: return photo["id"] != "chat") if restored_chat_erased else photos


func _morning_records() -> bool:
	return morning and engine_off


func scene_beats(ending: String) -> Array:
	var beats := super(ending)
	if ending == "taxi_morning_dark":
		beats[2][2]["rows"] = [
			_submission_row("두 시계가 맞은 화면", cabin_aligned and solved("morning")),
			_submission_row("하린의 14초", voicemail_clear),
			_submission_row("되살린 대화와 402호 사진", pocket_read.has("taxi:restored_chat") and not restored_chat_erased),
			_submission_row("원본을 달라는 문자", pocket_read.has("taxi:sister_capture")),
			_submission_row("돌려보낸 돈", bank_return_read),
			_submission_row("석 달 전 접수증", driver_lines.size() == 4 and read_mail.has("repair")),
		]
	return beats


func _submission_row(title: String, found: bool) -> Array:
	return [title, "확보", "check"] if found else [title, "미확인", "blank"]


func inbox() -> Array:
	var mails := super()
	if correction_received:
		mails.push_front({"id": "insurance_correction", "from": "다온손해보험", "subject": "운전자 정정 요청 접수", "time": "12월 23일 09:20", "sort_minutes": 586640, "locked": false,
			"body": "9월 22일 사고의 운전자 정정 요청이 접수되었습니다.\n상태: 확인 중"})
	return mails

var saw_dash := false
var saw_mirror := false
var saw_face := false
var saw_room := false
var saw_chat := false
var saw_selfie := false
var watched_hidden := false
var watched_chat := false
var watched_note := false
var shared_watch := false
var sister_saw_secret := false
var asked_secret := false
var expose_truth := false
var caught_name := false
var caught_drop := false
var arrived := false
var ignored := 0
var step := 0
var step_at := 0
var nudge_at := 0
var morning_at := 0
var saw_sangsu := false
var saw_hapjeong := false
var saw_mangwon := false

const NEVER := -1


func photo_marks(pid: String) -> void:
	if pid == "sister_capture":
		pocket_read["taxi:sister_capture"] = true
	if pid == "dash":
		saw_dash = true
	if pid == "mirror":
		saw_mirror = true
	if pid == "face" or pid == "selfie":
		saw_face = true
	if pid == "selfie":
		saw_selfie = true
	if pid == "chat":
		saw_chat = true
	if pid == "room" or pid == "chat" or pid == "door":
		saw_room = true


func mark_place(place_id: String) -> void:
	if place_id == "sangsu":
		saw_sangsu = true
	if place_id == "hapjeong":
		saw_hapjeong = true
	if place_id == "mangwon":
		saw_mangwon = true
	if place_id in ["sangsu", "hapjeong", "mangwon", "seogyo"]:
		saw_map = true


func has_everything() -> bool:
	return call_handled and driver_lines.size() == 4 and report_made


func can_offer_choice() -> bool:
	return has_everything() and arrived and not choice_offered and ending_id == ""


func question(moment: String) -> String:
	if moment == "night" and ignored >= 2:
		return "계속 기다리게 하실 건가요? 그 폰을 주세요."
	if moment == "night" and expose_truth:
		return "움직이지 마세요. 폰은 그대로 건네 주세요."
	return super(moment)


func closing_note(ending: String) -> String:
	match ending:
		"taxi_dokyeong", "taxi_morning_dokyeong":
			if sister_saw_secret or expose_truth:
				return "\n\n숨긴 기록을 본 뒤에 폰을 건넸다는 것은, 임도경도 알고 있습니다."
			if caught_name or caught_drop:
				return "\n\n이름이나 하차 지점을 물은 뒤에도, 폰은 망원 쪽으로 갔습니다."
		"taxi_police":
			if asked_secret or note_opened:
				return "\n\n대신 당신이 한 줄을 덧붙입니다. 01:21 뒤로 정하린의 답은 없고, 메모에는 운전대를 언니가 잡았다고 적혀 있습니다."
	return ""


func clue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	if call_handled:
		lines.append("7741의 전화")
	if saw_dash:
		lines.append("계기판의 메모")
	if saw_mirror:
		lines.append("백미러")
	if saw_face:
		lines.append("긴 머리")
	if saw_room:
		lines.append("402호")
	if saw_chat:
		lines.append("01:21 캡처")
	if expose_truth:
		lines.append("하린이 아니라는 말")
	if note_opened:
		lines.append("잠긴 메모")
	if saw_sangsu:
		lines.append("상수동")
	if saw_hapjeong:
		lines.append("합정 하차")
	if saw_mangwon:
		lines.append("망원 목적지")
	if deleted_seen:
		lines.append("삭제된 기록")
	if cloud_opened:
		lines.append("지우지 않은 기록")
	if arrived:
		lines.append("양쪽의 연락")
	if morning_photo_seen:
		lines.append("아침의 열쇠")
	for id in [ending_id, morning_ending]:
		if id != "":
			lines.append(CaseFile.current.ending(id)["title"])
	return lines


func hint_text(unlocked: bool) -> String:
	if not unlocked:
		return CaseFile.current.passcode_hint
	if morning_ending != "" or (ending_id != "" and ending_id != CaseFile.current.continues):
		return "이 선택은 기록에 남았습니다. 시계를 길게 눌러 결말 기록을 열면 물음으로 돌아가 다른 답을 고를 수 있습니다."
	if morning:
		if not cabin_aligned:
			return "설정의 화면 켜짐 기록을 열고 기사석의 실내 영상에서 불빛 사이 간격을 맞추세요."
		if not voicemail_clear:
			return "음성 메시지에서 ‘소리 키워 다시 듣기’를 누르세요."
		return "남 형사에게 하린의 음성 메시지를 보내세요."
	if not call_handled:
		return "잠시 기다리면 저장되지 않은 번호의 전화가 옵니다. 받거나 거절한 뒤의 문자를 보세요."
	match driver_lines.size():
		0:
			return "왼쪽 가장자리를 밀어 기사석을 여세요. 운행일지에는 호출 앱과 다른 하차 기록이 있습니다."
		1:
			return "전화한 사람이 차에 두고 내렸다고 한 물건을 떠올려 보세요. 운행일지의 탑승 기록과 맞춰 보세요."
		2:
			return "검은 코트의 손님입니다. 사진에서 그 코트를 찾거나 잠긴 메모의 하차 시각을 확인하세요."
		3:
			if not note_opened:
				return "‘내린 뒤에’의 암호는 운행일지에 적은 실제 하차 시각입니다."
			return "메일 ‘수리 접수증’에 적힌 연락처를 지금 문자를 보내는 번호와 비교하세요."
	return "운행일지에 네 문장을 기록했습니다. 이제 망원에서 연락한 사람에게 답할 수 있습니다."


func _read_harin() -> bool:
	var thread := thread_by_id("harin")
	return not thread.is_empty() and not bool(thread["unread"])


func stall_hint() -> Dictionary:
	if morning_ending != "" or (ending_id != "" and ending_id != CaseFile.current.continues):
		return {}
	if morning:
		if not pocket_read.has("phone:wake"):
			return stall_note("settings", "설정에서 화면 켜짐 기록을 확인해 보세요. 영상의 불빛과 비교할 수 있어요.")
		if not cabin_aligned:
			return {}
		if not voicemail_clear and inquiry_step >= 1:
			return stall_note("voicemail", "하린의 음성 메시지를 소리 키워 다시 들어 보세요.")
		return {}
	if choice_offered:
		return stall_note("messages", "망원 쪽 번호의 물음에 답해 보세요.", true)
	if driver_lines.size() == 3 and not note_opened:
		return stall_note("notes", "기사석에 적힌 하차 시각으로 잠긴 메모를 열어 보세요.")
	return {}
