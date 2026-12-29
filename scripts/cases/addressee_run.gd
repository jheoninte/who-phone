class_name AddresseeRun
extends CaseRuntime

var saw_entrance := false
var saw_cable := false
var sender_asked := false
var final_sent := false
var final_seen := false
## The first night has closed. Only then does the unknown number ask its question.
var ended := false
## How far 윤재 has gone while the finder still has not answered. 0 before the first nudge.
var pressure := 0
var pressure_at := 0
## Mom was told Yunjae is coming, and the minute she calls back.
var mom_told := false
var mom_at := 0
var morning_at := 0


## Both photos have been seen. The player asks by sending one back, not by picking a question.
func offer_sender_question() -> bool:
	return saw_entrance and saw_cable and not sender_asked and not choice_offered and not morning


## Extra closing lines for players who noticed the photos came from another phone.
func closing_note(card_id: String) -> String:
	if card_id == "light":
		return "\n\n클라우드에서 복구한 기록은, 창만 봤다는 편지와 맞지 않습니다." if cloud_opened else ""
	if not (saw_entrance and saw_cable):
		return ""
	match card_id:
		"police":
			return "\n\n받은 사진 두 장도 함께 넘어갑니다. 찍은 폰의 기종과 시각이 남아 있어, 그 시각 문 앞에 있던 사람을 찾기 시작합니다."
		"door":
			return "\n\n윤재는 문 앞 사진을 처음 본다고 합니다. 22:51에 거기 있던 사람은 따로 있습니다."
		"truth":
			return "\n\n문 앞의 폰을 찍은 사람은 그 새벽에도 맞은편에서 보고 있었습니다. 아침에 서 있던 사람도 그 사람입니다."
	return ""


func can_send_final() -> bool:
	var spoke := replied.has("yunjae") or replied.has("unknown")
	var saw_record := saw_entrance or note_opened
	return call_handled and spoke and saw_record and not final_sent


func thread_has_final(tid: String) -> bool:
	if tid != "unknown" or not final_sent:
		return false
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return false
	var messages: Array = thread["messages"]
	if messages.is_empty():
		return false
	return str(messages[messages.size() - 1]["text"]) == AddresseeCase.FINAL_TEXT


func mark_place(place_id: String) -> void:
	if place_id == "last" or place_id == "night":
		saw_map = true


func can_offer_choice() -> bool:
	return ended and mail_opened and not choice_offered and ending_id == ""


func clue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	if sender_asked:
		lines.append("사진을 찍은 사람")
	if mom_told:
		lines.append("엄마의 확인")
	if saw_entrance:
		lines.append("문 앞 사진")
	if saw_cable:
		lines.append("2분 뒤의 케이블")
	if note_opened:
		lines.append("잠긴 메모")
	if saw_map:
		lines.append("위치 기록")
	if mail_opened:
		lines.append("잠긴 편지")
	if deleted_seen:
		lines.append("삭제된 사진")
	if cloud_opened:
		lines.append("클라우드 백업")
	if call_handled:
		lines.append("윤재의 전화")
	if replied.has("yunjae") or replied.has("unknown"):
		lines.append("답장")
	if final_sent:
		lines.append("마지막 문자")
	if ending_id != "":
		lines.append(str(CaseFile.current.ending(ending_id)["title"]))
	if morning_photo_seen:
		lines.append("아침 창밖")
	if morning_mail_read:
		lines.append("아침 메일")
	if morning_ending != "":
		lines.append(str(CaseFile.current.ending(morning_ending)["title"]))
	return lines


