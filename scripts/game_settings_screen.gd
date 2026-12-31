class_name GameSettingsScreen
extends Control

signal closed
signal language_changed
signal edition_changed

var _frame: Panel
var _header: HBoxContainer
var _scroll: ScrollContainer
var _content: VBoxContainer
var _volume_value: Label
var _feedback: Label
var _save_volume: Timer
var _close: Button
var _controls: Array[Control] = []
var _restore_requested := false
var _status := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.025, 0.04, 0.86)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame = Ui.panel(self, Rect2(), Color("171a21"), 20)
	var style := Ui.box(Color("171a21"), 20)
	style.border_color = Color("323847")
	style.set_border_width_all(1)
	_frame.add_theme_stylebox_override("panel", style)
	_header = HBoxContainer.new()
	_frame.add_child(_header)
	_scroll = ScrollContainer.new()
	_frame.add_child(_scroll)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_save_volume = Timer.new()
	add_child(_save_volume)
	_save_volume.one_shot = true
	_save_volume.timeout.connect(GamePreferences.save)
	resized.connect(_fit)
	CaseStore.notice.connect(_store_notice)
	Ads.changed.connect(_refresh)
	_refresh()


func _exit_tree() -> void:
	if is_instance_valid(_save_volume) and not _save_volume.is_stopped():
		GamePreferences.save()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


func _fit() -> void:
	var panel_size := Vector2(minf(size.x - 24.0, 420.0), size.y - 24.0)
	# Follow the content height, clamped to the available viewport for short windows.
	if is_instance_valid(_content):
		panel_size.y = minf(size.y - 24.0, _content.get_combined_minimum_size().y + 94.0)
	_frame.size = panel_size.max(Vector2.ONE)
	_frame.position = (size - _frame.size) * 0.5
	_header.position = Vector2(20, 16)
	_header.size = Vector2(maxf(_frame.size.x - 40, 1.0), 44)
	_scroll.position = Vector2(1, 67)
	_scroll.size = Vector2(maxf(_frame.size.x - 2.0, 1.0), maxf(_frame.size.y - 69.0, 1.0))


func _refresh() -> void:
	var previous := get_viewport().gui_get_focus_owner()
	var focus_name := previous.name if previous != null and is_ancestor_of(previous) else &"CloseSettings"
	for child in _scroll.get_children():
		if child is MarginContainer:
			_scroll.remove_child(child)
			child.queue_free()
	_controls.clear()

	for child in _header.get_children():
		_header.remove_child(child)
		child.queue_free()
	var margin := MarginContainer.new()
	_scroll.add_child(margin)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 4 if edge == "top" else 20)
	_content = VBoxContainer.new()
	margin.add_child(_content)
	_content.add_theme_constant_override("separation", 10)

	var title := _label(GamePreferences.ui("appSettings.title"), 26, Color.WHITE)
	_header.add_child(title)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_close = _button(_header, GamePreferences.ui("common.close"), func() -> void: closed.emit(), "CloseSettings")

	_section(GamePreferences.ui("appSettings.editionLabel"))
	var editions := HBoxContainer.new()
	editions.add_theme_constant_override("separation", 8)
	_content.add_child(editions)
	for code: String in GamePreferences.EDITIONS:
		_choice(editions, GamePreferences.ui("appSettings.editionOptions." + code), "Edition_" + code,
			GamePreferences.edition == code, _set_edition.bind(code))
	if GamePreferences.edition == "jp":
		var preview := _label(GamePreferences.ui("appSettings.jpPreview"), 13, Color("b5bdcf"))
		preview.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_content.add_child(preview)

	_section(GamePreferences.ui("appSettings.localeLabel"))
	var languages := HBoxContainer.new()
	languages.add_theme_constant_override("separation", 8)
	_content.add_child(languages)
	_language(languages, "ko", GamePreferences.ui("appSettings.localeOptions.ko"))
	_language(languages, "ja", GamePreferences.ui("appSettings.localeOptions.ja"))
	var hint := _label(GamePreferences.ui("appSettings.localeNote"), 13, Color("b5bdcf"))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(hint)

	_section(GamePreferences.ui("appSettings.soundLabel"))
	var volume_row := HBoxContainer.new()
	_content.add_child(volume_row)
	var volume_title := _label(GamePreferences.ui("appSettings.volume"), 16, Color.WHITE)
	volume_row.add_child(volume_title)
	volume_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_volume_value = _label("%d%%" % GamePreferences.volume, 15, Color("e8b45a"))
	volume_row.add_child(_volume_value)
	var volume_slider := HSlider.new()
	volume_slider.name = "MasterVolume"
	volume_slider.max_value = 100
	volume_slider.step = 5
	volume_slider.value = GamePreferences.volume
	volume_slider.custom_minimum_size.y = 44.0
	volume_slider.focus_mode = Control.FOCUS_ALL
	volume_slider.accessibility_name = GamePreferences.ui("appSettings.volume")
	_content.add_child(volume_slider)
	_controls.append(volume_slider)
	volume_slider.value_changed.connect(_change_volume)

	_setting_toggle("accessibility.sound", "SoundEnabled", GamePreferences.sound_enabled)
	_setting_toggle("appSettings.hapticsLabel", "Vibration", GamePreferences.vibration)
	_setting_toggle("accessibility.hapticsIntensity", "HapticsIntensity", GamePreferences.reduced_haptics,
		["accessibility.hapticsNormal", "accessibility.hapticsReduced"])
	_setting_toggle("accessibility.subtitles", "Subtitles", GamePreferences.subtitles)
	_setting_toggle("accessibility.subtitleSize", "SubtitleSize", GamePreferences.large_subtitles,
		["accessibility.subtitleCompact", "accessibility.subtitleLarge"])
	_setting_toggle("accessibility.reducedMotion", "ReducedMotion", GamePreferences.reduced_motion)

	_section(GamePreferences.ui("appSettings.purchases"))
	_button(_content, GamePreferences.ui("store.restorePurchases"), _restore, "RestorePurchase")
	if Ads.needs_privacy_options():
		_button(_content, GamePreferences.text("광고 개인정보 설정"), Ads.show_privacy_options, "AdPrivacy")
	_feedback = _label(GamePreferences.text(_status), 14, Color("e8b45a"))
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.visible = not _status.is_empty()
	_content.add_child(_feedback)
	_content.minimum_size_changed.connect(_fit)
	_fit()
	_wire_focus(focus_name)


