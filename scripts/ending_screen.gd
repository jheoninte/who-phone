class_name EndingScreen
extends TouchArea
## Story cards, and the record of endings that opens over them or from the menu.

var os: PhoneShell

var _stack: Control
var _record: Control
var _over_card := false


func setup(shell: PhoneShell) -> void:
	os = shell
	feedback = Feedback.NONE
	visible = false
	size = Vector2(Ui.W, Ui.H)
	Ui.panel(self, Rect2(0, 0, Ui.W, Ui.H), Color("08090d"))
	_stack = Ui.layer(self)
	_record = Ui.layer(self)


func present(card: Dictionary, action_text: String, action: Callable, last := false, second := "", second_action := Callable()) -> void:
	Ui.clear(_stack)
	Ui.clear(_record)
	_stack.visible = true
	visible = true
	modulate.a = 0.0
	var show := create_tween()
	show.tween_property(self, "modulate:a", 1.0, 1.1)
	var title := Ui.label(_stack, card["title"], Rect2(32, 132, Ui.W - 64, 46), 32, Color.WHITE, 600)
	_reveal(show, title)
	var rewind := str(card.get("rewind", ""))
	var pan := Pan.make(_stack, Rect2(0, 198, Ui.W, 438 if rewind.is_empty() else 386))
	var y := 0.0
	var paragraphs := str(card["body"]).split("\n\n")
	for index in paragraphs.size():
		if index == paragraphs.size() - 1 and card.has("last_pause"):
			show.tween_interval(card["last_pause"])
		var part := paragraphs[index]
		var text := Ui.para(pan.content, part, Vector2(32, y), Ui.W - 64, 17, Color(0.86, 0.88, 0.93), 400, HORIZONTAL_ALIGNMENT_LEFT, 5)
		_reveal(show, text)
		y += text.size.y + 20.0
	pan.set_extent(y + 12.0)
	if not rewind.is_empty():
		var label := GamePreferences.ui("ending.rewindMorningCta" if rewind == "morning" else "ending.rewindNightCta")
		_reveal(show, Ui.text_button(_stack, label, Rect2(32, 590, Ui.W - 64, 46), RecordCard.BRASS, os.ask_rewind.bind(rewind), 16, 600))
	if str(card.get("note", "")) != "":
		_reveal(show, Ui.label(_stack, card["note"], Rect2(32, 644, Ui.W - 64, 22), 13, Color(1, 1, 1, 0.5)))
	var go := Ui.fill_button(_stack, action_text, Rect2(32, 676, Ui.W - 64, 52), Color(1, 1, 1, 0.16), func() -> void: _dismiss(action))
	_reveal(show, go)
	if last:
		var links := [[GamePreferences.ui("ending.recordCard"), open_card], [GamePreferences.ui("ending.openEndings"), open_record], [GamePreferences.ui("ending.caseListButton") if second == "" else second, os.put_down if second == "" else func() -> void: _dismiss(second_action)]]
		var part := (Ui.W - 48) / links.size()
		for i in links.size():
			_reveal(show, Ui.text_button(_stack, links[i][0], Rect2(24 + i * part, 738, part, 44), Color(1, 1, 1, 0.7), links[i][1], 15))

