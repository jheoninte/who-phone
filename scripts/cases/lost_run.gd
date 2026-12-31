class_name LostRun
extends CaseRuntime

const MOBILE_TICKET := "transit:ticket"
const BUS_TICKET_RECORDS := ["ticket", "mail:bus", MOBILE_TICKET]

## Which of his numbers have said the dog is three.
var age_said := {}
var feed_likes := {}
var feed_bookmarks := {}
var center_in := false
## The "counsellor" wrote 되요 or 갈께요. Until that happens nothing in his words gives him away.
var center_slipped := false
var center_asked := {}
## The player told him where she really got off.
var trapped := false
var socks := false
var walk_asked := false
var knows_unmarried := false
## He mentioned the ticket on her kitchen table, though the door never opened.
var knows_inside := false
var saw_sister := false
## The conversations the player has really read, by id.
var read_talk := {}
var saw_platform := false
## He has been shown the day the dog died, and which numbers said it died at three.
var knows_gone := false
var age_gone := {}
## The "counsellor" asked for the exit from the start, because he already knew the station.
var center_exit := false
## Times she rang and nobody picked up in the last scene, and whether she wrote instead.
var her_misses := 0
var her_texted := false
var saw_ticket := false
var saw_gift := false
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
## In front of the window: whether the camera can be turned to it, whether it is now, for how long, what has come.
var outside_open := false
var outside_on := false
var outside_time := 0.0
var outside_sent := 0
var outside_done := false
## A picture taken after the counsellor's message came while he was typing.
var outside_proof := false
var saw_outside := false
var met_eyes := false
## LostStory's place in his journey, and the story minutes at which people next act.
var step := 0
var step_at := 0
var nudge_at := 0
var morning_at := 0
## The display clock when an ending was chosen, in minutes.
var chose_at := 0
var share_off := false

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


func knows(key: String) -> bool:
	match key:
		"both_wrote":
			return read_talk.has("jaehyun") and read_talk.has("new")
		"heard_married":
			return 1 in first_call_beats
		"saw_center":
			return read_talk.has("center")
		"knows_sokcho":
			return has_seen_bus_ticket() or knows_inside
		"knows_yaksu":
			return note_opened or place_read.has("yaksu") or saw_platform
		"knows_adapter":
			return saw_gift or cloud_opened
	return super(key)


## Her sister is awake in the morning. He cannot be on the phone while he stands at the window.
func dial_answer(person_id: String, result: String) -> Dictionary:
	var answer := super(person_id, result)
	if person_id == "sister" and morning:
		answer["result"] = "busy"
	elif person_id == "mom" and replied.has("mom"):
		answer.merge({"thread": "mom", "reply_id": "dial_mom_text_only", "text": "지금은 목소리가 안 나올 것 같아요. 문자로 해 주세요."})
	elif person_id == "jaehyun" and arrived and not morning and ending_id == "":
		answer.merge({"result": "no_answer", "thread": "jaehyun", "reply_id": "c2_dial_jaehyun_outside", "text": "전화 말고 나와서 얘기해요."}, true)
	return answer


## The card shows the line that gives the "sister" away, not whatever came last.
func talk_line(thread: Dictionary, said: Array) -> String:
	if thread["id"] in ["new", "jaehyun"] and age_said.has(thread["id"]):
		for entry: Dictionary in said:
			if entry.get("line_id", "") == "c2_line_false_kongi_age":
				return entry["text"]
	return super(thread, said)


## She has only heard of the ticket if the player sent it.
func question_of_step() -> String:
	if inquiry_moment == "night" and inquiry_step == 3 and not BUS_TICKET_RECORDS.any(func(id: String) -> bool: return already_shown("mom", id)):
		return (CaseFile.current as LostCase).pilot_text("mom_night_s4_without_ticket", "그럼 우리 가영이는 지금 어디 있을까요?")
	return super()


func evidence() -> Array:
	var items := super()
	if not saw_ticket:
		return items.filter(func(item: Dictionary) -> bool: return item["id"] != "ticket")
	return items


func proved(moment: String, number: int) -> bool:
	return inquiry_solved.has(moment) or (inquiry_moment == moment and inquiry_step > number)


func mark_place(place_id: String) -> void:
	if place_id == "ieum":
		saw_map = true
	fit_center()


# --- The counsellor ---------------------------------------------------------

## What can be told to the counsellor grows with what has been read. Once he has slipped, he watches his spelling.
func has_seen_bus_ticket() -> bool:
	return saw_ticket or read_mail.has("bus") or pocket_read.has(MOBILE_TICKET)


