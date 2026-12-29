class_name TaxiRun
extends CaseRuntime

var saw_ticket := false
var saw_mirror := false
var named_harin := false
var sister_saw_secret := false
var asked_secret := false
var arrived := false
var ignored := 0
var step := 0
var step_at := 0
var nudge_at := 0
var morning_at := 0
var saw_hapjeong := false
var saw_mangwon := false
var saw_river := false

const NEVER := -1


func photo_marks(pid: String) -> void:
	if pid == "ticket":
		saw_ticket = true
	if pid == "mirror" or pid == "morningseat":
		saw_mirror = true


func mark_place(place_id: String) -> void:
	if place_id == "hapjeong":
		saw_hapjeong = true
	if place_id == "mangwon":
		saw_mangwon = true
	if place_id == "river":
		saw_river = true
	if place_id in ["hapjeong", "gangnam", "mangwon", "river"]:
		saw_map = true


func has_everything() -> bool:
	return call_handled and saw_hapjeong and saw_mangwon and saw_mirror and note_opened


func can_offer_choice() -> bool:
	return has_everything() and arrived and not choice_offered and ending_id == ""


func question(moment: String) -> String:
	if moment == "night" and ignored >= 2:
		return "계속 기다리게 하실 건가요? 하린이 폰을 주세요."
	return super(moment)


func closing_note(ending: String) -> String:
	match ending:
		"taxi_sister":
			if sister_saw_secret:
				return "\n\n숨긴 메모를 본 뒤에 폰을 건넸다는 것은, 오세진도 알고 있습니다."
			if saw_ticket:
				return "\n\n좌석의 쪽지는, 오세진이 폰을 받기 전에 이미 본 것입니다."
		"taxi_police":
			if asked_secret or named_harin:
				return "\n\n대신 당신이 한 줄을 덧붙입니다. 저장되지 않은 번호는 자신을 오하린이라고 했습니다."
		"taxi_morning_police":
			if note_opened and named_harin:
				return "\n\n01:52의 메모와, 자신을 오하린이라고 한 번호도 함께 적습니다."
			if saw_mirror:
				return "\n\n완료 장소가 합정이 아니었다는 기록과, 최근 삭제된 백미러 사진도 함께 냅니다."
	return ""


func clue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	if call_handled:
		lines.append("세진의 전화")
	if saw_ticket:
		lines.append("좌석의 쪽지")
	if saw_mirror:
		lines.append("백미러")
	if named_harin:
		lines.append("오하린이라는 이름")
	if sister_saw_secret:
		lines.append("언니에게 보낸 메모")
	if asked_secret:
		lines.append("숨기지 말라는 대답")
	if note_opened:
		lines.append("오늘의 메모")
	if saw_river:
		lines.append("합정 강변")
	if saw_hapjeong:
		lines.append("합정 하차")
	if saw_mangwon:
		lines.append("망원 목적지")
	if mail_opened:
		lines.append("내리기 전에")
	if deleted_seen:
		lines.append("삭제된 사진")
	if cloud_opened:
		lines.append("보내지 않은 말")
	if arrived:
		lines.append("골목의 사진")
	if morning_photo_seen:
		lines.append("아침의 뒷좌석")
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
			return "사진에 아침의 뒷좌석이 추가됐습니다. 좌석이 비어 있는지 보세요."
		if not morning_mail_read:
			return "메일함에 새벽 사고 소식이 있습니다."
		if not cloud_opened:
			return "클라우드의 잠긴 백업을 보세요. 암호는 강남에서 택시를 탄 시각입니다."
		return "저장되지 않은 번호가 폰을 누구에게 줄지 묻습니다."
	if not call_handled:
		return "잠시 기다리면 세진의 전화가 옵니다. 받거나 거절한 뒤의 문자를 보세요."
	if not saw_ticket:
		return "사진의 좌석 쪽지를 보세요. 적힌 시각이 남아 있습니다."
	if not saw_hapjeong or not saw_mangwon:
		return "지도를 보세요. 완료 알림은 망원이고, 마지막 위치는 합정입니다."
	if not saw_river:
		return "지도의 합정 강변을 보세요. 회식이라고 한 시각의 위치가 남아 있습니다."
	if not deleted_unlocked:
		return "사진의 최근 삭제된 항목을 여세요. 암호는 잠금과 같습니다."
	if not saw_mirror:
		return "삭제된 사진을 보세요. 백미러 안의 뒷길이 비어 있습니다."
	if not note_opened:
		return "메모의 '오늘'을 여세요. 휴대폰 암호와 같습니다. 언니에게 하지 못한 말이 적혀 있습니다."
	if not mail_opened:
		return "메일함의 잠긴 메모를 여세요. 암호는 앞유리 사진의 촬영 시각입니다."
	if not arrived and not choice_offered:
		return "볼 것은 다 봤습니다. 오하린이 곧 택시 쪽으로 옵니다."
	return "세진이 동생의 폰을 달라고 합니다. 그 답에 따라 밤이 갈립니다."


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
			return stall_note("messages", "메시지", "저장되지 않은 번호의 물음에 답해 보세요.", true)
		return {}
	if choice_offered:
		return stall_note("messages", "메시지", "세진의 물음에 답해 보세요. 그 답에 따라 밤이 갈립니다.", true)
	if not call_handled:
		return {}
	if not saw_hapjeong or not saw_mangwon or not saw_river:
		return stall_note("map", "지도", "방문한 장소를 열어 완료 장소와 새벽의 위치를 비교해 보세요.")
	if not deleted_unlocked or not saw_mirror:
		return stall_note("photos", "사진", "최근 삭제된 항목을 확인해 보세요.")
	if not note_opened:
		return stall_note("notes", "메모", "잠긴 메모가 있습니다. 열어 보세요.")
	return {}
