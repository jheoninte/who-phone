extends Node
## Plays a rewarded Google AdMob ad when the iOS ad plugin is in the build.
## Consent is checked at launch. The first tap on an ad asks for consent where it is required,
## then for permission to track, and only after both are answered does a rewarded ad load.
## The ads inside lists load quietly where no consent is waiting. They never open a question of their own, and
## until the player allows tracking iOS gives them no advertising identifier.

signal changed

enum Result { WATCHED, LEFT, NONE }

const MOBILE := "PoingGodotAdMob"
const REWARDED := "PoingGodotAdMobRewardedAd"
const CONSENT := "PoingGodotAdMobConsentInformation"
const FORMS := "PoingGodotAdMobUserMessagingPlatform"
## From addons/admob_ios/native_cell.patch. A plugin built without it has no ads in lists.
const CELLS := "PoingGodotAdMobNativeCell"
## Google's own test unit. It always answers and never earns.
const TEST_UNIT := "ca-app-pub-3940256099942544/1712485313"
const UNIT_SETTING := "ads/ios/rewarded_unit"
const LIST_TEST_UNIT := "ca-app-pub-3940256099942544/3986624511"
const LIST_SETTING := "ads/ios/native_unit"
## The apps with an ad in their list.
const LISTS := ["mail", "news"]
## After a list ad could not be had, the network is left alone for a while.
const RETRY_MSEC := 60 * 1000
const REQUEST := {"mediation_extras": {}, "extras": {}, "google_request_agent": "Godot-PoingStudios"}
const REQUIRED := 2
const PATIENCE := 10.0
## A loaded ad expires after an hour.
const FRESH_MSEC := 55 * 60 * 1000

var _mobile: Object
var _rewarded: Object
var _consent: Object
var _forms: Object
var _answer: Callable
var _consent_checked := false
var _form_done := false
var _form_open := false
var _tracking_open := false
var _tracking_done := false
var _started := false
var _loading := -1
var _ready_ad := -1
var _ready_at := 0
var _showing := -1
var _earned := false
## Every wait gets a number, so an old timer cannot end a newer request.
var _wait := 0
var _cells: Object
## By app: when the list ad was loaded, asked for, or refused, and which slot shows it.
var _list_ready := {}
var _list_asked := {}
var _list_refused := {}
var _list_owner := {}


func _ready() -> void:
	for plugin in [MOBILE, REWARDED, CONSENT, FORMS]:
		if not Engine.has_singleton(plugin):
			return
	attach(Engine.get_singleton(MOBILE), Engine.get_singleton(REWARDED), Engine.get_singleton(CONSENT), Engine.get_singleton(FORMS), Engine.get_singleton(CELLS) if Engine.has_singleton(CELLS) else null)


## The SDK may answer from its own thread, so every signal waits for the main one.
func attach(mobile: Object, rewarded: Object, consent: Object, forms: Object, cells: Object = null) -> void:
	_mobile = mobile
	_rewarded = rewarded
	_consent = consent
	_forms = forms
	_cells = cells
	_mobile.on_tracking_answered.connect(_on_tracking_answered.unbind(1), CONNECT_DEFERRED)
	_consent.on_consent_info_updated_success.connect(_on_consent_checked, CONNECT_DEFERRED)
	_consent.on_consent_info_updated_failure.connect(_on_consent_checked.unbind(1), CONNECT_DEFERRED)
	_forms.on_consent_form_load_success_listener.connect(_on_form_loaded, CONNECT_DEFERRED)
	_forms.on_consent_form_load_failure_listener.connect(_on_form_closed.unbind(1), CONNECT_DEFERRED)
	_forms.on_consent_form_dismissed.connect(_on_form_closed.unbind(2), CONNECT_DEFERRED)
	_forms.on_privacy_options_form_dismissed_listener.connect(_on_options_closed.unbind(1), CONNECT_DEFERRED)
	_rewarded.on_rewarded_ad_loaded.connect(_on_loaded, CONNECT_DEFERRED)
	_rewarded.on_rewarded_ad_failed_to_load.connect(_on_load_failed.unbind(1), CONNECT_DEFERRED)
	_rewarded.on_rewarded_ad_user_earned_reward.connect(_on_earned.unbind(1), CONNECT_DEFERRED)
	_rewarded.on_rewarded_ad_dismissed_full_screen_content.connect(_on_dismissed, CONNECT_DEFERRED)
	_rewarded.on_rewarded_ad_failed_to_show_full_screen_content.connect(_on_show_failed.unbind(1), CONNECT_DEFERRED)
	if _cells:
		_cells.on_native_cell_loaded.connect(_on_list_loaded, CONNECT_DEFERRED)
		_cells.on_native_cell_failed_to_load.connect(_on_list_failed.unbind(1), CONNECT_DEFERRED)
	_check_consent()


