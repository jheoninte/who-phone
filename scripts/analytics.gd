extends Node
## Sends where the player is, never what they read or typed. Pass ids and counts only.
## Works only on an exported web page whose head_include defines window.susininEvent.

## Every event, on any platform, so tests can follow them.
signal tracked(event_name: String, case_id: String, detail: String)

## True when this page really collects. The case list shows its notice only then.
var collecting := false


func _ready() -> void:
	if OS.has_feature("web"):
		collecting = JavaScriptBridge.eval("typeof window.susininEvent", true) == "function"


func track(event_name: String, case_id: String = "", detail: String = "") -> void:
	tracked.emit(event_name, case_id, detail)
	if not collecting:
		return
	JavaScriptBridge.eval("window.susininEvent(%s,%s,%s)" % [
		JSON.stringify(event_name),
		JSON.stringify(case_id),
		JSON.stringify(detail),
	], true)
