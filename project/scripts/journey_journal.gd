extends Control

const ScrollHint = preload("res://scripts/scroll_hint.gd")

const GUIDE_PORTRAIT: Texture2D = preload("res://brand/observatory_guide.png")
const AstralBackdrop = preload("res://scenes/astral_backdrop.tscn")
const NavigationIcons = preload("res://scripts/menu_button.gd")
const Achievements = preload("res://scripts/journey_achievements.gd")
const Progress = preload("res://scripts/journey_progress.gd")
const DailyResonance = preload("res://scripts/daily_resonance.gd")
const WaveJourney = preload("res://scripts/wave_journey.gd")
const Illustrations = preload("res://scripts/journey_illustrations.gd")
const ConstellationMeter = preload("res://scripts/constellation_meter.gd")
const Constellations = preload("res://scripts/constellation_catalog.gd")
const ConstellationChart = preload("res://scripts/constellation_chart.gd")
const Gallery = preload("res://scripts/universe_gallery.gd")
const ScoreChart = preload("res://scripts/journey_score_chart.gd")

signal closed
signal daily_requested

const TEXT_COLOR: Color = Color("#c9c3d9")
const ACCENT: Color = Color("#83ddd7")

var _progress: Progress
var _tabs: Array[Button]
var _content: VBoxContainer
var _scroll: ScrollContainer
var _section: int
var _constellation_index: int
var _preset: int
var _daily_date: String
var _daily_refresh: float


func _ready() -> void:
	var backdrop = AstralBackdrop.instantiate()
	backdrop.galaxy_index = 3
	add_child(backdrop)

	var frame: VBoxContainer = VBoxContainer.new()
	add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 22.0
	frame.offset_right = -22.0
	frame.offset_top = 24.0
	frame.offset_bottom = -24.0
	frame.add_theme_constant_override("separation", 12)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	frame.add_child(header)
	var back: Button = _button(header, "Back")
	back.custom_minimum_size.x = 44.0
	NavigationIcons.set_action(back, "Back")
	back.pressed.connect(_close)
	_label(header, "My journey", 27, Color.WHITE)

	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	frame.add_child(tabs)
	var group: ButtonGroup = ButtonGroup.new()
	for caption: String in ["Stars", "Records", "Awards", "Daily"]:
		var tab: Button = _button(tabs, caption)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.toggle_mode = true
		tab.button_group = group
		tab.pressed.connect(_show_section.bind(_tabs.size()))
		_tabs.append(tab)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(_scroll)
	ScrollHint.attach(_scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 12)
	_scroll.add_child(_content)
	hide()


func open(progress: Progress, daily: bool = false, constellation: bool = false) -> void:
	_progress = progress
	_constellation_index = Constellations.active_shape(progress.star_points)
	show()
	_show_section(3 if daily else (0 if constellation else 1))


func _process(delta: float) -> void:
	if visible and _section == 3:
		_daily_refresh += delta
		if _daily_refresh >= 1.0:
			_daily_refresh = 0.0
			if DailyResonance.today() != _daily_date:
				_show_section(3)


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	hide()
	closed.emit()


func _show_section(index: int) -> void:
	_section = index
	_tabs[index].set_pressed_no_signal(true)
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	_scroll.set_deferred("scroll_vertical", 0)
	match index:
		0:
			_show_constellation()
		1:
			_show_records()
		2:
			_show_awards()
		3:
			_show_daily()
	ScrollHint.enable_swipe_through(_content)


