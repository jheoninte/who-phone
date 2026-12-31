class_name RoomStory
extends StoryDirector
## 한소영 comes for the phone. 문채원 waits in the lobby and asks that the hidden album stay closed.

enum Step { COME, SILENCE, ARRIVE, DONE }

const NEVER := -1


func photo_seen(pid: String) -> void:
	run.photo_marks(pid)
	super(pid)
	if run.saw_hidden_photo and not run.hidden_asked and run.call_handled and run.ending_id == "":
		run.hidden_asked = true
		later(2.4, type_message.bind("wife", RoomCase.HIDDEN_ASK))


func mail_seen(mail: Dictionary) -> void:
	super(mail)
	if mail.get("locked", false) and not run.home_asked and run.ending_id == "":
		run.home_asked = true
		later(1.6, type_message.bind("seoha", "정후야, 아까 일곱 시에 집 앞까지 왔다가 왜 다시 성수 호텔로 갔어?"))
		later(3.2, type_message.bind("seoha", "배터리 꺼졌다면서 위치는 계속 켜져 있더라. 나 지금 호텔 앞이야."))
		later(4.8, type_message.bind("seoha", "프런트에 남편 폰 맡겨져 있나요?"))


func progressed() -> void:
	if run.has_everything() and not run.arrived and run.step <= Step.ARRIVE:
		run.step = Step.ARRIVE
		run.step_at = StoryClock.total()
	super()


func _after_answer(reply: Dictionary) -> void:
	if reply.has("named"):
		run.named_seoha = true
	if reply.has("wife_saw_photo"):
		run.wife_saw_photo = true
	if reply.has("asked_photo"):
		run.asked_photo = true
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
		run.step_at = now + 3
	elif now >= run.step_at:
		_take_step()


func _take_step() -> void:
	match run.step:
		Step.COME:
			_next(5)
			type_message("unknown", RoomCase.COMING if run.replied.has("wife") else RoomCase.COMING_IGNORED)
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
			place_call("저장되지 않은 번호", RoomCase.SECOND_CALL, _second_call_over)
		return
	_next(6)
	run.ignored += 1
	type_message("unknown", RoomCase.READ_NO_ANSWER)


func _second_call_over(accepted: bool) -> void:
	_next(6)
	if not accepted:
		run.ignored += 1
	var after_all: String = RoomCase.SECOND_CUT if run.call_cut else RoomCase.SECOND_TAKEN
	later(3.0, message.bind("unknown", after_all if accepted else RoomCase.SECOND_DECLINED))


func _arrive() -> void:
	run.step = Step.DONE
	run.arrived = true
	run.suggest("unknown", RoomCase.HERE_REPLIES)
	message("unknown", RoomCase.HERE)
	later(2.2, message.bind("unknown", "", RoomCase.LOBBY_PHOTO))
	progressed()


func _wait_for_the_answer(now: int) -> void:
	if run.nudge_at == 0:
		run.nudge_at = now + 4
	elif run.nudge_at != NEVER and now >= run.nudge_at:
		run.nudge_at = NEVER
		var unread: bool = run.thread_by_id("wife")["unread"]
		type_message("wife", RoomCase.WIFE_WAIT if unread else RoomCase.WIFE_WAIT_READ)


func _wait_in_the_morning(now: int) -> void:
	if run.morning_at == 0:
		run.morning_at = now + 4
	elif run.morning_at != NEVER and now >= run.morning_at and run.morning_ending == "":
		run.morning_at = NEVER
		type_message("unknown", RoomCase.MORNING_PUSH)
