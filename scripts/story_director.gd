class_name StoryDirector
extends Node
## Turns what the player has seen into the next call, message or ending.

var os: PhoneShell
var run: CaseRuntime

var _call_armed := false


## For effects only. Anything the story depends on goes through later().
func after(seconds: float, action: Callable) -> void:
	create_tween().tween_callback(action).set_delay(seconds)


## Runs one of this node's own methods later. It is saved until it runs, so a reload cannot lose it.
func later(seconds: float, beat: Callable) -> void:
	var entry := {"beat": beat.get_method(), "args": beat.get_bound_arguments(), "seconds": seconds}
	run.beats.append(entry)
	after(seconds, func() -> void:
		run.beats.erase(entry)
		beat.call())


func is_coming(beat: Callable) -> bool:
	return run.beats.any(func(entry: Dictionary) -> bool: return entry["beat"] == beat.get_method())


func start() -> void:
	later(3.0, message.bind("unknown", CaseData.FIRST_CONTACT))


func resume() -> void:
	var waiting := run.beats
	run.beats = []
	for entry in waiting:
		later(entry["seconds"], Callable(self, entry["beat"]).bindv(entry["args"]))
	_call_armed = is_coming(_try_call)
	if run.card != "":
		_show_card(run.card)


func unlocked() -> void:
	if _call_armed or run.call_handled:
		return
	_call_armed = true
	later(9.0, _try_call)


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
		run.final_seen = true


## The night card waits until the player steps away from the last message.
func stepped_away() -> void:
	if run.final_seen and not run.ended:
		run.ended = true
		_show_card("night")


func call_finished(accepted: bool) -> void:
	if run.call_handled:
		return
	var follow := run.call_followup(accepted)
	later(4.0, _follow_up.bind(follow["thread"], follow["text"]))


func _follow_up(tid: String, text: String) -> void:
	message(tid, text)
	check_final()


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
	later(2.4 + minf(answer.length() * 0.05, 1.8), _answer.bind(tid, reply))


func _answer(tid: String, reply: Dictionary) -> void:
	os.show_typing(tid, false)
	message(tid, reply["answer"])
	_after_answer(reply)


func check_final() -> void:
	if run.can_send_final() and not is_coming(_send_final):
		later(5.0, _send_final)


func _send_final() -> void:
	run.final_sent = true
	message("unknown", CaseRuntime.FINAL_TEXT)


func check_choice() -> void:
	if run.can_offer_choice() and not is_coming(_offer_choice):
		later(8.0, _offer_choice)


func check_morning() -> void:
	if run.can_offer_morning() and not is_coming(_ask_morning):
		later(6.0, _ask_morning)


func _ask_morning() -> void:
	run.offer_morning()
	message("unknown", CaseRuntime.MORNING_QUESTION)
	_keep_moment("morning")


func _offer_choice() -> void:
	if os.ending.visible:
		later(2.0, _offer_choice)
		return
	run.offer_choice()
	message("unknown", CaseRuntime.CHOICE_QUESTION)
	_keep_moment("night")


func _keep_moment(moment: String) -> void:
	var saved := AutoSave.snapshot(os).duplicate(true)
	saved["run"].erase("checkpoints")
	run.checkpoints[moment] = saved


func _try_call() -> void:
	if run.call_handled:
		return
	if not os.can_ring():
		later(2.0, _try_call)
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
		later(3.0, _show_card.bind("morning"))
	elif reply.has("ending"):
		run.choose_ending(reply["ending"])
		if run.ending_id == "light":
			later(2.4, message.bind("unknown", CaseRuntime.LIGHT_TEXT))
		later(5.4 if run.ending_id == "light" else 3.0, _show_card.bind("branch"))
	else:
		check_final()


## The card is remembered until it is dismissed, so it is still there after a reload.
func _show_card(kind: String) -> void:
	run.card = kind
	if kind != "night":
		EndingRecord.add(run.ending_id if kind == "branch" else run.morning_ending)
	match kind:
		"night":
			os.ending.present(CaseData.ending(""), "계속 보기", _after_night_card)
		"branch":
			_show_branch()
		"morning":
			_finish(CaseData.morning_ending(run.morning_ending), run.morning_ending)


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
	os.ending.present(card, "기록 다시 보기", _after_last_card, true)


func _after_last_card() -> void:
	run.card = ""
	os.go_home()


func _after_night_card() -> void:
	run.card = ""
	os.go_home()
	check_choice()


func _begin_morning() -> void:
	run.card = ""
	StoryClock.begin_morning()
	os.notices.clear()
	run.begin_morning(StoryClock.clock_text())
	for tid in ["yunjae", "unknown"]:
		var thread := run.thread_by_id(tid)
		os.notices.push_front({"app": "messages", "title": thread["name"], "body": thread["preview"], "thread": tid, "time": StoryClock.clock_text()})
	os.notices.push_front({"app": "mail", "title": "서윤", "body": "아침에", "mail": "morning", "time": "6:52"})
	os.start_morning()
