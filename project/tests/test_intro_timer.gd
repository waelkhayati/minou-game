extends SceneTree

const JourneyScene = preload("res://scenes/journey.tscn")
const CosmosField = preload("res://scripts/cosmos_field.gd")

var failures: int


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.size = Vector2i(365, 650)
	_check(CosmosField.TIMER_TICK_COUNT == 48, "the timer uses the documented 48-tick dial")
	_check(CosmosField.TIMER_CURVE_SEGMENTS >= 128, "the timer rail and progress use a smooth circular path")
	var screen = JourneyScene.instantiate()
	root.add_child(screen)
	screen.set_process(false)
	var identity: Control = screen.get_node("%Identity")
	identity.set_process(false)
	identity.begin_intro(false)
	var letters: TextureRect = identity.get_node("%Letters") as TextureRect
	_check(letters.texture.resource_path == "res://brand/sapphire_letters.png",
		"the MINU wordmark uses the generated display-letter PNG")
	var orbit: ColorRect = identity.get_node("%LivingO")
	var previous_opacity: float = 0.0
	for step in range(33):
		identity.elapsed = step * 0.1
		identity._render()
		_check(letters.modulate.a >= previous_opacity, "letters never fade out after appearing")
		previous_opacity = letters.modulate.a
		if step == 8:
			_check(orbit.visible and letters.modulate.a == 0.0, "orbit opens on its own")
			if DisplayServer.get_name() != "headless":
				await _save_root("classical-orbit")
		if step == 18:
			var material: ShaderMaterial = orbit.material as ShaderMaterial
			_check(is_equal_approx(material.get_shader_parameter("sync_progress"), 1.0), "waves lock before the bloom")
		if step == 32 and DisplayServer.get_name() != "headless":
			await _save_root("classical-wordmark")
	_check(letters.modulate.a == 1.0, "the final wordmark keeps its full lettering")

	identity.begin_intro(true)
	identity.elapsed = 0.12
	identity._render()
	_check(identity.get_node("%StaticO").visible and letters.modulate.a == 0.0,
		"reduced motion also reveals the O first")
	var tagline: Label = identity.get_node("%Tagline") as Label
	var rule: Control = identity.get_node("%HomeRule") as Control
	var logo_center_y: float = letters.position.y + letters.size.y * 59.0 / 130.0
	_check(is_equal_approx(logo_center_y, root.size.y * 0.365),
		"home wordmark sits slightly above its previous position")
	_check(is_equal_approx(tagline.position.y, root.size.y * 0.365 + 54.0)
		and is_equal_approx(rule.position.y, tagline.position.y + 33.0),
		"home tagline and divider move up with the wordmark")
	var sky_material: ShaderMaterial = identity.get_node("%IdentitySky").material as ShaderMaterial
	_check(sky_material.shader.code.contains("uniform float vignette_strength")
		and sky_material.shader.code.contains("vignette_strength = 0.82")
		and sky_material.shader.code.contains("smoothstep(0.22, 0.74")
		and sky_material.shader.code.contains("mix(sky, vignette_tone.rgb"),
		"home vignette is dramatic but still blends into Deep Space")

	if DisplayServer.get_name() != "headless":
		await _check_timer_pixels()

	screen.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: O-first intro, single lettering reveal, synchronized bloom and smooth circular timer rail")
	quit(failures)


func _check_timer_pixels() -> void:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = Vector2i(365, 650)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var field: CosmosField = CosmosField.new()
	field.size = Vector2(viewport.size)
	field.timer_visible = true
	field.timer_deadline = 10.0
	field.timer_left = 0.0
	viewport.add_child(field)
	await process_frame
	await RenderingServer.frame_post_draw
	var empty: Image = viewport.get_texture().get_image()
	var radius: float = CosmosField.BASE_RADIUS * 1.64
	var top_y: int = roundi(325.0 - radius)
	var rail_region: Rect2i = Rect2i(175, top_y - 5, 15, 11)
	_check(empty.get_region(rail_region).get_used_rect().has_area(), "ornament and rail are visible at zero")
	field.timer_left = 5.0
	field.queue_redraw()
	await RenderingServer.frame_post_draw
	var full: Image = viewport.get_texture().get_image()
	_check(empty.get_data() != full.get_data(), "only the time inlay drains")
	full.save_png("res://.godot/sprint-8/classical-timer-half.png")
	viewport.queue_free()


func _save_root(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/sprint-8/" + name + ".png")


func _check(condition: bool, label: String) -> void:
	if not condition:
		printerr("FAIL: ", label)
		failures += 1
