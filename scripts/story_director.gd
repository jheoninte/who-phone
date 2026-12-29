class_name StoryDirector
extends Node
## Turns what the player has seen into the next call, message or ending. A case adds its own turns.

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
	later(3.0, message.bind(CaseFile.current.first_thread, CaseFile.current.first_text))


func resume() -> void:
	var waiting := run.beats
	run.beats = []
	for entry in waiting:
		later(entry["seconds"], Callable(self, entry["beat"]).bindv(entry["args"]))
	_call_armed = is_coming(_try_call)
	if run.card != "":
		_show_card(run.card)


func unlocked() -> void:
	run.track_once("unlock_ok")
	if _call_armed or run.call_handled:
		return
	_call_armed = true
	later(9.0, _try_call)


## photo is an index into the case's received photos.
func message(tid: String, text: String, photo := -1) -> void:
	os.show_typing(tid, false)
	run.deliver(tid, text, StoryClock.clock_text(), photo)
	var thread := run.thread_by_id(tid)
	if thread.is_empty():
		return
	if os.is_reading(tid):
		thread["unread"] = false
		os.sound.alert("receive")
	else:
		os.notify({"app": "messages", "title": thread["name"], "body": thread["preview"], "thread": tid})
	os.refresh_app("messages")
	os.home.refresh()
	thread_seen(tid)


## The same, after a moment of typing dots for a player who has the conversation open.
func type_message(tid: String, text: String) -> void:
	os.show_typing(tid, true)
	later(1.4 + minf(text.length() * 0.06, 2.0), message.bind(tid, text))


## Takes back the last message they sent. Its notification goes with it.
func take_back(tid: String) -> void:
	run.take_back(tid)
	os.withdraw(tid)
	os.refresh_app("messages")


## Called once every story minute. Cases use it for people who act on their own.
func minute_passed() -> void:
	pass


## True while a call, message, or scheduled visit is still on its way.
func story_waiting() -> bool:
	if not run.beats.is_empty():
		return true
	if not run.call_handled and run.ending_id == "":
		return true
	return false


# --- What the player does ---------------------------------------------------

## Called after anything that may have completed the picture. Cases decide what comes next.
func progressed() -> void:
	check_choice()
	check_morning()


func thread_seen(_tid: String) -> void:
	pass


## The player went home or left a conversation.
func stepped_away() -> void:
	pass


func call_finished(accepted: bool) -> void:
	if run.call_handled:
		return
	run.track_once("call_done", "accepted" if accepted else "declined")
	var follow := run.call_followup(accepted)
	later(4.0, _follow_up.bind(follow["thread"], follow["text"]))


func _follow_up(tid: String, text: String) -> void:
	message(tid, text)
	progressed()


func photo_seen(pid: String) -> void:
	if pid == CaseFile.current.morning_photo_id:
		run.morning_photo_seen = true
	for photo in CaseFile.current.deleted_photos():
		if photo["id"] == pid:
			run.deleted_seen = true
	for photo in CaseFile.current.hidden_photos():
		if photo["id"] == pid:
			run.hidden_seen = true
	progressed()


func place_seen(place_id: String) -> void:
	run.mark_place(place_id)


func note_opened() -> void:
	run.note_opened = true
	progressed()


func mail_seen(mail: Dictionary) -> void:
	run.read_mail[mail["id"]] = true
	if mail["locked"]:
		run.mail_opened = true
	if mail["id"] == "morning":
		run.morning_mail_read = true
	progressed()
	os.home.refresh()


func cloud_opened() -> void:
	run.cloud_opened = true
	progressed()


func cloud_seen(file_id: String) -> void:
	run.cloud_read[file_id] = true


func evidence_sent(tid: String, item_id: String) -> void:
	var item := run.evidence_item(item_id)
	if item.is_empty():
		return
	Analytics.track("evidence_sent", CaseFile.current.id, item_id)
	var again := run.already_shown(tid, item_id)
	run.send_evidence(tid, item, StoryClock.clock_text())
	os.sound.play("sent", -9.0)
	os.refresh_app("messages")
	var reply := CaseFile.current.reaction(tid, item_id, run, again)
	var answer := str(reply.get("answer", ""))
	if answer == "":
		_after_answer(reply)
		return
	run.mark_shown(tid, item_id)
	after(1.1, func() -> void: os.show_typing(tid, true))
	later(2.4 + minf(answer.length() * 0.05, 1.8), _answer.bind(tid, reply))


