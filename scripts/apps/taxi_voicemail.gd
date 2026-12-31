extends AppView

var _caption: RichTextLabel
var _time: Label
var _button_label: Label
var _wave: Control
var _mode_label: Label
var _peaks := {}
var _progress := 0.0
var _segments := PackedStringArray()
var _playback: Tween
var _run: TaxiRun
var _can_replay := false


func build() -> void:
	_run = os.run as TaxiRun
	var made := list_page(GamePreferences.ui("apps.phone.tabVoicemail"), "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.panel(content, Rect2(16, 156, Ui.W - 32, 516), Color.WHITE, 18)
	var japanese := CaseFile.current.edition_id == "jp"
	var sender := "凛" if japanese else "하린"
	Ui.avatar(card, sender, Vector2(48, 45), 48)
	Ui.label(card, sender, Rect2(84, 21, 230, 29), 21, Ui.INK, 700)
	Ui.label(card, "12月23日 02:24 · 14秒" if japanese else "12월 23일 02:24 · 14초", Rect2(84, 51, 230, 22), 14, Ui.GRAY)
	Ui.panel(card, Rect2(18, 91, card.size.x - 36, 0.7), Ui.LINE)
	_time = Ui.label(card, "", Rect2(18, 106, card.size.x - 36, 25), 14, Ui.BLUE, 600)
	_mode_label = Ui.label(card, "", Rect2(18, 129, card.size.x - 36, 23), 13, Ui.GRAY, 600)
	_wave = Ui.blank(card, Rect2(18, 158, card.size.x - 36, 65))
	_wave.draw.connect(_draw_wave)
	_caption = RichTextLabel.new()
	card.add_child(_caption)
	_caption.position = Vector2(18, 238)
	_caption.size = Vector2(card.size.x - 36, 195)
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption.scroll_active = false
	_caption.add_theme_font_override("normal_font", Ui.font(500))
	_caption.add_theme_font_override("bold_font", Ui.font(700))
	_caption.add_theme_color_override("default_color", Ui.INK)
	_caption.add_theme_font_size_override("normal_font_size", 16)
	_caption.add_theme_font_size_override("bold_font_size", 16)
	var button := Ui.fill_button(card, "", Rect2(18, 450, card.size.x - 36, 48), Ui.BLUE, _play_or_stop)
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
	_segments.clear()
	_progress = 0.0
	if _run.voicemail_erased:
		_caption.text = "메시지가 삭제되었습니다."
		_button_label.text = ""
		_time.text = ""
		_mode_label.text = ""
		_wave.hide()
		return
	_can_replay = _run.morning and _run.engine_off
	_mode_label.text = GamePreferences.ui("apps.polish.clearRecording" if _can_replay else "apps.polish.nightRecording")
	_wave.show()
	_wave.queue_redraw()
	_button_label.text = GamePreferences.ui("apps.polish.enhancedReplay" if _can_replay else "apps.polish.play")
	_time.text = "00:00 / 00:14"
	if _run.voicemail_clear:
		_caption.text = _opening_caption() + "\n\n" + _version_caption("clear", TaxiCase.VOICEMAIL_CLEAR)
	elif _run.voicemail_heard:
		_caption.text = _opening_caption() + "\n\n" + _version_caption("night", TaxiCase.VOICEMAIL_NIGHT)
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
	_button_label.text = GamePreferences.ui("apps.polish.stop")
	os.sound.play_memo("memo_taxi_clear" if _can_replay else "memo_taxi_noisy")
	_playback = create_tween().set_parallel(true)
	_playback.tween_method(_elapsed, 0.0, 14.0, 14.0)
	_playback.tween_callback(_segment.bind(_opening_caption())).set_delay(0.4)
	_playback.tween_callback(_ending_caption).set_delay(7.0)
	_playback.tween_callback(_voice_through_door).set_delay(10.5)
	_playback.chain().tween_callback(_finish_recording)


func _elapsed(seconds: float) -> void:
	_time.text = "00:%02d / 00:14" % int(seconds)
	_progress = seconds / 14.0
	_wave.queue_redraw()


func _draw_wave() -> void:
	var sound := "memo_taxi_clear" if _can_replay else "memo_taxi_noisy"
	if not _peaks.has(sound):
		_peaks[sound] = os.sound.peaks(sound, 58, 14.0)
	var values: PackedFloat32Array = _peaks[sound]
	var gap := _wave.size.x / values.size()
	for i in values.size():
		var loud := minf(values[i] * 72.0, 60.0)
		var height := maxf(loud, 3.0)
		var tone := Ui.BLUE if float(i) / values.size() < _progress else Color("bac7d9")
		_wave.draw_rect(Rect2(i * gap, 32 - height * 0.5, gap - 2.0, height), tone)


func _segment(text: String) -> void:
	_segments.append(text)
	_caption.clear()
	for i in _segments.size():
		if i > 0:
			_caption.add_text("\n\n")
		if i + 1 == _segments.size():
			_caption.push_color(Ui.BLUE)
			_caption.push_bold()
			_caption.add_text(_segments[i])
			_caption.pop()
			_caption.pop()
		else:
			_caption.add_text(_segments[i])


func _ending_caption() -> void:
	_segment(_version_caption("clear", TaxiCase.VOICEMAIL_CLEAR).get_slice("\n\n", 0) if _can_replay else _version_caption("night", TaxiCase.VOICEMAIL_NIGHT))


func _voice_through_door() -> void:
	if _can_replay:
		_segment(_version_caption("clear", TaxiCase.VOICEMAIL_CLEAR).get_slice("\n\n", 1))


func _opening_caption() -> String:
	return CaseFile.current.pilot_story.get("voicemailRecords", {}).get("opening", TaxiCase.VOICEMAIL_OPEN)


func _version_caption(version: String, fallback: String) -> String:
	return CaseFile.current.pilot_story.get("voicemailRecords", {}).get(version, {}).get("subtitle", fallback)


func _finish_recording() -> void:
	_playback = null
	_run.voicemail_heard = true
	if _can_replay:
		_run.voicemail_clear = true
	os.director.pocket_seen("c5_ev_voicemail_clear" if _can_replay else "c5_ev_voicemail_night")
	_caption.text = "\n\n".join(_segments)
	_button_label.text = GamePreferences.ui("apps.polish.enhancedReplay" if _can_replay else "apps.polish.replay")


func _stop() -> void:
	if _playback:
		_playback.kill()
		_playback = null
		os.sound.stop_memo()
	_restate()
