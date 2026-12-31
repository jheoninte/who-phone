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
## The finder has opened the footage note or the empty room, and 윤재 has said he can see them reading.
var peeked := false
var watched := false
## Three digits of the door code have been pressed while the room is dark.
var at_the_door := false
## 윤재 has noticed the dark room, and then the light coming back.
var dark_seen := false
var dark_over := false
## 윤재 has told the player who walked into 302.
var accused := false
## 윤재 has mentioned the charger he saw go in.
var plugged_told := false


## Both photos have been seen. The player asks by sending one back, not by picking a question.
func offer_sender_question() -> bool:
	return saw_entrance and saw_cable and not sender_asked and not choice_offered and not morning


## Extra closing lines for players who noticed the photos came from another phone.
func closing_note(card_id: String) -> String:
	match card_id:
		"light":
			return "\n\n삭제된 사진은 현관 안쪽에서 찍혔습니다. 창만 봤다는 편지와 맞지 않습니다." if deleted_seen else ""
		"police":
			if saw_entrance and saw_cable:
				return "\n\n받은 사진 두 장에는 찍은 폰의 기종이 남아 있습니다. 모델 12. 주인은 금방 찾을 수 있을 것입니다."
		"door":
			if already_shown("yunjae", "p2") or already_shown("yunjae", "p3"):
				return "\n\n윤재는 문 앞 사진을 처음 본다고 합니다. 22시 51분에 거기 있던 사람은 따로 있습니다."
		"truth":
			if mom_told:
				return "\n\n서윤은 그날 저녁 집에 내려갔습니다. 엄마는 밥을 먹었느냐고만 물었습니다."
	return ""


func knows(key: String) -> bool:
	if key == "says_coming":
		return call_accepted or heard_words("그쪽으로 가고") or dark_seen
	## Her name, and the parcel that left the workshop, are only offered as answers once a record has pointed there.
	if key == "suspects_her":
		return cloud_read.has("vault") or read_mail.has("trade") or ["web:tradein", "web:cafe", "bank:cafe"].any(func(id: String) -> bool: return pocket_read.has(id))
	if key == "saw_fifth":
		return read_mail.has("quick") or read_mail.has("buyer")
	return super(key)


func dial_answer(who: String, result: String) -> Dictionary:
	var answer := super(who, result)
	if who == "엄마" and mom_knows():
		answer.merge({"thread": "mom", "text": "지금은 목소리가 안 나올 것 같아요. 문자로 해 주세요."})
	elif who == "윤재" and call_handled and ending_id == "":
		answer.merge({"thread": "yunjae", "text": "지금은 소리를 낼 수가 없어요. 문자로 해 주세요." if dark_seen else "지금은 전화 받기가 어려워요. 문자로 해 주세요."})
	elif who == "알 수 없음" and ending_id in ["", "light"] and morning_ending == "":
		answer.merge({"thread": "unknown", "text": "지금은 목소리가 안 나올 것 같아. 문자로 할게." if proved("morning", 0) else "전화로는 말 못 해. 문자로 해."})
	return answer


## The card for the opened door must not deny something the player told him.
func card_body(ending: String, body: String) -> String:
	if ending == "door" and ["cam:room_dark", "mail:parcel", "mail:refund", "web:socket", "web:infrared"].any(func(item: String) -> bool: return already_shown("yunjae", item)):
		return body.replace(" 당신은 그에게 콘센트 이야기를 한 적이 없습니다.", "")
	if ending == "" and mail_opened:
		return body.replace("한서윤이 당신 앞으로 쓴 편지는 메일함에 잠겨 있습니다.", "한서윤이 당신 앞으로 쓴 편지는 이미 읽었습니다. 이제 이 방을 볼 차례입니다.")
	return body


## The mother writes to her daughter until someone tells her the phone is with a stranger.
func mom_knows() -> bool:
	return thread_by_id("mom")["messages"].any(func(entry: Dictionary) -> bool: return entry["from"] == "me" and str(entry["text"]).begins_with("따님 폰이"))


