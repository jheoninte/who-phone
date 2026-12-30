class_name LostStory
extends StoryDirector
## Jaehyun comes for the phone on the story clock, whether or not the player answers him.
## He writes under two names, so he never writes from both at once.

enum Step { SISTER, TERMINAL, SILENCE, ARRIVE, WINDOW, WRONG_CALL, DONE }

const NEVER := -1

var _react_waiting := false


func thread_seen(tid: String) -> void:
	super(tid)
	if tid == "sister" and os.is_reading(tid) and run.offer_age_question():
		os.refresh_app("messages")


func resume() -> void:
	super()
	if run.memo_due or run.order_due:
		_queue_react(3.0)


func message(tid: String, text: String, photo := -1) -> void:
	super(tid, text, photo)
	if tid in ["jaehyun", "new"]:
		run.last_voice = tid


func call_finished(accepted: bool) -> void:
	super(accepted)
	_queue_react(6.8)


func stepped_away() -> void:
	_queue_react(1.6)


func photo_seen(pid: String) -> void:
	if pid == "ticket":
		run.saw_ticket = true
	if pid == "porridge":
		run.saw_porridge = true
	super(pid)


func note_opened() -> void:
	super()
	run.memo_due = true
	_queue_react(2.2)


func mail_seen(mail: Dictionary) -> void:
	super(mail)
	if mail.get("id", "") == "order":
		run.order_due = true
		_queue_react(2.2)


## Someone who has already read everything should not have to sit and wait for him.
func progressed() -> void:
	if run.has_everything() and not run.arrived and run.step <= Step.ARRIVE:
		run.step = Step.ARRIVE
		run.step_at = StoryClock.total()
	super()


func _after_answer(reply: Dictionary) -> void:
	if reply.has("unmarried"):
		run.knows_unmarried = true
		run.mom_at = StoryClock.total() + 5
	if reply.has("ticket"):
		run.knows_inside = true
	if reply.has("asks_age") and not run.asked_age:
		run.asked_age = true
		var other := "new" if str(reply.get("age_thread", "")) == "jaehyun" else "jaehyun"
		later(6.0, message.bind(other, LostCase.SLIP))
	elif reply.has("asks_age"):
		run.asked_age = true
	if reply.has("waits"):
		run.step_at += int(reply["waits"])
	super(reply)
	_queue_react(3.2)


## One pending reaction at a time. The wait itself is not a story beat, so the clock keeps moving.
func _queue_react(delay: float) -> void:
	if _react_waiting:
		return
	_react_waiting = true
	after(delay, _send_open_react)


## He reacts to the locked note and the order, but not before the call and not from both numbers at once.
func _send_open_react() -> void:
	_react_waiting = false
	if run.morning or run.ending_id != "" or not run.call_handled:
		return
	if os.phone_call.visible or os.ending.visible or not run.beats.is_empty():
		_queue_react(2.0)
		return
	if run.last_voice == "new" and not run.switch_waited and (run.memo_due or run.order_due):
		run.switch_waited = true
		_queue_react(3.5)
		return
	run.switch_waited = false
	if run.memo_due and not run.memo_said:
		run.memo_due = false
		run.memo_said = true
		if not run.already_shown("jaehyun", "note:leave"):
			run.mark_shown("jaehyun", "note:leave")
			type_message("jaehyun", LostCase.MEMO_REACT)
		if run.order_due and not run.order_said:
			_queue_react(4.0)
		return
	if run.order_due and not run.order_said:
		run.order_due = false
		run.order_said = true
		if not run.already_shown("jaehyun", "mail:order"):
			run.mark_shown("jaehyun", "mail:order")
			type_message("jaehyun", LostCase.ORDER_REACT)


func story_waiting() -> bool:
	if super():
		return true
	if run.morning:
		return run.morning_ending == "" and run.morning_at != NEVER
	if run.ending_id != "":
		return false
	if run.mom_at > 0:
		return true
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
	elif run.mom_at > 0 and now >= run.mom_at:
		run.mom_at = NEVER
		run.suggest("mom", LostCase.MOM_REPLIES)
		message("mom", LostCase.MOM_CALLED)
	elif run.choice_offered:
		_wait_for_the_answer(now)
	elif run.step_at == 0:
		run.step_at = now + 3
	elif now >= run.step_at:
		_take_step()


