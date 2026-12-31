class_name RoomRun
extends CaseRuntime

var linked_phone_rung := false
var waiting_for_chat_deletion := false
var room_call_ready := false
var room_chat_viewed := {}
var living_photos_viewed := {}
var submission_time := ""
var room_bed_seen := false
var hidden_photos_removed := 0
var recently_deleted_emptied := false
var letter_sent_at := ""
var backup_erased := false
var soyoung_unblocked := false
var blocked_messages_seen := false
var saw_bar := false
var saw_612 := false
var saw_hidden_photo := false
var named_seoha := false
var wife_saw_photo := false
var asked_photo := false
var hidden_asked := false
var arrived := false
var ignored := 0
var step := 0
var step_at := 0
var nudge_at := 0
var morning_at := 0
var realtor_seen := false
var finance_explained := false
var lease_explained := false

const NEVER := -1
const LINKED_PHONE_PROOF := "device:linked_phone"


func library() -> Array:
	var photos := super()
	var copies := CaseFile.current.received_photos()
	for tid in ["wife", "seoha"]:
		for entry: Dictionary in thread_by_id(tid)["messages"]:
			var index := int(entry.get("photo", -1))
			if index <= RoomCase.LOBBY_PHOTO or index >= copies.size():
				continue
			var photo: Dictionary = copies[index].duplicate()
			photo["taken"] = "%s %s" % [StoryClock.date_of(day_of(entry)), entry["time"]]
			photos.append(photo)
	return photos

func hidden_library() -> Array:
	return super().slice(hidden_photos_removed)


func deleted_library() -> Array:
	if recently_deleted_emptied:
		return []
	var photos := super()
	photos.append_array(CaseFile.current.hidden_photos().slice(0, hidden_photos_removed))
	return photos


func cloud_inventory() -> Array:
	return super().filter(func(entry: Dictionary) -> bool: return not backup_erased or not entry["locked"])


func inbox() -> Array:
	var mails := super()
	if letter_sent_at != "":
		for mail: Dictionary in mails:
			if mail["id"] == "sealed":
				mail.merge({"id": "room_sent_letter", "from": "배정후 · 보낸 편지", "to": "한소영", "time": letter_sent_at, "locked": false}, true)
				break
	return mails


func blocked_contacts() -> Array:
	return [] if soyoung_unblocked else [{"title": "소영", "sub": "12월 18일 22:40 차단"}]


func thread_blocked(tid: String) -> bool:
	return tid == "seoha" and not soyoung_unblocked


func evidence() -> Array:
	var items := super()
	for photo: Dictionary in CaseFile.current.life:
		if living_photos_viewed.has(photo["id"]):
			items.append(_photo_item(photo, "사진"))
	var bank := thread_by_id("ondam")
	if not bank.is_empty() and not bank["unread"]:
		items.append({"id": "room_bank_transfer", "kind": "문자", "app_id": "messages", "title": "온담은행 문자", "body": bank["messages"][0]["text"]})
	if blocked_messages_seen:
		items.append({"id": "room_blocked_texts", "kind": "문자", "app_id": "messages", "title": "차단된 문자", "body": RoomCase.BLOCKED_TEXTS})
	return items

func photo_marks(pid: String) -> void:
	if pid.begins_with("life_"):
		living_photos_viewed[pid] = true
	if pid in ["room_chat_15", "room_chat_17", "room_chat_18"]:
		room_chat_viewed[pid] = true
	if pid == "bed":
		room_bed_seen = true
	if pid == "bar":
		saw_bar = true
	if pid == "door612" or pid == "morning612":
		saw_612 = true
	if pid in ["chaewon", "pairbar", "bedface", "bedside"]:
		saw_hidden_photo = true


func mark_place(place_id: String) -> void:
	if place_id == "hotel" or place_id == "bar":
		saw_map = true


func can_offer_morning() -> bool:
	return StoryClock.total() >= RoomCase.MORNING_ARRIVAL and super()


func ready_for_inquiry() -> bool:
	return call_handled and not thread_by_id("unknown")["messages"].is_empty() and not choice_offered and ending_id == ""


func can_offer_choice() -> bool:
	return ready_for_inquiry() and solved("night")