## True where only a real ad may play. Other builds keep the stand-in countdown.
func real() -> bool:
	return _rewarded != null or OS.get_name() == "iOS"


static func unit() -> String:
	var own := str(ProjectSettings.get_setting(UNIT_SETTING, ""))
	return TEST_UNIT if own == "" or OS.is_debug_build() else own


## Gets an ad ready while the player looks at a screen that offers one.
func warm() -> void:
	if _rewarded != null and _consent_checked and _consent.can_request_ads() and _tracking_answered():
		_load()


## Calls answer once with a Result, unless cancel() comes first.
func watch(answer: Callable) -> void:
	_answer = answer
	_earned = false
	if _rewarded == null:
		_finish(Result.NONE)
		return
	if not _consent_checked:
		_check_consent()
	_start_waiting()
	_step()


func cancel() -> void:
	_answer = Callable()
	_wait += 1


func needs_privacy_options() -> bool:
	return _consent != null and _consent.get_privacy_options_requirement_status() == REQUIRED


func show_privacy_options() -> void:
	if needs_privacy_options():
		_forms.show_privacy_options_form()


func _check_consent() -> void:
	_consent.update({"tag_for_under_age_of_consent": false, "consent_debug_settings": {}})


func _step() -> void:
	if not _answer.is_valid() or not _consent_checked or _form_open or _tracking_open or _showing >= 0:
		return
	if not _form_done and _consent.get_consent_status() == REQUIRED and _consent.get_is_consent_form_available():
		_form_open = true
		_forms.load_consent_form()
		return
	if not _consent.can_request_ads():
		_finish(Result.NONE)
		return
	if not _tracking_answered():
		_tracking_open = true
		_wait += 1
		_mobile.request_tracking()
		return
	if _ready_ad >= 0 and Time.get_ticks_msec() - _ready_at < FRESH_MSEC:
		_show()
		return
	_load()


## The system asks only once per install. If it could not ask, the ad plays without tracking.
func _tracking_answered() -> bool:
	return _tracking_done or _mobile.get_tracking_status() != 0


func _load() -> void:
	if _ready_ad >= 0 and Time.get_ticks_msec() - _ready_at >= FRESH_MSEC:
		_rewarded.destroy(_ready_ad)
		_ready_ad = -1
	if _ready_ad >= 0 or _loading >= 0:
		return
	_start_sdk()
	_loading = _rewarded.create()
	_rewarded.load(unit(), REQUEST, PackedStringArray(), _loading)


func _start_sdk() -> void:
	if _started:
		return
	_started = true
	_mobile.set_request_configuration({"max_ad_content_rating": "T"}, PackedStringArray())
	_mobile.set_ios_app_pause_on_background(true)
	_mobile.initialize()


