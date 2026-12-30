extends Node
## Whether the device the game runs on is charging, so the phone in the story can charge with it.
## iOS answers through the ad plugin, see addons/admob_ios/tracking.patch. Browsers with the Battery Status API
## answer by themselves. Anywhere else the story battery only follows the story. Nothing leaves the device.

const EVERY := 1.0
const ASK := "navigator.getBattery && navigator.getBattery().then(function(b){window.whoPhoneBattery=b})"
## A computer without a battery also says it is charging and full.
const READ := "(function(){var b=window.whoPhoneBattery;if(!b)return -1;if(!b.charging)return 0;return b.level==1&&b.chargingTime==0?2:1})()"

var plugged := false

var _known := false
var _ran_on_battery := false
var _bridge: Object


func _ready() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval(ASK, true)
	elif Engine.has_singleton(Ads.MOBILE) and Engine.get_singleton(Ads.MOBILE).has_method("get_charging"):
		_bridge = Engine.get_singleton(Ads.MOBILE)
	else:
		return
	var timer := Timer.new()
	timer.wait_time = EVERY
	timer.timeout.connect(func() -> void: take(_read()))
	add_child(timer)
	timer.start()


func _read() -> int:
	return int(_bridge.call("get_charging")) if _bridge else int(JavaScriptBridge.eval(READ, true))


## 1 charging, 0 on battery, 2 full or no battery at all, -1 unknown. The first answer is only how things stand:
## the plugging-in scene is for a charger that goes in while the game is on.
func take(answer: int) -> void:
	if answer < 0 or (answer == 2 and not _ran_on_battery):
		return
	_ran_on_battery = _ran_on_battery or answer == 0
	var before := StoryClock.charging()
	plugged = answer > 0
	if _known and StoryClock.charging() != before:
		StoryClock.charging_changed.emit(StoryClock.charging())
	_known = true