## The last nameplate. The player's own name goes on it, or it stays blank.
func name_plate(plate: Dictionary, next_text: String, done: Callable) -> void:
	Ui.clear(_stack)
	Ui.clear(_record)
	_stack.visible = true
	visible = true
	modulate.a = 1.0
	var frame := Ui.blank(_stack, Rect2(24, 64, Ui.W - 48, 268))
	frame.clip_contents = true
	var full := Vector2(806, 1075)
	var at: Rect2 = plate["at"]
	var middle := (at.get_center() - Vector2(0, 62)) * full.x / 876.0
	if plate.has("photo_size"):
		var source: Vector2 = plate["photo_size"]
		full = source * 1.05
		middle = (at.get_center() - Vector2(0, 22)) * full.x / source.x
	var door := PhotoScene.make(frame, plate["scene"], Rect2(frame.size * 0.5 - middle, full))
	var japanese := GamePreferences.language == "ja"
	var prompt := GamePreferences.ui("keyboard.plateScenePrompt")
	var words := Ui.para(_stack, prompt, Vector2(32, 344), Ui.W - 64, 16, Color(0.86, 0.88, 0.93), 400, HORIZONTAL_ALIGNMENT_CENTER, 3)
	var field := LineEdit.new()
	field.max_length = 10 if japanese else 8
	field.text = EndingRecord.plate_name(CaseFile.current.edition_id)
	field.placeholder_text = GamePreferences.ui("keyboard.doorplatePlaceholder")
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.context_menu_enabled = false
	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_theme_font_override("font", Ui.font(500))
	field.add_theme_font_size_override("font_size", 19)
	for look in ["normal", "focus"]:
		field.add_theme_stylebox_override(look, Ui.box(Color(1, 1, 1, 0.1), 12))
	var row := Ui.touch(_stack, Rect2(64, 402, Ui.W - 128, 48), func() -> void:
		field.grab_focus()
		field.edit())
	row.add_child(field)
	field.size = row.size
	var buttons := Ui.layer(_stack)
	var finish := func() -> void:
		field.release_focus()
		row.visible = false
		Ui.clear(buttons)
		var who := EndingRecord.plate_name(CaseFile.current.edition_id)
		words.text = GamePreferences.ui("keyboard.plateBlank") if who.is_empty() else GamePreferences.ui("keyboard.plateNamed", {"name": who})
		Ui.fill_button(buttons, next_text, Rect2(32, 676, Ui.W - 64, 52), Color(1, 1, 1, 0.16), func() -> void: _dismiss(done))
	var carve := func(_typed := "") -> void:
		var who := field.text.strip_edges()
		if who == "":
			return
		EndingRecord.keep_plate(who, CaseFile.current.edition_id)
		door.queue_redraw()
		os.sound.play("lid", -8.0)
		GamePreferences.vibrate(40)
		finish.call()
	field.text_submitted.connect(carve)
	## Someone who has already told 서윤 their name finds it on the plate.
	if os.run.told_name and EndingRecord.plate_name(CaseFile.current.edition_id) != "":
		finish.call()
		Ui.text_button(buttons, GamePreferences.ui("keyboard.plateEdit"), Rect2(64, 402, Ui.W - 128, 40), Color(1, 1, 1, 0.7), func() -> void:
			os.run.told_name = false
			name_plate(plate, next_text, done), 16)
		return
	Ui.fill_button(buttons, GamePreferences.ui("keyboard.plateCarve"), Rect2(64, 460, Ui.W - 128, 46), Ui.BLUE, carve)
	Ui.text_button(buttons, GamePreferences.ui("keyboard.plateSkip"), Rect2(64, 516, Ui.W - 128, 40), Color(1, 1, 1, 0.7), func() -> void:
		EndingRecord.keep_plate("", CaseFile.current.edition_id)
		door.queue_redraw()
		finish.call(), 16)
	Ui.label(buttons, GamePreferences.ui("keyboard.doorplateLocalNotice"), Rect2(32, 562, Ui.W - 64, 22), 13, Color(1, 1, 1, 0.45), 400, HORIZONTAL_ALIGNMENT_CENTER)


## The letter that comes after every ending, as a card of its own.
func letter(next: Callable, second: String, second_action: Callable) -> void:
	Ui.clear(_stack)
	Ui.clear(_record)
	_stack.visible = true
	visible = true
	modulate.a = 1.0
	_stack.modulate.a = 0.0
	create_tween().tween_property(_stack, "modulate:a", 1.0, 0.9)
	os.sound.play("receive", -10.0)
	_paper(_stack)
	Ui.fill_button(_stack, CaseFile.current.epilogue["next"], Rect2(32, 700, Ui.W - 64, 50), Color(1, 1, 1, 0.16), func() -> void: _dismiss(next))
	Ui.text_button(_stack, second, Rect2(32, 754, Ui.W - 64, 44), Color(1, 1, 1, 0.7), func() -> void: _dismiss(second_action), 15)


## The same letter, read again from the list of endings.
func _open_letter() -> void:
	Ui.clear(_record)
	_paper(_record)
	Ui.fill_button(_record, CaseFile.current.epilogue["next"], Rect2(32, 700, Ui.W - 64, 50), Color(1, 1, 1, 0.16), os.director.on_to_the_next)
	Ui.text_button(_record, GamePreferences.ui("common.close"), Rect2(32, 754, Ui.W - 64, 44), Color(1, 1, 1, 0.7), func() -> void:
		var over := _over_card
		open_record()
		_over_card = over, 16)
	_show_record()


