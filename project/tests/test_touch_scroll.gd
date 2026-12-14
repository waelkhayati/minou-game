extends SceneTree

const JourneyScene = preload("res://scenes/journey.tscn")

var failures: int


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	Input.emulate_touch_from_mouse = true
	root.size = Vector2i(365, 650)
	var screen = JourneyScene.instantiate()
	root.add_child(screen)
	screen._open_guide()
	await _layout()

	var guide: Control = screen.get_node("%HowToPlay")
	var guide_scroll: ScrollContainer = guide.get_node("%GuideScroll")
	var demo: Button = guide.get_node("%PlayDemo")
	_swipe_over(demo)
	_check(guide_scroll.scroll_vertical > 0, "a swipe that starts on Play demo scrolls the guide")
	_check(demo.text == "Play demo", "swiping does not start the demo")

	screen._close_guide()
	screen._open_guide()
	await _layout()
	_tap(demo)
	_check(demo.text == "Restart demo", "a short tap starts the demo")

	screen._close_guide()
	screen._open_gallery()
	var gallery: Control = screen.get_node("%Gallery")
	var gallery_scroll: ScrollContainer = gallery.get_node("%GalleryScroll")
	var tiles: GridContainer = gallery.get_node("%Items")
	for old_tile: Node in tiles.get_children():
		tiles.remove_child(old_tile)
		old_tile.queue_free()
	gallery.get_node("%Empty").hide()
	gallery_scroll.show()
	for index in range(12):
		gallery._add_tile({
			"id": "fixture-%d" % index,
			"name": "Universe %d" % index,
			"finished_at_utc": 0,
			"difficulty": "Classic",
			"palette": "Nebula",
			"soundscape": "Celestial Drift",
			"score": 100,
			"capture_count": 1,
			"precision": 1.0,
			"best_combo": 1,
			"seed": index,
			"capture_history": [],
		})
	await _layout()
	var tile: Button = tiles.get_child(0) as Button
	_swipe_over(tile)
	_check(gallery_scroll.scroll_vertical > 0, "a swipe that starts on a generated tile scrolls the gallery")
	_check(not gallery.get_node("%GalleryDetail").visible, "swiping does not open the tile")
	_tap(tile)
	_check(gallery.get_node("%GalleryDetail").visible, "a short tap opens the tile")
	screen.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: swipes scroll over buttons and generated gallery tiles, short taps still activate")
	quit(failures)


func _layout() -> void:
	await process_frame
	await process_frame


func _swipe_over(control: Control) -> void:
	var start: Vector2 = control.get_global_rect().get_center()
	_touch(start, true)
	var change: Vector2 = Vector2(0, -15)
	var motion: InputEventScreenDrag = InputEventScreenDrag.new()
	motion.position = start + change
	motion.relative = change
	Input.parse_input_event(motion)
	Input.flush_buffered_events()
	_touch(start + change, false)


func _tap(control: Control) -> void:
	var point: Vector2 = control.get_global_rect().get_center()
	_touch(point, true)
	_touch(point, false)


func _touch(point: Vector2, pressed: bool) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.position = point
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _check(condition: bool, label: String) -> void:
	if not condition:
		printerr("FAIL: ", label)
		failures += 1
