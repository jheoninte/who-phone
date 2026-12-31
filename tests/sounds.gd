extends Node
## Writes every synthesised sound to a wav file and prints its length, peak and loudness.
## godot --headless --path . res://tests/sounds.tscn -- --out=/dir

func _ready() -> void:
	var out := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
	var sound := PhoneSound.new()
	add_child(sound)
	var source := FileAccess.get_file_as_string("res://scripts/phone_sound.gd")
	var names := RegEx.create_from_string("\\n\\t\\t\"([a-z_]+)\":").search_all(source).map(func(found: RegExMatch) -> String: return found.get_string(1))
	names.append("dtmf5")
	for name: String in names:
		var from := Time.get_ticks_msec()
		var wav := sound._stream(name)
		var top := 0
		var sum := 0.0
		var count := wav.data.size() / 2
		for i in count:
			var value := wav.data.decode_s16(i * 2)
			top = maxi(top, absi(value))
			sum += float(value) * value
		print("%-14s %5.2fs peak %.2f rms %.3f built in %d ms" % [name, wav.get_length(), top / 32767.0, sqrt(sum / count) / 32767.0, Time.get_ticks_msec() - from])
		if out != "":
			wav.save_to_wav(out.path_join(name + ".wav"))
	get_tree().quit()
