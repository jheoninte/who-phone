class_name NotesApp
extends AppView

var _list: Pan


func build() -> void:
	var made := list_page(GamePreferences.ui("apps.names.notes"), "", Ui.PAPER, Ui.YELLOW)
	_list = made["pan"]
	push(made["page"])
	refresh()


func opened(what: Dictionary) -> void:
	refresh()
	if what.has("note"):
		pop_all()
		for note in CaseFile.current.notes():
			if note["id"] == what["note"]:
				_show(note)
				break


func page_popped() -> void:
	refresh()


func refresh() -> void:
	var content := _list.content
	for child in content.get_children().slice(1):
		child.queue_free()
	var week := []
	var older := []
	var today := Time.get_unix_time_from_datetime_dict({"year": 2026, "month": 12, "day": StoryClock.day})
	for note in CaseFile.current.notes():
		var sealed: bool = note["locked"] and not os.run.note_opened
		var date: Dictionary = note.get("date_parts", {"year": 2026, "month": note.get("month", 0), "day": note.get("day", 0)})
		var has_date := int(date.get("month", 0)) >= 1 and int(date.get("day", 0)) >= 1
		var date_label := GamePreferences.format_date_parts(date) if has_date else str(note["when"])
		var row := {
			"title": note["title"],
			"sub": date_label + "   " + GamePreferences.ui("common.locked") if sealed else "%s   %s" % [note["when"], str(note["body"]).get_slice("\n", 0)],
			"action": _show.bind(note),
		}
		var stamp := Time.get_unix_time_from_datetime_dict(date) if has_date else 0
		(week if stamp >= today - 7 * 86400 and stamp <= today else older).append(row)
	var y := 156.0
	for part: Array in [[GamePreferences.ui("apps.notes.groupRecent"), week], [GamePreferences.ui("apps.notes.groupOlder"), older]]:
		if part[1].is_empty():
			continue
		Ui.label(content, part[0], Rect2(30, y, 200, 28), 17, Ui.INK, 700)
		y = group(content, y + 34.0, part[1]) + 8.0
	_list.set_extent(maxf(y + 40.0, Ui.H + 1.0))


func _show(note: Dictionary) -> void:
	if note["locked"] and not os.run.note_opened:
		var code := CaseFile.current.note_passcode if CaseFile.current.note_passcode != "" else CaseFile.current.passcode
		var prompt := CaseFile.current.note_prompt if CaseFile.current.note_prompt != "" else GamePreferences.ui("apps.notes.unlockPrompt")
		var locked := lock_page(note["title"], prompt, code, GamePreferences.ui("apps.notes.unlockWrong"), GamePreferences.ui("apps.names.notes"), Ui.YELLOW, func() -> void:
			replace_top(_note_page(note)))
		if CaseFile.current.note_decoy != "":
			var pad: LockPad = locked.get_meta("pad")
			var default_hint := pad.wrong_text
			pad.rejected.connect(func(_count: int) -> void:
				pad._title.text = CaseFile.current.note_decoy_hint if pad.last_try == CaseFile.current.note_decoy else default_hint)
		push(locked)
		return
	push(_note_page(note))


func _note_page(note: Dictionary) -> TouchArea:
	var node := page(Color.WHITE)
	node.set_meta("reading_record", true)
	back_button(node, GamePreferences.ui("apps.names.notes"), Ui.YELLOW)
	Ui.label(node, note["when"], Rect2(0, 102, Ui.W, 22), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(node, note["title"], Rect2(20, 128, Ui.W - 40, 42), 27, Ui.INK, 700)
	var pan := Pan.make(node, Rect2(0, 172, Ui.W, Ui.H - 172))
	var body := Ui.para(pan.content, note["body"], Vector2(20, 6), Ui.W - 40, 18, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 5)
	pan.set_extent(maxf(body.size.y + 60.0, pan.size.y + 1.0))
	os.director.note_seen(note["id"])
	if note["locked"]:
		os.director.note_opened()
	return node