func _morning_records() -> bool:
	return morning and cloud_opened

func awaits_record(tid: String) -> bool:
	if inquiry_moment == "night" and inquiry_step in [2, 3]:
		return false
	return super(tid)

func scene_beats(ending: String) -> Array:
	match ending:
		"room_wife":
			return _chaewon_pickup()
		"room_hold", "room_send":
			return [
				[0.7, "voice", "[엘리베이터 층수 6 · 5 · 4 · 3 · 2 · 1]"],
				[3.0, "voice", "(정후) 늦게까지 고생하시네요."],
				[2.5, "paper", {"title": "객실 카드키", "office": "성수 호텔", "rows": [["객실", "614"], ["반납", "완료", "check"]]}],
				[3.5, "paper_off"],
				[0.5, "wipe", "messages", "채원과의 대화", "이 대화를 삭제할까요?"],
				[2.7, "room_erase_chat"],
				[0.5, "room_open_draft"],
				[2.8, "room_send_draft"],
				[2.8, "say", "hotel", "배정후 님, 614호 카드키가 반납되었습니다. 이용해 주셔서 감사합니다."],
				[2.0, "clock", [19, 6, 0]],
				[1.0, "off"],
			]
		"room_keep":
			return [
				[0.5, "voice", "[충전 케이블을 꽂는 소리]"],
				[1.6, "room_unblock"],
				[0.5, "room_contact_soyoung"],
				[3.0, "say", "unknown", "안 주무세요? 저도 잠이 안 오네요."],
				[3.0, "dark", "room_desk", [[19, 1, 50], [19, 3, 30], [19, 6, 0], [19, 7, 12]], true],
			]
		"room_morning_first":
			return [
				[0.7, "paper", {"title": "임의 제출 확인서", "office": "휴대전화 1대", "rows": [["대화", "금전 요구로 보이는 문자"], ["이체", "3,000만 원"], ["편지", "메일 임시 보관 편지"]]}],
				[4.5, "paper_off"],
				[0.3, "hands", "evidence"],
				[0.5, "voice", "(경찰) 아내분은 더 내실 자료 없으세요?"],
				[4.0, "voice", "(소영) …없습니다."],
				[2.5, "voice", "(정후) 덕분에 살았습니다. 정말 꼼꼼히 봐 주셨어요."],
				[3.5, "say", "wife", "저 경찰서로 가요. 제가 보낸 화면, 말씀해 주셨어요?"],
				[3.5, "off"],
			]
		"room_morning_wife":
			return [
				[0.7, "paper", {"title": "본인 확인", "office": "성수 호텔 야간 프런트", "rows": [["신분증", "한소영", "check"], ["긴급 연락처", "일치", "check"]]}],
				[3.8, "paper_off"],
				[0.4, "voice", "(소영) 경찰분께는 제가 말씀드렸어요. 올라갔다 올게요."],
				[3.5, "hear", "room_knock", "[두 번 문을 두드린다] (소영) 나야.", -10.0, 0],
				[3.0, "voice", "(정후) 소영아, 채원이가…"],
				[2.8, "voice", "(소영) 응. 편지 읽었어. 눈 온다며."],
				[4.0, "room_open_new_home"],
				[8.0, "wipe", "cloud", "12월 17일 백업", "12월 17일 백업을 삭제할까요?"],
				[3.0, "room_erase_backup"],
				[0.9, "off"],
			]
		"room_morning_police":
			return _full_submission()
	return []


func _chaewon_pickup() -> Array:
	var beats := [
		[0.6, "hear", "room_elevator", "[엘리베이터 도착음. 젖은 구두 소리]", -16.0, 0],
		[2.5, "paper", {"title": "분실물 인계증", "office": "성수 호텔 야간 프런트", "rows": [["받은 사람", "문채원"], ["관계", "지인"], ["물건", "휴대전화 1대"]]}],
		[4.5, "paper_off"],
		[0.5, "voice", "(채원) 이것만 지울게요. 이것만."],
		[1.8, "room_open_hidden"],
	]
	for index in CaseFile.current.hidden_photos().size():
		beats.append([0.75, "room_remove_hidden", index + 1])
	beats.append_array([
		[0.8, "room_open_deleted"],
		[0.8, "wipe", "photos", "최근 삭제된 항목", "사진을 완전히 삭제할까요?"],
		[2.8, "room_empty_deleted"],
		[0.5, "say", "unknown", "채원아, 지금쯤 숨긴 사진부터 지우고 있겠지. 고마워. 네가 지운 걸로 남으면 완벽하거든."],
		[3.0, "clock", [19, 7, 5]],
		[1.0, "off"],
	])
	return beats

