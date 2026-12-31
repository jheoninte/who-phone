class_name AddresseeStory
extends StoryDirector

## The front gate is far away and the door is right here, so each sound is louder than the last.
const DARK_GAIN := {"gate": -16.0, "steps_up": -10.0, "lid": -5.0, "keypad": -3.0}

## The warning about the dark has been given at this door.
var _guarded := false


func _text(key: String, fallback: String) -> String:
	return (CaseFile.current as AddresseeCase).pilot_text(key, fallback)


func _flow() -> Dictionary:
	return (CaseFile.current as AddresseeCase).japanese_flow


func _heard(sound_id: String) -> String:
	return _flow().get("heard", {}).get(sound_id, AddresseeCase.HEARD[sound_id])


func _beat_line(section: String, beats: Array, index: int) -> String:
	var lines: Array = _flow().get(section, [])
	return lines[index] if not lines.is_empty() else beats[index][1]


func story_waiting() -> bool:
	if run.scene_waits():
		return false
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
	super()
	if not run.beats.is_empty() or os.ending.visible or os.phone_call.visible:
		return
	var now := StoryClock.total()
	if run.mom_at > 0 and now >= run.mom_at:
		run.mom_at = 0
		var replies: Array = AddresseeCase.MOM_REPLIES.duplicate(true)
		replies[0].merge(_flow().get("mom_reply", {}), true)
		run.suggest("mom", replies)
		message("mom", _text("mom_called", AddresseeCase.MOM_CALLED))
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
	var follow_up: bool = run.watched or run.plugged_told or last in CaseFile.current.followup.values()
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
					var lines: Array = _flow().get("second_call", AddresseeCase.SECOND_CALL).duplicate()
					if run.dark_seen:
						lines[1] = _text("second_near", AddresseeCase.SECOND_NEAR)
					place_call(CaseFile.current.caller, lines, _second_call_over, CaseFile.current.caller_id)
				else:
					run.pressure = 0
					run.pressure_at = now + 1
			else:
				type_message("yunjae", _text("read_no_answer", AddresseeCase.READ_NO_ANSWER))
		1:
			run.pressure = 2
			run.pressure_at = 0
			type_message("unknown", _text("still_off", AddresseeCase.STILL_OFF) if run.room_dark else _text("still_on", AddresseeCase.STILL_ON))


func _second_call_over(accepted: bool) -> void:
	later(3.0, message.bind("yunjae", _text("second_taken", AddresseeCase.SECOND_TAKEN) if accepted else _text("second_declined", AddresseeCase.SECOND_DECLINED)))


## Someone who leaves the morning unread still gets one question from across the street.
func _wait_in_the_morning(now: int) -> void:
	if run.morning_asked or run.morning_ending != "" or run.morning_photo_seen:
		return
	if run.morning_at == 0:
		run.morning_at = now + 6
	elif now >= run.morning_at:
		run.morning_at = 0
		type_message("unknown", _text("morning_wait", AddresseeCase.MORNING_WAIT))


func progressed() -> void:
	var spoke: bool = run.replied.has("yunjae") or run.replied.has("unknown") or run.pressure > 0
	if run.peeked and spoke and not run.watched and run.call_handled and not run.mail_opened and not is_coming(_follow_up):
		run.watched = true
		later(3.0, _watch.bind(0))
	if run.can_send_final() and not is_coming(_send_final):
		later(5.0, _send_final)
	super()


## While the finder is still looking around, 윤재 says what only someone inside the room could see.
func _watch(step: int) -> void:
	if run.mail_opened:
		return
	if os.phone_call.visible or os.ending.visible:
		later(2.0, _watch.bind(step))
		return
	if step == 0:
		var replies: Array = AddresseeCase.WATCHED_REPLIES.duplicate(true)
		var localized: Array = _flow().get("watch_replies", [])
		for i in localized.size():
			replies[i].merge(localized[i], true)
		run.suggest("yunjae", replies)
	message(AddresseeCase.WATCHED[step][0], _beat_line("watched", AddresseeCase.WATCHED, step))
	if step + 1 < AddresseeCase.WATCHED.size():
		later(4.0 if step == 0 else 5.0, _watch.bind(step + 1))


