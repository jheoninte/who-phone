class_name PhoneShell
extends Control
## The phone itself: layers, touch routing, app windows and system gestures.

enum Mode { IDLE, WAIT, AREA, HOME, SHADE, SHADE_UP, UNLOCK, BACK, DRIVER, DEAD, PINCH }

const APPS := {
	"voicemail": preload("res://scripts/apps/taxi_voicemail.gd"),
	"residence": preload("res://scripts/apps/dorm_records_app.gd"), "observatory": preload("res://scripts/apps/dorm_records_app.gd"),
	"messages": preload("res://scripts/apps/messages_app.gd"), "phone": preload("res://scripts/apps/phone_app.gd"),
	"photos": preload("res://scripts/apps/photos_app.gd"), "camera": preload("res://scripts/apps/camera_app.gd"),
	"notes": preload("res://scripts/apps/notes_app.gd"), "settings": preload("res://scripts/apps/settings_app.gd"),
	"map": preload("res://scripts/apps/map_app.gd"), "mail": preload("res://scripts/apps/mail_app.gd"),
	"cloud": preload("res://scripts/apps/cloud_app.gd"), "weather": preload("res://scripts/apps/weather_app.gd"),
	"calculator": preload("res://scripts/apps/calculator_app.gd"),
	"music": preload("res://scripts/apps/music_app.gd"), "calendar": preload("res://scripts/apps/extra_app.gd"),
	"health": preload("res://scripts/apps/extra_app.gd"), "bank": preload("res://scripts/apps/bank_app.gd"), "store": preload("res://scripts/apps/store_app.gd"),
	"transit": preload("res://scripts/apps/life_app.gd"), "delivery": preload("res://scripts/apps/life_app.gd"),
	"news": preload("res://scripts/apps/news_app.gd"), "market": preload("res://scripts/apps/life_app.gd"), "home": preload("res://scripts/apps/life_app.gd"),
	"lighting": preload("res://scripts/apps/life_app.gd"),
	"browser": preload("res://scripts/apps/kept_app.gd"), "clock": preload("res://scripts/apps/kept_app.gd"),
	"contacts": preload("res://scripts/apps/phone_app.gd"), "feed": preload("res://scripts/apps/kept_app.gd"), "voice": preload("res://scripts/apps/kept_app.gd"),
}
const POCKET_APPS := ["shared_wallet", "lodging", "private_chat", "securities", "navigation", "property"]
const POCKET_VIEW := preload("res://scripts/apps/extra_app.gd")

const SLOP := 9.0
const HOME_EDGE := 88.0
const CARD_SCALE := 0.66
const CARD_STEP := 274.0

## Battery levels at which the phone asks for a charger.
const LOW_STEPS := [20, 10, 5]
## Apps whose page changed while a finger was on the screen.
var _stale := {}

var run: CaseRuntime
var director: StoryDirector
var sound: PhoneSound
var home: HomeScreen
var lock: LockScreen
var shades: Shades
var phone_call: CallScreen
var _leave: Control
var ending: EndingScreen
var hands: PhoneHands
var paper: StationPaper
var alert: AlertBox
var status: StatusBar
var hint_ad: HintAd
var guide: HintGuide
var driver_seat: TaxiDriverSeat
var _driver_button: TouchArea
var _screen_crack: ScreenCrackOverlay
var _glass_dark_for := 0.0

var locked := true
## The hint already paid for with an ad. It opens again without one until the next hint.
var _hint_seen := ""
## Story minutes with no call, message, or scheduled visit, while a record is still unopened.
var _stall_quiet := 0
var _stall_sent := ""
var torch_on := false
var bluetooth_on := true
var brightness := 1.0
var front := ""
var switching := false
var cards := {}
var recent: Array[String] = []
var notices: Array = []
var after_unlock := {}

var _wall: TextureRect
var _home_veil: ColorRect
var _windows: Deck
var _windows_hint: Label
var _banner_layer: Control
var _banner: TouchArea
var _banner_motion: Tween
var _bar: Panel
var _system_nav: Panel
var android_theme := false
var three_button_nav := false
var _night: ColorRect
var _hud: Panel
var _heard: Control
var _cue_presenter: CuePresenter
var _home_motion: Tween
var _switch_at := 0.0

var _mode := Mode.IDLE
var _fingers := {}
## Middle x, middle y and distance of the fingers at the last move.
var _pinch_from := Vector3.ONE
var _magnified: TouchArea
var _magnify_turn := 0
var _chain: Array[TouchArea] = []
var _pressed: TouchArea
var _area: TouchArea
var _from := Vector2.ZERO
var _at := Vector2.ZERO
var _speed := Vector2.ZERO
var _trail: Array[Vector3] = []
var _down_at := 0
var _moved_at := 0
var _shade_control := false


static func restart(tree: SceneTree) -> void:
	tree.call_group("autosave", "stop")
	AutoSave.erase(CaseFile.current)
	tree.reload_current_scene()


func ask_restart() -> void:
	alert.present("처음부터 다시 할까요?", "저장된 진행이 지워집니다.\n본 결말의 기록은 남습니다.", [["취소", Callable()], [GamePreferences.ui("common.restart"), func() -> void: PhoneShell.restart(get_tree())]])


func ask_rewind(moment: String) -> void:
	alert.present("이 물음으로 돌아갈까요?", "그 뒤의 진행은 지워집니다.\n본 결말의 기록은 남습니다.", [["취소", Callable()], ["돌아가기", _rewind.bind(moment)]])


## Going back is loading the case as it was at the question, with today's phone settings.
func _rewind(moment: String) -> void:
	var saved: Dictionary = run.checkpoints[moment].duplicate(true)
	saved["run"]["checkpoints"] = run.checkpoints
	saved["phone"] = state().merged({"locked": false, "notices": saved["phone"]["notices"], "open": CaseFile.current.moments[moment]["thread"]}, true)
	get_tree().call_group("autosave", "stop")
	AutoSave.store(AutoSave.file_of(CaseFile.current), var_to_bytes(saved))
	get_tree().reload_current_scene()


## Leaves this phone where it is and goes back to the case list.
func put_down() -> void:
	get_tree().call_group("autosave", "save")
	get_tree().call_group("autosave", "stop")
	CaseShelf.remember("")
	get_tree().reload_current_scene()