func _paper(parent: Control) -> void:
	var case := CaseFile.current
	var said := case.letter(EndingRecord.plate_name(CaseFile.current.edition_id))
	EndingRecord.open_letter(case)
	Ui.label(parent, said["title"], Rect2(28, 62, Ui.W - 56, 34), 24, Color.WHITE, 600)
	Ui.label(parent, GamePreferences.ui("ending.sender", {"name": said["from"]}), Rect2(28, 96, Ui.W - 56, 22), 14, Color(1, 1, 1, 0.55))
	var sheet := Ui.panel(parent, Rect2(20, 130, Ui.W - 40, 552), Color("f3eee3"), 6)
	var pan := Pan.make(sheet, Rect2(0, 0, Ui.W - 40, 552))
	pan.name = "Letter"
	var y := 30.0
	var paragraphs: Array = said.get("paragraphs", [])
	if not said.has("paragraphs"):
		var lines := str(said["body"]).replace("\r\n", "\n").split("\n\n")
		for index in lines.size():
			paragraphs.append({"text": lines[index], "kind": "ps" if index == said.get("postscript_at", -1) else ""})
	for part: Dictionary in paragraphs:
		if part.get("kind", "") == "ps":
			Ui.panel(pan.content, Rect2(26, y + 4, 40, 1), Color(0.17, 0.16, 0.14, 0.35))
			if part.get("show_label", true) and said.has("paragraphs"):
				Ui.label(pan.content, GamePreferences.ui("ending.psPrefix"), Rect2(78, y - 6, 92, 22), 12, Color("2b2925"), 600)
			y += 26.0
		y += Ui.para(pan.content, part["text"], Vector2(26, y), Ui.W - 92, 17, Color("2b2925"), 400, HORIZONTAL_ALIGNMENT_LEFT, 7).size.y + 20.0
	pan.set_extent(y + 16.0)


func open_record() -> void:
	_over_card = visible
	_build_record()


func _build_record() -> void:
	_stack.visible = false
	Ui.clear(_record)
	var ids := EndingRecord.seen_in(CaseFile.current)
	Ui.label(_record, GamePreferences.ui("ending.caseBoardButton"), Rect2(28, 72, Ui.W - 56, 46), 32, Color.WHITE, 600)
	Ui.label(_record, GamePreferences.ui("ending.board.endingsSection", {"seen": ids.size(), "total": CaseFile.current.ending_ids().size()}), Rect2(28, 118, Ui.W - 56, 24), 15, Color(1, 1, 1, 0.6))
	var letters := not CaseFile.current.letter("").is_empty()
	_branch(150 if letters else 162, GamePreferences.ui("ending.board.nightRow"), "night", ids)
	_branch(386 if letters else 420, GamePreferences.ui("ending.board.morningRow"), "morning", ids)
	if letters:
		_letter_row(626)
	Ui.fill_button(_record, GamePreferences.ui("common.close"), Rect2(28, 692, Ui.W - 56, 48), Color(1, 1, 1, 0.16), _close_record)
	var links := [[GamePreferences.ui("common.restart"), os.ask_restart], [GamePreferences.ui("ending.caseListButton"), os.put_down]]
	if PeopleCards.ready(CaseFile.current):
		links.append([GamePreferences.ui("ending.board.charactersSection"), _open_people])
	if os.run.is_over():
		links.append([GamePreferences.ui("ending.recordCard"), open_card])
	var part := (Ui.W - 56) / links.size()
	for i in links.size():
		Ui.text_button(_record, links[i][0], Rect2(28 + i * part, 750, part, 44), Color(1, 1, 1, 0.6), links[i][1], 15)
	_show_record()


