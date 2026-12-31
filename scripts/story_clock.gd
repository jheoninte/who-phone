extends Node

signal minute_changed(hour: int, minute: int)
## The story phone has just been put on a charger, or taken off it.
signal charging_changed(on: bool)

const SECONDS_PER_MINUTE := 8.0
const WEEKDAY_IDS := ["sun", "mon", "tue", "wed", "thu", "fri", "sat"]

var hour: int
var minute: int
var day: int
var battery: int
var running := false
var reading_slowly := false
## The charger left with the phone is plugged in inside the story. A real one counts as well, see charging().
var cable := false:
	set(value):
		var before := charging()
		cable = value
		if charging() != before:
			charging_changed.emit(charging())

## Minutes that passed after the display stopped at the end of the night. The story still counts them.
var _over := 0
var _accum := 0.0


## The autoload outlives a scene reload, so every case has to set its own start.
func reset() -> void:
	cable = false
	reading_slowly = false
	_set_to(CaseFile.current.clock)


func state() -> Dictionary:
	return {"day": day, "hour": hour, "minute": minute, "battery": battery, "over": _over, "cable": cable}


func restore(saved: Dictionary, limit: Array = []) -> void:
	day = saved["day"]
	hour = saved["hour"]
	minute = saved["minute"]
	battery = saved["battery"]
	_over = saved.get("over", 0)
	if not limit.is_empty():
		var extra := (day - int(limit[0])) * 1440 + (hour - int(limit[1])) * 60 + minute - int(limit[2])
		if extra > 0:
			day = limit[0]
			hour = limit[1]
			minute = limit[2]
			_over += extra
	cable = saved.get("cable", false)
	if not CaseFile.current.battery_timeline.is_empty():
		_use_battery()
	_accum = 0.0


func _process(delta: float) -> void:
	if not running:
		return
	_accum += delta * (0.5 if reading_slowly else 1.0)
	if _accum >= SECONDS_PER_MINUTE:
		_accum = 0.0
		advance()


func charging() -> bool:
	return (CaseFile.current == null or CaseFile.current.battery_timeline.is_empty()) and (cable or Charger.plugged)


## A charging phone gains one percent a minute. The last tenth drains slowly, and it never goes out.
func _use_battery() -> void:
	var timeline := CaseFile.current.battery_timeline
	if not timeline.is_empty():
		var shown := (day * 24 + hour) * 60 + minute
		var level := int(timeline.back()[3])
		for i in range(1, timeline.size()):
			var finish: Array = timeline[i]
			var until := (int(finish[0]) * 24 + int(finish[1])) * 60 + int(finish[2])
			if shown > until:
				continue
			var start: Array = timeline[i - 1]
			var since := (int(start[0]) * 24 + int(start[1])) * 60 + int(start[2])
			var elapsed := clampf(float(shown - since) / float(until - since), 0.0, 1.0)
			level = ceili(lerpf(float(start[3]), float(finish[3]), elapsed))
			break
		battery = mini(battery, level)
	elif charging():
		battery = mini(battery + 1, 100)
	elif minute % (4 if battery > 10 else 8) == 0 and battery > 1:
		battery -= 1


func advance() -> void:
	if _at_case_limit():
		_over += 1
		if charging():
			_use_battery()
		minute_changed.emit(hour, minute)
		return
	minute += 1
	if minute >= 60:
		minute = 0
		hour += 1
		if hour >= 24:
			hour = 0
			day += 1
	_use_battery()
	minute_changed.emit(hour, minute)


## Minutes since the calendar began, for measuring how long something has been waiting.
func total() -> int:
	return (day * 24 + hour) * 60 + minute + _over


## Lets hours pass at once. Someone who is already later than that only waits a little more.
func skip_to(when: Array) -> String:
	var wanted: int = (when[0] * 24 + when[1]) * 60 + when[2]
	var now := (day * 24 + hour) * 60 + minute
	if now >= wanted:
		wanted = now + 12
	var used := (wanted - now) / 30
	if CaseFile.current.battery_timeline.is_empty():
		battery = mini(battery + used * 3, 100) if charging() else maxi(battery - used, mini(battery, 4))
	day = wanted / 1440
	hour = wanted / 60 % 24
	minute = wanted % 60
	if not CaseFile.current.battery_timeline.is_empty():
		_use_battery()
	_accum = 0.0
	minute_changed.emit(hour, minute)
	return clock_text()


func _at_case_limit() -> bool:
	var now := [day, hour, minute]
	return now == CaseFile.current.night_until or now == CaseFile.current.morning_until


func clock_text() -> String:
	return "%d:%02d" % [hour, minute]


func sort_minutes() -> int:
	return day * 1440 + hour * 60 + minute


## Authored event times and old saves store a fixed H:MM clock.
static func authored_minutes(clock: String) -> int:
	var colon := clock.find(":")
	return int(clock.left(colon)) * 60 + int(clock.substr(colon + 1)) if colon > 0 else 0


static func fill_sort_minutes(entry: Dictionary, opening_day: int) -> void:
	if not entry.has("sort_minutes"):
		entry["sort_minutes"] = int(entry.get("day", opening_day)) * 1440 + authored_minutes(str(entry.get("time", "")))


static func fill_thread_times(threads: Array, opening_day: int) -> void:
	for thread: Dictionary in threads:
		fill_sort_minutes(thread, opening_day)
		for message: Dictionary in thread["messages"]:
			fill_sort_minutes(message, opening_day)


func begin_morning() -> void:
	var left := battery
	_set_to(CaseFile.current.morning_clock)
	battery = 100 if charging() else mini(battery, left)
	minute_changed.emit(hour, minute)


func _set_to(start: Array) -> void:
	day = start[0]
	hour = start[1]
	minute = start[2]
	battery = start[3]
	_over = 0
	_accum = 0.0


func date_text() -> String:
	return GamePreferences.ui("format.dateWithLongWeekday", {
		"month": 12 if day > 0 else 11,
		"day": day if day > 0 else day + 30,
		"weekday_long": weekday(),
	})


## Days count from 1 December 2026, so 0 is 30 November.
static func date_of(which: int) -> String:
	return "12월 %d일" % which if which > 0 else "11월 %d일" % (which + 30)


## 27 December 2026 is a Sunday.
func weekday() -> String:
	return GamePreferences.ui("format.weekdaysLong." + weekday_id(day))


static func weekday_id(which: int) -> String:
	return WEEKDAY_IDS[posmod(which - 27, 7)]


func day_name(other: int) -> String:
	if other == day:
		return GamePreferences.ui("format.today")
	if other == day - 1:
		return GamePreferences.ui("format.yesterday")
	return date_of(other)