## Someone who already put the light out does not get told to do it for the first time.
func open_step() -> void:
	super()
	_fit_fifth()
	if inquiry_moment != "night" or inquiry_step != 1:
		return
	var shot := captures.any(func(photo: Dictionary) -> bool: return photo["scene"] == "room_dark")
	for reply in thread_by_id(inquiry_thread())["replies"]:
		if reply["deduce"] and (shot or dark_seen):
			reply["answer"] = AddresseeCase.EARLY_SHOT if shot else AddresseeCase.EARLY_DARK


## She does not start over about something the player has already shown her.
func current_step() -> Dictionary:
	var step := super()
	if step.is_empty() or inquiry_moment != "morning":
		return step
	if inquiry_step == 0 and already_shown("unknown", "p7"):
		return step.merged({"lead": [AddresseeCase.MORNING_SHOWN] + step["lead"].slice(1)}, true)
	if inquiry_step == 1 and _fifth_shown():
		return step.merged({"ask": AddresseeCase.FIFTH_SHOWN["ask"]}, true)
	return step


func mark_shown(tid: String, item_id: String) -> void:
	super(tid, item_id)
	_fit_fifth()


## The mail may be shown before the question or while it is still open.
func _fit_fifth() -> void:
	if inquiry_moment != "morning" or inquiry_step != 1 or not inquiry_open or not _fifth_shown():
		return
	for reply in thread_by_id(inquiry_thread())["replies"]:
		if reply.get("deduce", false):
			reply["answer"] = AddresseeCase.FIFTH_SHOWN["answer"]


func _fifth_shown() -> bool:
	return already_shown("unknown", "mail:quick") or already_shown("unknown", "mail:buyer")


## "Who are you?" makes no sense once she has said her name.
func close_step() -> bool:
	var closed := super()
	if closed and inquiry_moment == "morning":
		thread_by_id(inquiry_thread())["replies"] = []
	return closed


func call_followup(accepted: bool) -> Dictionary:
	var replies: Array = thread_by_id("yunjae")["replies"]
	if replies.any(func(reply: Dictionary) -> bool: return reply["label"] == AddresseeCase.ASK_TABLE["label"]):
		return super(accepted)
	replies.insert(mini(1, replies.size()), (AddresseeCase.ASK_TABLE if accepted else AddresseeCase.ASK_PLACE).duplicate())
	return super(accepted)


## He does not say the light was on all night to someone whose light went out.
func begin_morning(clock: String) -> void:
	super(clock)
	if not dark_seen:
		return
	var thread := thread_by_id("yunjae")
	var said := str(thread["messages"].back()["text"]).replace(AddresseeCase.MORNING_LIT, AddresseeCase.MORNING_RELIT)
	thread["messages"].back()["text"] = said
	thread["preview"] = said


## She only asks for the light when it is still off. Many players put it back on before they send the photo.
func judge(item_id: String) -> Dictionary:
	if item_id == "talk:yunjae" and inquiry_moment == "night" and inquiry_step == 2 and not gave_himself_away():
		inquiry_proving = false
		return {"answer": AddresseeCase.TALK_TOO_SOON, "proved": false}
	var verdict := super(item_id)
	if not room_dark:
		verdict["answer"] = str(verdict["answer"]).replace(" 불, 다시 켜.", " 잘했어. 이제 불 끄지 마.")
	return verdict


## 윤재 has said something only a person watching this room could know.
func gave_himself_away() -> bool:
	return call_accepted or watched or dark_seen or plugged_told or pressure > 0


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
	return str(messages[messages.size() - 1]["text"]) in [AddresseeCase.FINAL_TEXT, AddresseeCase.FINAL_READ]


func mark_place(place_id: String) -> void:
	if place_id == "last" or place_id == "night":
		saw_map = true


func ready_for_inquiry() -> bool:
	return ended and mail_opened and ending_id == ""


func can_offer_choice() -> bool:
	return ended and mail_opened and solved("night") and not room_dark and not choice_offered and ending_id == ""


