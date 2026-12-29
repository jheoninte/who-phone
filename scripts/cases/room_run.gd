class_name RoomRun
extends CaseRuntime

var saw_bar := false
var saw_612 := false
var saw_hidden_photo := false
var named_seoha := false
var wife_saw_photo := false
var asked_photo := false
var hidden_asked := false
var home_asked := false
var arrived := false
var ignored := 0
var step := 0
var step_at := 0
var nudge_at := 0
var morning_at := 0

const NEVER := -1


func photo_marks(pid: String) -> void:
	if pid == "bar":
		saw_bar = true
	if pid == "door612" or pid == "morning612":
		saw_612 = true
	if pid in ["chaewon", "pairbar", "bedface", "bedside", "bedwide", "slipface", "slipside", "slipwindow", "slipsit"]:
		saw_hidden_photo = true


func mark_place(place_id: String) -> void:
	if place_id == "hotel" or place_id == "bar":
		saw_map = true


func has_everything() -> bool:
	return call_handled and saw_612 and saw_hidden_photo and mail_opened


func can_offer_choice() -> bool:
	return has_everything() and arrived and not choice_offered and ending_id == ""


func question(moment: String) -> String:
	if moment == "night" and ignored >= 2:
		return "계속 기다리게 하실 건가요? 그 폰을 누구에게 줄 건가요?"
	return super(moment)


func closing_note(ending: String) -> String:
	match ending:
		"room_wife":
			if wife_saw_photo:
				return "\n\n숨긴 사진을 본 뒤에 폰을 건넸다는 것은, 채원도 알고 있습니다."
			if saw_bar:
				return "\n\n잔이 두 개였다는 사진은, 채원이 폰을 받기 전에 이미 본 것입니다."
		"room_send":
			if named_seoha:
				return "\n\n저장되지 않은 번호는, 메일을 읽은 뒤 자신을 한소영이라고 했습니다."
		"room_morning_police":
			if saw_hidden_photo and named_seoha:
				return "\n\n숨긴 앨범의 사진과, 자신을 한소영이라고 한 번호도 함께 적습니다."
			if saw_612:
				return "\n\n최근 삭제된 항목에 남아 있던 612호 문 사진과 거울 사진도 함께 냅니다."
	return ""


func clue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	if call_handled:
		lines.append("채원의 전화")
	if saw_bar:
		lines.append("바의 잔 두 개")
	if saw_hidden_photo:
		lines.append("숨긴 사진")
	if saw_612:
		lines.append("612호 문")
	if named_seoha:
		lines.append("한소영이라는 이름")
	if wife_saw_photo:
		lines.append("채원에게 보낸 사진")
	if asked_photo:
		lines.append("사진을 본 대답")
	if note_opened:
		lines.append("오늘의 메모")
	if saw_map:
		lines.append("호텔 위치")
	if mail_opened:
		lines.append("소영에게")
	if deleted_seen:
		lines.append("삭제된 사진")
	if hidden_unlocked:
		lines.append("숨긴 항목")
	if cloud_opened:
		lines.append("숨긴 앨범 백업")
	if arrived:
		lines.append("호텔 앞의 사진")
	if morning_photo_seen:
		lines.append("아침의 612호")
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
			return "사진에 아침의 612호가 추가됐습니다. 문이 열려 있는지 보세요."
		if not morning_mail_read:
			return "메일함에 야간 키 기록이 있습니다."
		if not cloud_opened:
			return "클라우드의 잠긴 백업을 보세요. 암호는 614호 침대 사진의 촬영 시각입니다."
		return "저장되지 않은 번호가 폰을 누구에게 줄지 묻습니다."
	if not call_handled:
		return "잠시 기다리면 채원의 전화가 옵니다. 받거나 거절한 뒤의 문자를 보세요."
	if not hidden_unlocked:
		return "사진의 숨긴 항목을 여세요. 암호는 잠금과 같습니다. 채원이 숨기라고 한 사진이 있습니다."
	if not saw_hidden_photo:
		return "숨긴 항목의 사진을 보세요. 두 사람이 같이 있고, 침대와 창가에 있는 여자도 있습니다."
	if not deleted_unlocked:
		return "사진의 최근 삭제된 항목을 여세요. 암호는 잠금과 같습니다."
	if not saw_612:
		return "삭제된 사진을 보세요. 612호 문과, 거울에 비친 두 사람이 있습니다."
	if not mail_opened:
		return "메일함의 잠긴 초안을 여세요. 암호는 오늘 밤의 방 번호입니다. 복도와 예약 메일을 보세요."
	if not arrived and not choice_offered:
		return "볼 것은 다 봤습니다. 한소영이 곧 호텔 앞에 옵니다."
	return "저장되지 않은 번호가 폰을 누구에게 줄지 묻습니다. 그 답에 따라 밤이 갈립니다."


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
		return stall_note("messages", "메시지", "저장되지 않은 번호의 물음에 답해 보세요. 그 답에 따라 밤이 갈립니다.", true)
	if not call_handled:
		return {}
	if not hidden_unlocked or not saw_hidden_photo:
		return stall_note("photos", "사진", "숨긴 항목을 확인해 보세요.")
	if not deleted_unlocked or not saw_612:
		return stall_note("photos", "사진", "최근 삭제된 항목을 확인해 보세요.")
	if not mail_opened:
		return stall_note("mail", "메일", "잠긴 초안이 있습니다. 오늘 밤의 방 번호를 넣어 보세요.")
	return {}
