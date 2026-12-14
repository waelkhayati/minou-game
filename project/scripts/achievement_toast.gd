extends PanelContainer
## Displays one earned achievement at a time while the gameplay HUD is visible.

const DISPLAY_SECONDS: float = 2.4
const FADE_SECONDS: float = 0.25

var reduced_motion: bool
var _queued: PackedStringArray
var _remaining: float

@onready var _name: Label = %AchievementName


func _ready() -> void:
	set_process(false)


func enqueue(names: PackedStringArray) -> void:
	_queued.append_array(names)
	if _remaining <= 0.0:
		_show_next()


func clear() -> void:
	_queued.clear()
	_remaining = 0.0
	set_process(false)
	hide()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_remaining -= delta
	if _remaining <= 0.0:
		_show_next()
	elif not reduced_motion:
		modulate.a = clampf(_remaining / FADE_SECONDS, 0.0, 1.0)


func _show_next() -> void:
	if _queued.is_empty():
		set_process(false)
		hide()
		return
	_name.text = _queued[0]
	_queued.remove_at(0)
	_remaining = DISPLAY_SECONDS
	modulate.a = 1.0
	set_process(true)
	show()
