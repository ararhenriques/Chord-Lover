extends SceneTree

func _initialize() -> void:
    var texture := load("res://assets/icon.svg") as Texture2D
    var icon := texture.get_image() if texture != null else null
    if icon == null or icon.is_empty():
        push_error("ICON TEST FAILED: app icon could not be rendered")
        quit(1)
        return
    icon.resize(512, 512, Image.INTERPOLATE_LANCZOS)
    var preview_path := ProjectSettings.globalize_path("res://../build/app-icon-preview.png")
    if icon.save_png(preview_path) != OK:
        push_error("ICON TEST FAILED: preview could not be saved")
        quit(1)
        return
    print("Chord Lover app icon test passed.")
    quit(0)
