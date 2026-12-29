class_name HintAd
extends TouchArea
## A rewarded watch. The hint opens only after this finishes; leaving early shows nothing.
## The iPhone app plays a Google ad. When no ad can be had, the hint opens without one.
## Other builds have no ad network, so they count down instead.

signal finished

const WATCH := 6.0

var _title: Label
var _note: Label
var _bar: ColorRect
var _fill: ColorRect
var _close: TouchArea
var _open: TouchArea
var _left := 0.0
var _done: Callable
var _watching := false


func setup() -> void:
	feedback = Feedback.NONE
	visible = false
	size = Vector2(Ui.W, Ui.H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Ui.panel(self, Rect2(0, 0, Ui.W, Ui.H), Color("05060a"))
	Ui.label(self, "광고", Rect2(28, 72, 80, 24), 14, Color(1, 1, 1, 0.55), 600)
	_title = Ui.label(self, "힌트를 보려면\n광고를 끝까지 보세요", Rect2(28, 280, Ui.W - 56, 80), 26, Color.WHITE, 700, HORIZONTAL_ALIGNMENT_CENTER)
	_note = Ui.label(self, "", Rect2(28, 390, Ui.W - 56, 28), 16, Color(1, 1, 1, 0.7), 500, HORIZONTAL_ALIGNMENT_CENTER)
	_bar = ColorRect.new()
	_bar.color = Color(1, 1, 1, 0.16)
	_bar.position = Vector2(48, 450)
	_bar.size = Vector2(Ui.W - 96, 6)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar)
	_fill = ColorRect.new()
	_fill.color = Color.WHITE
	_fill.size = Vector2(0, 6)
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_child(_fill)
	_close = Ui.text_button(self, "닫기", Rect2(Ui.W * 0.5 - 60, 520, 120, 44), Color.WHITE, _abandon, 17, 600)
	_open = Ui.text_button(self, "확인", Rect2(Ui.W * 0.5 - 60, 520, 120, 44), Color.WHITE, _complete, 17, 600)
	set_process(false)


func present(done: Callable, prompt := "힌트를 보려면\n광고를 끝까지 보세요") -> void:
	_done = done
	_title.text = prompt
	_watching = true
	_close.visible = true
	_open.visible = false
	_bar.visible = not Ads.real()
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)
	if Ads.real():
		_note.text = "광고를 불러오는 중"
		Ads.watch(_ad_answered)
		return
	_left = WATCH
	_fill.size.x = 0.0
	_note.text = "남은 시간 %d초" % ceili(_left)
	set_process(true)


func _ad_answered(result: Ads.Result) -> void:
	match result:
		Ads.Result.WATCHED:
			_complete()
		Ads.Result.LEFT:
			_abandon()
		_:
			_title.text = "지금은 볼 수 있는\n광고가 없습니다"
			_note.text = "광고 없이 바로 알려 드립니다."
			_close.visible = false
			_open.visible = true


func _process(delta: float) -> void:
	if not _watching:
		return
	_left = maxf(_left - delta, 0.0)
	_fill.size.x = _bar.size.x * (1.0 - _left / WATCH)
	_note.text = "남은 시간 %d초" % ceili(_left)
	if _left <= 0.0:
		_complete()


func _complete() -> void:
	if not _watching:
		return
	_watching = false
	set_process(false)
	visible = false
	var done := _done
	_done = Callable()
	finished.emit()
	if done.is_valid():
		done.call()


func _abandon() -> void:
	if not _watching:
		return
	_watching = false
	set_process(false)
	_done = Callable()
	visible = false
	Ads.cancel()
