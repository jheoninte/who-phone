extends Node

signal minute_changed(hour: int, minute: int)

const SECONDS_PER_MINUTE := 8.0
const WEEKDAYS := ["일", "월", "화", "수", "목", "금", "토"]

var hour: int
var minute: int
var day: int
var battery: int
var running := false

## Minutes that passed after the display stopped at the end of the night. The story still counts them.
var _over := 0
var _accum := 0.0


## The autoload outlives a scene reload, so every case has to set its own start.
func reset() -> void:
	_set_to(CaseFile.current.clock)


func state() -> Dictionary:
	return {"day": day, "hour": hour, "minute": minute, "battery": battery, "over": _over}


func restore(saved: Dictionary) -> void:
	day = saved["day"]
	hour = saved["hour"]
	minute = saved["minute"]
	battery = saved["battery"]
	_over = saved.get("over", 0)
	_accum = 0.0


func _process(delta: float) -> void:
	if not running:
		return
	_accum += delta
	if _accum >= SECONDS_PER_MINUTE:
		_accum = 0.0
		advance()


func advance() -> void:
	if _night_over():
		_over += 1
		minute_changed.emit(hour, minute)
		return
	minute += 1
	if minute >= 60:
		minute = 0
		hour += 1
		if hour >= 24:
			hour = 0
			day += 1
	if minute % 4 == 0 and battery > 9:
		battery -= 1
	minute_changed.emit(hour, minute)


## Minutes since the calendar began, for measuring how long something has been waiting.
func total() -> int:
	return (day * 24 + hour) * 60 + minute + _over


func _night_over() -> bool:
	return [day, hour, minute] == CaseFile.current.night_until


func clock_text() -> String:
	return "%d:%02d" % [hour, minute]


func begin_morning() -> void:
	var left := battery
	_set_to(CaseFile.current.morning_clock)
	battery = mini(battery, left)
	minute_changed.emit(hour, minute)


func _set_to(start: Array) -> void:
	day = start[0]
	hour = start[1]
	minute = start[2]
	battery = start[3]
	_over = 0
	_accum = 0.0


func date_text() -> String:
	return "%s %s요일" % [date_of(day), weekday()]


## Days count from 1 December 2026, so 0 is 30 November.
static func date_of(which: int) -> String:
	return "12월 %d일" % which if which > 0 else "11월 %d일" % (which + 30)


## 27 December 2026 is a Sunday.
func weekday() -> String:
	return WEEKDAYS[posmod(day - 27, 7)]


func day_name(other: int) -> String:
	if other == day:
		return "오늘"
	if other == day - 1:
		return "어제"
	return date_of(other)
