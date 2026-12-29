extends SceneTree
## Writes the blurred wallpapers used behind the passcode and calls, so those screens need no live blur.
## godot --headless --path . --script res://tools/make_blur.gd


func _init() -> void:
	for wall in ["wallpaper", "lost_wallpaper", "room_wallpaper", "dorm_wallpaper", "taxi_wallpaper"]:
		var picture := (load("res://assets/photos/%s.jpg" % wall) as Texture2D).get_image()
		picture.convert(Image.FORMAT_RGB8)
		picture.resize(195, 422, Image.INTERPOLATE_LANCZOS)
		picture.resize(18, 39, Image.INTERPOLATE_TRILINEAR)
		picture.resize(156, 338, Image.INTERPOLATE_CUBIC)
		picture.save_png("res://assets/photos/%s_blur.png" % wall)
	quit()
