class_name StoryDirector
extends Node
## Turns what the player has seen into the next call, message or ending.

var os: PhoneShell
var run: CaseRuntime

var _call_armed := false
var _final_armed := false
var _final_seen := false
var _choice_armed := false
var _morning_armed := false


func after(seconds: float, action: Callable) -> void:
	create_tween().tween_callback(action).set_delay(seconds)


func start() -> void:
	after(3.0, func() -> void: message("unknown", CaseData.FIRST_CONTACT))


func unlocked() -> void:
	if _call_armed:
		return
	_call_armed = true
	after(9.0, _try_call)


func message(tid: String, text: String) -> void:
	run.deliver(tid, text, StoryClock.clock_text())
	var thread := run.thread_by_id(tid)
	if os.is_reading(tid):
		thread["unread"] = false
		os.sound.alert("receive")
	else:
		os.notify({"app": "messages", "title": thread["name"], "body": text, "thread": tid})
	os.refresh_app("messages")
	os.home.refresh()
	thread_seen(tid)


func thread_seen(tid: String) -> void:
	if os.is_reading(tid) and not run.ended and run.thread_has_final(tid):
		_final_seen = true


## The night card waits until the player steps away from the last message.
func stepped_away() -> void:
	if _final_seen and not run.ended:
		run.ended = true
		os.ending.present(CaseData.ending(""), "계속 보기", _after_night_card)


func call_finished(accepted: bool) -> void:
	if run.call_handled:
		return
	var follow := run.call_followup(accepted)
	after(4.0, func() -> void:
		message(follow["thread"], follow["text"])
		check_final())


func photo_seen(pid: String) -> void:
	match pid:
		"p2":
			run.saw_entrance = true
			check_final()
			_offer_sender_question()
		"p3":
			run.saw_cable = true
			_offer_sender_question()
		"p7":
			run.morning_photo_seen = true
			check_morning()
		"d1":
			run.deleted_seen = true


func _offer_sender_question() -> void:
	if run.offer_sender_question():
		os.refresh_app("messages")


func note_opened() -> void:
	run.note_opened = true
	check_final()


func mail_seen(mail: Dictionary) -> void:
	run.read_mail[mail["id"]] = true
	if mail["locked"]:
		run.mail_opened = true
		check_choice()
	if mail["id"] == "morning":
		run.morning_mail_read = true
		check_morning()
	os.home.refresh()


func cloud_opened() -> void:
	run.cloud_opened = true
	check_morning()


func reply_sent(tid: String, reply: Dictionary) -> void:
	run.send_reply(tid, reply["label"], StoryClock.clock_text())
	os.sound.play("sent", -9.0)
	os.refresh_app("messages")
	var answer := str(reply["answer"])
	after(1.1, func() -> void: os.show_typing(tid, true))
	after(2.4 + minf(answer.length() * 0.05, 1.8), func() -> void:
		os.show_typing(tid, false)
		message(tid, answer)
		_after_answer(reply))


func check_final() -> void:
	if _final_armed or not run.can_send_final():
		return
	_final_armed = true
	after(5.0, func() -> void:
		run.final_sent = true
		message("unknown", CaseRuntime.FINAL_TEXT))


func check_choice() -> void:
	if _choice_armed or not run.can_offer_choice():
		return
	_choice_armed = true
	after(8.0, _offer_choice)


func check_morning() -> void:
	if _morning_armed or not run.can_offer_morning():
		return
	_morning_armed = true
	after(6.0, func() -> void:
		run.offer_morning()
		message("unknown", CaseRuntime.MORNING_QUESTION))


func _offer_choice() -> void:
	if os.ending.visible:
		after(2.0, _offer_choice)
		return
	run.offer_choice()
	message("unknown", CaseRuntime.CHOICE_QUESTION)


func _try_call() -> void:
	if run.call_handled:
		return
	if not os.can_ring():
		after(2.0, _try_call)
		return
	os.ring("윤재", func(accepted: bool) -> void:
		run.log_call("윤재", "수신" if accepted else "부재중")
		os.home.refresh()
		os.refresh_app("phone")
		if accepted:
			os.phone_call.closed.connect(func() -> void: call_finished(true), CONNECT_ONE_SHOT)
			os.phone_call.talk(CaseData.call_lines())
		else:
			call_finished(false))


func _after_answer(reply: Dictionary) -> void:
	if reply.has("morning"):
		run.choose_morning(reply["morning"])
		after(3.0, func() -> void: _finish(CaseData.morning_ending(run.morning_ending), run.morning_ending))
	elif reply.has("ending"):
		run.choose_ending(reply["ending"])
		if run.ending_id == "light":
			after(2.4, func() -> void: message("unknown", CaseRuntime.LIGHT_TEXT))
		after(5.4 if run.ending_id == "light" else 3.0, _show_branch)
	else:
		check_final()


func _show_branch() -> void:
	var card := CaseData.ending(run.ending_id)
	if run.ending_id != "light":
		_finish(card, run.ending_id)
		return
	if run.cloud_opened:
		card["body"] += "\n\n클라우드에서 복구한 기록은, 창만 봤다는 편지와 맞지 않습니다."
	os.ending.present(card, "다음 날 아침", _begin_morning)


func _finish(card: Dictionary, card_id: String) -> void:
	card["body"] += run.closing_note(card_id)
	os.ending.present(card, "기록 다시 보기", os.go_home, true)


func _after_night_card() -> void:
	os.go_home()
	check_choice()


func _begin_morning() -> void:
	StoryClock.begin_morning()
	os.notices.clear()
	run.begin_morning(StoryClock.clock_text())
	for tid in ["yunjae", "unknown"]:
		var thread := run.thread_by_id(tid)
		os.notices.push_front({"app": "messages", "title": thread["name"], "body": thread["preview"], "thread": tid, "time": StoryClock.clock_text()})
	os.notices.push_front({"app": "mail", "title": "서윤", "body": "아침에", "mail": "morning", "time": "6:52"})
	os.start_morning()
