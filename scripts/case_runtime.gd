class_name CaseRuntime
extends RefCounted

const FINAL_TEXT := "불을 끄지 마. 그 집에 있는 사람이 너라는 걸, 이제 알겠어."

var threads: Array = []
var replied: Dictionary = {}
var call_handled := false
var call_accepted := false
var saw_entrance := false
var note_opened := false
var final_sent := false
var ended := false


func _init() -> void:
	threads = CaseData.threads()


func thread_by_id(tid: String) -> Dictionary:
	for thread in threads:
		if thread["id"] == tid:
			return thread
	return {}


func apply_reply(tid: String, label: String, answer: String, clock: String) -> void:
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return
	thread["messages"].append({"from": "me", "text": label, "time": clock})
	thread["messages"].append({"from": "them", "text": answer, "time": clock})
	thread["replies"] = []
	thread["preview"] = answer
	thread["time"] = clock
	thread["unread"] = false
	replied[tid] = label


func deliver(tid: String, text: String, clock: String) -> void:
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return
	thread["messages"].append({"from": "them", "text": text, "time": clock})
	thread["preview"] = text
	thread["time"] = clock
	thread["unread"] = true


func call_followup(accepted: bool) -> Dictionary:
	call_handled = true
	call_accepted = accepted
	if accepted:
		return {
			"thread": "yunjae",
			"name": "윤재",
			"text": "문 앞에 두고 간다. 가져갔으면 답해. 누구한테도 말하지 마.",
		}
	return {
		"thread": "yunjae",
		"name": "윤재",
		"text": "왜 안 받아. 아직 집 앞이야.",
	}


func can_send_final() -> bool:
	var spoke := replied.has("yunjae") or replied.has("unknown")
	var saw_record := saw_entrance or note_opened
	return call_handled and spoke and saw_record and not final_sent


func mark_final(clock: String) -> void:
	final_sent = true
	deliver("unknown", FINAL_TEXT, clock)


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


func clue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	if saw_entrance:
		lines.append("현관 앞 사진")
	if note_opened:
		lines.append("잠긴 메모")
	if call_handled:
		lines.append("윤재의 전화")
	if replied.has("yunjae") or replied.has("unknown"):
		lines.append("답장")
	if final_sent:
		lines.append("마지막 문자")
	return lines


func hint_text(unlocked: bool) -> String:
	if not unlocked:
		return CaseData.PASSCODE_HINT
	if not call_handled:
		return "홈 화면에 머물면 윤재의 전화가 옵니다. 받거나 거절한 뒤의 문자를 보세요."
	if not saw_entrance and not note_opened:
		return "사진의 현관 앞, 또는 잠긴 메모를 열어 기록을 맞춰 보세요."
	if not replied.has("yunjae") and not replied.has("unknown"):
		return "윤재나 알 수 없는 번호에 답장하면 다음 연락이 옵니다."
	if not final_sent:
		return "전화와 답장, 기록을 확인하면 알 수 없는 번호가 다시 연락합니다."
	if not ended:
		return "알 수 없는 번호의 마지막 문자를 열어 보세요."
	return "그날 밤은 여기서 닫힙니다. 기록은 다시 읽을 수 있습니다."
