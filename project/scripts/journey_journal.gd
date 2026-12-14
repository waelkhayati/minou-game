extends Control

const ScrollHint = preload("res://scripts/scroll_hint.gd")

const AstralBackdrop = preload("res://scenes/astral_backdrop.tscn")
const NavigationIcons = preload("res://scripts/menu_button.gd")
const Achievements = preload("res://scripts/journey_achievements.gd")
const Progress = preload("res://scripts/journey_progress.gd")
const DailyResonance = preload("res://scripts/daily_resonance.gd")
const WaveJourney = preload("res://scripts/wave_journey.gd")
const Illustrations = preload("res://scripts/journey_illustrations.gd")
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
var _preset: int
var _daily_date: String
var _daily_refresh: float


func _ready() -> void:
	add_child(AstralBackdrop.instantiate())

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
	for caption: String in ["Records", "Awards", "Daily"]:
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


func open(progress: Progress, daily: bool = false) -> void:
	_progress = progress
	show()
	_show_section(2 if daily else 0)


func _process(delta: float) -> void:
	if visible and _section == 2:
		_daily_refresh += delta
		if _daily_refresh >= 1.0:
			_daily_refresh = 0.0
			if DailyResonance.today() != _daily_date:
				_show_section(2)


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
			_show_records()
		1:
			_show_awards()
		2:
			_show_daily()
	ScrollHint.enable_swipe_through(_content)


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
		_meter(goal_panel, int(_progress.metrics.get(goal[1], 0)), int(goal[2]))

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
	daily_button.pressed.connect(_show_section.bind(2))


func _select_preset(index: int) -> void:
	_preset = index
	_show_section(0)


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
	var next: Array = [] if completed == DailyResonance.MISSIONS.size() else DailyResonance.mission_for(_daily_date, completed)
	var accent: Color = ACCENT if next.is_empty() else Illustrations.accent(next[0])
	var panel: VBoxContainer = _panel(accent)
	_label(panel, "Daily Resonance", 24, Color.WHITE)
	_label(panel, _daily_date, 14, accent)
	if not next.is_empty():
		var art: TextureRect = Illustrations.add_to(panel, next[0], 152.0)
		art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_label(panel, next[0], 22, accent)
		_label(panel, next[1], 15)
	else:
		var completed_art: HBoxContainer = HBoxContainer.new()
		completed_art.alignment = BoxContainer.ALIGNMENT_CENTER
		panel.add_child(completed_art)
		for index in range(DailyResonance.MISSIONS.size()):
			var mission: Array = DailyResonance.mission_for(_daily_date, index)
			Illustrations.add_to(completed_art, mission[0], 65.0)
		_label(panel, "Today's goals are complete", 21, ACCENT)
	_meter(panel, completed, DailyResonance.MISSIONS.size(), accent)
	if int(best.get("score", 0)) > 0:
		_label(panel, "Daily best  %d points" % int(best["score"]), 16)
	var play: Button = _button(panel, "Play journey")
	play.theme_type_variation = &"AstralPrimary"
	play.pressed.connect(_start_daily)
	_label(_content, "Clear each goal during a regular journey. New goals arrive at local midnight.", 14)


func _start_daily() -> void:
	if DailyResonance.today() != _daily_date:
		_show_section(2)
		return
	hide()
	daily_requested.emit()


func _meter(parent: Container, value: int, target: int, accent: Color = ACCENT) -> void:
	var meter: ProgressBar = ProgressBar.new()
	meter.show_percentage = false
	meter.max_value = target
	meter.value = mini(value, target)
	meter.custom_minimum_size.y = 6.0
	meter.add_theme_stylebox_override("background", _box(Color("#263950"), 0))
	meter.add_theme_stylebox_override("fill", _box(accent, 0))
	parent.add_child(meter)
	_label(parent, "%d / %d" % [mini(value, target), target], 14, accent)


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
