class_name TaxiRun
extends CaseRuntime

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
	return call_handled and saw_face and saw_mirror and saw_room and saw_chat and note_opened and saw_sangsu and saw_hapjeong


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
		"taxi_morning_dark":
			if note_opened and saw_room:
				return "\n\n01:21의 캡처와 0922 메모는, 폰을 끄기 전에 이미 남겨 두었습니다."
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
		if not morning_photo_seen:
			return "사진에 아침의 뒷좌석이 추가됐습니다. 열쇠의 태그를 보세요."
		if not morning_mail_read:
			return "메일함에 402호 소식이 있습니다."
		if not cloud_opened:
			return "클라우드의 잠긴 백업을 보세요. 암호는 택시에 오른 시각입니다."
		return "합정 쪽 번호가 폰을 누구에게 줄지 묻습니다."
	if not call_handled:
		return "잠시 기다리면 저장되지 않은 번호의 전화가 옵니다. 받거나 거절한 뒤의 문자를 보세요."
	if not _read_harin():
		return "메시지에서 정하린을 보세요. 어젯밤 상수동 402호가 있습니다."
	if not saw_face:
		return "사진의 임지안을 보세요. 긴 머리인지, 전화한 사람과 같은지도 보세요."
	if not saw_dash:
		return "사진의 계기판을 보세요. 메모에는 합정 하차가 적혀 있습니다."
	if not saw_sangsu or not saw_hapjeong:
		return "지도를 보세요. 완료 알림은 망원이고, 마지막 위치는 합정입니다. 00:42의 위치는 상수동입니다."
	if not deleted_unlocked or not hidden_unlocked:
		return "사진의 숨긴 항목과 최근 삭제된 항목을 여세요. 암호는 정하린이 말한 402호입니다."
	if not saw_room:
		return "숨긴 사진의 빈 방과, 삭제된 402호 문을 보세요."
	if not saw_chat:
		return "최근 삭제된 항목의 01:22 캡처를 보세요. 마지막 말은 01:21입니다."
	if not saw_mirror:
		return "사진의 백미러를 보세요. 뒷길이 비어 있습니다."
	if not note_opened:
		return "메모의 '절대 열지 말 것'을 여세요. 암호는 메일함에 적힌 사고 날짜입니다."
	if not arrived and not choice_offered:
		return "볼 것은 다 봤습니다. 두 번호가 곧 이쪽으로 옵니다."
	return "망원 쪽 번호가 폰을 달라고 합니다. 확인한 기록으로 물어볼 수 있고, 그 답에 따라 밤이 갈립니다."


func _read_harin() -> bool:
	var thread := thread_by_id("harin")
	return not thread.is_empty() and not bool(thread["unread"])


func stall_hint() -> Dictionary:
	if morning_ending != "" or (ending_id != "" and ending_id != CaseFile.current.continues):
		return {}
	if morning:
		if not morning_photo_seen:
			return stall_note("photos", "사진", "사진에 아침에 추가된 사진이 있습니다. 열어 보세요.")
		if not morning_mail_read:
			return stall_note("mail", "메일", "메일함에 아침에 온 기록이 있습니다.")
		if not cloud_opened:
			return stall_note("cloud", "클라우드", "클라우드에 잠긴 백업이 있습니다. 열어 보세요.")
		if choice_offered or morning_asked:
			return stall_note("messages", "메시지", "합정 쪽 번호의 물음에 답해 보세요.", true)
		return {}
	if choice_offered:
		return stall_note("messages", "메시지", "망원 쪽 번호의 물음에 답해 보세요. 그 답에 따라 밤이 갈립니다.", true)
	if not call_handled:
		return {}
	if not saw_sangsu or not saw_hapjeong:
		return stall_note("map", "지도", "방문한 장소를 열어 완료 장소와 새벽의 위치를 비교해 보세요.")
	if not deleted_unlocked or not hidden_unlocked or not saw_room or not saw_chat:
		return stall_note("photos", "사진", "숨긴 항목과 최근 삭제된 항목을 확인해 보세요.")
	if not note_opened:
		return stall_note("notes", "메모", "잠긴 메모가 있습니다. 열어 보세요.")
	return {}
