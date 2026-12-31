class_name MailApp
extends AppView

## Keep short inboxes together and place the ad below their last message.
const AD_AFTER := 3

var _list: Pan
var _with_ad := false


func build() -> void:
	var made := list_page("받은 편지함")
	_list = made["pan"]
	push(made["page"])
	refresh(true)


func opened(what: Dictionary) -> void:
	refresh(true)
	if what.has("mail"):
		pop_all()
		for mail in os.run.inbox():
			if mail["id"] == what["mail"]:
				_show(mail)


func page_popped() -> void:
	refresh(true)


func refresh(take_ad := false) -> void:
	if take_ad:
		_with_ad = AdSlot.wanted(os, self)
	var content := _list.content
	for child in content.get_children().slice(1):
		child.queue_free()
	var y := 150.0
	var inbox := os.run.inbox()
	var ad_after := mini(AD_AFTER, inbox.size())
	var above := 0
	for mail in inbox:
		var row := Ui.touch(content, Rect2(0, y, Ui.W, 90), _show.bind(mail), TouchArea.Feedback.SHADE)
		if not os.run.read_mail.has(mail["id"]):
			Ui.panel(row, Rect2(10, 18, 10, 10), Ui.BLUE, 5)
		Ui.label(row, mail["from"], Rect2(28, 10, 200, 24), 17, Ui.INK, 600)
		var stamp := str(mail["time"])
		var today := StoryClock.date_of(StoryClock.day) + " "
		Ui.label(row, stamp.trim_prefix(today), Rect2(Ui.W - 166, 10, 134, 24), 14, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		Ui.symbol(row, "forward", Rect2(Ui.W - 30, 15, 15, 15), Color("c4c4c8"))
		Ui.label(row, mail["subject"], Rect2(28, 34, Ui.W - 60, 22), 15, Ui.INK)
		var sealed_mail: bool = mail["locked"] and not os.run.mail_opened
		if sealed_mail:
			Ui.symbol(row, "lock", Rect2(27, 59, 16, 16), Ui.GRAY)
		Ui.label(row, CaseFile.current.mail_sealed if sealed_mail else str(mail["body"]).replace("\n", " "), Rect2(48 if sealed_mail else 28, 56, Ui.W - 70, 22), 15, Ui.GRAY)
		Ui.panel(row, Rect2(28, 89.3, Ui.W - 28, 0.7), Ui.LINE)
		y += 90.0
		above += 1
		if above == ad_after and _with_ad:
			AdSlot.make(content, os, self, Rect2(0, y, Ui.W, AdSlot.TALL - 0.7), BAR, 28.0, 0.0, Ui.BLUE)
			Ui.panel(content, Rect2(28, y + AdSlot.TALL - 0.7, Ui.W - 28, 0.7), Ui.LINE)
			y += AdSlot.TALL
	_list.set_extent(maxf(y + 60.0, Ui.H + 1.0))


func _show(mail: Dictionary) -> void:
	if mail["locked"] and not os.run.mail_opened:
		var locked := lock_page(mail["subject"], CaseFile.current.mail_prompt, CaseFile.current.mail_passcode, "암호가 틀렸습니다.\n네 자리를 다시 입력하세요.", CaseFile.current.mail_home, Ui.BLUE, func() -> void:
			replace_top(_mail_page(mail)))
		if CaseFile.current.mail_decoy != "":
			var pad: LockPad = locked.get_meta("pad")
			var retry := pad.wrong_text
			pad.rejected.connect(func(_count: int) -> void:
				pad._title.text = CaseFile.current.mail_decoy_hint if pad.last_try == CaseFile.current.mail_decoy else retry)
		push(locked)
		return
	push(_mail_page(mail))


func _mail_page(mail: Dictionary) -> TouchArea:
	var node := page(Color.WHITE)
	var pan := Pan.make(node, Rect2(0, 98, Ui.W, Ui.H - 98))
	back_button(node, CaseFile.current.mail_home)
	Ui.avatar(pan.content, mail["from"], Vector2(40, 34), 44)
	Ui.label(pan.content, mail["from"], Rect2(74, 10, 220, 24), 17, Ui.INK, 600)
	Ui.label(pan.content, "받는 사람: %s" % mail.get("to", CaseFile.current.owner), Rect2(74, 33, 240, 20), 13, Ui.GRAY)
	Ui.label(pan.content, mail["time"], Rect2(Ui.W - 156, 10, 140, 24), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	Ui.panel(pan.content, Rect2(18, 68, Ui.W - 18, 0.7), Ui.LINE)
	Ui.label(pan.content, mail["subject"], Rect2(18, 82, Ui.W - 36, 40), 23, Ui.INK, 700)
	var body := Ui.para(pan.content, mail["body"], Vector2(18, 134), Ui.W - 36, 17, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 5)
	var end := 134.0 + body.size.y + 24.0
	if mail.has("status_text"):
		Ui.label(pan.content, "ⓘ " + mail["status_text"], Rect2(18, end, Ui.W - 36, 22), 14, Ui.GRAY, 600)
		end += 32.0
	if mail.has("attachment"):
		Ui.label(pan.content, "조치 사진", Rect2(18, end, 240, 22), 14, Ui.GRAY, 600)
		PhotoScene.make(pan.content, mail["attachment"], Rect2(18, end + 30, 220, 165)).radius = 10.0
		end += 195.0
	pan.set_extent(maxf(end + 46.0, pan.size.y + 1.0))
	os.director.mail_seen(mail)
	node.set_meta("letter", mail["locked"])
	node.set_meta("reading_record", true)
	return node