## True once this step of the night or morning inquiry has been answered with its record.
func proved(moment: String, step: int) -> bool:
	return solved(moment) or (inquiry_moment == moment and inquiry_step > step)


## Each line appears only after the player has read, heard or proved it.
func facts() -> Array:
	var known := []
	var add := func(when: bool, who: String, line: String) -> void:
		if when:
			known.append([who, line])
	var opened := pocket_read
	add.call(true, "한서윤", "이 폰의 주인.")
	add.call(place_read.has("night"), "한서윤", "12월 25일 01:09부터 46분 동안 이 주소 3층에 폰이 있었다.")
	add.call(opened.has("note:folder"), "한서윤", "공용 컴퓨터에서 이 집 영상이 든 주소 폴더를 봤다고 적었다.")
	add.call(mail_opened, "한서윤", "편지에는 창만 봤고, 들어가지 않았다고 썼다.")
	add.call(proved("night", 3), "한서윤", "편지의 그 줄은 거짓말이다. 302호에 들어갔다.")
	add.call(opened.has("contact:윤재"), "윤재", "같은 작업실에서 도배와 전기를 맡는다.")
	add.call(call_handled, "윤재", "서윤이 위치를 공유해 줘서 폰이 여기 있는 걸 알았다고 했다.")
	add.call(call_handled and place_read.has("last"), "윤재", "그 말은 맞지 않는다. 이 폰의 위치를 공유받는 사람은 없다.")
	add.call(call_accepted and (watched or mail_opened), "윤재", ("전화로" if heard_words("탁자") else "문자로") + " 탁자 이야기를 했다. 폰을 탁자에 둔 것은 아무에게도 말한 적이 없다.")
	add.call(read_mail.has("parcel"), "윤재", "작업실로 온 어댑터 다섯 개를 받은 사람이다.")
	add.call(read_mail.has("refund"), "윤재", "현장 네 곳의 침대 옆 콘센트를 바꾸고 돈을 받지 않았다.")
	add.call(proved("night", 2), "윤재", "302호 벽에 어댑터를 꽂았다.")
	add.call(mom_told and mom_at == 0, "엄마", "윤재에게 폰을 맡긴다는 말을 들은 적이 없다.")
	add.call(opened.has("contacts"), "알 수 없음", "이 폰의 연락처에 없는 번호다.")
	add.call(saw_entrance, "알 수 없음", "이 폰이 문 앞에 놓인 순간을 찍어 보냈다. 찍은 폰은 모델 12다.")
	add.call(proved("morning", 0), "알 수 없음", "쓰던 폰을 다시 켠 한서윤이었다.")
	add.call(proved("night", 0), "302호", "빈 방 사진은 내 방에서 찍혔다.")
	add.call(proved("night", 1), "302호", "불을 끄고 찍으니 침대 옆 어댑터에서 보랏빛 점이 나왔다.")
	add.call(proved("morning", 1), "문가영", "다섯 번째 어댑터를 받은 사람. 중화동에 산다.")
	return known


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
	if scene_waits():
		return "한서윤이 문 앞에서 답을 기다립니다. 메시지에서 답하세요." if scene == "truth" else "윤재가 문 앞에서 답을 기다립니다. 메시지에서 답하세요."
	if scene != "" and not room_dark:
		return "당신이 고른 대로 일이 벌어지고 있습니다. 폰을 지켜보세요."
	if room_dark:
		return "방의 불이 꺼져 있습니다. 카메라에서 다시 켜세요. 불이 켜진 집에는 그가 들어오지 않습니다."
	if not call_handled:
		return "잠금을 풀고 잠시 기다리면 윤재의 전화가 옵니다. 그가 무엇을 알고 있는지 들어 보세요."
	if pressure > 0 and not replied.has("yunjae") and not replied.has("unknown"):
		return "윤재는 답을 기다리지 않습니다. 문자나 알 수 없는 번호에 답해 보세요."
	if not saw_entrance and not note_opened:
		return "알 수 없는 번호가 보낸 문 앞 사진을 열어 시각을 보세요. ⓘ를 누르면 찍은 기종도 나옵니다. 메모도 열어 보세요."
	if saw_entrance and saw_cable and not sender_asked:
		return "두 사진을 다 봤으면, 대화에서 ＋를 눌러 그중 한 장을 다시 보내 보세요."
	if not replied.has("yunjae") and not replied.has("unknown"):
		return "윤재나 알 수 없는 번호에 답장하면 다음 연락이 옵니다."
	if not final_sent:
		return "전화와 답장, 기록을 확인하면 알 수 없는 번호가 다시 연락합니다."
	if not ended:
		return "알 수 없는 번호의 마지막 문자를 읽고 대화에서 나와 보세요."
	if not mail_opened:
		return "메일함의 잠긴 편지를 여세요. 암호는 그 방에 도착한 시각입니다. 빈 방 사진과 지도에 같은 시각이 있습니다."
	if morning and not morning_photo_seen:
		return "사진에 아침 창밖이 추가됐습니다. 누가 서 있는지, 누가 찍었는지 보세요."
	if morning and not morning_mail_read:
		return "메일함에 아침에 온 편지가 있습니다."
	if morning and not cloud_opened:
		return "클라우드의 잠긴 백업을 보세요. 보안 질문은 이 주소에 처음 머문 날입니다. 지도에 날짜가 있습니다."
	if morning and morning_ending == "":
		return "알 수 없는 번호가 아침에 다시 묻습니다."
	if morning_ending != "":
		return "이 아침의 선택은 기록에 남았습니다. 시계를 길게 눌러 결말 기록을 열면 물음으로 돌아가 다른 답을 고를 수 있습니다."
	if ending_id == "":
		return "알 수 없는 번호가 곧 마지막으로 묻습니다. 그 답에 따라 밤이 갈립니다."
	if ending_id == "light" and not morning:
		return "켜 둔 불 다음에, 다음 날 아침으로 넘어갈 수 있습니다."
	return "이 밤의 선택은 기록에 남았습니다. 시계를 길게 눌러 결말 기록을 열면 물음으로 돌아가 다른 답을 고를 수 있습니다."