func _send_final() -> void:
	run.final_sent = true
	message("unknown", _text("final_read", AddresseeCase.FINAL_READ) if run.mail_opened else _text("final_text", AddresseeCase.FINAL_TEXT), -1, "c1_line_final_contact")


func thread_seen(tid: String) -> void:
	super(tid)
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
		"p6":
			run.peeked = true
	super(pid)


func note_seen(note_id: String) -> void:
	super(note_id)
	run.pocket_read["note:" + note_id] = true
	if note_id == "folder":
		run.peeked = true
		progressed()


func _after_answer(reply: Dictionary) -> void:
	if reply.has("asked_sender"):
		run.sender_asked = true
	if reply.has("mom_told") and not run.mom_told:
		run.mom_told = true
		run.mom_at = StoryClock.total() + 5
	super(reply)


func inquiry_closed(moment: String) -> void:
	if moment != "night":
		return
	var tid := run.inquiry_thread()
	later(1.6, message.bind(tid, _text("slip", AddresseeCase.SLIP)))
	later(3.4, take_back.bind(tid))
	after(4.4, func() -> void: os.show_typing(tid, true))
	later(6.0, message.bind(tid, _text("slip_over", AddresseeCase.SLIP_OVER)))


func plugged_in() -> void:
	if run.plugged_told or not run.call_handled or run.room_dark or run.morning or run.ending_id != "":
		return
	run.plugged_told = true
	later(5.0, message.bind("yunjae", _text("plugged", AddresseeCase.PLUGGED)))


# --- The dark room ----------------------------------------------------------

func room_light(on: bool) -> void:
	super(on)
	if run.ending_id != "" or not run.call_handled or run.dark_over:
		return
	if on:
		run.at_the_door = false
		if run.dark_seen:
			os.sound_cue("steps_down", _heard("steps_down"), -7.0)
			run.dark_over = true
			later(2.4, message.bind("yunjae", _text("lit_again", AddresseeCase.LIT_AGAIN)))
	elif not is_coming(_dark_beat):
		later(4.0, _dark_beat.bind(0))


## The light has to be on for him to leave. Put out now, it brings him to the last digit.
func _own_beat(beat: Array) -> bool:
	if beat[1] != "guard" or not run.room_dark:
		_guarded = false
		return true
	if not _guarded:
		_guarded = true
		os.sound_cue("keypad", _heard("keypad"), DARK_GAIN["keypad"])
		message("unknown", _text("guard", "켜. 지금."))
	return false


## Each line comes only while the light is still off. He stops at the door: someone may be awake.
func _dark_beat(step: int) -> void:
	if not run.room_dark or run.dark_over or run.ending_id != "":
		return
	run.dark_seen = true
	var beat: Array = AddresseeCase.DARK_BEATS[step]
	if beat[2] != "":
		os.sound_cue(beat[2], _heard(beat[2]), DARK_GAIN[beat[2]])
	if beat[2] == "keypad" and not run.at_the_door:
		## Three of the four digits, then nothing. The message comes after the silence.
		run.at_the_door = true
		later(0.7, _buzz)
		later(2.4, _last_warning.bind(step))
		return
	message(beat[0], _beat_line("dark_beats", AddresseeCase.DARK_BEATS, step))
	if step + 1 < AddresseeCase.DARK_BEATS.size():
		later(6.0, _dark_beat.bind(step + 1))


func _buzz() -> void:
	if run.room_dark:
		os.sound.haptic("hap_alarm_flutter")


func _last_warning(step: int) -> void:
	if run.room_dark and not run.dark_over and run.ending_id == "":
		message(AddresseeCase.DARK_BEATS[step][0], _beat_line("dark_beats", AddresseeCase.DARK_BEATS, step))


## Before the last question of the night, 윤재 tells the one true thing that hurts 서윤.
func _lead_in() -> void:
	if run.inquiry_moment == "night" and run.inquiry_step == 3 and not run.accused:
		run.accused = true
		message("yunjae", _text("accused", AddresseeCase.ACCUSED))
		later(5.0, _lead_in)
		return
	super()
