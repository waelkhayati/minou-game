extends SceneTree

const JourneyScene = preload("res://scenes/journey.tscn")
const UniverseExport = preload("res://scripts/universe_export.gd")

var failures: int


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.size = Vector2i(450, 1000)
	var screen = JourneyScene.instantiate()
	var directory: String = "user://gallery-test-" + Crypto.new().generate_random_bytes(8).hex_encode()
	screen._universe_archive.directory = directory
	root.add_child(screen)
	screen.set_process(false)
	screen._identity.show_menu(false)
	await _frame("home")
	screen._identity.get_node("%MyUniverses").pressed.emit()
	_check(screen._gallery.get_node("%Empty").visible, "home opens an empty gallery")
	screen._gallery.go_back()
	screen._restore_journey_setup()
	screen._activate_card()
	for index in range(13):
		screen.journey.advance(screen.journey.round_data.meetings[0])
		screen.journey.tap()
		screen.journey.advance(screen.journey.cooldown_left)
	screen.journey.advance(120.0)
	screen._refresh()
	_check(screen._result_preview.visible, "finished journey shows result artwork")
	await _frame("result")

	screen._result_preview.pressed.emit()
	var gallery: Control = screen._gallery
	var record: Dictionary = gallery._record
	_check(record.get("capture_count") == 13, "result opens the same universe")
	var artwork: Control = gallery.get_node("%GalleryArt") as Control
	var favorite_button: Button = gallery.get_node("%FavoriteUniverse") as Button
	var favorite_star: Control = favorite_button.get_node("Star") as Control
	_check(artwork.get_parent() is PanelContainer
		and artwork.get_parent().theme_type_variation == &"AstralAchievement",
		"universe detail artwork sits in the themed astral frame")
	var save_button: Button = gallery.get_node("%SaveName") as Button
	var delete_button: Button = gallery.get_node("%RemoveUniverse") as Button
	var default_theme: Theme = screen.theme
	for state in ["normal", "hover", "pressed"]:
		var default_frame: StyleBoxTexture = default_theme.get_stylebox(state, "Button") as StyleBoxTexture
		var save_frame: StyleBoxTexture = save_button.get_theme_stylebox(state) as StyleBoxTexture
		var delete_frame: StyleBoxTexture = delete_button.get_theme_stylebox(state) as StyleBoxTexture
		_check(default_frame != null and save_frame != null and delete_frame != null
			and save_frame.region_rect.size == default_frame.region_rect.size
			and delete_frame.region_rect.size == default_frame.region_rect.size
			and is_equal_approx(save_frame.texture_margin_left, default_frame.texture_margin_left)
			and is_equal_approx(save_frame.texture_margin_top, default_frame.texture_margin_top)
			and is_equal_approx(save_frame.texture_margin_right, default_frame.texture_margin_right)
			and is_equal_approx(save_frame.texture_margin_bottom, default_frame.texture_margin_bottom)
			and is_equal_approx(delete_frame.texture_margin_left, default_frame.texture_margin_left)
			and is_equal_approx(delete_frame.texture_margin_top, default_frame.texture_margin_top)
			and is_equal_approx(delete_frame.texture_margin_right, default_frame.texture_margin_right)
			and is_equal_approx(delete_frame.texture_margin_bottom, default_frame.texture_margin_bottom),
			"%s Save/Delete retain the original button frame" % state)
	_check(save_button.theme_type_variation == &"AstralGold"
		and delete_button.theme_type_variation == &"AstralDanger"
		and save_button.get_theme_color("font_color") == Color(1, 0.914, 0.77, 1),
		"Save and Delete use color-only button variations")
	var colored_button_svg: String = FileAccess.get_file_as_string("res://brand/astral_action_buttons.svg")
	_check(colored_button_svg.contains("M10 1H54L63 10V54L54 63H10L1 54V10Z"),
		"colored buttons retain the original octagonal silhouette")
	_check(favorite_button.get_class() == "Button"
		and favorite_button.get_parent() == gallery.get_node("%ArtworkFrame")
		and not favorite_star.get("favorite"),
		"detail artwork has a star action button rather than a favorite toggle")
	var id: String = record.get("id", "")
	if id.is_empty():
		quit(1)
		return
	gallery.get_node("%UniverseName").text = "Sapphire Test"
	await _frame("detail-actions")
	gallery.get_node("%SaveName").pressed.emit()
	favorite_button.pressed.emit()
	var saved: Dictionary = screen._universe_archive.load_record(id)
	_check(saved.get("name") == "Sapphire Test" and saved.get("favorite"), "name and favorite reload from disk")
	_check(favorite_star.get("favorite") and favorite_button.accessibility_name == "Remove from favorites",
		"pressing the faceted star saves and displays the favorite")
	await _frame("detail")
	gallery.get_node("%ShowFullscreen").pressed.emit()
	_check(gallery.get_node("%Fullscreen").visible, "fullscreen artwork opens")
	_check(gallery.get_node("%FullscreenArt").get_parent() is PanelContainer,
		"fullscreen artwork keeps the astral frame")
	await _frame("fullscreen")
	gallery.go_back()
	gallery.go_back()
	_check(gallery.get_node("%Items").get_child_count() == 1, "gallery contains the saved result")
	var tile: Button = gallery.get_node("%Items").get_child(0) as Button
	_check(tile.accessibility_name.ends_with(", favorite")
		and tile.get_child(tile.get_child_count() - 1).get_script() == load("res://scripts/universe_favorite_star.gd"),
		"favorite thumbnails use the custom star artwork and expose favorite status")
	var favorites_button: Button = gallery.get_node("%GalleryFavorites") as Button
	_check(favorites_button.get_class() == "Button", "favorites filter is an action button, not a toggle control")
	favorites_button.pressed.emit()
	gallery.get_node("%GalleryLayout").pressed.emit()
	_check(gallery.get_node("%Items").columns == 1 and gallery.get_node("%Items").get_child_count() == 1,
		"favorites filter and single-column browser work")
	_check(favorites_button.text == "Show all", "favorites button advertises the action to clear the filter")
	favorites_button.pressed.emit()
	_check(gallery.get_node("%Items").get_child_count() == 1 and favorites_button.text == "Show favorites",
		"favorites button returns to the complete universe list")
	await _frame("gallery")

	var square: Image
	for index in range(UniverseExport.DIMENSIONS.size()):
		var dimensions: Vector2i = UniverseExport.DIMENSIONS[index]
		var image: Image = await UniverseExport.render(screen, saved, dimensions, index != 0, index == 2)
		_check(image != null and image.get_size() == dimensions, "export renders at the selected resolution")
		if index == 0:
			square = image
		_check(image.save_png("res://.godot/sprint-7/export-%d.png" % index) == OK, "export writes a PNG")
	var repeat: Image = await UniverseExport.render(screen, saved, UniverseExport.DIMENSIONS[0], false, false)
	_check(square.get_data() == repeat.get_data(), "same record renders identical square pixels")

	gallery.get_node("%Items").get_child(0).pressed.emit()
	gallery.get_node("%RemoveUniverse").pressed.emit()
	_check(gallery.get_node("%DeleteUniverse").visible, "deleting first asks for confirmation")
	gallery.get_node("%DeleteUniverse").hide()
	gallery.get_node("%DeleteUniverse").confirmed.emit()
	_check(screen._universe_archive.list_records().is_empty(), "confirmed delete removes the local record")
	gallery.go_back()
	_check(not screen._result_preview.visible, "deleted artwork disappears from previous results")
	DirAccess.remove_absolute(directory)
	screen.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: gallery, results, edits, favorites, full screen, deterministic PNGs and confirmed deletion")
	quit(failures)


func _frame(name: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/sprint-7/" + name + ".png")


func _check(condition: bool, label: String) -> void:
	if not condition:
		printerr("FAIL: ", label)
		failures += 1
