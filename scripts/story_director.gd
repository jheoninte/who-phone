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
	watch_promo()


## The case's reserved app comes out once, two quiet minutes in a row after the night has begun: nobody is about
## to write or ring, no question is waiting, and the player is not in the middle of a conversation or a photo.
func watch_promo() -> void:
	if CaseFile.current.promo.is_empty() or run.promo_told:
		return
	var busy := story_waiting() or os.locked or os.switching or os.has_banner() or os.alert.visible or os.ending.visible or os.phone_call.visible
	if busy or run.room_dark or run.morning or run.choice_offered or run.inquiry_proving or run.unread_count() > 0 or os.front in ["messages", "camera", "store"]:
		run.promo_calm = 0
		return
	run.promo_calm += 1
	if run.promo_calm >= 2:
		run.promo_told = true
		run.track_once("promo_shown")
		os.notify(CaseFile.current.promo.duplicate())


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
	check_inquiry()
	check_choice()
	check_morning()


func thread_seen(tid: String) -> void:
	for entry in run.thread_by_id(tid)["messages"]:
		if entry.has("record"):
			pocket_seen(entry["record"])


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
	run.place_read[place_id] = true
	run.mark_place(place_id)


## An installed app, or the call list, that can be sent as a record from now on.
func pocket_seen(kind: String) -> void:
	run.pocket_read[kind] = true


## The player switched the light of their own room from the camera.
func room_light(on: bool) -> void:
	run.room_dark = not on
	os.sound.play("switch", -3.0)
	Input.vibrate_handheld(15)
	os.refresh_app("camera")
	progressed()


## The phone has just started charging, from the player's own charger or the one in the story.
func plugged_in() -> void:
	pass


func note_seen(_note_id: String) -> void:
	pass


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
	var judged := run.awaits_record(tid)
	var reply := run.judge(item_id) if judged else CaseFile.current.reaction(tid, item_id, run, again)
	if judged:
		os.refresh_app("messages")
	var answer := str(reply.get("answer", ""))
	if answer == "":
		_after_answer(reply)
		return
	if not judged:
		run.mark_shown(tid, item_id)
	_write_back(tid, reply)


func reply_sent(tid: String, reply: Dictionary) -> void:
	run.track_once("reply_sent", tid)
	run.send_reply(tid, reply["label"], StoryClock.clock_text())
	if reply.has("deduce"):
		run.hold_choices(tid)
	os.sound.play("sent", -9.0)
	os.refresh_app("messages")
	var answer := str(reply["answer"])
	if answer == "":
		_after_answer(reply)
		return
	_write_back(tid, reply)


## They read, then write. An answer that opens with "…" starts, stops and starts again before it comes.
## A reply with a slip sends those words first and takes them back.
func _write_back(tid: String, reply: Dictionary) -> void:
	var answer := str(reply["answer"])
	var wait := 1.1
	after(wait, func() -> void: os.show_typing(tid, true))
	if reply.has("slip"):
		later(wait + 1.3, message.bind(tid, reply["slip"]))
		later(wait + 2.6, take_back.bind(tid))
		wait += 3.6
		after(wait, func() -> void: os.show_typing(tid, true))
	elif answer.begins_with("…"):
		after(wait + 1.3, func() -> void: os.show_typing(tid, false))
		wait += 2.5
		after(wait, func() -> void: os.show_typing(tid, true))
	later(wait + 1.3 + minf(answer.length() * 0.05, 1.8), _answer.bind(tid, reply))


func _answer(tid: String, reply: Dictionary) -> void:
	os.show_typing(tid, false)
	if reply.has("next"):
		run.thread_by_id(tid)["replies"].append_array(reply["next"].duplicate(true))
	message(tid, reply["answer"])
	_after_answer(reply)


func _after_answer(reply: Dictionary) -> void:
	if reply.has("deduce"):
		_judge_answer(reply)
	elif reply.has("proved"):
		_judge_record(reply["proved"])
	elif reply.has("morning"):
		run.choose_morning(reply["morning"])
		later(3.0, _show_card.bind("morning"))
	elif reply.has("ending"):
		run.choose_ending(reply["ending"])
		if reply.has("last_word"):
			later(2.4, message.bind(CaseFile.current.moments["night"]["thread"], reply["last_word"]))
		later(5.4 if reply.has("last_word") else 3.0, _show_card.bind("branch"))
	else:
		progressed()


# --- The inquiry ------------------------------------------------------------

func check_inquiry() -> void:
	if run.can_start_inquiry() and not is_coming(_start_inquiry):
		later(7.0, _start_inquiry)


func _start_inquiry() -> void:
	if os.ending.visible or os.phone_call.visible or is_coming(_answer):
		later(2.0, _start_inquiry)
		return
	run.start_inquiry()
	_lead_in()