## Gets an ad for each list before the player opens it. A row that arrives while the list is being read would push
## a mail out from under the finger, so a list takes in its ad only when it is drawn again.
func warm_lists(extra := "") -> void:
	if _cells == null or list_unit() == "" or not _consent_checked or not _consent.can_request_ads():
		return
	var lists := LISTS + ["music"] if extra == "music" else LISTS
	for list: String in lists:
		if list_ready(list) or _list_asked.get(list, false):
			continue
		if _list_refused.has(list) and Time.get_ticks_msec() - _list_refused[list] < RETRY_MSEC:
			continue
		_start_sdk()
		_list_ready.erase(list)
		_list_asked[list] = true
		_cells.load_ad(list, list_unit())


## A release without a unit of its own has no list ads, so a test ad never reaches a player.
static func list_unit() -> String:
	var own := str(ProjectSettings.get_setting(LIST_SETTING, ""))
	return LIST_TEST_UNIT if OS.is_debug_build() else own


func list_ready(list: String) -> bool:
	return _consent_checked and _consent != null and _consent.can_request_ads() and _list_ready.has(list) and Time.get_ticks_msec() - _list_ready[list] < FRESH_MSEC


func place_list_ad(list: String, slot: Node, row: Rect2, window: Rect2, style: Dictionary) -> bool:
	if _cells == null or not _list_ready.has(list):
		return false
	_list_owner[list] = slot.get_instance_id()
	_cells.place(list, row, window, style)
	return true


## A list that is drawn again has its new slot before the old one is gone, so only the current one may hide the ad.
func hide_list_ad(list: String, slot: Node) -> void:
	if _cells and _list_owner.get(list, 0) == slot.get_instance_id():
		_list_owner.erase(list)
		_cells.hide(list)


func _on_list_loaded(list: String) -> void:
	_list_asked.erase(list)
	_list_ready[list] = Time.get_ticks_msec()


func _on_list_failed(list: String) -> void:
	_list_asked.erase(list)
	_list_refused[list] = Time.get_ticks_msec()


func _show() -> void:
	_showing = _ready_ad
	_ready_ad = -1
	_wait += 1
	_rewarded.show(_showing)


func _start_waiting() -> void:
	_wait += 1
	var mine := _wait
	get_tree().create_timer(PATIENCE, true, false, true).timeout.connect(func() -> void:
		if mine == _wait:
			_form_open = false
			_finish(Result.NONE))


func _finish(result: Result) -> void:
	_wait += 1
	var answer := _answer
	_answer = Callable()
	if answer.is_valid():
		answer.call(result)


func _on_consent_checked() -> void:
	_consent_checked = true
	changed.emit()
	_step()


## Reading the form takes as long as it takes, so the wait stops while it is open.
func _on_form_loaded(form: int) -> void:
	if not _answer.is_valid() or not _form_open:
		_form_open = false
		return
	_wait += 1
	_forms.show(form)


func _on_form_closed() -> void:
	_form_open = false
	_form_done = true
	changed.emit()
	if _answer.is_valid():
		_start_waiting()
		_step()


func _on_tracking_answered() -> void:
	_tracking_open = false
	_tracking_done = true
	if _answer.is_valid():
		_start_waiting()
		_step()


func _on_options_closed() -> void:
	changed.emit()


func _on_loaded(ad: int) -> void:
	if ad != _loading:
		return
	_loading = -1
	_ready_ad = ad
	_ready_at = Time.get_ticks_msec()
	_step()


func _on_load_failed(ad: int) -> void:
	if ad != _loading:
		return
	_loading = -1
	if _consent_checked and not _form_open and _showing < 0:
		_finish(Result.NONE)


func _on_earned(ad: int) -> void:
	if ad == _showing:
		_earned = true


func _on_dismissed(ad: int) -> void:
	if ad == _showing:
		_close_ad(Result.WATCHED if _earned else Result.LEFT)


func _on_show_failed(ad: int) -> void:
	if ad == _showing:
		_close_ad(Result.NONE)


func _close_ad(result: Result) -> void:
	_rewarded.destroy(_showing)
	_showing = -1
	_finish(result)