func _ready() -> void:
	size = Vector2(Ui.W, Ui.H)
	android_theme = OsThemeManager.android(CaseFile.current.device_visual)
	three_button_nav = CaseFile.current.device_visual.get("navStyle") == "three_button"
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var saved := AutoSave.read(CaseFile.current)
	run = CaseFile.current.new_run()
	StoryClock.reset()
	StoryClock.running = true
	if not saved.is_empty():
		run.restore(saved["run"])
		var morning_limit := CaseFile.current.morning_until if run.morning and run.scene == "" and run.morning_ending == "" else []
		StoryClock.restore(saved["clock"], morning_limit)
	sound = PhoneSound.new()
	add_child(sound)
	sound.busy = func() -> bool: return phone_call.visible or ending.visible or hint_ad.visible
	director = CaseFile.current.new_story()
	director.os = self
	director.run = run
	add_child(director)
	notices = CaseFile.current.notices()
	status = StatusBar.new()
	status.android_theme = android_theme
	_wall = Ui.wallpaper(self)
	if CaseFile.current.home_wallpaper != "":
		_wall.texture = load("res://assets/photos/%s.jpg" % CaseFile.current.home_wallpaper)
	_wall.pivot_offset = size * 0.5
	_wall.modulate = Color.WHITE.darkened(CaseFile.current.home_dim)
	home = HomeScreen.new()
	add_child(home)
	home.setup(self)
	_home_veil = _veil(self)
	_windows = Deck.new()
	_windows.feedback = TouchArea.Feedback.NONE
	_windows.slid.connect(func(step: float) -> void:
		_switch_at = clampf(_switch_at + step / CARD_STEP, -0.3, recent.size() - 0.7)
		_lay_cards(false))
	_windows.dropped.connect(func(speed: float) -> void:
		_switch_at = clampf(roundf(_switch_at + speed * 0.0009), 0.0, maxf(recent.size() - 1.0, 0.0))
		_lay_cards(true))
	add_child(_windows)
	_windows.size = size
	_windows.visible = false
	_windows.tapped.connect(func() -> void:
		if switching:
			go_home())
	if run is TaxiRun:
		_driver_button = Ui.text_button(self, "기사석 ›", Rect2(15, 58, 76, 32), Color.WHITE, open_driver, 14, 600)
		driver_seat = TaxiDriverSeat.new()
		add_child(driver_seat)
		driver_seat.setup(self)
		driver_seat.hide()
	_windows_hint = Ui.label(_windows, "", Rect2(0, 400, Ui.W, 40), 17, Color(1, 1, 1, 0.8), 500, HORIZONTAL_ALIGNMENT_CENTER)
	lock = LockScreen.new()
	add_child(lock)
	lock.setup(self)
	shades = Shades.new()
	add_child(shades)
	shades.setup(self)
	phone_call = CallScreen.new()
	add_child(phone_call)
	phone_call.setup(self)
	_banner_layer = Ui.layer(self)
	hands = PhoneHands.new()
	add_child(hands)
	hands.setup()
	_screen_crack = ScreenCrackOverlay.mount(hands, CaseFile.current.device_visual, Rect2(Vector2.ZERO, size))
	if _screen_crack.enabled():
		lock.woken.connect(pulse_screen_glint)
		# The hands' black screen is on the glass; the driver's belongings sit in front of it.
		if driver_seat:
			move_child(driver_seat, hands.get_index())
	paper = StationPaper.new()
	add_child(paper)
	paper.setup()
	_heard = Ui.layer(self)
	_cue_presenter = CuePresenter.new()
	_cue_presenter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cue_presenter)
	_leave = Ui.layer(self)
	Ui.panel(_leave, Rect2(0, 0, 108, 30), Color(0, 0, 0, 0.42), 15)
	Ui.text_button(_leave, GamePreferences.ui("ending.caseListButton"), Rect2(0, 0, 108, 30), Color.WHITE, put_down, 14, 600)
	_leave.visible = false
	ending = EndingScreen.new()
	add_child(ending)
	ending.setup(self)
	alert = AlertBox.new()
	add_child(alert)
	alert.setup()
	add_child(status)
	guide = HintGuide.new()
	add_child(guide)
	guide.setup(self)
	hint_ad = HintAd.new()
	add_child(hint_ad)
	hint_ad.setup()
	_bar = Ui.panel(self, Rect2(Ui.W * 0.5 - 70, Ui.H - 13, 140, 5), Color.WHITE, 3)
	if three_button_nav:
		_build_system_nav()
	_hud = Ui.panel(self, Rect2(14, 214, 8, 150), Color(0, 0, 0, 0.35), 4)
	Ui.panel(_hud, Rect2(0, 0, 8, 150), Color.WHITE, 4)
	_hud.modulate.a = 0.0
	_night = _veil(self)
	StoryClock.minute_changed.connect(_on_minute)
	StoryClock.charging_changed.connect(_on_charging)
	lock.sleep()
	if saved.is_empty():
		if CaseFile.current.passcode == "":
			locked = false
			lock.visible = false
			sound.silent = true
		director.start()
	else:
		_resume(saved["phone"])
	_update_screen_crack(0.0, _wants_light())
	_play_air()
	var autosave := AutoSave.new()
	autosave.os = self
	add_child(autosave)


## Story time waits during a call, a story card, an ad, and while the locked letter is on screen.
func _time_stands_still() -> bool:
	if phone_call.active() or ending.visible or hint_ad.visible or hands.covers() or paper.showing:
		return true
	return front == "mail" and not locked and not cards["mail"].view.pages.is_empty() and cards["mail"].view.pages.back().get_meta("letter", false)


func _reading_record() -> bool:
	if locked or switching or front.is_empty() or not cards.has(front):
		return false
	var pages: Array = cards[front].view.pages
	return not pages.is_empty() and (pages.back() is PhotoViewer or pages.back().get_meta("reading_record", false))


func sound_cue(id: String, caption := "", gain := -8.0) -> void:
	var cue := SoundCues.get_cue(id)
	sound.play(cue["sound_id"], gain)
	if id == "knock":
		# The three knocks are a story beat. Their spacing matches the audio impacts.
		sound.haptic("hap_threat_knock", [[48, 472, 0.82], [48, 472, 0.82], [58, 0, 0.9]])
	elif id == "room_knock":
		sound.haptic("hap_threat_knock", [[45, 475, 0.72], [55, 0, 0.8]])
	else:
		sound.haptic(cue["haptic"])
	var words := caption if not caption.is_empty() else GamePreferences.ui("soundCue." + id)
	var bottom := -1.0
	if locked and lock.stage == LockScreen.Stage.COVER and cue["source_direction"] != "system":
		bottom = minf(570.0, lock._list.position.y - 10.0)
	_cue_presenter.present(cue, words, bottom)


## Spoken story lines stay visible with environmental subtitles disabled.
func hear(text: String, seconds := 3.4) -> void:
	var direction := "cabin" if run is TaxiRun else "room"
	_cue_presenter.present({"cue_id": "spoken_line", "category": "speech", "source_direction": direction,
		"distance": "mid", "hold_ms": maxi(0, roundi(seconds * 1000.0)), "fade_ms": 500}, text)


## The phone leaves the player's hands: whatever they were doing stops, and the screen is open.
func taken() -> void:
	_release_press(false)
	_mode = Mode.IDLE
	_fingers.clear()
	shades.close_now()
	alert.visible = false
	_hide_banner()
	if switching:
		go_home()
	if locked:
		after_unlock = {}
		unlock()


## Notices pass in front of whatever the hands are doing, or go back behind it.
func banners_in_front(front_most: bool) -> void:
	if front_most != (_banner_layer.get_index() > hands.get_index()):
		move_child(_banner_layer, hands.get_index())


func _play_air() -> void:
	if run is TaxiRun:
		sound.set_air("taxi_roof_rain" if run.engine_off and not run.morning else "taxi_cabin_air" if not run.morning else "")
		return
	var air: Array = CaseFile.current.air
	sound.set_air("" if air.is_empty() else air[1 if run.morning else 0])


