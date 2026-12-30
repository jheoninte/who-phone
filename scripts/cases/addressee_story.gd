class_name AddresseeStory
extends StoryDirector


func story_waiting() -> bool:
	if super():
		return true
	if run.mom_at > 0:
		return true
	if run.can_send_final():
		return true
	if run.morning:
		return run.morning_ending == "" and not run.morning_photo_seen and run.morning_asked == false and run.morning_at > 0
	if run.ended or run.ending_id != "":
		return false
	if not run.replied.has("yunjae") and not run.replied.has("unknown") and run.pressure < 2:
		return true
	return false


## 윤재 is outside. If the finder does not answer, he does not simply wait.
func minute_passed() -> void:
	if not run.beats.is_empty() or os.ending.visible or os.phone_call.visible:
		return
	var now := StoryClock.total()
	if run.mom_at > 0 and now >= run.mom_at:
		run.mom_at = 0
		run.suggest("mom", AddresseeCase.MOM_REPLIES)
		message("mom", AddresseeCase.MOM_CALLED)
		return
	if run.morning:
		_wait_in_the_morning(now)
		return
	if not run.call_handled or run.final_sent or run.ended:
		return
	if run.ending_id != "":
		return
	if run.replied.has("yunjae") or run.replied.has("unknown"):
		return
	var thread: Dictionary = run.thread_by_id("yunjae")
	var last := "" if thread["messages"].is_empty() else str(thread["messages"].back()["text"])
	var follow_up := last.begins_with("왜 안 받아") or last.begins_with("그 폰은 탁자 위에")
	if run.pressure == 0 and run.pressure_at == 0 and not follow_up:
		return
	if run.pressure_at == 0:
		run.pressure_at = now + 8
		return
	if now < run.pressure_at:
		return
	match run.pressure:
		0:
			run.pressure = 1
			run.pressure_at = now + 7
			if thread["unread"]:
				if os.can_ring():
					place_call("윤재", AddresseeCase.SECOND_CALL, _second_call_over)
				else:
					run.pressure = 0
					run.pressure_at = now + 1
			else:
				type_message("yunjae", AddresseeCase.READ_NO_ANSWER)
		1:
			run.pressure = 2
			run.pressure_at = 0
			type_message("unknown", AddresseeCase.STILL_ON)


func _second_call_over(accepted: bool) -> void:
	later(3.0, message.bind("yunjae", AddresseeCase.SECOND_TAKEN if accepted else AddresseeCase.SECOND_DECLINED))


## Someone who leaves the morning unread still gets one question from across the street.
func _wait_in_the_morning(now: int) -> void:
	if run.morning_asked or run.morning_ending != "" or run.morning_photo_seen:
		return
	if run.morning_at == 0:
		run.morning_at = now + 6
	elif now >= run.morning_at:
		run.morning_at = 0
		type_message("unknown", AddresseeCase.MORNING_WAIT)


func progressed() -> void:
	if run.can_send_final() and not is_coming(_send_final):
		later(5.0, _send_final)
	super()


func _send_final() -> void:
	run.final_sent = true
	message("unknown", AddresseeCase.FINAL_TEXT)


func thread_seen(tid: String) -> void:
	if os.is_reading(tid) and not run.ended and run.thread_has_final(tid):
		run.final_seen = true


## The night card waits until the player steps away from the last message.
func stepped_away() -> void:
	if run.final_seen and not run.ended:
		run.ended = true
		_show_card("night")


func photo_seen(pid: String) -> void:
	match pid:
		"p2":
			run.saw_entrance = true
		"p3":
			run.saw_cable = true
	super(pid)


func _after_answer(reply: Dictionary) -> void:
	if reply.has("asked_sender"):
		run.sender_asked = true
	if reply.has("mom_told") and not run.mom_told:
		run.mom_told = true
		run.mom_at = StoryClock.total() + 5
	super(reply)


# --- The dark room ----------------------------------------------------------

func room_light(on: bool) -> void:
	super(on)
	if run.ending_id != "" or not run.call_handled or run.dark_over:
		return
	if on:
		if run.dark_seen:
			run.dark_over = true
			later(2.4, message.bind("yunjae", AddresseeCase.LIT_AGAIN))
	elif not is_coming(_dark_beat):
		later(4.0, _dark_beat.bind(0))


## Each line comes only while the light is still off. He stops at the door: someone may be awake.
func _dark_beat(step: int) -> void:
	if not run.room_dark or run.ending_id != "":
		return
	run.dark_seen = true
	message(AddresseeCase.DARK_BEATS[step][0], AddresseeCase.DARK_BEATS[step][1])
	if step + 1 < AddresseeCase.DARK_BEATS.size():
		later(6.0, _dark_beat.bind(step + 1))


## Before the last question of the night, 윤재 tells the one true thing that hurts 서윤.
func _lead_in() -> void:
	if run.inquiry_moment == "night" and run.inquiry_step == 3 and not run.accused:
		run.accused = true
		message("yunjae", AddresseeCase.ACCUSED)
		later(5.0, _lead_in)
		return
	super()