func fit_center() -> void:
	if not center_in or scene != "" or ending_id != "" or morning:
		return
	var replies := []
	var case := CaseFile.current as LostCase
	var variant := "_clean" if center_slipped else "_typo"
	## Once he knows the station there is nothing left to refuse.
	if not trapped:
		if (note_opened or place_read.has("yaksu")) and not center_asked.has("yaksu"):
			replies.append({"label": "霞ケ関で降りたそうです。" if case.edition_id == "jp" else "약수역에서 내렸대요.", "id": "yaksu", "trapped": true, "slips": true,
				"answer": case.pilot_text("center_prompt_after_trap" + variant, "확인 감사합니다. 바로 확인하겠습니다. 수고하셨습니다." if center_slipped else "확인 감사합니다. 약수역 방면으로 바로 확인하러 갈께요. 수고하셨습니다.")})
		if has_seen_bus_ticket() and not center_asked.has("socks"):
			replies.append({"label": "仙台へ行ったようです。" if case.edition_id == "jp" else "속초로 가신 것 같아요.", "id": "socks", "socks": true, "slips": true,
				"answer": case.pilot_text("center_prompt_after_sendai" + variant, "속초요? …속초는 아닙니다. 추가 확인 전까지 폰만 켜 두십시오." if center_slipped else "속초요? …속초는 아닙니다. 추가 확인 전까지 폰만 켜 두시면 되요.")})
	if not trapped and not center_asked.has("who"):
		replies.append({"label": "本人確認が終わるまではお渡しできません。" if case.edition_id == "jp" else "신원 확인 전엔 못 드려요.", "id": "who", "slips": true,
			"answer": case.pilot_text("center_prompt_after_refuse" + variant, "긴급 보호 사안이라 절차를 생략했습니다. 역 이름만 빠르게 확인해 주십시오." if center_slipped else "긴급 보호 사안이라 절차를 생략했습니다. 역 이름만 빠르게 확인해 주시면 되요.")})
	thread_by_id("center")["replies"] = replies


func send_reply(tid: String, label: String, clock: String, selected := {}) -> void:
	if tid == "center":
		var choice := selected
		for reply in thread_by_id(tid)["replies"]:
			if same_reply(reply, choice) and reply.has("id"):
				center_asked[reply["id"]] = true
	super(tid, label, clock, selected)


# --- Outside the window -----------------------------------------------------

func camera_view() -> Dictionary:
	if not outside_on:
		return super()
	return CaseFile.current.camera["look" if outside_time >= 16.0 else "typing"]


func add_capture() -> Dictionary:
	var photo := super()
	if photo["scene"] in CaseFile.current.camera["records"]:
		photo["title"] = "유리창 밖"
		outside_proof = outside_proof or outside_sent >= 2
	return photo


func shot_outside() -> bool:
	return captures.any(func(shot: Dictionary) -> bool: return shot["scene"] in CaseFile.current.camera["records"])


# --- The inquiry ------------------------------------------------------------

func ready_for_inquiry() -> bool:
	return call_handled and knows_unmarried and ending_id == ""


func _morning_records() -> bool:
	return morning and morning_photo_seen and morning_mail_read


func can_offer_morning() -> bool:
	return cloud_opened and super()


func can_offer_choice() -> bool:
	return solved("night") and saw_outside and arrived and not outside_on and not choice_offered and ending_id == ""


func judge(item: String) -> Dictionary:
	var number := inquiry_step
	if inquiry_moment == "night" and number == 3 and item in BUS_TICKET_RECORDS:
		return super("mail:bus")
	if inquiry_moment == "morning" and number == 0 and item == "home:log":
		return super("mail:door")
	var reply := super(item)
	if inquiry_moment != "night":
		return reply
	var near := ""
	match number:
		1:
			if reply["proved"] and age_gone.has("new"):
				reply["answer"] = "세 살에 갔다니요. 콩이는 이 년 전에 열네 살로 떠났어요. 그 번호, 우리 나영이 아니에요."
			if item == "talk:new" and not age_said.has("new"):
				near = "언니라고는 하는데, 이 말만 봐서는 모르겠어요. 둘이 정해 둔 확인 방법을 써 보세요."
			elif item == "talk:jaehyun" and age_said.has("jaehyun"):
				near = "이 사람도 세 살이래요?… 언니라는 번호에도 같은 사진을 보내 보세요."
			elif item == "talk:center" and center_in:
				near = "상담소 번호 말고, 언니라는 번호가 몇 살이라고 하는지 봐 주세요."
		2:
			if item == "talk:center" and not center_slipped:
				near = "이 말만 보면 진짜 상담소 같기도 해요. 답을 하나 해 보고, 뭐라고 하는지 봐 주세요."
			elif item in LostLines.OUTSIDE:
				if not outside_proof:
					near = "기둥 옆에 서 있는 건 보이네요. 상담소 번호가 가짜라는 건 상담소 메일이랑 비교해 봐야 알 것 같아요." if outside_done else "기둥 옆에 서 있는 건 보이네요. 저 사람이 상담소 문자까지 보내는지, 조금 더 지켜봐 주세요."
				else:
					reply["answer"] = "기둥 옆 그 남자가 폰을 누르자마자 상담소 문자가 왔다고요? 세 번호가 전부 밖의 그 사람이었네요. 하마터면 큰일 날 뻔했어요."
			if near == "" and reply["proved"] and CaseFile.current.edition_id == "jp":
				var version := "mom_night_s3_clear_" + ("window_" if item in LostLines.OUTSIDE else "") + ("trapped" if trapped else "clean")
				reply["answer"] = (CaseFile.current as LostCase).pilot_text(version, reply["answer"])
			elif near == "" and reply["proved"] and trapped:
				reply["answer"] = CaseFile.localized("c2_night_s3_done_window_post_trap", "기둥 옆 그 남자가 폰을 누르자마자 상담소 문자가 왔다고요? 세 번호가 전부 밖의 그 사람이었네요. 벌써 말해 버렸으면 어떡해요. 이제라도 더는 말하지 말아 주세요.") if item in LostLines.OUTSIDE else CaseFile.localized("c2_night_s3_done_post_trap", "벌써 말해 버렸으면 어떡해요. 이제라도 더는 말하지 말아 주세요.")
	return reply if near == "" else {"answer": near, "proved": false}


