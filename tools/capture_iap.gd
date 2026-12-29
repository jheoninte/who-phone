extends Node
## Captures the unlock sheet of each paid case, for the App Store's purchase review.
## godot --path . --resolution 1320x2868 --fixed-fps 60 res://tools/capture_iap.tscn -- --out=/tmp/iap


class QuietStore extends RefCounted:
	signal response(response_name: String, data: Dictionary)

	func request(_request_name: String, _data: Dictionary) -> int:
		return 0


var out := "/tmp/iap"


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
	IntroScreen.skip = true
	# A still screen is not redrawn in low processor mode, and the shot would wait forever.
	OS.low_processor_usage_mode = false
	# Large frames are slow without a GPU, so only the frames before each shot are drawn.
	RenderingServer.render_loop_enabled = false
	DirAccess.make_dir_recursive_absolute(out)
	AutoSave.folder = "user://iap_capture/"
	DirAccess.make_dir_recursive_absolute(AutoSave.folder)
	for file in DirAccess.get_files_at(AutoSave.folder):
		DirAccess.remove_absolute(AutoSave.folder + file)
	# With a store attached the sheet leaves out its test build line, as on a phone.
	CaseStore.attach(QuietStore.new())
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.5).timeout
	var shelf: ShelfScreen = main._shelf
	for case in CaseShelf.cases():
		if CaseShelf.can_open(case):
			continue
		shelf._open_sheet(case)
		await get_tree().create_timer(0.6).timeout
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		image.convert(Image.FORMAT_RGB8)
		image.save_png("%s/%s.png" % [out, case.id])
		RenderingServer.render_loop_enabled = false
		shelf._close_sheet()
		await get_tree().process_frame
	print("IAP CAPTURE OK")
	get_tree().quit()