func _take_step() -> void:
	match run.step:
		Step.SISTER:
			_next(5)
			os.show_typing("jaehyun", true)
			later(2.6, _switch_numbers)
		Step.TERMINAL:
			_next(8)
			os.show_typing("jaehyun", true)
			later(2.4, _leave_terminal)
		Step.SILENCE:
			_notice_silence()
		Step.ARRIVE:
			_next(10)
			message("new", LostCase.HERE)
			later(6.5, _regret)
		Step.WINDOW:
			_next(9)
			var ignored: bool = run.silence() != "answered"
			run.ignored += int(ignored)
			message("jaehyun", "", LostCase.WINDOW_PHOTO)
			later(2.4, _press.bind(LostCase.SEEN_IGNORED if ignored else LostCase.SEEN))
		Step.WRONG_CALL:
			if os.can_ring():
				place_call("저장되지 않은 번호", LostCase.WRONG_CALL, _wrong_call_over)


func _next(minutes: int) -> void:
	run.step += 1
	run.step_at = StoryClock.total() + minutes


## Something he writes himself, whose answer he then watches for.
func _press(text: String) -> void:
	message("jaehyun", text)
	run.watch()


## The dots stop under his name, and the "sister" writes instead.
func _switch_numbers() -> void:
	os.show_typing("jaehyun", false)
	later(1.6, message.bind("new", LostCase.SISTER_PUSH if run.silence() == "answered" else LostCase.SISTER_PUSH_IGNORED))


func _leave_terminal() -> void:
	run.suggest("jaehyun", LostCase.TERMINAL_REPLIES)
	_press(LostCase.TERMINAL)


func _notice_silence() -> void:
	match run.silence():
		"answered":
			_next(12)
			type_message("jaehyun", LostCase.ON_THE_ROAD)
		"read":
			_next(12)
			run.ignored += 1
			type_message("jaehyun", LostCase.LEFT_ON_READ)
		_:
			if os.can_ring():
				place_call("재현", LostCase.SECOND_CALL, _second_call_over)


func _second_call_over(accepted: bool) -> void:
	_next(12)
	if accepted:
		later(4.0, _ask_for_her)
	else:
		run.ignored += 1
		later(4.0, _press.bind(LostCase.SECOND_CALL_DECLINED))


func _ask_for_her() -> void:
	run.suggest("jaehyun", LostCase.HER_REPLIES)
	_press(LostCase.SECOND_CALL_TAKEN)


## He sent it from the sister's number. He takes it back and sends it again from his own.
func _regret() -> void:
	run.saw_unsent = true
	run.suggest("new", LostCase.UNSENT_REPLIES)
	take_back("new")
	later(3.4, _arrive)


func _arrive() -> void:
	run.arrived = true
	run.suggest("jaehyun", LostCase.HERE_REPLIES)
	_press(LostCase.HERE)
	later(2.4, message.bind("jaehyun", "", LostCase.EXIT_PHOTO))
	progressed()


func _wrong_call_over(accepted: bool) -> void:
	_next(0)
	if accepted:
		run.heard_man = true
	later(4.0, message.bind("new", LostCase.WRONG_CALL_TAKEN if accepted else LostCase.WRONG_CALL_DECLINED))


func _wait_for_the_answer(now: int) -> void:
	if run.nudge_at == 0:
		run.nudge_at = now + 4
	elif run.nudge_at != NEVER and now >= run.nudge_at:
		run.nudge_at = NEVER
		type_message("jaehyun", LostCase.NUDGE if run.thread_by_id("jaehyun")["unread"] else LostCase.NUDGE_READ)


func _wait_in_the_morning(now: int) -> void:
	if run.morning_at == 0:
		run.morning_at = now + 4
	elif run.morning_at != NEVER and now >= run.morning_at and run.morning_ending == "":
		run.morning_at = NEVER
		type_message("jaehyun", LostCase.MORNING_PUSH)
