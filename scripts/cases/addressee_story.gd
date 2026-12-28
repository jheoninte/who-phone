class_name AddresseeStory
extends StoryDirector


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
	super(reply)