func choose_ending(ending: String) -> void:
	chose_at = _shown_minute()
	super(ending)


func choose_morning(ending: String) -> void:
	chose_at = _shown_minute()
	super(ending)


func _shown_minute() -> int:
	return (StoryClock.day * 24 + StoryClock.hour) * 60 + StoryClock.minute


func scene_beats(ending: String) -> Array:
	return (CaseFile.current as LostCase).beats_for(ending, self)


func card_body(ending: String, body: String) -> String:
	match ending:
		"lost_police":
			if CaseFile.current.edition_id == "jp":
				return (CaseFile.current as LostCase).pilot_text("ending_night2_card_" + ("trapped" if trapped else "clean"), body)
			if trapped:
				return CaseFile.localized("c2_card_police_post_trap", "그 사람은 폰이 경찰에 있다는 것을 압니다.\n\n가영이 어디서 내렸는지도, 이제 압니다.")
		"lost_first":
			if not age_said.is_empty():
				return body + "\n\n그는 끝까지 콩이가 몇 살이었는지 몰랐습니다."
	return body


## What the player has learned so far, as [who, line].
func facts() -> Array:
	var known := []
	var add := func(when: bool, who: String, line: String) -> void:
		if when:
			known.append([who, line])
	var opened := pocket_read
	add.call(true, "문가영", "이 폰의 주인. 폰을 주운 사람이 먼저 열어 보기를 바랐다.")
	add.call(knows_unmarried, "문가영", "엄마는 가영이 결혼한 적이 없다고 한다.")
	add.call(place_read.has("ieum"), "문가영", "11월 19일 오후 2시에 신당동 상가 4층에 있었다. 재현에게는 치과라고 답했다.")
	add.call(note_opened, "문가영", "폰을 일부러 막차에 두고 내렸다고 적었다.")
	add.call(proved("night", 3), "문가영", "속초가 아니라 약수역에서 내렸다.")
	add.call(proved("morning", 1), "문가영", "그 사람의 말을 함께 본 사람을 남기려 했다.")
	add.call(1 in first_call_beats, "서재현", "전화로 결혼한 지 3년 된 남편이라고 했다.")
	add.call(mail_opened, "서재현", "접근금지 결정을 받은 전 직장 동료. 혼인 관계가 아니다.")
	add.call(age_said.has("jaehyun"), "서재현", "콩이가 세 살이라고 했다.")
	add.call(knows_inside, "서재현", "집 안 식탁에 있던 속초 표를 알고 있다.")
	add.call(proved("morning", 0), "서재현", "12월 4일 문 앞에 온 어댑터로 집 안을 봤다.")
	add.call(saw_sister, "문나영", "밤에는 전화를 끈다. 가족이라는 사람에게는 콩이 나이를 물어보라고 했다.")
	add.call(age_said.has("new"), LostCase.NEW, "콩이가 세 살이라고 했다.")
	add.call(heard_man, LostCase.NEW, "언니라는 번호에서 남자 목소리가 들렸다.")
	add.call(proved("night", 1), LostCase.NEW, "언니 문나영이 아니다.")
	add.call(center_in, LostCase.CENTER, "이음 상담소라며 가영이 %s을 물었다." % ("나간 출구 번호" if center_exit else "내린 역"))
	add.call(socks, LostCase.CENTER, "속초는 아니라고 했다. 속초 표 이야기는 들려준 적이 없다.")
	add.call(proved("night", 2), LostCase.CENTER, "이음 상담소가 아니다.")
	add.call(read_mail.has("ieum"), "이음 상담소", "밤에 문자로 어디에 있는지 묻지 않는다고 했다.")
	add.call(opened.has("post:blanket"), "콩이", "재현이 피드에 몇 살이냐고 물었고, 가영은 답하지 않았다.")
	add.call(proved("night", 1), "콩이", "이 년 전 열네 살에 떠났다.")
	return known


