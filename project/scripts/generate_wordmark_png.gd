extends SceneTree

const DISPLAY_FONT: FontFile = preload("res://brand/Cinzel-Variable.ttf")
const OUTPUT_PATH: String = "res://brand/sapphire_letters.png"
const CANVAS_SIZE: Vector2i = Vector2i(1080, 390)
const FONT_SIZE: int = 210


class Glints extends Control:
	func _draw() -> void:
		for position in [
			Vector2(94.0, 113.0),
			Vector2(312.0, 105.0),
			Vector2(535.0, 113.0),
			Vector2(972.0, 113.0),
		]:
			draw_circle(position, 8.0, Color(1.0, 0.70, 0.32, 0.20))
			draw_line(position - Vector2(12.0, 0.0), position + Vector2(12.0, 0.0),
				Color("#fff0c8"), 1.7, true)
			draw_line(position - Vector2(0.0, 12.0), position + Vector2(0.0, 12.0),
				Color("#fff0c8"), 1.7, true)
			draw_colored_polygon(PackedVector2Array([
				position + Vector2(0.0, -7.0),
				position + Vector2(2.0, 0.0),
				position + Vector2(0.0, 7.0),
				position + Vector2(-2.0, 0.0),
			]), Color("#fff7df"))


func _initialize() -> void:
	call_deferred("_generate")


func _generate() -> void:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = CANVAS_SIZE
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	for letter_data in [
		["M", 147.0, 246.0],
		["I", 315.0, 132.0],
		["N", 480.0, 246.0],
		["U", 921.0, 270.0],
	]:
		_add_letter(viewport, str(letter_data[0]), float(letter_data[1]), float(letter_data[2]))

	var glints: Glints = Glints.new()
	glints.size = CANVAS_SIZE
	glints.mouse_filter = Control.MOUSE_FILTER_IGNORE
	viewport.add_child(glints)

	await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	var error: Error = image.save_png(ProjectSettings.globalize_path(OUTPUT_PATH))
	if error != OK:
		push_error("Could not save wordmark PNG: %s" % error_string(error))
		quit(1)
		return
	print("Generated %s (%dx%d)" % [OUTPUT_PATH, CANVAS_SIZE.x, CANVAS_SIZE.y])
	quit()


func _add_letter(parent: Node, character: String, center_x: float, width: float) -> void:
	var origin_x: float = center_x - width * 0.5
	var shadow: Label = _make_letter(character, width, Color("#a7642c"), Color("#45230f"), 3)
	shadow.position = Vector2(origin_x + 2.0, 5.0)
	parent.add_child(shadow)

	var body: Label = _make_letter(character, width, Color("#c98b46"), Color("#8a501f"), 2)
	body.position = Vector2(origin_x + 1.0, 2.0)
	parent.add_child(body)

	var face: Label = _make_letter(character, width, Color("#ffedc5"), Color("#fff0ca"), 0)
	face.position = Vector2(origin_x - 1.0, -1.5)
	parent.add_child(face)


func _make_letter(character: String, width: float, color: Color, outline: Color, outline_size: int) -> Label:
	var label: Label = Label.new()
	label.text = character
	label.size = Vector2(width, CANVAS_SIZE.y)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", DISPLAY_FONT)
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", outline)
	label.add_theme_constant_override("outline_size", outline_size)
	label.add_theme_color_override("font_shadow_color", Color("#26140d"))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 5)
	return label