func _process(delta: float) -> void:
	if _mode != Mode.WAIT and not _stale.is_empty():
		_redraw_stale()
	StoryClock.running = not _time_stands_still()
	StoryClock.reading_slowly = _reading_record()
	var light := _wants_light()
	_update_screen_crack(delta, light)
	status.ink = Color.WHITE if light else Ui.INK
	status.show_clock = android_theme or (not (locked and lock.stage == LockScreen.Stage.COVER) and not shades.notice_open) or phone_call.visible
	var bar := Color(1, 1, 1, 0.92) if light else Color(0, 0, 0, 0.88)
	if _bar.self_modulate != bar:
		_bar.self_modulate = bar
	_bar.visible = not three_button_nav and not alert.visible and not ending.visible and not hands.covers()
	if android_theme:
		status.set_notice_states(run.unread_count() > 0, run.missed > 0, run.unread_mail() > 0)
	if _system_nav:
		_system_nav.visible = not _system_modal()
	status.visible = ending.visible or not hands.covers()
	if _driver_button != null:
		_driver_button.visible = not locked and front == "" and not switching and not driver_seat.visible and not shades.any_open() and not phone_call.visible and not ending.visible and not hands.covers()
	_wall.visible = home.visible or locked
	_place_leave()
	if _mode == Mode.WAIT and _from.y < 54.0 and _from.x < 130.0 and Time.get_ticks_msec() - _down_at > 550:
		_mode = Mode.DEAD
		_release_press(false)
		open_menu()


func _system_modal() -> bool:
	return alert.visible or ending.visible or hands.covers() or phone_call.visible or hint_ad.visible or paper.showing


func _build_system_nav() -> void:
	_system_nav = Ui.panel(self, Rect2(0, OsThemeManager.NAV_TOP, Ui.W, Ui.H - OsThemeManager.NAV_TOP), OsThemeManager.DARK)
	_system_nav.name = "SystemNavigation"
	var actions := [_system_back, _system_home, _system_recents]
	for i in actions.size():
		var key := Ui.touch(_system_nav, Rect2(i * 130, 0, 130, 33), actions[i], TouchArea.Feedback.SHADE)
		key.name = ["Back", "Home", "Recents"][i]
		key.draw.connect(_draw_system_key.bind(key, i))


func _draw_system_key(key: Control, index: int) -> void:
	var center := Vector2(65, 15)
	var ink := OsThemeManager.CONTAINER
	match index:
		0:
			key.draw_polyline(PackedVector2Array([center + Vector2(6, -7), center + Vector2(-5, 0), center + Vector2(6, 7), center + Vector2(6, -7)]), ink, 1.7, true)
		1:
			key.draw_circle(center, 7, ink, false, 1.7, true)
		2:
			var outline := Ui.box(Color.TRANSPARENT, 2)
			outline.border_color = ink
			outline.set_border_width_all(2)
			key.draw_style_box(outline, Rect2(center - Vector2(7, 7), Vector2(14, 14)))


func _system_back() -> void:
	if _system_modal():
		return
	if shades.on_screen():
		shades.close_now()
	elif locked:
		if lock.stage != LockScreen.Stage.COVER:
			lock.back()
	elif not switching and front != "" and cards[front].view.pages.size() > 1:
		cards[front].view.pop()
	else:
		go_home()


func _system_home() -> void:
	if _system_modal():
		return
	shades.close_now()
	if locked:
		if lock.stage == LockScreen.Stage.COVER:
			lock.ask_passcode({})
		else:
			lock.show_cover()
		return
	go_home()


func _system_recents() -> void:
	if _system_modal() or locked:
		return
	shades.close_now()
	_hide_banner()
	if switching:
		go_home()
	elif not recent.is_empty():
		_enter_switcher()


func _update_screen_crack(delta: float, dark_ui: bool) -> void:
	if not _screen_crack.enabled():
		return
	_glass_dark_for = maxf(0.0, _glass_dark_for - delta)
	_screen_crack.visible = not (hands.mode in ["bag", "evidence"] or paper.showing
		or ending.visible or alert.visible or hint_ad.visible or (driver_seat != null and driver_seat.visible))
	if hands.mode in ["off", "asleep"] or (locked and lock.asleep):
		_screen_crack.set_visual_mode("screen_off")
	elif dark_ui or hands.covers() or _glass_dark_for > 0.0:
		_screen_crack.set_visual_mode("dark_screen")
	else:
		_screen_crack.set_visual_mode("bright_app")


func pulse_screen_glint() -> void:
	if _screen_crack.enabled():
		_update_screen_crack(0.0, _wants_light())
		_screen_crack.pulse_glint()


func darken_screen_glass(seconds: float) -> void:
	_glass_dark_for = seconds


# --- System state -----------------------------------------------------------

func state() -> Dictionary:
	return {
		"locked": locked, "notices": notices, "brightness": brightness, "bluetooth": bluetooth_on,
		"silent": sound.silent, "volume": sound.volume, "wifi": status.wifi_on, "low_power": status.low_power,
	}


## Comes back to the home screen, or to the lock screen if the phone was left locked.
func _resume(saved: Dictionary) -> void:
	locked = saved["locked"] and CaseFile.current.passcode != ""
	notices = saved["notices"]
	bluetooth_on = saved["bluetooth"]
	sound.silent = saved["silent"]
	sound.volume = saved["volume"]
	status.wifi_on = saved["wifi"]
	status.low_power = saved["low_power"]
	set_brightness(saved["brightness"])
	home.refresh()
	lock.refresh()
	director.resume()
	if locked:
		director.after(0.8, lock.wake)
		return
	lock.visible = false
	director.unlocked()
	if saved.has("open"):
		director.after(0.7, open_app.bind("messages", {"thread": saved["open"]}))
	else:
		director.after(1.2, _settle_at_home)


func _settle_at_home() -> void:
	if not locked and front == "":
		director.stepped_away()


func unlock() -> void:
	locked = false
	sound.play("unlock", -10.0)
	sound.haptic("hap_tap_soft")
	lock.leave()
	notices = notices.filter(func(notice: Dictionary) -> bool: return notice["app"] != "phone")
	if front == "" and not after_unlock.has("app"):
		home.scale = Vector2.ONE
		home.modulate.a = 1.0
		_home_veil.color.a = 0.0
		home.arrive(LockScreen.SWING)
		_wall.scale = Vector2.ONE * 1.18
		create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).tween_property(_wall, "scale", Vector2.ONE, 0.85).set_delay(LockScreen.SWING)
	home.refresh()
	_warm_lists()
	director.unlocked()
	var what := after_unlock
	after_unlock = {}
	if what.has("app"):
		open_app(what["app"], what)
	else:
		_settle_at_home()
	pulse_screen_glint()


func lock_device() -> void:
	if locked or phone_call.active() or ending.visible:
		return
	sound.play("lock")
	_leave_switcher_now()
	shades.close_now()
	_hide_banner()
	locked = true
	lock.visible = true
	lock.sleep()


func side_button() -> void:
	if not locked:
		lock_device()
	elif lock.asleep:
		lock.wake()
	else:
		sound.play("lock")
		lock.sleep()


