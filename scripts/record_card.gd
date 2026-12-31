class_name RecordCard
extends RefCounted
## How one phone was read: the records found, the wrong answers, the endings, and how much was never noticed.
## The picture gives no titles of missed secrets away, so it can be shown to someone who has not played.

const EXTENT := Vector2(540, 675)
const FILE := "user://who-phone-record.png"
const BRASS := Color("d9b36c")
const PAPER := Color("0b0d13")
const SHARE := """(function(data,name){
var bytes=Uint8Array.from(atob(data),function(c){return c.charCodeAt(0)});
var file=new File([bytes],name,{type:'image/png'});
function save(){var a=document.createElement('a');a.href=URL.createObjectURL(file);a.download=name;a.click();setTimeout(function(){URL.revokeObjectURL(a.href)},4000)}
if(navigator.canShare&&navigator.canShare({files:[file]}))navigator.share({files:[file]}).catch(function(e){if(e.name!=='AbortError')save()});
else save()})(%s,%s)"""


static func build(parent: Node, run: CaseRuntime, at: Vector2, wide: float) -> Control:
	var case := CaseFile.current
	var card := Ui.blank(parent, Rect2(at, EXTENT))
	card.scale = Vector2.ONE * wide / EXTENT.x
	card.clip_contents = true
	Ui.panel(card, Rect2(Vector2.ZERO, EXTENT), PAPER)
	var photo := PhotoScene.make(card, case.home_scene(), Rect2(0, 0, EXTENT.x, 330))
	photo.modulate = Color(0.82, 0.82, 0.86)
	Ui.gradient(card, Rect2(0, 100, EXTENT.x, 231), Color(PAPER, 0.0), PAPER)
	Ui.label(card, "수신인 : 남의 폰", Rect2(36, 28, 300, 28), 18, Color(1, 1, 1, 0.85), 600)
	Ui.label(card, case.title, Rect2(36, 246, EXTENT.x - 72, 58), 40, Color.WHITE, 700)
	var ending_id := run.morning_ending if run.morning_ending != "" else run.ending_id
	if ending_id != "":
		Ui.label(card, "결말 · " + str(case.ending(ending_id)["title"]), Rect2(36, 304, EXTENT.x - 72, 32), 20, BRASS, 500)
	var found := run.records_found()
	var stats := [
		["%d/%d" % found, "찾아 읽은 기록"], [str(run.total_misses()), "헛짚은 답"],
		["%d/%d" % [EndingRecord.seen_in(case).size(), case.ending_ids().size()], "본 결말"],
	]
	var part := (EXTENT.x - 72) / 3.0
	for i in 3:
		Ui.label(card, stats[i][0], Rect2(36 + i * part, 368, part, 58), 42, Color.WHITE, 600)
		Ui.label(card, stats[i][1], Rect2(36 + i * part, 424, part, 26), 17, Color(1, 1, 1, 0.55))
	Ui.panel(card, Rect2(36, 476, EXTENT.x - 72, 1), Color(1, 1, 1, 0.14))
	var known := run.secrets_found()
	if known.is_empty():
		Ui.label(card, case.blurb.get_slice(".", 0) + ".", Rect2(36, 500, EXTENT.x - 72, 28), 18, Color(1, 1, 1, 0.7))
		return card
	var left := known.count(false)
	Ui.label(card, "숨은 이야기", Rect2(36, 494, 240, 30), 20, Color.WHITE, 600)
	Ui.label(card, "%d/%d" % [known.count(true), known.size()], Rect2(EXTENT.x - 156, 494, 120, 30), 20, BRASS, 600, HORIZONTAL_ALIGNMENT_RIGHT)
	## Small nameplates, engraved ones for what was found.
	var step := (EXTENT.x - 72 + 10.0) / known.size()
	for i in known.size():
		var plate := Ui.panel(card, Rect2(36 + i * step, 540, step - 10.0, 34), BRASS if known[i] else Color(1, 1, 1, 0.05), 5)
		if known[i]:
			Ui.panel(plate, Rect2((step - 10.0) * 0.5 - 9, 16, 18, 2), Color(0.35, 0.25, 0.1))
		else:
			var empty := Ui.box(Color(1, 1, 1, 0.04), 5)
			empty.border_color = Color(1, 1, 1, 0.24)
			empty.set_border_width_all(1)
			plate.add_theme_stylebox_override("panel", empty)
	Ui.label(card, "남김없이 읽었습니다." if left == 0 else "아직 읽지 못한 이야기가 %d개 있습니다." % left, Rect2(36, 596, EXTENT.x - 72, 30), 18, Color(1, 1, 1, 0.7))
	return card


## Draws the card at twice its size and hands it to whatever this device shares pictures with.
## Returns what to tell the player, or nothing when the system shows its own sheet.
static func share(host: Node, run: CaseRuntime) -> String:
	var stage := SubViewport.new()
	stage.size = Vector2i(EXTENT * 2.0)
	## Letters are drawn at the doubled size, not stretched to it.
	stage.oversampling_override = 2.0
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	host.add_child(stage)
	build(stage, run, Vector2.ZERO, EXTENT.x * 2.0)
	## The saving mode draws nothing while the screen stands still, and this needs two drawn frames.
	var saving := OS.low_processor_usage_mode
	OS.low_processor_usage_mode = false
	for i in 2:
		await RenderingServer.frame_post_draw
	OS.low_processor_usage_mode = saving
	var picture := stage.get_texture().get_image()
	stage.queue_free()
	Analytics.track("record_share", CaseFile.current.id)
	if OS.has_feature("web"):
		JavaScriptBridge.eval(SHARE % [JSON.stringify(Marshalls.raw_to_base64(picture.save_png_to_buffer())), JSON.stringify("who-phone-record.png")], true)
		return ""
	if picture.save_png(FILE) != OK:
		return "카드를 저장하지 못했습니다."
	var path := ProjectSettings.globalize_path(FILE)
	if Engine.has_singleton(Ads.MOBILE) and Engine.get_singleton(Ads.MOBILE).has_method("share_image"):
		return "" if Engine.get_singleton(Ads.MOBILE).call("share_image", path) else "공유 화면을 열지 못했습니다."
	if OS.has_feature("mobile"):
		return "이 버전에서는 화면을 캡처해 공유해 주세요."
	if DisplayServer.get_name() != "headless" and not OS.has_feature("linux"):
		OS.shell_show_in_file_manager(path)
	return "카드를 그림 파일로 저장했습니다."