func _lead_in() -> void:
	var wait := 0.2
	for line in run.current_step().get("lead", []):
		later(wait, message.bind(run.inquiry_thread(), line))
		wait += 2.4
	later(wait, _ask_step)


func _ask_step() -> void:
	run.open_step()
	message(run.inquiry_thread(), run.current_step()["ask"])


func _judge_answer(reply: Dictionary) -> void:
	var tid := run.inquiry_thread()
	if not reply["deduce"]:
		run.miss()
		run.thread_by_id(tid)["replies"] = run.inquiry_left
		os.refresh_app("messages")
	elif run.current_step().get("proof", []).is_empty():
		_judge_record(true)
	else:
		run.inquiry_proving = true
		os.refresh_app("messages")


func _judge_record(proved: bool) -> void:
	if not proved:
		run.miss()
		run.inquiry_proving = true
		os.refresh_app("messages")
		return
	Analytics.track("deduction", CaseFile.current.id, "%s_%d" % [run.inquiry_moment, run.inquiry_step + 1])
	if not run.close_step():
		later(2.6, _lead_in)
		return
	os.refresh_app("messages")
	inquiry_closed(run.inquiry_moment)
	progressed()


## Everything has been answered. Cases use it for what that changes.
func inquiry_closed(_moment: String) -> void:
	pass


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

const LETTER_COMES := "편지 한 통이 도착했습니다"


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
		"plate":
			if EndingRecord.letter_waiting(CaseFile.current):
				os.ending.name_plate(CaseFile.current.plate, LETTER_COMES, _show_card.bind("letter"))
			else:
				os.ending.name_plate(CaseFile.current.plate, "기록 하나가 더 있습니다", _show_card.bind("epilogue"))
		"letter":
			## The night that leads on to a morning still has its morning.
			if run.ending_id == CaseFile.current.continues and not run.morning:
				os.ending.letter(on_to_the_next, CaseFile.current.continue_label, _begin_morning)
			else:
				os.ending.letter(on_to_the_next, "기록 다시 보기", _after_last_card)
		"epilogue":
			var last: Dictionary = CaseFile.current.epilogue
			os.ending.present(last, last["next"], on_to_the_next, true, "기록 다시 보기", _after_last_card)


func _show_ending(ending_id: String) -> void:
	EndingRecord.add(ending_id)
	var card := CaseFile.current.ending(ending_id)
	card["body"] += run.closing_note(ending_id)
	var note := run.deduction_note()
	var tally := "결말 %d/%d" % [EndingRecord.seen_in(CaseFile.current).size(), CaseFile.current.ending_ids().size()]
	card["note"] = tally if note == "" else note + " · " + tally
	if CaseFile.current.people.any(func(person: Dictionary) -> bool: return person.get("tally", false) and person["needs"] == ending_id):
		var found := run.records_found()
		EndingRecord.keep_tally(CaseFile.current.id, run.total_misses(), found[0], found[1])
	var plated: bool = CaseFile.current.plate.get("ending", "") == ending_id
	if EndingRecord.letter_waiting(CaseFile.current) and not plated:
		if ending_id != CaseFile.current.continues:
			run.track_once("case_complete", ending_id)
		os.ending.present(card, LETTER_COMES, _show_card.bind("letter"))
	elif ending_id == CaseFile.current.continues:
		os.ending.present(card, CaseFile.current.continue_label, _begin_morning)
	else:
		run.track_once("case_complete", ending_id)
		if plated:
			os.ending.present(card, "작은 문패 보기", _show_card.bind("plate"), true)
		elif _epilogue_after(ending_id):
			os.ending.present(card, "기록 하나가 더 있습니다", _show_card.bind("epilogue"), true)
		else:
			os.ending.present(card, "기록 다시 보기", _after_last_card, true)


## After the ending it belongs to, and after whichever last ending the player reaches first.
func _epilogue_after(ending_id: String) -> bool:
	var case := CaseFile.current
	if case.epilogue.is_empty():
		return false
	var others := Array(EndingRecord.seen_in(case)).filter(func(id: String) -> bool: return id != ending_id and id != case.continues)
	return others.is_empty() or ending_id == case.epilogue["ending"]


func on_to_the_next() -> void:
	run.card = ""
	CaseShelf.next_up = CaseFile.current.epilogue.get("case", "")
	os.put_down()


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
		os.notices.push_front({"app": "messages", "title": thread["name"], "body": thread["preview"], "thread": tid, "time": thread["time"]})
	os.notices.append_array(CaseFile.current.morning_notices.duplicate(true))
	if not run.promo_told and not CaseFile.current.promo.is_empty():
		run.promo_told = true
		os.notices.append(CaseFile.current.promo.merged({"time": "7:00"}))
	var mail := CaseFile.current.morning_mail()
	os.notices.push_front({"app": "mail", "title": mail["from"], "body": mail["subject"], "mail": mail["id"], "time": str(mail["time"]).get_slice(" ", 2).trim_prefix("0")})
	os.start_morning()
