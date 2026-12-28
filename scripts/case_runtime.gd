class_name CaseRuntime
extends RefCounted

const LIGHT_TEXT := "아직 켜져 있네. 그 집에 있는 사람은 그대로 두자."
const CHOICE_QUESTION := "편지를 읽었구나. 문을 열 거야?"
const MORNING_QUESTION := "아침 사진을 봤지. 문을 열 거야?"
const CHOICE_REPLIES := [
	{"label": "문을 열게요.", "answer": "현관 앞에 있을게. 문은 네가 열어.", "ending": "door"},
	{"label": "경찰에 알릴게요.", "answer": "그럼 그 폰은 네 손에서 떠난다. 기록도 같이.", "ending": "police"},
	{"label": "불은 켜 둘게요.", "answer": "문은 열지 마. 불만 남겨 둬.", "ending": "light"},
]
const MORNING_REPLIES := [
	{"label": "문을 열게요.", "answer": "그럼 창밖은 보지 마.", "morning": "open"},
	{"label": "들어갔다는 기록을 봤어요.", "answer": "그럼 이제, 누가 그 방에 있었는지 알겠지.", "morning": "truth"},
	{"label": "불은 그대로 둘게요.", "answer": "그래. 꺼질 때까지 보고 있을게.", "morning": "stay"},
]
const FINAL_TEXT := "불을 끄지 마. 그 집에 있는 사람이 너라는 걸, 이제 알겠어."

var threads: Array = []
var calls: Array = []
var missed := 4
var captures: Array = []
var read_mail := {"studio": true, "keep": true}
var replied: Dictionary = {}
var call_handled := false
var call_accepted := false
var saw_medical := false
var saw_entrance := false
var saw_cable := false
var sender_asked := false
var note_opened := false
var saw_map := false
var mail_opened := false
var cloud_opened := false
var deleted_seen := false
var deleted_unlocked := false
var final_sent := false
var final_seen := false
var ended := false
var choice_offered := false
var ending_id := ""
var morning := false
var morning_photo_seen := false
var morning_mail_read := false
var morning_asked := false
var morning_ending := ""
## Story events still on their way, as {beat, args, seconds}. StoryDirector.later() fills this.
var beats: Array = []
## The story card on screen: "night", "branch", "morning" or none.
var card := ""
## The saved case at each question, "night" and "morning", for going back to answer differently.
var checkpoints := {}


func _init() -> void:
	threads = CaseData.threads()
	calls = CaseData.calls()


## Every variable above is plain data, so new ones are saved without being listed here.
func state() -> Dictionary:
	var saved := {}
	for property in get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			saved[property["name"]] = get(property["name"])
	return saved


func restore(saved: Dictionary) -> void:
	for key in saved:
		if key in self:
			set(key, saved[key])


func thread_by_id(tid: String) -> Dictionary:
	for thread in threads:
		if thread["id"] == tid:
			return thread
	return {}


func send_reply(tid: String, label: String, clock: String) -> void:
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return
	thread["messages"].append({"from": "me", "text": label, "time": clock, "day": StoryClock.day})
	thread["replies"] = []
	thread["preview"] = label
	thread["time"] = clock
	thread["day"] = StoryClock.day
	thread["unread"] = false
	replied[tid] = label


func deliver(tid: String, text: String, clock: String) -> void:
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return
	thread["messages"].append({"from": "them", "text": text, "time": clock, "day": StoryClock.day})
	thread["preview"] = text
	thread["time"] = clock
	thread["day"] = StoryClock.day
	thread["unread"] = true


func unread_count() -> int:
	return threads.reduce(func(sum: int, thread: Dictionary) -> int: return sum + int(thread["unread"]), 0)


func threads_by_time() -> Array:
	var sorted := threads.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return stamp(a) > stamp(b))
	return sorted


static func stamp(entry: Dictionary) -> int:
	var parts := str(entry["time"]).split(":")
	return int(entry.get("day", 27)) * 1440 + int(parts[0]) * 60 + int(parts[1])


func log_call(who: String, kind: String) -> void:
	calls.push_front({"name": who, "kind": kind, "time": StoryClock.clock_text(), "day": StoryClock.day, "count": 1})
	if kind == "부재중":
		missed += 1


