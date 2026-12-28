extends Node

signal minute_changed(hour: int, minute: int)

const SECONDS_PER_MINUTE := 8.0
const WEEKDAYS := ["일", "월", "화", "수", "목", "금", "토"]

var hour: int
var minute: int
var day: int
var battery: int
var running := true

var _accum := 0.0


func _init() -> void:
	reset()


## The autoload outlives a scene reload, so "처음부터" has to rewind it explicitly.
func reset() -> void:
	day = 27
	hour = 23
	minute = 17
	battery = 46
	_accum = 0.0


func state() -> Dictionary:
	return {"day": day, "hour": hour, "minute": minute, "battery": battery}


func restore(saved: Dictionary) -> void:
	day = saved["day"]
	hour = saved["hour"]
	minute = saved["minute"]
	battery = saved["battery"]
	_accum = 0.0


func _process(delta: float) -> void:
	if not running:
		return
	_accum += delta
	if _accum >= SECONDS_PER_MINUTE:
		_accum = 0.0
		advance()


func advance() -> void:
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


func clock_text() -> String:
	return "%d:%02d" % [hour, minute]


func begin_morning() -> void:
	day = 28
	hour = 7
	minute = 12
	battery = mini(battery, 24)
	_accum = 0.0
	minute_changed.emit(hour, minute)


func date_text() -> String:
	return "12월 %d일 %s요일" % [day, weekday()]


## 27 December 2026 is a Sunday.
func weekday() -> String:
	return WEEKDAYS[posmod(day - 27, 7)]


func day_name(other: int) -> String:
	if other == day:
		return "오늘"
	if other == day - 1:
		return "어제"
	return "12월 %d일" % other
