class_name LostStory
extends StoryDirector


func thread_seen(tid: String) -> void:
	if tid == "sister" and os.is_reading(tid) and run.offer_age_question():
		os.refresh_app("messages")


func _after_answer(reply: Dictionary) -> void:
	if reply.has("unmarried"):
		run.knows_unmarried = true
	if reply.has("asks_age"):
		run.asked_age = true
		later(6.0, message.bind("jaehyun", LostCase.SLIP))
	super(reply)