func start_morning() -> void:
	sound.stop_song()
	_play_air()
	_leave_switcher_now()
	for id in cards.keys():
		_drop_card(id)
	front = ""
	_windows.visible = false
	home.visible = true
	home.scale = Vector2.ONE
	_home_veil.color.a = 0.0
	home.refresh()
	locked = true
	lock.visible = true
	lock.sleep()
	director.after(1.6, func() -> void:
		sound.alert("receive")
		lock.wake())


func toggle_torch() -> bool:
	torch_on = not torch_on
	sound.play("key", -8.0)
	lock.refresh()
	refresh_app("camera")
	return torch_on


func toggle_silent() -> bool:
	sound.silent = not sound.silent
	var note := GamePreferences.ui("controlCenter.silentOn" if sound.silent else "controlCenter.silentOff")
	status.announce("bell_off" if sound.silent else "speaker", note, Color("ff6961") if sound.silent else Color.WHITE)
	if sound.silent:
		GamePreferences.vibrate(120)
	return sound.silent


func set_brightness(value: float) -> void:
	brightness = value
	_night.color.a = (1.0 - value) * 0.68


func nudge_volume(step: float) -> void:
	sound.volume = clampf(sound.volume + step, 0.0, 1.0)
	var fill := _hud.get_child(0) as Panel
	fill.size.y = 150.0 * sound.volume
	fill.position.y = 150.0 - fill.size.y
	_hud.modulate.a = 1.0
	var fade := create_tween()
	fade.tween_interval(1.2)
	fade.tween_property(_hud, "modulate:a", 0.0, 0.3)


func notify(notice: Dictionary) -> void:
	if not bool(notice.get("stall", false)) and not notice.has("product"):
		_stall_quiet = 0
		_stall_sent = ""
	notice["time"] = StoryClock.clock_text()
	notices = notices.filter(func(old: Dictionary) -> bool: return old.get("thread", "") != notice.get("thread", "-"))
	if bool(notice.get("stall", false)):
		notices = notices.filter(func(old: Dictionary) -> bool: return not old.get("stall", false))
	notices.push_front(notice)
	sound.alert("guide" if bool(notice.get("stall", false)) else "mail" if notice["app"] == "mail" else "receive")
	if locked:
		lock.refresh()
		if lock.asleep:
			lock.wake()
	else:
		_show_banner(notice)
	shades.refresh()


func clear_notices(app_id: String, thread := "") -> void:
	notices = notices.filter(func(notice: Dictionary) -> bool:
		return notice["app"] != app_id or (thread != "" and notice.get("thread", "") != thread))


## Removes a conversation's notification everywhere, including a banner still on screen.
func withdraw(tid: String) -> void:
	clear_notices("messages", tid)
	if _banner != null and is_instance_valid(_banner) and _banner.get_meta("thread", "") == tid:
		_hide_banner()
	if locked:
		lock.refresh()
	shades.refresh()
	home.refresh()


func is_reading(tid: String) -> bool:
	return not locked and front == "messages" and not switching and cards.has("messages") and cards["messages"].view.is_showing(tid)


func show_typing(tid: String, on: bool) -> void:
	if cards.has("messages"):
		cards["messages"].view.set_typing(tid, on)


## A page redrawn under a finger would lose the tap, so it waits for the finger to lift.
func refresh_app(app_id: String) -> void:
	if _mode == Mode.WAIT:
		_stale[app_id] = true
		return
	if cards.has(app_id) and cards[app_id].view.has_method("refresh"):
		cards[app_id].view.refresh()


func can_ring() -> bool:
	return not (ending.visible or alert.visible or phone_call.active() or hint_ad.visible or _mode != Mode.IDLE)


## Whether the clock is on screen with nothing covering it, so the guide can point there.
func can_guide() -> bool:
	if not can_ring() or not status.show_clock or shades.any_open():
		return false
	if _banner == null or not is_instance_valid(_banner):
		return true
	## The guide takes the place of a quiet reminder, never of a message from the story.
	if _banner.get_meta("stall", false):
		_hide_banner()
		return true
	return false


## The part of the screen where only the app's own first page is drawn, for the ad in a list. Empty while the app
## moves or anything of the phone lies over it.
func list_window(app_id: String) -> Rect2:
	if locked or lock.visible or switching or front != app_id or shades.on_screen() or guide.showing() or hands.holding() or hands.covers():
		return Rect2()
	if phone_call.visible or ending.visible or alert.visible or hint_ad.visible or _heard.get_child_count() > 0 or _cue_presenter.presenting() or _night.color.a > 0.0:
		return Rect2()
	if not cards[app_id].frame.is_equal_approx(AppCard.FULL) or cards[app_id].radius > 0.0:
		return Rect2()
	var top := 54.0
	for banner: Control in _banner_layer.get_children():
		top = maxf(top, banner.position.y + banner.size.y)
	return Rect2(0, top, Ui.W, (OsThemeManager.NAV_TOP if three_button_nav else Ui.H - 24.0) - top)


func ring(who: String, on_answer: Callable) -> void:
	shades.close()
	_hide_banner()
	if front != "" and cards.has(front) and cards[front].sealed:
		go_home()
	phone_call.answered.connect(on_answer, CONNECT_ONE_SHOT)
	phone_call.ringing(who)


## Keeps 사건 목록 above banners, the lock cover, the home screen, and a call.
func _place_leave() -> void:
	var on_call := phone_call.visible
	var on_lock := locked and lock.visible and lock.stage == LockScreen.Stage.COVER
	var on_home := not locked and front == "" and not switching and (driver_seat == null or not driver_seat.visible)
	_leave.visible = not hands.holding() and not paper.showing and not alert.visible and not ending.visible and not hint_ad.visible and not guide.showing() and (on_call or on_lock or on_home)
	if android_theme and shades.on_screen():
		_leave.hide()
	if not _leave.visible:
		return
	_leave.position = Vector2(Ui.W - 122, 52) if on_home and not on_call else Vector2(14, 56)
	move_child(_leave, get_child_count() - 1)


func call_out(who: String, label := "", result := "no_answer", person_id := "") -> void:
	if phone_call.active():
		phone_call.show_interactive()
		return
	if label == "":
		run.log_call(who, "outgoing", person_id)
		result = run.dial_answer(person_id, result)["result"]
	phone_call.closed.connect(func() -> void: director.after(1.6, director.call_unanswered.bind(person_id)), CONNECT_ONE_SHOT)
	phone_call.dial(who, label, result, person_id)
	refresh_app("phone")


func open_menu() -> void:
	sound.key()
	if not _hint_is_free():
		Ads.warm()
	var lines := run.clue_lines()
	var body := GamePreferences.ui("controlCenter.noProof") if lines.is_empty() else (GamePreferences.ui("controlCenter.proof") + "\n") + " · ".join(lines)
	var choices := [
		[GamePreferences.ui("controlCenter.openHints"), _show_hint, "" if _hint_is_free() else "ad_play"],
		[GamePreferences.ui("common.help"), func() -> void: alert.present(GamePreferences.ui("common.help"), GamePreferences.ui("controlCenter.guide"), [[GamePreferences.ui("common.confirm"), Callable()]])],
		[GamePreferences.ui("ending.caseListButton"), put_down],
		[GamePreferences.ui("common.restart"), ask_restart],
		["닫기", Callable()],
	]
	if not run.facts().is_empty():
		body = ""
		choices.insert(1, [GamePreferences.ui("controlCenter.tabFacts"), ending.open_facts])
	if EndingRecord.can_rewind():
		choices.insert(1, [GamePreferences.ui("ending.caseBoardButton"), ending.open_record])
	alert.present(GamePreferences.ui("controlCenter.menu"), body, choices)