## How this phone was read, and what is still waiting in it. Found secrets have their names, the others only a nudge.
func open_card() -> void:
	## Opened over the ending list, it goes back to whatever that list was covering.
	if _record.get_child_count() == 0:
		_over_card = visible
	_stack.visible = false
	Ui.clear(_record)
	RecordCard.build(_record, os.run, Vector2(45, 58), 300.0)
	var secrets: Array = CaseFile.current.secrets
	var known := os.run.secrets_found()
	var pan := Pan.make(_record, Rect2(0, 448, Ui.W, 216))
	var y := 4.0
	for i in secrets.size():
		var mark := Ui.panel(pan.content, Rect2(28, y + 9, 14, 7), RecordCard.BRASS if known[i] else Color(1, 1, 1, 0.16), 2)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var line := Ui.para(pan.content, secrets[i]["title"] if known[i] else secrets[i]["tease"], Vector2(54, y), Ui.W - 82, 15, Color.WHITE if known[i] else Color(1, 1, 1, 0.55), 600 if known[i] else 400, HORIZONTAL_ALIGNMENT_LEFT, 2)
		y += line.size.y + 10.0
	pan.set_extent(y + 8.0)
	var share := func() -> void:
		var told: String = await RecordCard.share(self, os.run)
		if told != "":
			os.alert.present(GamePreferences.ui("ending.recordCard"), told, [[GamePreferences.ui("common.confirm"), Callable()]])
	Ui.fill_button(_record, GamePreferences.ui("common.share"), Rect2(28, 680, Ui.W - 56, 50), Color(1, 1, 1, 0.16), share)
	Ui.text_button(_record, GamePreferences.ui("common.close"), Rect2(28, 740, Ui.W - 56, 44), Color(1, 1, 1, 0.7), _close_record, 16)
	_show_record()


func _show_record() -> void:
	_record.modulate.a = 0.0
	create_tween().tween_property(_record, "modulate:a", 1.0, 0.25)
	if not visible:
		visible = true
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.25)


func _open_people() -> void:
	Ui.clear(_record)
	Ui.label(_record, GamePreferences.ui("ending.board.charactersSection"), Rect2(24, 64, Ui.W - 48, 46), 30, Color.WHITE, 600)
	PeopleCards.build(_record, CaseFile.current, Vector2(24, 120), Ui.W - 48, 1, 140.0, func(card: Control, text: String, spot: Rect2, _id: String) -> void:
		Ui.fill_button(card, text, spot, Color(1, 1, 1, 0.12), os.put_down))
	Ui.fill_button(_record, GamePreferences.ui("common.close"), Rect2(28, 742, Ui.W - 56, 48), Color(1, 1, 1, 0.16), func() -> void:
		var over := _over_card
		open_record()
		_over_card = over)
	_show_record()


## Lines the player has already read, for someone coming back after a few days. No faces, nothing new.
func open_facts() -> void:
	_over_card = visible
	_stack.visible = false
	Ui.clear(_record)
	Ui.label(_record, GamePreferences.ui("controlCenter.tabFacts"), Rect2(28, 72, Ui.W - 56, 46), 32, Color.WHITE, 600)
	Ui.label(_record, GamePreferences.ui("ending.factsNote"), Rect2(28, 118, Ui.W - 56, 24), 15, Color(1, 1, 1, 0.6))
	var pan := Pan.make(_record, Rect2(0, 156, Ui.W, 560))
	var y := 0.0
	var who := ""
	for fact: Array in os.run.facts():
		if fact[0] != who:
			who = fact[0]
			y += 14.0 if y > 0.0 else 0.0
			Ui.label(pan.content, who, Rect2(28, y, Ui.W - 56, 26), 17, Color.WHITE, 700)
			y += 30.0
		y += Ui.para(pan.content, fact[1], Vector2(28, y), Ui.W - 56, 16, Color(0.86, 0.88, 0.93), 400, HORIZONTAL_ALIGNMENT_LEFT, 3).size.y + 8.0
	pan.set_extent(y + 20.0)
	Ui.fill_button(_record, GamePreferences.ui("common.close"), Rect2(28, 742, Ui.W - 56, 48), Color(1, 1, 1, 0.16), _close_record)
	_show_record()


