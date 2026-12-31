class_name LostStory
extends StoryDirector
## Jaehyun comes for the phone on the story clock, whether or not the player answers him.
## He writes under three names with one pair of hands, so he never writes from two of them at once.

enum Step { SISTER, TERMINAL, SILENCE, ARRIVE, WRONG_CALL, INSIDE, STEPS, DONE }

const NEVER := -1
## Seconds of looking out before anything counts as seen.
const GLANCE := 4.0

var _react_waiting := false


func thread_seen(tid: String) -> void:
	super(tid)
	if not os.is_reading(tid):
		return
	run.read_talk[tid] = true
	if tid == "sister":
		run.saw_sister = true


func resume() -> void:
	super()
	if run.memo_due or run.order_due:
		_queue_react(3.0)


func message(tid: String, text: String, photo := -1, line_id := "") -> void:
	super(tid, text, photo, line_id)
	if tid in LostLines.HIS:
		run.last_voice = tid


func call_finished(accepted: bool) -> void:
	super(accepted)
	_queue_react(6.8)


func stepped_away() -> void:
	_queue_react(1.6)


func photo_seen(pid: String) -> void:
	match pid:
		"ticket":
			run.saw_ticket = true
			run.fit_center()
		"gift":
			run.saw_gift = true
		"platform":
			run.saw_platform = true
	super(pid)


func note_opened() -> void:
	super()
	run.fit_center()
	run.memo_due = true
	_queue_react(2.2)


func pocket_seen(kind: String) -> void:
	super(kind)
	if kind == LostRun.MOBILE_TICKET:
		run.fit_center()
		os.refresh_app("messages")


func mail_seen(mail: Dictionary) -> void:
	super(mail)
	run.fit_center()
	if mail.get("id", "") == "order" and not run.order_said:
		run.order_due = true
		_queue_react(2.2)


func _after_answer(reply: Dictionary) -> void:
	if reply.has("unmarried"):
		run.knows_unmarried = true
	if reply.has("inside"):
		run.knows_inside = true
	if reply.has("age"):
		run.age_said[reply["age"]] = true
		var thread := run.thread_by_id(reply["age"])
		if not thread["messages"].is_empty():
			thread["messages"].back()["line_id"] = "c2_line_false_kongi_age"
	if reply.has("age_gone"):
		run.age_gone[reply["age_gone"]] = true
	if reply.has("gone"):
		run.knows_gone = true
	if reply.has("socks"):
		run.socks = true
	if reply.has("walk"):
		run.walk_asked = true
	if reply.has("trapped") and not run.trapped:
		run.trapped = true
		if run.step > Step.STEPS:
			later(5.0, _heard.bind("away", "steps_back", -8.0))
	if reply.has("slips"):
		run.center_slipped = true
	run.fit_center()
	os.refresh_app("messages")
	super(reply)
	_queue_react(3.2)


## His three numbers wait for one another. A second one starts typing only after the first has been sent.
func _write_back(tid: String, reply: Dictionary) -> void:
	var other: bool = run.beats.any(func(entry: Dictionary) -> bool: return entry["beat"] == "_answer" and entry["args"][0] in LostLines.HIS)
	if tid in LostLines.HIS and other:
		later(2.4, _write_back.bind(tid, reply))
		return
	super(tid, reply)


# --- Records he did not want opened -----------------------------------------

## One pending reaction at a time. The wait itself is not a story beat, so the clock keeps moving.
func _queue_react(delay: float) -> void:
	if _react_waiting:
		return
	_react_waiting = true
	after(delay, _send_open_react)


## He reacts to the locked note and the order, but not before the call and not from two numbers at once.
func _send_open_react() -> void:
	_react_waiting = false
	if run.morning or run.ending_id != "" or not run.call_handled or not (run.memo_due or run.order_due):
		return
	if os.phone_call.visible or os.ending.visible or run.outside_on or not run.beats.is_empty():
		_queue_react(2.0)
		return
	if run.last_voice != "jaehyun" and not run.switch_waited:
		run.switch_waited = true
		_queue_react(3.5)
		return
	run.switch_waited = false
	if run.memo_due:
		run.memo_due = false
		if not run.memo_said:
			run.memo_said = true
			run.knows_inside = true
			type_message("jaehyun", LostCase.MEMO_REACT)
		if run.order_due:
			_queue_react(5.0)
		return
	run.order_due = false
	if not run.order_said:
		run.order_said = true
		run.mark_shown("jaehyun", "mail:order")
		type_message("jaehyun", LostCase.ORDER_REACT)
		if not run.center_in:
			later(14.0, _center_comes)


## Ten quiet seconds after his own number stops, a "counsellor" writes.
func _center_comes() -> void:
	if run.center_in or run.ending_id != "":
		return
	run.center_in = true
	message("center", LostCase.CENTER_FIRST[0])
	os.show_typing("center", true)
	later(4.2, _center_asks)


func _center_asks() -> void:
	run.center_exit = run.trapped
	message("center", LostCase.CENTER_EXIT if run.trapped else LostCase.CENTER_FIRST[1])
	run.fit_center()
	os.refresh_app("messages")