func _show_hint() -> void:
	if _hint_is_free():
		_open_hint()
	else:
		hint_ad.present(_open_hint)


## One ad opens one hint, both its first push and the rest. Reading it again is free,
## and so is a note that only says to wait or that the case is over.
func _hint_is_free() -> bool:
	return run.is_over() or (not locked and not run.call_handled) or _hint_seen == run.hint_key(not locked)


func _open_hint() -> void:
	_hint_seen = run.hint_key(not locked)
	Analytics.track("hint_open", CaseFile.current.id)
	var nudge: String = "" if locked else run.nudge()
	if nudge == "":
		_show_full_hint()
	else:
		alert.present(GamePreferences.ui("controlCenter.tabHints"), nudge, [[GamePreferences.ui("controlCenter.hintRevealTier2"), _show_full_hint], [GamePreferences.ui("common.confirm"), Callable()]])


func _show_full_hint() -> void:
	alert.present(GamePreferences.ui("controlCenter.tabHints"), run.hint(not locked), [[GamePreferences.ui("common.confirm"), Callable()]])


## Corner mark on a four-digit pad. The code is shown only after the ad finishes.
func passcode_ad(parent: Control, dark: bool, top: float, code: String) -> void:
	Ads.warm()
	var spot := Rect2(Ui.W - 56, top, 44, 32)
	var button := Ui.touch(parent, spot, func() -> void:
		hint_ad.present(func() -> void:
			Analytics.track("passcode_reveal", CaseFile.current.id)
			alert.present("암호", code, [[GamePreferences.ui("common.confirm"), Callable()]]), "광고를 끝까지 보면\n암호를 알려 줍니다"))
	var face := Ui.panel(button, Rect2(0, 0, spot.size.x, spot.size.y), Color(1, 1, 1, 0.16) if dark else Color(0, 0, 0, 0.08), 8)
	Ui.label(face, "AD", Rect2(0, 0, spot.size.x, spot.size.y), 13, Color.WHITE if dark else Ui.INK, 700, HORIZONTAL_ALIGNMENT_CENTER)


## After a quiet stretch, the phone points at the record that is holding the night still.
func _watch_stall() -> void:
	## A locked phone still needs the reminder. notify() wakes the lock screen and leaves the notice there.
	var blocked := ending.visible or phone_call.visible or alert.visible or hint_ad.visible
	var hint: Dictionary = run.quiet_hint()
	## An unread message used to hold the quiet timer at zero, so a phone left alone
	## never raised the reminder. The reminder itself waits until the story has gone quiet.
	if run.unread_count() > 0:
		hint = run.stall_note("messages", "읽지 않은 문자가 있어요. 열어서 확인하세요.")
	var key := str(hint.get("body", ""))
	## A missing record can be pointed out while the next contact is still on the way.
	## A reply or a question waits until the story itself has gone quiet.
	var hold := bool(hint.get("wait", false)) and director.story_waiting()
	if blocked or key == "" or hold:
		_stall_quiet = 0
		if key == "" or key != _stall_sent:
			_stall_sent = ""
		return
	if key == _stall_sent and _stall_notice_up(key):
		return
	_stall_quiet += 1
	if _stall_quiet < 5:
		return
	_stall_quiet = 0
	_stall_sent = key
	hint["stall"] = true
	Analytics.track("stall_hint", CaseFile.current.id)
	notify(hint)


func _stall_notice_up(body: String) -> bool:
	for notice in notices:
		if str(notice.get("body", "")) == body:
			return true
	return false


func _on_minute(_hour: int, _minute: int) -> void:
	if director.is_coming(director._show_card):
		return
	## While an ending is happening nobody else writes. Only a name still owed is worth a reminder.
	if run.scene != "":
		if run.hands == "" and run.scene_waits():
			_watch_stall()
		return
	director.minute_passed()
	_watch_stall()
	_watch_battery()


## Nothing covers the answer that decides the ending.
func _choosing() -> bool:
	return front == "messages" and cards["messages"].view.deciding()


## Each step is told once, and again only after the phone has been charged past it.
func _watch_battery() -> void:
	var left := StoryClock.battery
	if StoryClock.charging() or left > LOW_STEPS[0]:
		run.low_told = 100
		return
	var step: int = LOW_STEPS.filter(func(mark: int) -> bool: return left <= mark).back()
	if step >= run.low_told or locked or not can_ring() or _choosing():
		return
	run.low_told = step
	if step == LOW_STEPS[0] and status.low_power:
		return
	sound.alert("low")
	sound.haptic("hap_alarm_flutter")
	var buttons := [["닫기", Callable()]]
	if step < LOW_STEPS[0] and CaseFile.current.cable != "":
		buttons.push_front([CaseFile.current.cable, func() -> void: StoryClock.cable = true])
	elif not status.low_power:
		buttons.push_front(["저전력 모드", func() -> void:
			status.low_power = true
			status.queue_redraw()])
	alert.present("배터리 부족", "배터리 잔량이 %d%%입니다." % left + ("" if step == LOW_STEPS[0] else "\n곧 전원이 꺼집니다."), buttons)


func _on_charging(on: bool) -> void:
	home.refresh()
	refresh_app("settings")
	if not on:
		return
	sound.play("charge", -8.0)
	sound.haptic("hap_tap_soft")
	ChargePop.show_on(_heard)
	director.plugged_in()


func _wants_light() -> bool:
	if ending.visible or phone_call.visible or shades.any_open():
		return true
	if driver_seat != null and driver_seat.visible:
		return driver_seat.is_dark()
	if locked:
		return lock.light_text()
	if front == "" or switching or _mode == Mode.HOME:
		return true
	return cards[front].view.is_dark()


# --- App windows ------------------------------------------------------------

class Deck:
	extends TouchArea
	signal slid(step: float)
	signal dropped(speed: float)

	func drag(_total: Vector2, step: Vector2) -> void:
		slid.emit(step.x)

	func drag_end(_total: Vector2, velocity: Vector2) -> void:
		dropped.emit(velocity.x)


func open_driver() -> void:
	if driver_seat == null or locked or switching or shades.any_open() or not can_ring() or hands.covers():
		return
	_hide_banner()
	driver_seat.opened({})