func clue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	for clue: Array in [
		[call_handled, "재현의 전화"], [saw_sister, "언니의 당부"], [not age_said.is_empty(), "세 살이라는 대답"],
		[knows_unmarried, "엄마의 답장"], [knows_inside, "식탁 위의 표"], [saw_unsent, "취소한 문자"], [heard_man, "언니 번호의 남자"],
		[note_opened, "두고 가는 것"], [saw_map, "신당동 기록"], [mail_opened, "결정문"], [saw_outside, "유리창 밖"],
		[deleted_seen, "도어락 사진"], [cloud_opened, "표를 둔 이유"], [morning_photo_seen, "콩이의 목걸이"],
	]:
		if clue[0]:
			lines.append(clue[1])
	for id in [ending_id, morning_ending]:
		if id != "":
			lines.append(CaseFile.current.ending(id)["title"])
	return lines


func hint_text(unlocked: bool) -> String:
	if not unlocked:
		return CaseFile.current.passcode_hint
	if is_over():
		return "이 선택은 기록에 남았습니다. 시계를 길게 눌러 결말 기록을 열면 물음으로 돌아가 다른 답을 고를 수 있습니다."
	if morning:
		if not morning_photo_seen:
			return "언니가 아침에 사진을 보냈습니다. 목걸이를 자세히 보세요."
		if not morning_mail_read:
			return "메일함에 이 폰을 가진 사람에게 온 편지가 있습니다."
		if solved("morning") and not cloud_opened:
			return "클라우드의 잠긴 백업을 보세요. 콩이가 떠난 날은 사진의 촬영일로 남아 있습니다. 1103을 넣으면 열립니다."
		return "언니가 폰을 누구에게 줄지 묻습니다."
	if not call_handled:
		return "잠시 기다리면 재현의 전화가 옵니다. 받거나 거절한 뒤의 문자를 보세요."
	if not knows_unmarried and not knows("both_wrote"):
		return "이 폰을 찾는 사람이 누구인지 먼저 보세요. 서재현과 저장되지 않은 번호 1의 문자를 읽어 보세요."
	if not knows_unmarried:
		return "가영의 엄마에게 폰이 여기 있다고 알리고, 누가 연락했는지 말해 보세요. 정말 가족인지 엄마는 압니다."
	if not solved("night"):
		return "엄마가 묻는 것에 하나씩 답해 보세요. 답마다 근거가 되는 기록이 필요합니다."
	if not outside_open:
		return "재현이 역으로 오고 있습니다. 문은 열지 말고 기다려 보세요."
	if not saw_outside:
		return "카메라를 열고 '유리창 밖 비추기'를 누르세요. 문을 열지 않고도 밖을 볼 수 있습니다."
	return "재현이 역 앞에서 폰을 달라고 합니다. 그 답에 따라 밤이 갈립니다."


func stall_hint() -> Dictionary:
	if is_over():
		return {}
	if morning:
		if not morning_photo_seen:
			return stall_note("messages", "언니가 아침에 사진을 보냈어요. 열어 보세요.")
		if not morning_mail_read:
			return stall_note("mail", "메일함에 이 폰을 가진 사람에게 온 편지가 있어요.")
		if solved("morning") and not cloud_opened:
			return stall_note("cloud", "클라우드에 잠긴 백업이 있어요. 열어 보세요.")
		return stall_note("messages", "언니의 물음에 답해 보세요.", true)
	if choice_offered:
		return stall_note("messages", "재현의 물음에 답해 보세요. 그 답에 따라 밤이 갈려요.", true)
	if not call_handled:
		return {}
	if not knows_unmarried and replied.has("mom") and not knows("both_wrote"):
		return stall_note("messages", "이 폰을 찾는 사람들의 문자를 읽어 보세요.")
	if not knows_unmarried:
		return stall_note("messages", "가영의 엄마에게 %s 알려 보세요." % ("누가 연락했는지" if replied.has("mom") else "폰이 여기 있다고"))
	if solved("night") and outside_open and not saw_outside:
		return stall_note("camera", LostCase.OUTSIDE_NOTICE)
	return {}
