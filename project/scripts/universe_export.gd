extends RefCounted

const UniverseArt = preload("res://scripts/universe_art.gd")
const DIMENSIONS: Array[Vector2i] = [Vector2i(1080, 1080), Vector2i(1080, 1920), Vector2i(1920, 1080)]


static func render(parent: Node, record: Dictionary, dimensions: Vector2i, signature: bool, stats: bool) -> Image:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = dimensions
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	parent.add_child(viewport)
	var art: UniverseArt = UniverseArt.new()
	art.size = Vector2(dimensions)
	art.include_signature = signature
	art.include_stats = stats
	art.set_record(record)
	viewport.add_child(art)
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	viewport.queue_free()
	return image


static func save(image: Image, name: String) -> String:
	var suffix: String = Crypto.new().generate_random_bytes(4).hex_encode()
	var filename: String = "%s-%s.png" % [_file_stem(name), suffix]
	if OS.get_name() == "Android":
		if _save_to_android_pictures(image.save_png_to_buffer(), filename):
			return "Saved to Pictures / Minou"
		return ""
	var directory: String = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join("Minou")
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		return ""
	if image.save_png(directory.path_join(filename)) != OK:
		return ""
	return "Saved to Pictures / Minou"


static func choose_destination(image: Image, name: String, completed: Callable) -> Error:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		return ERR_UNAVAILABLE
	return DisplayServer.file_dialog_show("Save universe", "", _file_stem(name) + ".png", false,
		DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, PackedStringArray(["*.png;PNG image;image/png"]),
		func(accepted: bool, paths: PackedStringArray, _filter: int) -> void:
			if not accepted or paths.is_empty():
				completed.call("", false)
				return
			var file: FileAccess = FileAccess.open(paths[0], FileAccess.WRITE)
			if file == null:
				completed.call("Could not export this image.", false)
				return
			file.store_buffer(image.save_png_to_buffer())
			file.flush()
			var written: bool = file.get_error() == OK
			file.close()
			completed.call("Image saved." if written else "Could not export this image.", written)
	)


static func _file_stem(name: String) -> String:
	var stem: String = name.validate_filename().strip_edges().left(60)
	return stem if not stem.is_empty() else "Minou"


static func _save_to_android_pictures(png: PackedByteArray, filename: String) -> bool:
	if not Engine.has_singleton("AndroidRuntime") or png.is_empty():
		return false
	var version: JavaClass = JavaClassWrapper.wrap("android.os.Build$VERSION")
	if version.SDK_INT < 29:
		return false

	var context: JavaObject = Engine.get_singleton("AndroidRuntime").getApplicationContext()
	var resolver: JavaObject = context.getContentResolver()
	var content_values: JavaClass = JavaClassWrapper.wrap("android.content.ContentValues")
	var values: JavaObject = content_values.new()
	values.put("_display_name", filename)
	values.put("mime_type", "image/png")
	values.put("relative_path", "Pictures/Minou")
	values.put("is_pending", "1")
	var media: JavaClass = JavaClassWrapper.wrap("android.provider.MediaStore$Images$Media")
	var uri: JavaObject = resolver.insert(media.getContentUri("external_primary"), values)
	if uri == null or JavaClassWrapper.get_exception() != null:
		return false

	var stream: JavaObject = resolver.openOutputStream(uri)
	if stream == null or JavaClassWrapper.get_exception() != null:
		resolver.delete(uri, "", PackedStringArray())
		return false
	stream.write(png)
	var written: bool = JavaClassWrapper.get_exception() == null
	stream.close()
	written = JavaClassWrapper.get_exception() == null and written
	if written:
		values.clear()
		values.put("is_pending", "0")
		var updated: Variant = resolver.update(uri, values, "", PackedStringArray())
		if JavaClassWrapper.get_exception() == null and updated == 1:
			return true
	resolver.delete(uri, "", PackedStringArray())
	return false
