extends SceneTree
## Writes the blurred wallpaper used behind the passcode and calls, so those screens need no live blur.
## godot --headless --path . --script res://tools/make_blur.gd


func _init() -> void:
	var picture := (load("res://assets/photos/wallpaper.svg") as Texture2D).get_image()
	picture.convert(Image.FORMAT_RGB8)
	picture.resize(195, 422, Image.INTERPOLATE_LANCZOS)
	picture.resize(18, 39, Image.INTERPOLATE_TRILINEAR)
	picture.resize(156, 338, Image.INTERPOLATE_CUBIC)
	picture.save_png("res://assets/photos/wallpaper_blur.png")
	quit()