func add_capture() -> Dictionary:
	var number := 1843 + captures.size()
	if number >= 1850:
		number += 1
	var photo := {
		"id": "shot%d" % number, "title": "현관", "scene": "hall", "taken": "12월 %d일 %s" % [StoryClock.day, StoryClock.clock_text()],
		"place": "위치 없음", "file": "IMG_%d.JPG" % number, "caption": "방금 이 폰으로 찍은 현관.",
	}
	captures.append(photo)
	return photo


func library() -> Array:
	var photos := CaseData.photos()
	photos.append_array(captures)
	if morning:
		photos.append(CaseData.morning_photo())
	photos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["file"]) < str(b["file"]))
	return photos


func inbox() -> Array:
	var mails := CaseData.mails()
	if morning:
		mails.append(CaseData.morning_mail())
	mails.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["time"]) > str(b["time"]))
	return mails


func unread_mail() -> int:
	return inbox().filter(func(mail: Dictionary) -> bool: return not read_mail.has(mail["id"])).size()


func call_followup(accepted: bool) -> Dictionary:
	call_handled = true
	call_accepted = accepted
	if accepted:
		return {
			"thread": "yunjae",
			"name": "윤재",
			"text": "문 앞에 폰이 없어. 가져갔으면 답해. 누구한테도 말하지 마.",
		}
	return {
		"thread": "yunjae",
		"name": "윤재",
		"text": "왜 안 받아. 아직 집 앞이야.",
	}


## Once both photos have been looked at, the player can ask who took them.
func offer_sender_question() -> bool:
	if sender_asked or choice_offered or morning or not (saw_entrance and saw_cable):
		return false
	sender_asked = true
	thread_by_id("unknown")["replies"].push_front({"label": "사진은 누가 찍었어요?", "answer": "폰이 놓이는 걸 본 사람. 25일에도 여기 있었어."})
	return true


## Extra closing lines for players who noticed the photos came from another phone.
func closing_note(card_id: String) -> String:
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
	return str(messages[messages.size() - 1]["text"]) == FINAL_TEXT


func mark_place(place_id: String) -> void:
	if place_id == "last" or place_id == "night":
		saw_map = true


func can_offer_choice() -> bool:
	return ended and mail_opened and not choice_offered and ending_id == ""


func offer_choice() -> void:
	choice_offered = true
	var thread := thread_by_id("unknown")
	if thread.is_empty():
		return
	thread["replies"] = CHOICE_REPLIES.duplicate(true)


func choose_ending(ending: String) -> void:
	ending_id = ending


func begin_morning(clock: String) -> void:
	morning = true
	deliver("yunjae", "서윤이 아침에도 연락이 안 돼. 폰은 아직 거기 있어?", clock)
	deliver("unknown", "아침이 됐네. 불은 아직 켜져 있지.", clock)


func can_offer_morning() -> bool:
	return morning and cloud_opened and morning_photo_seen and morning_mail_read and not morning_asked and morning_ending == ""


func offer_morning() -> void:
	morning_asked = true
	var thread := thread_by_id("unknown")
	if thread.is_empty():
		return
	thread["replies"] = MORNING_REPLIES.duplicate(true)


func choose_morning(ending: String) -> void:
	morning_ending = ending


func clue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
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
		lines.append(str(CaseData.ending(ending_id)["title"]))
	if morning_photo_seen:
		lines.append("아침 창밖")
	if morning_mail_read:
		lines.append("아침 메일")
	if morning_ending != "":
		lines.append(str(CaseData.morning_ending(morning_ending)["title"]))
	return lines


func hint_text(unlocked: bool) -> String:
	if not unlocked:
		return CaseData.PASSCODE_HINT
	if not call_handled:
		return "잠금을 풀고 잠시 기다리면 윤재의 전화가 옵니다. 받거나 거절한 뒤의 문자를 보세요."
	if not saw_entrance and not note_opened:
		return "알 수 없는 번호가 보낸 문 앞 사진, 또는 잠긴 메모를 열어 기록을 맞춰 보세요."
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