func _show_constellation() -> void:
	var index: int = _constellation_index
	var title: String = Constellations.NAMES[index]
	var stars: int = Constellations.star_count(index)
	var lit: int = clampi(Constellations.completed_stars(_progress.star_points) - Constellations.first_star(index), 0, stars)
	var navigation: HBoxContainer = HBoxContainer.new()
	_content.add_child(navigation)
	var previous: Button = _button(navigation, "<")
	previous.accessibility_name = "Previous constellation"
	previous.custom_minimum_size.x = 44.0
	previous.disabled = index == 0
	previous.pressed.connect(_change_constellation.bind(-1))
	var name_label: Label = _label(navigation, title, 24, Color("#ffebcb"))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var next: Button = _button(navigation, ">")
	next.accessibility_name = "Next constellation"
	next.custom_minimum_size.x = 44.0
	next.visible = index < Constellations.active_shape(_progress.star_points)
	if not next.visible:
		var spacer: Control = Control.new()
		spacer.custom_minimum_size.x = next.custom_minimum_size.x
		navigation.add_child(spacer)
	next.pressed.connect(_change_constellation.bind(1))

	var chart: ConstellationChart = ConstellationChart.new()
	_content.add_child(chart)
	chart.show_stars(index, lit)
	var count: Label = _label(_content, "%d of %d stars lit" % [lit, stars], 21, Color("#ffebcb"))
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var meter: ConstellationMeter = ConstellationMeter.new()
	_content.add_child(meter)
	meter.show_points(_progress.star_points, _progress.star_points, false, index)

	var reward: VBoxContainer = _panel()
	var preview: HBoxContainer = HBoxContainer.new()
	preview.add_theme_constant_override("separation", 12)
	reward.add_child(preview)
	var art: TextureRect = TextureRect.new()
	art.custom_minimum_size = Vector2(86.0, 62.0)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.texture = ConstellationChart.artwork(index)
	if Constellations.is_background(index):
		var detail: AtlasTexture = AtlasTexture.new()
		detail.atlas = Gallery.constellation_background(index)
		var sky: Vector2 = detail.atlas.get_size()
		detail.region = Rect2(sky * Vector2(0.12, 0.57), sky * Vector2(0.86, 0.35))
		detail.filter_clip = true
		art.texture = detail
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	preview.add_child(art)
	var caption: VBoxContainer = VBoxContainer.new()
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	preview.add_child(caption)
	_label(caption, Constellations.REWARDS[index], 19, Color("#ffebcb"))
	_label(caption, Constellations.DESCRIPTIONS[index], 14)
	if _progress.constellation_unlocked(index):
		var equip: Button = _button(reward, "Unequip" if _progress.constellation_equipped(index) else "Equip")
		equip.pressed.connect(_toggle_constellation_reward)
	elif index > Constellations.active_shape(_progress.star_points):
		_label(reward, "Complete %s to start" % Constellations.NAMES[index - 1], 13, ACCENT)
	else:
		_label(reward, "Light all %d stars to unlock" % stars, 13, ACCENT)


func _change_constellation(direction: int) -> void:
	_constellation_index += direction
	_show_section(0)


func _toggle_constellation_reward() -> void:
	_progress.toggle_constellation_reward(_constellation_index)
	_show_section(0)