func _label(words: String, points: int, color: Color) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_font_override("font", Ui.font(500))
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)
	return label


func _section(title: String) -> void:
	_content.add_child(HSeparator.new())
	_content.add_child(_label(title, 13, Color("aab5cb")))


func _button(parent: Control, words: String, action: Callable, key: String, selected := false) -> Button:
	var button := Button.new()
	button.name = key
	button.text = words
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size = Vector2(62, 44)
	button.add_theme_font_override("font", Ui.font(600))
	button.add_theme_font_size_override("font_size", 15)
	var fill := Color("624b2d") if selected else Color("252a35")
	button.add_theme_stylebox_override("normal", Ui.box(fill, 10))
	button.add_theme_stylebox_override("hover", Ui.box(fill.lightened(0.15), 10))
	button.add_theme_stylebox_override("pressed", Ui.box(fill.darkened(0.15), 10))
	var ring := Ui.box(Color.TRANSPARENT, 10)
	ring.border_color = Color("f2bf70")
	ring.set_border_width_all(2)
	button.add_theme_stylebox_override("focus", ring)
	parent.add_child(button)
	button.pressed.connect(action)
	_controls.append(button)
	return button


func _language(parent: Control, code: String, title: String) -> void:
	_choice(parent, title, "Language_" + code, GamePreferences.language == code, _set_language.bind(code))


func _choice(parent: Control, title: String, key: String, chosen: bool, action: Callable) -> void:
	var button := _button(parent, ("✓  " if chosen else "") + title, action, key, chosen)
	button.accessibility_name = title
	button.toggle_mode = true
	button.set_pressed_no_signal(chosen)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _wire_focus(focus_name: StringName) -> void:
	var focus: Control = _close
	for i in _controls.size():
		var control := _controls[i]
		var prev := control.get_path_to(_controls[posmod(i - 1, _controls.size())])
		var next := control.get_path_to(_controls[(i + 1) % _controls.size()])
		control.focus_previous = prev
		control.focus_next = next
		control.focus_neighbor_top = prev
		control.focus_neighbor_bottom = next
		control.focus_neighbor_left = prev
		control.focus_neighbor_right = next
		if control.name == focus_name:
			focus = control
	focus.grab_focus()


func _set_language(code: String) -> void:
	GamePreferences.set_language(code)
	language_changed.emit()
	_refresh()


func _set_edition(code: String) -> void:
	GamePreferences.set_edition(code)
	Analytics.snapshot_profile()
	edition_changed.emit()
	_refresh()


func _change_volume(value: float) -> void:
	GamePreferences.set_volume(int(value))
	_volume_value.text = "%d%%" % GamePreferences.volume
	_save_volume.start(0.25)


func _setting_toggle(label: String, id: String, on: bool, states := ["common.off", "common.on"]) -> void:
	var title := GamePreferences.ui(label)
	var button := _button(_content, "%s   %s" % [title, GamePreferences.ui(states[int(on)])], _change_accessibility.bind(id, not on), id)
	button.accessibility_name = title
	button.toggle_mode = true
	button.set_pressed_no_signal(on)


func _change_accessibility(id: String, on: bool) -> void:
	match id:
		"SoundEnabled": GamePreferences.set_sound(on)
		"Vibration": GamePreferences.vibration = on
		"HapticsIntensity": GamePreferences.reduced_haptics = on
		"Subtitles": GamePreferences.subtitles = on
		"SubtitleSize": GamePreferences.large_subtitles = on
		"ReducedMotion": GamePreferences.reduced_motion = on
	GamePreferences.save()
	if id in ["Vibration", "HapticsIntensity"]:
		GamePreferences.vibrate(35)
	_refresh()


func _restore() -> void:
	_restore_requested = true
	CaseStore.restore()


func _store_notice(message: String) -> void:
	if not _restore_requested:
		return
	_status = message
	_feedback.text = GamePreferences.text(message)
	_feedback.visible = not message.is_empty()
	_fit()
	if _feedback.visible:
		_scroll.ensure_control_visible.call_deferred(_feedback)
