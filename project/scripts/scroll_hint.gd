extends PanelContainer

const TOUCH_DEADZONE: int = 8

var _scroll: ScrollContainer
var _caption: Label


static func attach(scroll: ScrollContainer) -> void:
	scroll.scroll_deadzone = TOUCH_DEADZONE
	for child: Node in scroll.get_children():
		enable_swipe_through(child)
	var hint := new()
	hint._scroll = scroll
	var parent: VBoxContainer = scroll.get_parent() as VBoxContainer
	parent.add_child(hint)
	parent.move_child(hint, scroll.get_index() + 1)


static func enable_swipe_through(node: Node) -> void:
	# A drag reaching ScrollContainer cancels the button's pending release action.
	if node is BaseButton:
		node.mouse_filter = Control.MOUSE_FILTER_PASS
		node.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	elif node is Container and node.mouse_filter == Control.MOUSE_FILTER_STOP:
		node.mouse_filter = Control.MOUSE_FILTER_PASS
	for child: Node in node.get_children():
		enable_swipe_through(child)


func _ready() -> void:
	hide()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	theme_type_variation = &"AstralMission"
	_caption = Label.new()
	_caption.add_theme_font_size_override("font_size", 12)
	_caption.add_theme_color_override("font_color", Color("#e8ca9c"))
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caption)
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var bar: VScrollBar = _scroll.get_v_scroll_bar()
	bar.changed.connect(_refresh, CONNECT_DEFERRED)
	bar.value_changed.connect(func(_value: float) -> void: _refresh())
	_scroll.resized.connect(_refresh, CONNECT_DEFERRED)
	_scroll.visibility_changed.connect(_refresh, CONNECT_DEFERRED)
	_refresh.call_deferred()


func _refresh() -> void:
	var bar: VScrollBar = _scroll.get_v_scroll_bar()
	var occupied_height: float = 0.0
	if visible:
		var stack: VBoxContainer = get_parent() as VBoxContainer
		occupied_height = size.y + stack.get_theme_constant("separation")
	visible = _scroll.visible and bar.max_value - bar.page > occupied_height + 1.0
	if visible:
		var at_bottom: bool = bar.value + bar.page >= bar.max_value - 1.0
		_caption.text = "Scroll back up  ↑" if at_bottom else "Scroll for more  ↓"

