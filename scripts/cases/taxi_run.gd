class_name TaxiRun
extends CaseRuntime

var saw_ticket := false
var saw_mirror := false
var named_junho := false
var sister_saw_mirror := false
var asked_mirror := false
var arrived := false
var ignored := 0
var step := 0
var step_at := 0
var nudge_at := 0
var morning_at := 0

const NEVER := -1


func photo_marks(pid: String) -> void:
	if pid == "ticket":
		saw_ticket = true
	if pid == "mirror" or pid == "morningseat":
		saw_mirror = true


func mark_place(place_id: String) -> void:
	if place_id == "hapjeong" or place_id == "gangnam":
		saw_map = true


func has_everything() -> bool:
	return call_handled and note_opened and saw_mirror


func can_offer_choice() -> bool:
	return has_everything() and arrived and not choice_offered and ending_id == ""


func question(moment: String) -> String:
	if moment == "night" and ignored >= 2:
		return "계속 기다리게 하실 건가요? 동생 폰을 주세요."
	return super(moment)


func closing_note(ending: String) -> String:
	match ending:
		"taxi_sister":
			if sister_saw_mirror:
				return "\n\n백미러를 본 뒤에 폰을 건넸다는 것은, 언니도 알고 있습니다."
			if saw_ticket:
				return "\n\n좌석의 쪽지는, 언니가 폰을 받기 전에 이미 본 것입니다."
		"taxi_police":
			if asked_mirror or named_junho:
				return "\n\n대신 당신이 한 줄을 덧붙입니다. 저장되지 않은 번호는 자신을 준호라고 했습니다."
		"taxi_morning_police":
			if saw_mirror and named_junho:
				return "\n\n지워진 백미러 사진과, 자신을 준호라고 한 번호도 함께 적습니다."
			if saw_mirror:
				return "\n\n최근 삭제된 항목에 남아 있던 백미러 사진도 함께 냅니다."
	return ""


func clue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	if call_handled:
		lines.append("언니의 전화")
	if saw_ticket:
		lines.append("좌석의 쪽지")
	if saw_mirror:
		lines.append("백미러")
	if named_junho:
		lines.append("준호라는 이름")
	if sister_saw_mirror:
		lines.append("언니에게 보낸 백미러")
	if asked_mirror:
		lines.append("모른다는 대답")
	if note_opened:
		lines.append("오늘의 메모")
	if saw_map:
		lines.append("합정 위치")
	if mail_opened:
		lines.append("내리기 전에")
	if deleted_seen:
		lines.append("삭제된 사진")
	if cloud_opened:
		lines.append("준호가 한 말")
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
			return "메일함에 유실물 접수 기록이 있습니다."
		if not cloud_opened:
			return "클라우드의 잠긴 백업을 보세요. 오늘 밤 그가 택시를 탄 시각입니다."
		return "저장되지 않은 번호가 폰을 누구에게 줄지 묻습니다."
	if not call_handled:
		return "잠시 기다리면 언니의 전화가 옵니다. 받거나 거절한 뒤의 문자를 보세요."
	if not saw_ticket:
		return "사진의 좌석 쪽지를 보세요. 적힌 시각이 남아 있습니다."
	if not deleted_unlocked:
		return "사진의 최근 삭제된 항목을 여세요. 암호는 잠금과 같습니다."
	if not saw_mirror:
		return "삭제된 사진을 보세요. 찍힌 곳은 집이 아닙니다."
	if not note_opened:
		return "메모의 '오늘'을 여세요. 휴대폰 암호와 같습니다."
	if not mail_opened:
		return "메일함의 잠긴 메모를 여세요. 암호는 폰을 좌석에 두고 내린 시각입니다."
	if not arrived and not choice_offered:
		return "볼 것은 다 봤습니다. 준호가 곧 택시 쪽으로 옵니다."
	return "언니가 동생 폰을 달라고 합니다. 그 답에 따라 밤이 갈립니다."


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
			return stall_note("messages", "메시지", "저장되지 않은 번호의 물음에 답해 보세요.")
		return {}
	if choice_offered:
		return stall_note("messages", "메시지", "언니의 물음에 답해 보세요. 그 답에 따라 밤이 갈립니다.")
	if not call_handled or not arrived:
		return {}
	if not deleted_unlocked or not saw_mirror:
		return stall_note("photos", "사진", "최근 삭제된 항목을 확인해 보세요. 휴대폰 암호로 열 수 있습니다.")
	if not note_opened:
		return stall_note("notes", "메모", "잠긴 메모가 있습니다. 휴대폰 암호로 열 수 있습니다.")
	return {}