func hint_text(unlocked: bool) -> String:
	if not unlocked:
		return CaseFile.current.passcode_hint
	if not call_handled:
		return "잠금을 풀고 잠시 기다리면 윤재의 전화가 옵니다. 받거나 거절한 뒤의 문자를 보세요."
	if pressure > 0 and not replied.has("yunjae") and not replied.has("unknown"):
		return "윤재는 답을 기다리지 않습니다. 문 앞에 남아 다시 연락합니다."
	if not saw_entrance and not note_opened:
		return "알 수 없는 번호가 보낸 문 앞 사진, 또는 잠긴 메모를 열어 기록을 맞춰 보세요."
	if saw_entrance and saw_cable and not sender_asked:
		return "두 사진을 다 봤으면, 대화에서 ＋를 눌러 그중 한 장을 다시 보내 보세요."
	if not mom_told and (saw_entrance or note_opened):
		return "엄마에게 따님 폰이 여기 있다고 말해 보세요. 이 주소를 아는지 물을 수 있습니다."
	if not replied.has("yunjae") and not replied.has("unknown"):
		return "윤재나 알 수 없는 번호에 답장하면 다음 연락이 옵니다."
	if not final_sent:
		return "전화와 답장, 기록을 확인하면 알 수 없는 번호가 다시 연락합니다."
	if not ended:
		return "알 수 없는 번호의 마지막 문자를 열어 보세요."
	if not saw_map:
		return "지도의 위치 기록을 보세요. 마지막 위치와 01:09의 기록이 남아 있습니다."
	if not mail_opened:
		return "메일함의 잠긴 편지를 여세요. 암호는 사진과 지도에 같은 시각으로 남아 있습니다."
	if morning and not morning_photo_seen:
		return "사진에 아침 창밖이 추가됐습니다. 촬영 시각은 12월 28일 06:40입니다."
	if morning and not morning_mail_read:
		return "메일함에 아침에 온 편지가 있습니다."
	if morning and not cloud_opened:
		return "클라우드의 잠긴 백업을 보세요. 아침의 물음에 답하려면 그 기록이 필요합니다."
	if morning and morning_ending == "":
		return "알 수 없는 번호가 아침에 다시 묻습니다."
	if morning_ending != "":
		return "이 아침의 선택은 기록에 남았습니다. 시계를 길게 눌러 결말 기록을 열면 물음으로 돌아가 다른 답을 고를 수 있습니다."
	if not cloud_opened:
		return "클라우드의 잠긴 백업을 보세요. 보안 질문은 지도에 남은, 이 주소에 처음 머문 날입니다."
	if ending_id == "":
		return "알 수 없는 번호가 편지를 읽었는지 다시 묻습니다. 그 답에 따라 밤이 갈립니다."
	if ending_id == "light" and not morning:
		return "켜 둔 불 다음에, 다음 날 아침으로 넘어갈 수 있습니다."
	return "이 밤의 선택은 기록에 남았습니다. 시계를 길게 눌러 결말 기록을 열면 물음으로 돌아가 다른 답을 고를 수 있습니다."


func stall_hint() -> Dictionary:
	if morning_ending != "" or (ending_id != "" and ending_id != "light"):
		return {}
	if morning:
		if not morning_photo_seen:
			return stall_note("photos", "사진", "사진에 아침 창밖이 있습니다. 열어 보세요.")
		if not morning_mail_read:
			return stall_note("mail", "메일", "메일함에 아침에 온 편지가 있습니다.")
		if not cloud_opened:
			return stall_note("cloud", "클라우드", "클라우드에 잠긴 백업이 있습니다. 열어 보세요.")
		if choice_offered or morning_asked:
			return stall_note("messages", "메시지", "알 수 없는 번호의 물음에 답해 보세요.", true)
		return {}
	if choice_offered:
		return stall_note("messages", "메시지", "알 수 없는 번호의 물음에 답해 보세요. 그 답에 따라 밤이 갈립니다.", true)
	if not call_handled:
		return {}
	if not replied.has("yunjae") and not replied.has("unknown"):
		if pressure >= 2:
			return stall_note("messages", "메시지", "온 문자에 답장하면 다음 연락이 옵니다.", true)
		return {}
	if not saw_entrance and not note_opened:
		return stall_note("messages", "메시지", "알 수 없는 번호가 보낸 사진을 보거나, 잠긴 메모를 열어 보세요.")
	if final_sent and not ended:
		return stall_note("messages", "메시지", "마지막 문자를 확인한 뒤, 대화에서 나가 보세요.", true)
	if ended and not mail_opened:
		return stall_note("mail", "메일", "메일함에 잠긴 편지가 있습니다. 열어 보세요.")
	return {}