func open_app(app_id: String, what := {}) -> void:
	if driver_seat != null:
		driver_seat.hide()
	## The game's own reminder points at a conversation without being one of its messages.
	if what.has("at"):
		notices = notices.filter(func(notice: Dictionary) -> bool: return not notice.get("stall", false))
		what = {"thread": what["at"]}
	if locked:
		lock.ask_passcode({"app": app_id}.merged(what))
		return
	if run is DormRun and what.get("record") == "watch_finder":
		run.finder_notice_read = true
	if shades.any_open():
		shades.close()
	clear_notices(app_id, what.get("thread", ""))
	_warm_lists(app_id)
	if front == app_id and not switching:
		cards[app_id].view.opened(what)
		return
	var previous := front
	var fresh := not cards.has(app_id)
	if fresh:
		var app: AppView = (POCKET_VIEW if app_id in POCKET_APPS else APPS[app_id]).new()
		app.kind = app_id
		cards[app_id] = AppCard.make(_windows, app_id, app, self)
		cards[app_id].tapped.connect(_card_tapped.bind(app_id))
		cards[app_id].tapped_at.connect(func(pos: Vector2) -> void:
			if pos.x < 0.0:
				_lay_cards(true))
		cards[app_id].thrown.connect(_throw_card.bind(app_id))
	var card: AppCard = cards[app_id]
	_leave_switcher_now()
	if previous != "" and previous != app_id:
		cards[previous].view.left()
	_windows.visible = true
	_windows.move_child(card, -1)
	front = app_id
	recent.erase(app_id)
	recent.push_front(app_id)
	card.visible = true
	card.sealed = false
	var start := home.icon_frame(app_id) if previous == "" else Rect2()
	if start.size.x < 1.0:
		start = Rect2(Ui.W * 0.5 - 60, Ui.H * 0.5 - 130, 120, 260)
	card.frame = start
	card.radius = 30.0 if android_theme else 14.0
	card.icon_mix = 1.0 if start.size.x < 100.0 else 0.0
	home.hide_icon(app_id)
	card.fly(AppCard.FULL, 54.0, 0.0, 0.46, func() -> void:
		card.radius = 0.0
		for id in cards:
			cards[id].visible = id == front
		home.hide_icon()
		home.visible = front == "")
	_move_home(0.88, 0.5, 0.46)
	card.view.opened(what)
	home.refresh()


func _warm_lists(app_id := "") -> void:
	if AdSlot.enabled_for(CaseFile.current.id):
		Ads.warm_lists(app_id)


func go_home() -> void:
	if front == "" and not switching:
		if home.pan.page() != 0:
			home.pan.glide_to(0.0)
		return
	var app_id := front
	_leave_switcher_now()
	front = ""
	home.visible = true
	home.refresh()
	_move_home(1.0, 1.0, 0.5)
	if app_id == "":
		_windows.visible = false
		return
	var card: AppCard = cards[app_id]
	card.view.left()
	card.sealed = true
	var goal := home.icon_frame(app_id)
	var radius := 30.0 if android_theme else 14.0
	var mix := 1.0
	if goal.size.x < 1.0:
		goal = Rect2(Ui.W * 0.5 - 20, Ui.H * 0.5, 40, 86)
		mix = 0.0
	else:
		home.hide_icon(app_id)
	card.fly(goal, radius, mix, 0.44, func() -> void:
		card.visible = false
		card.modulate.a = 1.0
		home.hide_icon()
		if front == "" and not switching:
			_windows.visible = false)
	if mix < 0.5:
		card.fade_out()
	director.stepped_away()


func close_banner_and_open(notice: Dictionary) -> void:
	_hide_banner()
	open_app(notice["app"], notice)


func _move_home(zoom: float, bright: float, seconds: float) -> void:
	if _home_motion:
		_home_motion.kill()
	_home_motion = create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_home_motion.tween_property(home, "scale", Vector2.ONE * zoom, seconds)
	_home_motion.tween_property(home, "modulate:a", 1.0, seconds * 0.5)
	_home_motion.tween_property(_home_veil, "color:a", 1.0 - bright, seconds)


func _enter_switcher() -> void:
	switching = true
	home.hide_icon()
	_switch_at = 0.0
	home.visible = true
	_windows.visible = true
	_windows.claims = TouchArea.Claims.HORIZONTAL
	for id in recent:
		var card: AppCard = cards[id]
		card.visible = true
		card.sealed = true
		card.claims = TouchArea.Claims.VERTICAL
		if id != front:
			card.icon_mix = 0.0
			card.frame = _card_frame(recent.find(id) + 1)
			card.radius = 36.0
	_lay_cards(true)
	_move_home(0.86, 0.45, 0.4)


func _leave_switcher_now() -> void:
	switching = false
	_windows.claims = TouchArea.Claims.NONE
	_windows_hint.text = ""
	for id in cards:
		var card: AppCard = cards[id]
		card.claims = TouchArea.Claims.NONE
		card.sealed = false
		if id != front:
			card.visible = false


func _card_frame(index: float) -> Rect2:
	var extent := Vector2(Ui.W, Ui.H) * CARD_SCALE
	return Rect2(Vector2((Ui.W - extent.x) * 0.5 - (index - _switch_at) * CARD_STEP, (Ui.H - extent.y) * 0.5), extent)


func _lay_cards(animated: bool) -> void:
	_windows_hint.text = "최근에 연 앱 없음" if recent.is_empty() else ""
	for i in recent.size():
		var card: AppCard = cards[recent[i]]
		if animated:
			card.fly(_card_frame(i), 36.0, 0.0, 0.4)
		else:
			card.hold()
			card.frame = _card_frame(i)
			card.radius = 36.0


func _card_tapped(app_id: String) -> void:
	if not switching:
		return
	var card: AppCard = cards[app_id]
	var changed := front != app_id
	if changed and front != "":
		cards[front].view.left()
	front = app_id
	recent.erase(app_id)
	recent.push_front(app_id)
	_windows.move_child(card, -1)
	switching = false
	_windows.claims = TouchArea.Claims.NONE
	card.sealed = false
	card.claims = TouchArea.Claims.NONE
	card.fly(AppCard.FULL, 54.0, 0.0, 0.42, func() -> void:
		card.radius = 0.0
		_leave_switcher_now()
		home.visible = front == "")
	if changed:
		card.view.opened({})


func _throw_card(app_id: String) -> void:
	var card: AppCard = cards[app_id]
	if front == app_id:
		card.view.left()
		front = ""
	recent.erase(app_id)
	card.fly(Rect2(card.frame.position - Vector2(0, Ui.H), card.frame.size), 36.0, 0.0, 0.32, func() -> void: _drop_card(app_id))
	_switch_at = clampf(_switch_at, 0.0, maxf(recent.size() - 1.0, 0.0))
	_lay_cards(true)
	if recent.is_empty():
		director.after(0.5, func() -> void:
			if switching:
				go_home())


func _drop_card(app_id: String) -> void:
	if cards.has(app_id):
		cards[app_id].queue_free()
		cards.erase(app_id)
	recent.erase(app_id)


# --- Banner -----------------------------------------------------------------

class Banner:
	extends TouchArea
	signal flicked

	func drag(total: Vector2, _step: Vector2) -> void:
		position.y = 54.0 + (total.y if total.y < 0.0 else total.y * 0.15)

	func drag_end(total: Vector2, velocity: Vector2) -> void:
		if total.y < -14.0 or velocity.y < -200.0:
			flicked.emit()