func _full_submission() -> Array:
	var records := [
		["채원의 대화", "확보" if room_chat_viewed.size() == 3 else "미확인"],
		["17일 보관본", "확보" if cloud_opened else "미확인"],
		["편지 초안 기록", "확보" if cloud_read.has("letter_history") else "미확인"],
		["두 번째 폰", "확보" if room_bed_seen else "미확인"],
		["차단된 문자", "확보" if blocked_messages_seen else "미확인"],
		["신고 연습 기록", "확보" if cloud_read.has("rehearsal") else "미확인"],
	]
	var beats := [
		[0.8, "paper", {"title": "임의 제출 목록", "office": "성수 호텔 야간 프런트", "rows": records, "button": "세 기록 함께 제출하기"}],
		[0.2, "paper_off"],
		[0.6, "room_open_chaewon"],
	]
	for line: Dictionary in RoomCase.MISSING_LINES:
		beats.append([1.1, "room_restore_line", line])
	beats.append_array([
		[2.0, "voice", "(채원) 여덟 달 동안 몰랐어요. (소영) 저는 칠 년이요."],
		[3.0, "paper", {"title": "객실 내선", "office": "성수 호텔", "rows": [["객실", "614호"]], "button": "614호"}],
		[0.2, "paper_off"],
		[0.3, "dial", "614호", ["…네. 경찰분 오셨어요?"]],
		[0.4, "room_open_jeonghoo"],
		[0.2, "ask", "unknown", {"choice_id": "c3_reply_opt_stay_in_room", "label": "아직 방에 계세요."}],
		[0.5, "voice", "(나) 그대로 계세요. 경찰이 올라갑니다."],
		[3.5, "voice", "(정후) …어디까지 보셨어요? (나) 빠진 줄까지요."],
		[3.5, "say", "seoha", "찌개는 버렸어."],
		[2.5, "paper", {"title": "인계 메모", "office": "송수아 · 저녁 청소", "rows": [["614호", "문 밑으로 불 켜져 있음"], ["인계", submission_time]]}],
		[4.0, "paper_off"],
	])
	return beats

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
		if not cloud_opened:
			return "클라우드에서 17일 보관본을 여세요. 서울숲 사진의 촬영 날짜가 보안 질문의 답입니다."
		return "한소영과의 대화에서 백업과 편지를 확인하세요."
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
		return "메일함의 잠긴 초안을 여세요. 캘린더의 결혼기념일을 보세요."
	if not arrived and not choice_offered:
		return "저장되지 않은 번호와의 대화를 확인하세요. 첫 물음은 그 여자가 누구인지입니다."
	return "저장되지 않은 번호가 폰을 누구에게 줄지 묻습니다. 그 답에 따라 밤이 갈립니다."


func stall_hint() -> Dictionary:
	if morning_ending != "" or (ending_id != "" and ending_id != CaseFile.current.continues):
		return {}
	if morning:
		if not cloud_opened:
			return stall_note("cloud", "소영이 보관본 열람을 허용했어요.")
		if morning_asked:
			return stall_note("messages", "마지막 물음에 답해 보세요.", true)
		return {}
	if choice_offered:
		return stall_note("messages", "저장되지 않은 번호의 물음에 답해 보세요. 그 답에 따라 밤이 갈려요.", true)
	if not call_handled:
		return {}
	if not hidden_unlocked or not saw_hidden_photo:
		return stall_note("photos", "숨긴 항목을 확인해 보세요.")
	if not deleted_unlocked or not saw_612:
		return stall_note("photos", "최근 삭제된 항목을 확인해 보세요.")
	if not mail_opened:
		return stall_note("mail", "잠긴 초안이 있어요. 캘린더에서 결혼기념일을 찾아 보세요.")
	return {}