func _show_records() -> void:
	var total: int = _progress.unlocked_achievements().size()
	var overview: VBoxContainer = _panel()
	_label(overview, Achievements.rank_for(total), 26, Color.WHITE)
	_label(overview, "%d journeys completed · %d captures" % [
		_progress.metrics.get("runs", 0), _progress.metrics.get("captures", 0)], 14)
	var goal: Array = Achievements.next_goal(_progress.metrics)
	if not goal.is_empty():
		var goal_panel: VBoxContainer = _panel()
		_label(goal_panel, "Next goal", 14, ACCENT)
		_label(goal_panel, goal[0], 18, Color.WHITE)
		var metric: String = goal[1]
		var best_value: int = int(_progress.metrics.get(metric, 0))
		var target: int = int(goal[2])
		_meter(goal_panel, best_value, target, ACCENT, "Best streak: %d of %d" if metric in ["combo", "perfect_chain"] else "Best: %d of %d")
		match metric:
			"combo":
				_label(goal_panel, "Only Excellent and Perfect captures count. A lower grade or a lost life breaks the streak. Your best updates when the journey ends.", 14)
			"perfect_chain":
				_label(goal_panel, "Only Perfect captures count. A lower grade or a lost life breaks the streak. Your best updates when the journey ends.", 14)

	var bests: VBoxContainer = _panel()
	_label(bests, "Personal bests", 20, Color.WHITE)
	var difficulty: OptionButton = OptionButton.new()
	difficulty.accessibility_name = "Record difficulty"
	difficulty.custom_minimum_size.y = 44.0
	for preset: String in WaveJourney.PRESET_NAMES:
		difficulty.add_item(preset)
	difficulty.select(_preset)
	difficulty.item_selected.connect(_select_preset)
	bests.add_child(difficulty)

	var best: Dictionary = _progress.records.get(WaveJourney.PRESET_NAMES[_preset], {})
	if best.is_empty():
		_label(bests, "Finish a journey on this difficulty to set your first record.", 15)
	else:
		_label(bests, "%d points · %d captures" % [best.get("score", 0), best.get("captures", 0)], 17, Color.WHITE)
		var combo: String = "×%d" % best["combo"] if int(best.get("combo", 0)) >= 2 else "None yet"
		_label(bests, "Best combo %s · Best precision %.1f%%" % [combo, 100.0 * best.get("precision", 0.0)], 14)
		var graph: ScoreChart = ScoreChart.new()
		graph.set_scores(best.get("recent", []))
		bests.add_child(graph)
		_label(bests, "Recent scores, oldest to newest", 13)
	var daily_button: Button = _button(_content, "Daily Resonance")
	daily_button.pressed.connect(_show_section.bind(3))


func _select_preset(index: int) -> void:
	_preset = index
	_show_section(1)


func _show_awards() -> void:
	var metrics: Dictionary = _progress.metrics
	var earned: PackedStringArray = _progress.unlocked_achievements()
	var summary: VBoxContainer = _panel()
	_label(summary, Achievements.rank_for(earned.size()), 23, Color.WHITE)
	var total: int = 0
	for entries: Array in Achievements.GROUPS.values():
		total += entries.size()
	_label(summary, "%d of %d achievements earned" % [earned.size(), total], 15, ACCENT)
	for category: String in Achievements.GROUPS:
		var accent: Color = Illustrations.accent(category)
		var panel: VBoxContainer = _panel(accent)
		var entries: Array = Achievements.GROUPS[category]
		var achieved: int = 0
		for entry: Array in entries:
			achieved += int(earned.has(entry[0]))
		var heading: HBoxContainer = HBoxContainer.new()
		heading.add_theme_constant_override("separation", 12)
		panel.add_child(heading)
		Illustrations.add_to(heading, category, 66.0)
		var heading_text: VBoxContainer = VBoxContainer.new()
		heading_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		heading_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		heading.add_child(heading_text)
		_label(heading_text, category, 20, Color.WHITE)
		_label(heading_text, "%d of %d earned" % [achieved, entries.size()], 14, accent)
		for entry: Array in entries:
			var value: int = mini(int(metrics.get(entry[2], 0)), int(entry[3]))
			var complete: bool = earned.has(entry[0])
			var title: String = String(entry[0]) + (" · Earned" if complete else "")
			_label(panel, title, 16, accent if complete else Color.WHITE)
			var description: String = entry[1]
			if not complete and int(entry[3]) > 1:
				description += "  (%d / %d)" % [value, entry[3]]
			_label(panel, description, 13)