func reply_sent(tid: String, reply: Dictionary) -> void:
	run.track_once("reply_sent", tid)
	run.send_reply(tid, reply["label"], StoryClock.clock_text())
	os.sound.play("sent", -9.0)
	os.refresh_app("messages")
	var answer := str(reply["answer"])
	if answer == "":
		_after_answer(reply)
		return
	after(1.1, func() -> void: os.show_typing(tid, true))
	later(2.4 + minf(answer.length() * 0.05, 1.8), _answer.bind(tid, reply))


func _answer(tid: String, reply: Dictionary) -> void:
	os.show_typing(tid, false)
	if reply.has("next"):
		run.thread_by_id(tid)["replies"].append_array(reply["next"].duplicate(true))
	message(tid, reply["answer"])
	_after_answer(reply)


func _after_answer(reply: Dictionary) -> void:
	if reply.has("morning"):
		run.choose_morning(reply["morning"])
		later(3.0, _show_card.bind("morning"))
	elif reply.has("ending"):
		run.choose_ending(reply["ending"])
		if reply.has("last_word"):
			later(2.4, message.bind(CaseFile.current.moments["night"]["thread"], reply["last_word"]))
		later(5.4 if reply.has("last_word") else 3.0, _show_card.bind("branch"))
	else:
		progressed()


# --- The two questions ------------------------------------------------------

func check_choice() -> void:
	if run.can_offer_choice() and not is_coming(_offer_choice):
		later(8.0, _offer_choice)


func check_morning() -> void:
	if run.can_offer_morning() and not is_coming(_ask_morning):
		later(6.0, _ask_morning)


func _offer_choice() -> void:
	if os.ending.visible or is_coming(_answer):
		later(2.0, _offer_choice)
		return
	run.offer_choice()
	run.track_once("night_question")
	_put_question("night")


func _ask_morning() -> void:
	if is_coming(_answer):
		later(2.0, _ask_morning)
		return
	run.offer_morning()
	_put_question("morning")


func _put_question(moment: String) -> void:
	var asked: Dictionary = CaseFile.current.moments[moment]
	message(asked["thread"], run.question(moment))
	var saved := AutoSave.snapshot(os).duplicate(true)
	saved["run"].erase("checkpoints")
	run.checkpoints[moment] = saved


func _try_call() -> void:
	if run.call_handled:
		return
	if not os.can_ring():
		later(2.0, _try_call)
		return
	place_call(CaseFile.current.caller, CaseFile.current.call_lines, call_finished)


## Rings now. done(accepted) runs once the call is over, so check os.can_ring() first.
func place_call(who: String, lines: Array, done: Callable) -> void:
	os.ring(who, func(accepted: bool) -> void:
		run.log_call(who, "수신" if accepted else "부재중")
		os.home.refresh()
		os.refresh_app("phone")
		if accepted:
			os.phone_call.closed.connect(func() -> void: done.call(true), CONNECT_ONE_SHOT)
			os.phone_call.talk(lines)
		else:
			done.call(false))


# --- Story cards ------------------------------------------------------------

## The card is remembered until it is dismissed, so it is still there after a reload.
func _show_card(kind: String) -> void:
	run.card = kind
	match kind:
		"night":
			os.ending.present(CaseFile.current.ending(""), "계속 보기", _after_night_card)
		"branch":
			_show_ending(run.ending_id)
		"morning":
			_show_ending(run.morning_ending)


func _show_ending(ending_id: String) -> void:
	EndingRecord.add(ending_id)
	var card := CaseFile.current.ending(ending_id)
	card["body"] += run.closing_note(ending_id)
	if ending_id == CaseFile.current.continues:
		os.ending.present(card, CaseFile.current.continue_label, _begin_morning)
	else:
		run.track_once("case_complete", ending_id)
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
	run.track_once("morning_start")
	StoryClock.begin_morning()
	os.notices.clear()
	run.begin_morning(StoryClock.clock_text())
	var told := {}
	for entry in CaseFile.current.morning_messages:
		told[entry["thread"]] = true
	for tid in told:
		var thread := run.thread_by_id(tid)
		os.notices.push_front({"app": "messages", "title": thread["name"], "body": thread["preview"], "thread": tid, "time": StoryClock.clock_text()})
	var mail := CaseFile.current.morning_mail()
	os.notices.push_front({"app": "mail", "title": mail["from"], "body": mail["subject"], "mail": mail["id"], "time": str(mail["time"]).get_slice(" ", 2).trim_prefix("0")})
	os.start_morning()