func _show_banner(notice: Dictionary) -> void:
	if driver_seat != null and driver_seat.visible:
		return
	if guide.showing():
		## A reminder is already in the notification list, and the guide says more.
		if bool(notice.get("stall", false)):
			return
		guide.hide_guide()
	Ui.clear(_banner_layer)
	var width := Ui.W - 20.0
	var tall := NoticeList.height(notice, width)
	var holder := Banner.new()
	holder.claims = TouchArea.Claims.VERTICAL
	holder.feedback = TouchArea.Feedback.NONE
	_banner_layer.add_child(holder)
	holder.position = Vector2(10, -tall - 10.0)
	holder.size = Vector2(width, tall)
	var shown := notice.duplicate()
	shown["time"] = "지금"
	NoticeList.card(holder, shown, Rect2(0, 0, width, tall), func() -> void: close_banner_and_open(notice), Color(0.15, 0.16, 0.2, 0.97))
	holder.flicked.connect(_hide_banner)
	holder.set_meta("thread", notice.get("thread", ""))
	holder.set_meta("stall", notice.get("stall", false))
	_banner = holder
	if _banner_motion:
		_banner_motion.kill()
	_banner_motion = create_tween()
	_banner_motion.tween_property(holder, "position:y", 54.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	## A reminder for a phone left alone stays up. A story banner still leaves on its own.
	if not bool(notice.get("stall", false)):
		_banner_motion.tween_interval(4.6)
		_banner_motion.tween_callback(_hide_banner)


func has_banner() -> bool:
	return _banner != null and is_instance_valid(_banner)


func _hide_banner() -> void:
	if _banner == null or not is_instance_valid(_banner):
		return
	if _banner_motion:
		_banner_motion.kill()
	var gone := _banner
	_banner = null
	gone.tappable = false
	_banner_motion = create_tween()
	_banner_motion.tween_property(gone, "position:y", -gone.size.y - 14.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_banner_motion.tween_callback(gone.queue_free)


# --- Touch routing ----------------------------------------------------------

func _input(event: InputEvent) -> void:
	if hands.holding() and not ending.visible:
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch:
		_finger(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag:
		_finger_moved(event.index, event.position)
	elif event is InputEventMagnifyGesture:
		_magnify(event.position, event.factor)
	elif event is InputEventMouseButton:
		var local := _local(event.position)
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and Rect2(Vector2.ZERO, size).has_point(local):
				_stall_quiet = 0
				_down(event.position)
				get_viewport().set_input_as_handled()
			elif not event.pressed and _mode != Mode.IDLE:
				_up()
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var way := -1.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0
			if event.ctrl_pressed:
				_magnify(event.position, 1.0 - way * 0.08)
				return
			_wheel(event.position, way * 46.0 * maxf(event.factor, 0.2))
	elif event is InputEventPanGesture:
		_wheel(event.position, event.delta.y * 24.0)
	elif event is InputEventMouseMotion and _mode != Mode.IDLE:
		_move(event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		_stall_quiet = 0
		_key(event)


## A finger that was down when the game lost the screen never reports going up.
func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_fingers.clear()
		_release_press(false)
		if _mode == Mode.WAIT:
			_mode = Mode.IDLE
		if _mode == Mode.PINCH:
			_pinch_stop()


## The first finger also arrives as the mouse and drives everything else. A second one on something that can be
## pinched takes the gesture over until every finger is up.
func _finger(index: int, pos: Vector2, down: bool) -> void:
	if down:
		_fingers[index] = pos
		if _mode == Mode.PINCH:
			_pinch_from = _pinch_now()
		elif _fingers.size() == 2:
			_pinch_start()
		return
	_fingers.erase(index)
	if _mode != Mode.PINCH:
		return
	if _fingers.is_empty():
		_pinch_stop()
	else:
		_pinch_from = _pinch_now()


func _finger_moved(index: int, pos: Vector2) -> void:
	if not _fingers.has(index):
		return
	_fingers[index] = pos
	if _mode != Mode.PINCH or not is_instance_valid(_area):
		return
	var now := _pinch_now()
	var inward := _area.get_global_transform().affine_inverse()
	_area.pinch_move(inward * Vector2(now.x, now.y), inward * Vector2(_pinch_from.x, _pinch_from.y), now.z / _pinch_from.z if _fingers.size() > 1 else 1.0)
	_pinch_from = now


## The middle of the first two fingers and the distance between them.
func _pinch_now() -> Vector3:
	var spots := _fingers.values()
	if spots.size() < 2:
		return Vector3(spots[0].x, spots[0].y, 1.0)
	var middle: Vector2 = (spots[0] + spots[1]) * 0.5
	return Vector3(middle.x, middle.y, maxf(spots[0].distance_to(spots[1]), 12.0))


func _pinch_target(pos: Vector2) -> TouchArea:
	for area in TouchArea.chain_at(self, pos):
		if area.pinchable:
			return area
	return null


func _pinch_start() -> void:
	if not _mode in [Mode.IDLE, Mode.WAIT, Mode.AREA, Mode.DEAD]:
		return
	var now := _pinch_now()
	var target := _pinch_target(Vector2(now.x, now.y))
	if target == null:
		return
	_release_press(false)
	if _mode == Mode.AREA and is_instance_valid(_area):
		_area.drag_end(Vector2.ZERO, Vector2.ZERO)
	_mode = Mode.PINCH
	_area = target
	_pinch_from = now
	target.pinch_begin()


func _pinch_stop() -> void:
	_mode = Mode.IDLE
	if is_instance_valid(_area):
		_area.pinch_end()
	_area = null
	_chain.clear()


## A trackpad pinch, or the wheel with Ctrl held, on a computer.
func _magnify(pos: Vector2, factor: float) -> void:
	if _mode != Mode.IDLE:
		return
	var target := _pinch_target(pos)
	if target == null:
		return
	var spot := target.get_global_transform().affine_inverse() * pos
	if _magnified != target:
		_magnified = target
		target.pinch_begin()
	target.pinch_move(spot, spot, factor)
	_magnify_turn += 1
	var turn := _magnify_turn
	await get_tree().create_timer(0.16).timeout
	if turn == _magnify_turn:
		_magnified = null
		if is_instance_valid(target):
			target.pinch_end()


func _local(pos: Vector2) -> Vector2:
	return get_global_transform().affine_inverse() * pos


func _key(event: InputEventKey) -> void:
	if event.keycode == KEY_ESCAPE:
		if alert.visible or ending.visible or phone_call.visible:
			return
		if shades.any_open():
			shades.close()
		elif locked and lock.stage != LockScreen.Stage.COVER:
			lock.back()
		elif not locked:
			go_home()
		return
	var pad := _active_pad()
	if pad == null:
		return
	if event.keycode == KEY_BACKSPACE:
		pad.erase()
	elif event.unicode >= 48 and event.unicode <= 57:
		pad.enter(char(event.unicode))


func _active_pad() -> LockPad:
	if alert.visible or ending.visible or phone_call.visible:
		return null
	if locked:
		return lock.pad if lock.stage == LockScreen.Stage.PASSCODE else null
	if front != "" and not cards[front].view.pages.is_empty():
		var page: TouchArea = cards[front].view.pages.back()
		return page.get_meta("pad") if page.has_meta("pad") else null
	return null


func _wheel(pos: Vector2, amount: float) -> void:
	for area in TouchArea.chain_at(self, pos):
		if area is Pan and not (area as Pan).horizontal:
			(area as Pan).wheel(amount)
			return


func _down(global_pos: Vector2) -> void:
	if _mode != Mode.IDLE:
		return
	_mode = Mode.WAIT
	_from = _local(global_pos)
	_at = _from
	_speed = Vector2.ZERO
	_down_at = Time.get_ticks_msec()
	_moved_at = Time.get_ticks_usec()
	_trail = [Vector3(_from.x, _from.y, 0.0)]
	_chain = TouchArea.chain_at(self, global_pos)
	_pressed = null
	for area in _chain:
		if area is Pan:
			area.press(_from)
		elif area.tappable and _pressed == null:
			_pressed = area
			area.press(_from)
			if area.commits_on_press:
				area.commit(area.get_global_transform().affine_inverse() * global_pos)


func _move(global_pos: Vector2) -> void:
	var pos := _local(global_pos)
	var step := pos - _at
	_moved_at = Time.get_ticks_usec()
	_track(pos)
	_at = pos
	var total := pos - _from
	if _mode == Mode.WAIT:
		if total.length() < SLOP:
			return
		if _pressed != null and is_instance_valid(_pressed) and _pressed.commits_on_press:
			return
		_claim(total)
		step = total
	match _mode:
		Mode.AREA:
			if is_instance_valid(_area):
				_area.drag(total, step)
		Mode.HOME:
			_home_follow(total)
		Mode.SHADE:
			shades.pull(_shade_control, total.y)
		Mode.SHADE_UP:
			shades.push_up(-total.y)
		Mode.UNLOCK:
			lock.lift(-total.y)
		Mode.BACK:
			cards[front].view.swipe_back(total.x)


## Speed over the last tenth of a second, so one late frame cannot hide a flick.
func _track(pos: Vector2) -> void:
	var now := Time.get_ticks_msec() - _down_at
	if _trail.size() > 1 and now - _trail.back().z < 8.0:
		_trail.pop_back()
	_trail.append(Vector3(pos.x, pos.y, now))
	while _trail.size() > 2 and now - _trail[0].z > 100.0:
		_trail.pop_front()
	var first := _trail[0]
	_speed = (pos - Vector2(first.x, first.y)) / maxf((now - first.z) / 1000.0, 0.008)


func _claim(total: Vector2) -> void:
	_release_press(false)
	_mode = Mode.DEAD
	var upright := absf(total.y) > absf(total.x)
	var modal := phone_call.visible or ending.visible or alert.visible or hint_ad.visible
	if driver_seat != null and driver_seat.visible and not modal:
		if _from.y > Ui.H - HOME_EDGE and total.y < 0.0 and upright:
			_mode = Mode.DRIVER
			return
		for area in _chain:
			if is_instance_valid(area) and area.wants(total):
				_area = area
				_mode = Mode.AREA
				area.drag_begin(_from)
				return
		return
	if not modal:
		if _from.y > Ui.H - HOME_EDGE and total.y < 0.0 and upright:
			_mode = _home_mode()
			return
		if _from.y < 46.0 and total.y > 0.0 and upright and not shades.any_open():
			_shade_control = _from.x > Ui.W * 0.6
			_mode = Mode.SHADE
			return
		if not locked and front != "" and not switching and _from.x < 26.0 and total.x > 0.0 and not upright and cards[front].view.pages.size() > 1:
			_mode = Mode.BACK
			return
	if not modal and driver_seat != null and not locked and not switching and not shades.any_open() and _from.x < 26.0 and total.x > 0.0 and not upright:
		_mode = Mode.DRIVER
		return
	for area in _chain:
		if is_instance_valid(area) and area.wants(total):
			_area = area
			_mode = Mode.AREA
			area.drag_begin(_from)
			return
	if modal:
		return
	if shades.any_open() and total.y < 0.0 and upright:
		_mode = Mode.SHADE_UP
	elif locked and lock.stage == LockScreen.Stage.COVER and total.y < 0.0 and upright:
		_mode = Mode.UNLOCK


func _home_mode() -> Mode:
	if shades.any_open():
		return Mode.SHADE_UP
	if locked:
		return Mode.UNLOCK if lock.stage == LockScreen.Stage.COVER else Mode.HOME
	if front != "" and not switching:
		home.visible = true
		home.hide_icon(front)
		cards[front].hold()
		cards[front].sealed = true
	return Mode.HOME


func _home_follow(total: Vector2) -> void:
	if locked or switching or front == "":
		return
	var rise := maxf(-total.y, 0.0)
	var zoom := lerpf(1.0, 0.42, 1.0 - exp(-rise / 420.0))
	var extent := Vector2(Ui.W, Ui.H) * zoom
	var card: AppCard = cards[front]
	card.radius = lerpf(54.0, 36.0, clampf(rise / 260.0, 0.0, 1.0))
	card.frame = Rect2(Vector2((Ui.W - extent.x) * 0.5 + total.x * 0.55, Ui.H - extent.y - rise * 0.62), extent)
	var near := clampf(rise / 420.0, 0.0, 1.0)
	home.scale = Vector2.ONE * lerpf(0.88, 0.95, near)
	_home_veil.color.a = lerpf(0.5, 0.3, near)


func _up() -> void:
	if _mode == Mode.PINCH:
		return
	var mode := _mode
	var total := _at - _from
	_mode = Mode.IDLE
	if Time.get_ticks_usec() - _moved_at > 120000 + int(get_process_delta_time() * 1500000.0):
		_speed = Vector2.ZERO
	match mode:
		Mode.WAIT:
			_release_press(true)
		Mode.AREA:
			if is_instance_valid(_area):
				_area.drag_end(total, _speed)
		Mode.HOME:
			_home_release(total)
		Mode.SHADE:
			shades.pull_end(_shade_control, total.y, _speed.y)
		Mode.SHADE_UP:
			shades.push_up_end(-total.y, _speed.y)
		Mode.UNLOCK:
			lock.lift_end(-total.y, _speed.y)
		Mode.BACK:
			cards[front].view.swipe_back_end(total.x, _speed.x)
		Mode.DRIVER:
			if driver_seat.visible:
				driver_seat.hide()
			elif total.x >= 55.0:
				open_driver()
	_area = null
	_chain.clear()
	_redraw_stale()


func _redraw_stale() -> void:
	var waiting := _stale.keys()
	_stale.clear()
	for app_id: String in waiting:
		refresh_app(app_id)


func _home_release(total: Vector2) -> void:
	var rise := -total.y
	if locked:
		if rise > 50.0:
			lock.back()
		return
	if front == "" or switching:
		if rise > 40.0:
			go_home()
		return
	if rise > 120.0 and _speed.length() < 240.0:
		_enter_switcher()
	elif rise > 55.0 or _speed.y < -300.0:
		go_home()
	else:
		var card: AppCard = cards[front]
		card.sealed = false
		card.fly(AppCard.FULL, 54.0, 0.0, 0.3, func() -> void:
			card.radius = 0.0
			home.hide_icon()
			home.visible = front == "")


func _release_press(fire: bool) -> void:
	if _pressed == null or not is_instance_valid(_pressed):
		_pressed = null
		return
	var area := _pressed
	_pressed = null
	if fire:
		area.tap(area.get_global_transform().affine_inverse() * (get_global_transform() * _at))
	else:
		area.cancel()


func _veil(parent: Node) -> ColorRect:
	var node := ColorRect.new()
	node.color = Color(0, 0, 0, 0)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	node.size = Vector2(Ui.W, Ui.H)
	return node