func stall_hint() -> Dictionary:
	if scene_waits():
		return stall_note("messages", "답을 기다리는 사람이 있어요. 메시지를 열어 보세요.")
	if scene == "light" and room_dark:
		return stall_note("camera", "방의 불이 꺼져 있어요. 다시 켜세요.")
	if morning_ending != "" or (ending_id != "" and ending_id != "light"):
		return {}
	if morning:
		if not morning_photo_seen:
			return stall_note("photos", "사진에 아침 창밖이 있어요. 열어 보세요.")
		if not morning_mail_read:
			return stall_note("mail", "메일함에 아침에 온 편지가 있어요.")
		if not cloud_opened:
			return stall_note("cloud", "클라우드에 잠긴 백업이 있어요. 열어 보세요.")
		if choice_offered or morning_asked:
			return stall_note("messages", "알 수 없는 번호의 물음에 답해 보세요.", true)
		return {}
	if room_dark:
		return stall_note("camera", "방의 불이 꺼져 있어요. 다시 켜세요.")
	if choice_offered:
		return stall_note("messages", "알 수 없는 번호의 물음에 답해 보세요. 그 답에 따라 밤이 갈려요.", true)
	if not call_handled:
		return {}
	if not replied.has("yunjae") and not replied.has("unknown"):
		return stall_note("messages", "온 문자에 답장하면 다음 연락이 와요.")
	if not saw_entrance and not note_opened:
		return stall_note("messages", "알 수 없는 번호가 보낸 사진을 보거나, 잠긴 메모를 열어 보세요.")
	if final_sent and not ended:
		return stall_note("messages", "마지막 문자를 확인한 뒤, 대화에서 나가 보세요.", true)
	if ended and not mail_opened:
		return stall_note("mail", "메일함에 잠긴 편지가 있어요. 열어 보세요.")
	return {}
