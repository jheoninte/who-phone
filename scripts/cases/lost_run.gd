class_name LostRun
extends CaseRuntime

var saw_sister := false
var asked_age := false
var knows_unmarried := false


## Once the sister's advice has been read, the player can put her question to the new number.
func offer_age_question() -> bool:
	if saw_sister:
		return false
	saw_sister = true
	thread_by_id("new")["replies"].push_front(LostCase.AGE_QUESTION.duplicate())
	return true


func mark_place(place_id: String) -> void:
	if place_id == "ieum":
		saw_map = true


func can_offer_choice() -> bool:
	return call_handled and note_opened and mail_opened and not choice_offered and ending_id == ""


func closing_note(ending: String) -> String:
	match ending:
		"lost_hand":
			if asked_age:
				return "\n\n콩이가 세 살이라던 사람과 역 앞의 남자가 같은 말투였다는 것을, 폰을 건넨 뒤에야 떠올립니다."
		"lost_police":
			if asked_age or knows_unmarried:
				return "\n\n대신 당신이 한 줄을 덧붙입니다. 남편이라고 한 사람은 남편이 아니었습니다."
		"lost_witness":
			if asked_age:
				return "\n\n콩이의 나이를 물었던 문자도 함께 냅니다. 언니라고 한 번호와 남편이라고 한 번호는 같은 사람의 것이었습니다."
	return ""


func clue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	if call_handled:
		lines.append("재현의 전화")
	if saw_sister:
		lines.append("언니의 당부")
	if asked_age:
		lines.append("세 살이라는 대답")
	if knows_unmarried:
		lines.append("엄마의 답장")
	if note_opened:
		lines.append("두고 가는 것")
	if saw_map:
		lines.append("신당동 기록")
	if mail_opened:
		lines.append("결정문")
	if deleted_seen:
		lines.append("도어락 사진")
	if cloud_opened:
		lines.append("표를 둔 이유")
	if morning_photo_seen:
		lines.append("콩이의 목걸이")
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
			return "언니가 아침에 사진을 보냈습니다. 목걸이를 자세히 보세요."
		if not morning_mail_read:
			return "메일함에 이 폰을 가진 사람에게 온 편지가 있습니다."
		if not cloud_opened:
			return "클라우드의 잠긴 백업을 보세요. 콩이가 떠난 날은 사진의 촬영일로 남아 있습니다."
		return "언니가 폰을 누구에게 줄지 묻습니다."
	if not call_handled:
		return "잠시 기다리면 재현의 전화가 옵니다. 받거나 거절한 뒤의 문자를 보세요."
	if not saw_sister:
		return "언니와 가영이 나눈 대화를 읽어 보세요. 가족이라는 사람을 확인할 방법이 있습니다."
	if not note_opened:
		return "메모의 '두고 가는 것'을 여세요. 휴대폰 암호와 같습니다."
	if not mail_opened:
		if saw_map:
			return "메일함의 결정문 사본을 여세요. 암호는 신당동에 처음 간 날입니다."
		return "메일함의 결정문 사본은 처음 상담 받은 날로 잠겨 있습니다. 상담소가 있는 신당동을 지도에서 찾아보세요."
	if not asked_age and not choice_offered:
		return "저장되지 않은 번호에 콩이의 나이를 물어보세요. 진짜 나이는 사진에 적혀 있습니다."
	return "재현이 역 앞에서 폰을 달라고 합니다. 그 답에 따라 밤이 갈립니다."