## Mom can only ask about the counsellor once there is one.
func _lead_in() -> void:
	if run.inquiry_moment == "night" and run.inquiry_step == 2 and not run.center_in:
		if not is_coming(_center_comes):
			_center_comes()
		later(7.0, _lead_in)
		return
	super()


## Every answer Mom accepts brings him closer.
func _judge_record(proved: bool) -> void:
	super(proved)
	if proved and run.inquiry_moment == "night" and run.step_at > 0:
		run.step_at = mini(run.step_at, StoryClock.total() + 2)
		if run.solved("night") and run.step < Step.ARRIVE:
			run.step = Step.ARRIVE


# --- His way here -----------------------------------------------------------

func story_waiting() -> bool:
	if run.scene_waits():
		return false
	if super():
		return true
	if run.morning:
		return run.morning_ending == "" and run.morning_at != NEVER
	if run.ending_id != "":
		return false
	if run.choice_offered:
		return run.nudge_at != NEVER
	return run.step < Step.DONE and not _held_back()


## Mom does not know yet that the sister's number is his, so nothing may give it away.
func _held_back() -> bool:
	return run.step == Step.WRONG_CALL and not run.proved("night", 1)


func minute_passed() -> void:
	if not run.call_handled or not run.beats.is_empty() or os.ending.visible or os.phone_call.visible or run.outside_on:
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
	elif now >= run.step_at and not _held_back():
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
			_next(6)
			if run.proved("night", 1):
				message("new", LostCase.SLIPPED)
				later(6.5, _regret)
			else:
				_arrive()
		Step.WRONG_CALL:
			if os.can_ring():
				place_call(LostCase.NEW, LostCase.WRONG_CALL, _wrong_call_over, "new")
		Step.INSIDE:
			_next(3)
			type_message("jaehyun", LostCase.INSIDE)
		Step.STEPS:
			_next(3)
			_heard("stop", "steps_slow", -6.0)
			later(3.0, _someone_outside)


func _next(minutes: int) -> void:
	run.step += 1
	run.step_at = StoryClock.total() + (mini(minutes, 2) if run.solved("night") else minutes)


func _heard(caption: String, sound: String, gain: float) -> void:
	os.sound_cue(sound, LostCase.HEARD[caption] if GamePreferences.language == "ko" else "", gain)


## Something he writes himself, whose answer he then watches for.
func _press(text: String) -> void:
	message("jaehyun", text)
	run.watch()


## The dots stop under his name, and the "sister" writes instead.
func _switch_numbers() -> void:
	os.show_typing("jaehyun", false)
	later(1.6, message.bind("new", LostCase.SISTER_PUSH))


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
				place_call("서재현", LostCase.SECOND_CALL, _second_call_over, "jaehyun")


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
	## What was said while he was still at the terminal is not said again to a man at the door.
	var him := run.thread_by_id("jaehyun")
	him["replies"] = him["replies"].filter(func(reply: Dictionary) -> bool: return not LostCase.TERMINAL_REPLIES.any(func(old: Dictionary) -> bool: return CaseRuntime.same_reply(old, reply)))
	run.suggest("jaehyun", LostCase.HERE_REPLIES)
	_press(LostCase.HERE)
	later(2.4, message.bind("jaehyun", "", LostCase.EXIT_PHOTO))
	progressed()


func _wrong_call_over(accepted: bool) -> void:
	_next(4)
	run.heard_man = accepted and 2 in run.last_call_beats
	later(4.0, message.bind("new", LostCase.WRONG_CALL_TAKEN if accepted else LostCase.WRONG_CALL_DECLINED))


func _someone_outside() -> void:
	run.outside_open = true
	os.refresh_app("camera")
	os.notify({"app": "camera", "title": "카메라", "body": LostCase.OUTSIDE_NOTICE})


# --- Outside the window -----------------------------------------------------

## The camera is turned to the window, or back to the counter.
func look_outside(on: bool) -> void:
	run.outside_on = on
	os.sound.play("switch", -6.0)
	GamePreferences.vibrate(15)
	os.refresh_app("camera")
	if not on:
		_looked_away()


## His thumbs move, and a second later the "sister" writes. Then the "counsellor". Then he looks up.
func _process(delta: float) -> void:
	if run == null or not run.outside_on:
		return
	if os.locked or os.front != "camera" or os.switching:
		if not os.phone_call.visible and not os.switching:
			run.outside_on = false
			_looked_away()
		return
	if os.phone_call.visible or os.ending.visible or os.alert.visible or os.hint_ad.visible:
		return
	var before: float = run.outside_time
	run.outside_time += delta
	if run.outside_time >= GLANCE:
		run.saw_outside = true
	if before < 16.0 and run.outside_time >= 16.0:
		run.met_eyes = true
		GamePreferences.vibrate(120)
		os.refresh_app("camera")
	if run.outside_done or run.outside_sent >= LostCase.OUTSIDE_LINES.size():
		return
	var next: Array = LostCase.OUTSIDE_LINES[run.outside_sent]
	if run.outside_time < next[0]:
		return
	run.outside_sent += 1
	if next[1] == "center" and run.trapped:
		message("center", LostCase.CENTER_AGAIN)
	else:
		message(next[1], next[2])
	if next[1] == "jaehyun":
		_heard("tap", "tap", -5.0)


