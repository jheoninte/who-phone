class_name LostRun
extends CaseRuntime

var saw_sister := false
var asked_age := false
var knows_unmarried := false
## He mentioned the ticket on her kitchen table, so he has been inside.
var knows_inside := false
var saw_ticket := false
var saw_porridge := false
## Opening the locked note or the order waits until the call, and until the other number has finished.
var memo_due := false
var order_due := false
var memo_said := false
var order_said := false
var switch_waited := false
var last_voice := ""
var saw_unsent := false
var heard_man := false
var arrived := false
var ignored := 0
## LostStory's place in his journey, and the story minutes at which people next act.
var step := 0
var step_at := 0
var mom_at := 0
var nudge_at := 0
var morning_at := 0

var _watched := 0


func _init() -> void:
	super()
	watch()


## From here on, silence() is about what the player does with his latest message.
func watch() -> void:
	_watched = thread_by_id("jaehyun")["messages"].size()


## "answered", "read" or "unread", which is all the other side can see.
func silence() -> String:
	var thread := thread_by_id("jaehyun")
	if thread["messages"].slice(_watched).any(func(entry: Dictionary) -> bool: return entry["from"] == "me"):
		return "answered"
	return "unread" if thread["unread"] else "read"


## Reading the sister's advice is still a clue. The question itself is no longer handed over:
## the player sends the dog's photo, and the wrong age comes back.
func offer_age_question() -> bool:
	if saw_sister:
		return false
	saw_sister = true
	return true


func mark_place(place_id: String) -> void:
	if place_id == "ieum":
		saw_map = true


func has_everything() -> bool:
	return call_handled and note_opened and mail_opened and (asked_age or knows_unmarried)


func can_offer_choice() -> bool:
	return has_everything() and arrived and not choice_offered and ending_id == ""


func question(moment: String) -> String:
	if moment == "night" and ignored >= 2:
		return LostCase.QUESTION_IGNORED
	return super(moment)


func closing_note(ending: String) -> String:
	var note := ""
	match ending:
		"lost_hand":
			if knows_inside and not asked_age:
				note = "\n\n가영의 식탁에 있던 표를 그가 어떻게 봤는지는, 폰을 건넨 뒤에야 생각합니다."
			elif asked_age:
				note = "\n\n콩이가 세 살이라던 사람과 역 앞의 남자가 같은 말투였다는 것을, 폰을 건넨 뒤에야 떠올립니다."
		"lost_keep":
			if step > LostStory.Step.WINDOW:
				note = "\n\n그가 보낸 사진 속에서, 불 켜진 창 안에 서 있는 사람은 당신입니다."
		"lost_police":
			if knows_inside or (saw_ticket and saw_porridge):
				note = "\n\n대신 당신이 한 줄을 덧붙입니다. 문 앞에 두었다던 사람이 식탁 위 속초 표를 읽었습니다."
			elif asked_age or knows_unmarried:
				note = "\n\n대신 당신이 한 줄을 덧붙입니다. 남편이라고 한 사람은 남편이 아니었습니다."
		"lost_first":
			if asked_age:
				note = "\n\n그는 끝까지 목걸이도, 콩이 나이도 말하지 못했습니다."
		"lost_sister":
			if saw_ticket:
				note = "\n\n문나영은 동생이 속초로 가지 않았고, 이제 연락이 닿았다고 말합니다."
		"lost_witness":
			if asked_age and (knows_inside or saw_ticket):
				note = "\n\n콩이 사진을 보냈을 때 돌아온 대답과, 식탁 위의 표를 말한 문자도 함께 냅니다. 언니도 남편도 아닌 사람이 그 집에 들어갔다는 뜻입니다."
			elif asked_age:
				note = "\n\n콩이 사진을 보냈을 때 세 살이라는 대답도 함께 냅니다. 언니라고 한 번호와 남편이라고 한 번호는 같은 사람의 것이었습니다."
			elif saw_unsent:
				note = "\n\n취소된 문자에 무엇이 적혀 있었는지도 씁니다. 그것을 본 사람은 당신뿐입니다."
			if cloud_opened:
				note += "\n\n2024년 11월 3일 사진 옆에 가영이 남겨 둔 백업 기록도 함께 냈습니다."
	return note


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
	if knows_inside or saw_ticket:
		lines.append("식탁 위의 표")
	if saw_unsent:
		lines.append("취소한 문자")
	if heard_man:
		lines.append("언니 번호의 남자")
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
	if not asked_age and not knows_unmarried:
		return "콩이 사진을 열어 나이를 확인한 뒤, 대화에서 ＋를 눌러 그 사진을 보내 보세요. 가족이라는 사람은 나이를 모릅니다."
	if not note_opened:
		return "메모의 '두고 가는 것'을 여세요. 휴대폰 암호와 같습니다."
	if not mail_opened:
		if saw_map:
			return "메일함의 결정문 사본을 여세요. 암호는 신당동에 처음 간 날입니다."
		return "상담소 메일이 묻는 건 치과에 간 날이 아닙니다. 치과라고 답한 날의 지도를 보세요."
	if has_everything() and not saw_ticket and not choice_offered:
		return "곧 역 앞에 도착합니다. 원하면 집 안 사진과 다른 기록을 더 볼 수 있습니다."
	if not arrived and not choice_offered:
		return "볼 것은 다 봤습니다. 재현이 곧 역 앞에 도착합니다."
	return "재현이 역 앞에서 폰을 달라고 합니다. 그 답에 따라 밤이 갈립니다."


func stall_hint() -> Dictionary:
	if morning_ending != "" or (ending_id != "" and ending_id != CaseFile.current.continues):
		return {}
	if morning:
		if not morning_photo_seen:
			return stall_note("messages", "메시지", "언니가 아침에 사진을 보냈습니다. 열어 보세요.")
		if not morning_mail_read:
			return stall_note("mail", "메일", "메일함에 이 폰을 가진 사람에게 온 편지가 있습니다.")
		if not cloud_opened:
			return stall_note("cloud", "클라우드", "클라우드에 잠긴 백업이 있습니다. 열어 보세요.")
		if choice_offered or morning_asked:
			return stall_note("messages", "메시지", "언니의 물음에 답해 보세요.", true)
		return {}
	if choice_offered:
		return stall_note("messages", "메시지", "재현의 물음에 답해 보세요. 그 답에 따라 밤이 갈립니다.", true)
	if not call_handled:
		return {}
	if not saw_sister:
		return stall_note("messages", "메시지", "읽지 않은 언니의 대화가 있습니다. 열어 보세요.")
	if not asked_age and not knows_unmarried:
		return stall_note("messages", "메시지", "가족이라는 번호에 콩이 사진을 보내 보세요.")
	if not note_opened:
		return stall_note("notes", "메모", "잠긴 메모가 있습니다. 열어 보세요.")
	if not mail_opened:
		return stall_note("mail", "메일", "메일함에 잠긴 기록이 있습니다. 암호는 지도에 남아 있습니다.")
	return {}
