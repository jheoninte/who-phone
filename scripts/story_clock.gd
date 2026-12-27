extends Node

signal minute_changed(hour: int, minute: int)

var hour: int = 23
var minute: int = 17
var running: bool = true

var _accum: float = 0.0
const SECONDS_PER_MINUTE := 8.0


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
		hour = (hour + 1) % 24
	minute_changed.emit(hour, minute)


func clock_text() -> String:
	return "%02d:%02d" % [hour, minute]


func date_text() -> String:
	return "12월 27일 일요일"


func lock_date_text() -> String:
	return "12월 27일 일요일"