func _looked_away() -> void:
	if not run.saw_outside or run.outside_done:
		return
	run.outside_done = true
	run.outside_time = maxf(run.outside_time, 16.0)
	var shot: bool = run.shot_outside()
	later(2.4, message.bind("jaehyun", "", LostCase.WINDOW_PHOTO))
	later(4.4, _press.bind(LostCase.WINDOW_SHOT if shot else LostCase.WINDOW_SEEN))
	if not run.knows_inside:
		run.knows_inside = true
		later(8.0, message.bind("jaehyun", LostCase.TABLE))
	later(9.0, progressed)


# --- Waiting for an answer --------------------------------------------------

func _wait_for_the_answer(now: int) -> void:
	if run.nudge_at == 0:
		run.nudge_at = now + 4
	elif run.nudge_at != NEVER and now >= run.nudge_at:
		run.nudge_at = NEVER
		if not run.thread_by_id("jaehyun")["unread"]:
			type_message("jaehyun", LostCase.NUDGE)


func _wait_in_the_morning(now: int) -> void:
	if run.morning_at == 0:
		run.morning_at = now + 4
	elif run.morning_at != NEVER and now >= run.morning_at and run.morning_ending == "":
		run.morning_at = NEVER
		type_message("jaehyun", LostCase.MORNING_PUSH)


# --- What only these endings do ---------------------------------------------

func _own_beat(beat: Array) -> bool:
	match beat[1]:
		"home":
			os.go_home()
		"show":
			os.open_app("messages", {"thread": beat[2]})
		"share":
			_stop_sharing()
		"write":
			_write_as_her_sister(beat[2], beat[3])
		"drive":
			var spots := {}
			for place in CaseFile.current.places():
				spots[place["id"]] = Vector2(place["x"], place["y"])
			os.open_app("map", {"travel": spots["yaksu"] if beat[2] == "yaksu" else Vector2(0.62, 0.36), "from": spots["station"]})
			for i in beat[3].size():
				after(2.6 + i * 2.6, StoryClock.skip_to.bind(beat[3][i]))
	return true


func _scene_goes_on() -> bool:
	return is_coming(_she_writes)


func _long_beat(beat: Array) -> bool:
	if beat[1] != "her_call":
		return false
	_she_calls()
	return true


## Whoever holds the phone goes straight to who can see where it is, and ends that.
func _stop_sharing() -> void:
	os.open_app("settings", {"page": "location"})
	after(1.3, func() -> void: os.hands.press(Vector2(Ui.W - 72.0, 226.0)))
	after(1.6, func() -> void:
		run.share_off = true
		os.open_app("settings", {"page": "location"})
		os.alert.present("위치 공유가 해제되었습니다", "서재현 님은 이제 이 휴대폰의 위치를 볼 수 없습니다.", [["확인", Callable()]]))
	after(3.8, func() -> void: os.alert.visible = false)


func _write_as_her_sister(tid: String, text: String) -> void:
	os.open_app("messages", {"thread": tid})
	after(1.6, func() -> void:
		run.send_reply(tid, text, StoryClock.clock_text())
		os.sound.play("sent", -9.0)
		os.refresh_app("messages"))


## Nobody picks up, so she says it in writing, from her sister's phone.
func _she_writes(line: int) -> void:
	if line < LostScenes.HER_TEXTS.size():
		message("sister", LostScenes.HER_TEXTS[line])
		later(3.4, _she_writes.bind(line + 1))
		return
	run.her_texted = true
	run.suggest("sister", [{"choice_id": "c2_reply_opt_real_kongi_age", "label": LostScenes.HER_CHOICE, "answer": " ".join(LostScenes.HER_ANSWER), "goes_on": true}])
	os.refresh_app("messages")


## The owner calls her own phone. Declined twice, she writes.
func _she_calls() -> void:
	if run.her_misses >= 2:
		_she_writes(LostScenes.HER_TEXTS.size() if run.her_texted else 0)
		return
	os.ring(LostCase.HIDDEN, func(accepted: bool) -> void:
		run.log_call(LostCase.HIDDEN, "incoming" if accepted else "missed")
		os.refresh_app("phone")
		if not accepted:
			run.her_misses += 1
			if run.her_misses < 2:
				message("sister", LostScenes.PICK_UP)
				later(5.0, _beat.bind(run.scene_step))
			else:
				later(3.0, _she_writes.bind(0))
			return
		os.phone_call.closed.connect(func() -> void:
			## Hung up before the last thing between them was said, so it is said in writing.
			if LostScenes.HER_LINES.size() in os.phone_call.heard_beats:
				_next_beat()
			else:
				run.her_misses = 2
				later(3.0, _she_writes.bind(0)), CONNECT_ONE_SHOT)
		os.phone_call.talk(LostScenes.HER_LINES, LostScenes.HER_CHOICE, LostScenes.HER_ANSWER))