func _show_daily() -> void:
	_daily_date = DailyResonance.today()
	var completed: int = _progress.missions_completed(_daily_date)
	var best: Dictionary = _progress.daily.get(_daily_date, {})
	var total: int = DailyResonance.TASKS_PER_DAY
	var panel: VBoxContainer = _panel(ACCENT)
	var pairing: HBoxContainer = HBoxContainer.new()
	pairing.add_theme_constant_override("separation", 12)
	panel.add_child(pairing)
	_add_guide_portrait(pairing)
	var summary: VBoxContainer = VBoxContainer.new()
	summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pairing.add_child(summary)
	_label(summary, "Daily Resonance", 23, Color.WHITE)
	_label(summary, _daily_date, 14, ACCENT)
	_meter(summary, completed, total)
	if int(best.get("score", 0)) > 0:
		_label(panel, "Daily best  %d points" % int(best["score"]), 16)
	var play: Button = _button(panel, "Play journey")
	play.theme_type_variation = &"AstralPrimary"
	play.pressed.connect(_start_daily)
	for index: int in range(total):
		var mission: Array = DailyResonance.mission_for(_daily_date, index)
		var accent: Color = DailyResonance.ACCENTS[index]
		var task: VBoxContainer = _panel(accent)
		var status: String = "Upcoming"
		if index < completed:
			status = "Complete"
		elif index == completed:
			status = "In progress"
		_label(task, status, 13, accent if index <= completed else TEXT_COLOR)
		_label(task, mission[0], 20, Color.WHITE)
		_label(task, mission[1], 15)
		if index == completed and mission[2] == "daily_excellent":
			_meter(task, _progress.daily_capture_progress(_daily_date), int(mission[3]), accent)
	_label(_content, "Clear each goal during a regular journey. New goals arrive at local midnight.", 14)


func _add_guide_portrait(parent: HBoxContainer) -> void:
	var frame: PanelContainer = PanelContainer.new()
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(frame)
	var border: StyleBoxFlat = StyleBoxFlat.new()
	border.bg_color = Color("#100c21")
	border.border_color = Color("#c39e69")
	border.set_border_width_all(1)
	border.set_corner_radius_all(5)
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		border.set_content_margin(side, 4.0)
	frame.add_theme_stylebox_override("panel", border)
	var portrait: TextureRect = TextureRect.new()
	portrait.texture = GUIDE_PORTRAIT
	portrait.custom_minimum_size = Vector2(68.0, 82.0)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(portrait)


func _start_daily() -> void:
	if DailyResonance.today() != _daily_date:
		_show_section(3)
		return
	hide()
	daily_requested.emit()


func _meter(parent: Container, value: int, target: int, accent: Color = ACCENT,
		caption: String = "%d / %d") -> void:
	var meter: ProgressBar = ProgressBar.new()
	meter.show_percentage = false
	meter.max_value = target
	meter.value = mini(value, target)
	meter.custom_minimum_size.y = 6.0
	meter.add_theme_stylebox_override("background", _box(Color("#263950"), 0))
	meter.add_theme_stylebox_override("fill", _box(accent, 0))
	parent.add_child(meter)
	_label(parent, caption % [mini(value, target), target], 14, accent)


func _panel(accent: Color = Color.TRANSPARENT) -> VBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	var surface: StyleBoxTexture = get_theme_stylebox("panel", "PanelContainer").duplicate() as StyleBoxTexture
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		surface.set_content_margin(side, 15.0)
	if accent.a > 0.0:
		surface.modulate_color = Color.WHITE.lerp(accent, 0.24)
	panel.add_theme_stylebox_override("panel", surface)
	_content.add_child(panel)
	var body: VBoxContainer = VBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	panel.add_child(body)
	return body


func _box(color: Color, margin: int) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(10)
	if margin > 0:
		box.set_border_width_all(1)
		box.border_color = Color("#304a69")
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_content_margin(side, margin)
	return box


func _label(parent: Container, text: String, font_size: int, color: Color = TEXT_COLOR) -> Label:
	var label: Label = Label.new()
	label.text = text
	if font_size >= 19:
		label.theme_type_variation = &"AstralHeading"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func _button(parent: Container, title: String) -> Button:
	var button: Button = Button.new()
	button.text = title
	button.custom_minimum_size.y = 44.0
	parent.add_child(button)
	return button
