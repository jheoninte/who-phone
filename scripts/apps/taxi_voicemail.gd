extends AppView

var _caption: Label
var _time: Label
var _button_label: Label
var _playback: Tween
var _run: TaxiRun
var _can_replay := false


func build() -> void:
	_run = os.run as TaxiRun
	var made := list_page("음성 메시지", "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.panel(content, Rect2(16, 156, Ui.W - 32, 467), Color.WHITE, 18)
	Ui.avatar(card, "하린", Vector2(48, 45), 48)
	Ui.label(card, "하린", Rect2(84, 21, 230, 29), 21, Ui.INK, 700)
	Ui.label(card, "12월 23일 02:24 · 14초", Rect2(84, 51, 230, 22), 14, Ui.GRAY)
	Ui.panel(card, Rect2(18, 91, card.size.x - 36, 0.7), Ui.LINE)
	_time = Ui.label(card, "", Rect2(18, 106, card.size.x - 36, 25), 14, Ui.BLUE, 600)
	_caption = Ui.label(card, "", Rect2(18, 148, card.size.x - 36, 182), 17, Ui.INK)
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var button := Ui.fill_button(card, "", Rect2(18, 382, card.size.x - 36, 48), Ui.BLUE, _play_or_stop)
	_button_label = button.find_children("*", "Label", true, false)[0]
	made["pan"].set_extent(Ui.H)
	push(made["page"])
	_restate()


func opened(_what: Dictionary) -> void:
	_restate()


func left() -> void:
	_stop()


func _process(_delta: float) -> void:
	if _playback and (os.locked or os.phone_call.active() or os.ending.visible or os.front != kind):
		_stop()


func _restate() -> void:
	if _run.voicemail_erased:
		_caption.text = "메시지가 삭제되었습니다."
		_button_label.text = ""
		_time.text = ""
		return
	_can_replay = _run.morning and _run.engine_off
	_button_label.text = "소리 키워 다시 듣기" if _can_replay else "재생"
	_time.text = "00:00 / 00:14"
	if _run.voicemail_clear:
		_caption.text = TaxiCase.VOICEMAIL_OPEN + "\n\n" + TaxiCase.VOICEMAIL_CLEAR
	elif _run.voicemail_heard:
		_caption.text = TaxiCase.VOICEMAIL_OPEN + "\n\n" + TaxiCase.VOICEMAIL_NIGHT
	else:
		_caption.text = ""


func _play_or_stop() -> void:
	if _run.voicemail_erased:
		return
	if _playback:
		_stop()
		return
	_restate()
	_caption.text = ""
	_button_label.text = "정지"
	os.sound.play_memo("memo_taxi_clear" if _can_replay else "memo_taxi_noisy")
	_playback = create_tween().set_parallel(true)
	_playback.tween_method(_elapsed, 0.0, 14.0, 14.0)
	_playback.tween_callback(func() -> void: _caption.text = TaxiCase.VOICEMAIL_OPEN).set_delay(0.4)
	_playback.tween_callback(_ending_caption).set_delay(7.0)
	_playback.tween_callback(_voice_through_door).set_delay(10.5)
	_playback.chain().tween_callback(_finish_recording)


func _elapsed(seconds: float) -> void:
	_time.text = "00:%02d / 00:14" % int(seconds)


func _ending_caption() -> void:
	_caption.text += "\n\n" + (TaxiCase.VOICEMAIL_CLEAR.get_slice("\n\n", 0) if _can_replay else TaxiCase.VOICEMAIL_NIGHT)


func _voice_through_door() -> void:
	if _can_replay:
		_caption.text += "\n\n" + TaxiCase.VOICEMAIL_CLEAR.get_slice("\n\n", 1)


func _finish_recording() -> void:
	_playback = null
	_run.voicemail_heard = true
	if _can_replay:
		_run.voicemail_clear = true
	os.director.pocket_seen("voicemail:clear" if _can_replay else "voicemail:night")
	_button_label.text = "소리 키워 다시 듣기" if _can_replay else "다시 듣기"


func _stop() -> void:
	if _playback:
		_playback.kill()
		_playback = null
		os.sound.stop_memo()
	_restate()