## The seventh line is there from the start, shut until the six above it are filled.
func _letter_row(y: float) -> void:
	var case := CaseFile.current
	var come := EndingRecord.has_letter(case)
	var row := Ui.touch(_record, Rect2(28, y, Ui.W - 56, 50), _open_letter if come else Callable(), TouchArea.Feedback.SHADE if come else TouchArea.Feedback.NONE)
	row.shade_radius = 14.0
	Ui.panel(row, Rect2(0, 0, Ui.W - 56, 50), Color(0.95, 0.93, 0.89, 0.16) if come else Color(1, 1, 1, 0.07), 14).show_behind_parent = true
	Ui.label(row, case.letter("")["title"] if come else GamePreferences.ui("ending.letterMissing"), Rect2(16, 0, 190, 50), 16, Color.WHITE if come else Color(1, 1, 1, 0.38), 500 if come else 400)
	var side := GamePreferences.ui("ending.letterUnread") if EndingRecord.letter_waiting(case) else GamePreferences.ui("ending.letterReread")
	Ui.label(row, side if come else GamePreferences.ui("ending.letterUnlock"), Rect2(170, 0, row.size.x - 186, 50), 13, RecordCard.BRASS if come else Color(1, 1, 1, 0.38), 400, HORIZONTAL_ALIGNMENT_RIGHT)


## Unseen endings give nothing away.
func _branch(y: float, title: String, moment: String, ids: PackedStringArray) -> void:
	var replies: Array = CaseFile.current.moments[moment]["replies"]
	Ui.label(_record, title, Rect2(28, y, Ui.W - 56, 28), 17, Color.WHITE, 600)
	var card := Ui.panel(_record, Rect2(28, y + 36, Ui.W - 56, replies.size() * 46.0), Color(1, 1, 1, 0.07), 14)
	for i in replies.size():
		var ending_id := CaseFile.ending_of(replies[i])
		var known := ids.has(ending_id)
		var top := i * 46.0
		var row := Ui.touch(card, Rect2(0, top, card.size.x, 46), _ending_summary.bind(ending_id) if known else Callable(),
			TouchArea.Feedback.SHADE if known else TouchArea.Feedback.NONE)
		Ui.label(row, CaseFile.current.ending(ending_id)["title"] if known else GamePreferences.ui("ending.unseen"), Rect2(16, 0, 190, 46), 16, Color.WHITE if known else Color(1, 1, 1, 0.38), 500 if known else 400)
		if known:
			Ui.label(row, replies[i]["label"], Rect2(120, 0, card.size.x - 146, 46), 13, Color(1, 1, 1, 0.55), 400, HORIZONTAL_ALIGNMENT_RIGHT)
		if i > 0:
			Ui.panel(card, Rect2(16, top, card.size.x - 16, 0.7), Color(1, 1, 1, 0.1))
	var low := y + 36.0 + card.size.y + 10.0
	if os.run.checkpoints.has(moment) and EndingRecord.can_rewind():
		Ui.fill_button(_record, GamePreferences.ui("ending.rewindQuestion"), Rect2(28, low, Ui.W - 56, 44), Ui.BLUE, os.ask_rewind.bind(moment))
	else:
		Ui.label(_record, GamePreferences.ui("ending.board.questionLocked"), Rect2(28, low, Ui.W - 56, 44), 14, Color(1, 1, 1, 0.5))


func _ending_summary(id: String) -> void:
	var ending := CaseFile.current.ending(id)
	Ui.clear(_record)
	var title := Ui.para(_record, ending["title"], Vector2(28, 91), Ui.W - 56, 28, Color.WHITE, 650)
	var top := title.position.y + title.size.y + 26.0
	var pan := Pan.make(_record, Rect2(0, top, Ui.W, 686.0 - top))
	var body := Ui.para(pan.content, ending["body"], Vector2(28, 0), Ui.W - 56, 17, Color("dfe3ee"), 400, HORIZONTAL_ALIGNMENT_LEFT, 6)
	pan.set_extent(maxf(body.size.y + 18.0, pan.size.y + 1.0))
	Ui.fill_button(_record, GamePreferences.ui("ending.caseBoardButton"), Rect2(28, 704, Ui.W - 56, 46), Color(1, 1, 1, 0.16), _build_record)


func _close_record() -> void:
	if not _over_card:
		_dismiss(Callable())
		return
	Ui.clear(_record)
	_stack.visible = true


func _reveal(show: Tween, node: Control) -> void:
	node.modulate.a = 0.0
	show.tween_property(node, "modulate:a", 1.0, 0.7)


func run_card() -> String:
	return os.run.card


func _dismiss(action: Callable) -> void:
	var card := run_card()
	if action.is_valid():
		action.call()
	if run_card() != "" and run_card() != card:
		return
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.5)
	fade.tween_callback(func() -> void: visible = false)
