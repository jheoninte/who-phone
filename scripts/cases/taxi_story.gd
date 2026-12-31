class_name TaxiStory
extends StoryDirector
## 010-****-9012 comes for the phone. 010-****-7741 asks for it from Mangwon.

enum Step { TEXTS, COME, SILENCE, ARRIVE, DONE }

const NEVER := -1


## The lock lights on the notices already there. Jian writes only after the call.
func start() -> void:
	later(3.0, _wake_for_the_night)


func _wake_for_the_night() -> void:
	if os.locked and os.lock.asleep:
		os.lock.wake()
		os.lock.refresh()


func photo_seen(pid: String) -> void:
	run.photo_marks(pid)
	super(pid)
	_refresh_questions()
	_watch()


func note_opened() -> void:
	super()
	_refresh_questions()
	_watch()


func call_finished(accepted: bool) -> void:
	super(accepted)
	later(5.0, _watch)


func progressed() -> void:
	_refresh_questions()
	if run.has_everything() and not run.arrived and run.step <= Step.ARRIVE:
		run.step = Step.ARRIVE
		run.step_at = StoryClock.total()
	super()


func _after_answer(reply: Dictionary) -> void:
	if reply.has("expose"):
		run.expose_truth = true
	if reply.has("caught_name"):
		run.caught_name = true
	if reply.has("caught_drop"):
		run.caught_drop = true
	if reply.has("sister_saw_secret"):
		run.sister_saw_secret = true
	if reply.has("asked_secret"):
		run.asked_secret = true
	if reply.has("waits"):
		run.step_at += int(reply["waits"])
	super(reply)


func story_waiting() -> bool:
	if super():
		return true
	if run.morning:
		return run.morning_ending == "" and run.morning_at != NEVER
	if run.ending_id != "":
		return false
	if run.choice_offered:
		return run.nudge_at != NEVER
	return run.step < Step.DONE


func minute_passed() -> void:
	if not run.call_handled or not run.beats.is_empty() or os.ending.visible or os.phone_call.visible:
		return
	var now := StoryClock.total()
	if run.morning:
		_wait_in_the_morning(now)
	elif run.ending_id != "":
		return
	elif run.choice_offered:
		_wait_for_the_answer(now)
	elif run.step_at == 0:
		run.step_at = now + 2
	elif now >= run.step_at:
		_take_step()


func _take_step() -> void:
	match run.step:
		Step.TEXTS:
			_next(3)
			later(0.4, type_message.bind("unknown", TaxiCase.FIRST_JIAN))
			later(4.2, type_message.bind("unknown", TaxiCase.JIAN_LINES[0]))
			later(8.0, type_message.bind("unknown", TaxiCase.JIAN_LINES[1]))
			later(11.6, type_message.bind("unknown", TaxiCase.JIAN_LINES[2]))
		Step.COME:
			_next(4)
			type_message("unknown", TaxiCase.HERE)
		Step.SILENCE:
			_notice_silence()
		Step.ARRIVE:
			_arrive()


func _next(minutes: int) -> void:
	run.step += 1
	run.step_at = StoryClock.total() + minutes


func _notice_silence() -> void:
	var thread: Dictionary = run.thread_by_id("unknown")
	if thread["unread"]:
		if os.can_ring():
			place_call("010-****-9012", TaxiCase.SECOND_CALL, _second_call_over)
		return
	_next(5)
	run.ignored += 1
	type_message("unknown", TaxiCase.READ_NO_ANSWER)


func _second_call_over(accepted: bool) -> void:
	_next(5)
	if not accepted:
		run.ignored += 1
	var after_all: String = TaxiCase.SECOND_CUT if run.call_cut else TaxiCase.SECOND_TAKEN
	later(3.0, message.bind("unknown", after_all if accepted else TaxiCase.SECOND_DECLINED))


func _arrive() -> void:
	run.step = Step.DONE
	run.arrived = true
	run.suggest("unknown", TaxiCase.HERE_REPLIES)
	message("unknown", TaxiCase.HERE)
	var close := TaxiCase.SISTER_CLOSE if run.expose_truth else "기사님, 지금 어디세요? 망원 골목으로 오고 계시죠?"
	later(1.6, message.bind("sister", close))
	os.notify({"app": "map", "title": "위치 공유", "body": "임도경 님의 위치가 망원동을 출발해 합정 방면으로 이동 중입니다."})
	progressed()


func _wait_for_the_answer(now: int) -> void:
	if run.nudge_at == 0:
		run.nudge_at = now + 4
	elif run.nudge_at != NEVER and now >= run.nudge_at:
		run.nudge_at = NEVER
		var unread: bool = run.thread_by_id("sister")["unread"]
		type_message("sister", TaxiCase.SISTER_WAIT if unread else TaxiCase.SISTER_WAIT_READ)


func _wait_in_the_morning(now: int) -> void:
	if run.morning_at == 0:
		run.morning_at = now + 4
	elif run.morning_at != NEVER and now >= run.morning_at and run.morning_ending == "":
		run.morning_at = NEVER
		type_message("unknown", TaxiCase.MORNING_PUSH)


## Contradiction questions appear only after the matching record has been opened.
func _refresh_questions() -> void:
	if run.choice_offered or run.morning or run.ending_id != "":
		return
	var thread: Dictionary = run.thread_by_id("sister")
	if thread.is_empty():
		return
	var next: Array = []
	if not _said("sister", TaxiCase.SAFE_REPLY["label"]):
		next.append(TaxiCase.SAFE_REPLY.duplicate(true))
	if run.saw_face and not _said("sister", TaxiCase.NAME_REPLY["label"]):
		next.append(TaxiCase.NAME_REPLY.duplicate(true))
	if (run.saw_dash or run.saw_hapjeong) and not _said("sister", TaxiCase.DROP_REPLY["label"]):
		next.append(TaxiCase.DROP_REPLY.duplicate(true))
	if run.note_opened and run.saw_chat and not _said("sister", TaxiCase.EXPOSE_REPLY["label"]):
		next.append(TaxiCase.EXPOSE_REPLY.duplicate(true))
	if _same_labels(thread["replies"], next):
		return
	thread["replies"] = next
	os.refresh_app("messages")


func _said(tid: String, label: String) -> bool:
	for entry in run.thread_by_id(tid)["messages"]:
		if entry["from"] == "me" and str(entry.get("text", "")) == label:
			return true
	return false


func _same_labels(have: Array, want: Array) -> bool:
	if have.size() != want.size():
		return false
	for i in have.size():
		if str(have[i].get("label", "")) != str(want[i].get("label", "")):
			return false
	return true


## Location sharing stays on, so opening a hidden record draws a text.
func _watch() -> void:
	if not run.call_handled or run.ending_id != "" or run.morning or os.phone_call.visible:
		return
	if not run.shared_watch and (run.hidden_seen or run.saw_chat or run.note_opened):
		run.shared_watch = true
		os.notify({"app": "settings", "title": "위치 공유", "body": "임도경 님과 위치 공유 중 · 현재 합정"})
	if run.hidden_seen and not run.watched_hidden:
		run.watched_hidden = true
		later(2.2, type_message.bind("sister", TaxiCase.SAW_HIDDEN))
	if run.saw_chat and not run.watched_chat:
		run.watched_chat = true
		later(2.6, type_message.bind("sister", TaxiCase.SAW_CHAT))
	if run.note_opened and not run.watched_note:
		run.watched_note = true
		later(2.4, type_message.bind("sister", TaxiCase.SAW_NOTE))
