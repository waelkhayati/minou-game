extends Control

const ScrollHint = preload("res://scripts/scroll_hint.gd")

const UniverseArt = preload("res://scripts/universe_art.gd")
const UniverseArchive = preload("res://scripts/universe_archive.gd")
const UniverseExport = preload("res://scripts/universe_export.gd")
const NavigationIcons = preload("res://scripts/menu_button.gd")
const Constellations = preload("res://scripts/constellation_catalog.gd")
const REGAL_FRAME: Texture2D = preload("res://brand/regal_universe_frame.svg")
const GALLERY_SKY: Texture2D = preload("res://brand/my_universes_sky.png")
const MOONLIT_SKY: Texture2D = preload("res://brand/moonlit_archive.png")
const EMBER_SKY: Texture2D = preload("res://brand/emberlight_den.png")
const AURORA_SKY: Texture2D = preload("res://brand/aurora_deep.png")
const FavoriteStarScript = preload("res://scripts/universe_favorite_star.gd")
const PAGE_SIZE: int = 12
const SORT_LABELS: Array[String] = ["Recent", "Score", "Precision", "Name"]

signal closed
signal universe_named
signal universe_exported

var archive: UniverseArchive
var _records: Array[Dictionary]
var _record: Dictionary = {}
var _page: int
var _grid_mode: bool = true
var _viewing_art: bool
var _exporting: bool
var _favorites_only: bool
var _is_favorite: bool
var _regal: bool

@onready var _frame: VBoxContainer = %Frame
@onready var _heading: Label = %Heading
@onready var _back: Button = %GalleryBack
@onready var _browse: VBoxContainer = %Browse
@onready var _sort: OptionButton = %GallerySort
@onready var _favorites: Button = %GalleryFavorites
@onready var _layout: Button = %GalleryLayout
@onready var _scroll: ScrollContainer = %GalleryScroll
@onready var _items: GridContainer = %Items
@onready var _pages: HBoxContainer = %Pages
@onready var _page_label: Label = %PageLabel
@onready var _previous: Button = %Previous
@onready var _next: Button = %Next
@onready var _empty: Label = %Empty
@onready var _detail: VBoxContainer = %GalleryDetail
@onready var _art: UniverseArt = %GalleryArt
@onready var _name: LineEdit = %UniverseName
@onready var _meta: Label = %UniverseMeta
@onready var _favorite: Button = %FavoriteUniverse
@onready var _favorite_star: Control = _favorite.get_node("Star") as Control
@onready var _status: Label = %GalleryStatus
@onready var _export_options: ConfirmationDialog = %ExportOptions
@onready var _shape: OptionButton = %ExportShape
@onready var _signature: CheckBox = %ExportSignature
@onready var _stats: CheckBox = %ExportStats
@onready var _delete: ConfirmationDialog = %DeleteUniverse
@onready var _fullscreen: UniverseArt = %FullscreenArt


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		go_back()
		get_viewport().set_input_as_handled()


func _ready() -> void:
	_update_art_frames()
	ScrollHint.attach(_scroll)
	ScrollHint.attach(%DetailScroll)
	NavigationIcons.set_action(_back, "Back")
	NavigationIcons.set_action(%CloseFullscreen, "Back")
	for text in SORT_LABELS:
		_sort.add_item(text)
	for text in ["Square · 1080 × 1080", "Portrait · 1080 × 1920", "Landscape · 1920 × 1080"]:
		_shape.add_item(text)
	_shape.select(0)
	_back.pressed.connect(go_back)
	_sort.item_selected.connect(func(_index: int) -> void: _reset_page())
	_favorites.pressed.connect(_toggle_favorites)
	_layout.pressed.connect(_toggle_layout)
	_previous.pressed.connect(func() -> void: _change_page(-1))
	_next.pressed.connect(func() -> void: _change_page(1))
	%SaveName.pressed.connect(_rename)
	_name.text_submitted.connect(func(_text: String) -> void: _rename())
	%SuggestName.pressed.connect(_suggest_name)
	_favorite.pressed.connect(_toggle_favorite)
	%ShowFullscreen.pressed.connect(_show_fullscreen)
	%CloseFullscreen.pressed.connect(go_back)
	%ExportUniverse.pressed.connect(func() -> void: _export_options.popup_centered())
	_export_options.confirmed.connect(_export_png)
	%RemoveUniverse.pressed.connect(_confirm_delete)
	_delete.confirmed.connect(_delete_selected)


static func constellation_background(index: int) -> Texture2D:
	match index:
		Constellations.Shape.SWAN:
			return MOONLIT_SKY
		Constellations.Shape.FOX:
			return EMBER_SKY
		Constellations.Shape.LEVIATHAN:
			return AURORA_SKY
		_:
			return GALLERY_SKY


func set_constellation_rewards(background: int, regal: bool) -> void:
	$DeepSpace.texture = constellation_background(background)
	if _regal != regal:
		_regal = regal
		_update_art_frames()


func _update_art_frames() -> void:
	for frame: PanelContainer in [_art.get_parent(), _fullscreen.get_parent()]:
		frame.remove_theme_stylebox_override("panel")
		var base: StyleBoxTexture = frame.get_theme_stylebox("panel") as StyleBoxTexture
		var border: StyleBoxTexture = _regal_style(base) if _regal else base.duplicate()
		for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			border.set_content_margin(side, 4.0)
		frame.add_theme_stylebox_override("panel", border)


func _regal_style(base: StyleBoxTexture) -> StyleBoxTexture:
	var border: StyleBoxTexture = base.duplicate()
	border.texture = REGAL_FRAME
	border.region_rect = Rect2(Vector2.ZERO, REGAL_FRAME.get_size())
	border.modulate_color = Color.WHITE
	return border


func open() -> void:
	show()
	_show_browse()


func open_record(record: Dictionary) -> void:
	if record.is_empty():
		open()
		return
	show()
	_select(record)


func go_back() -> void:
	if _exporting:
		return
	if _viewing_art:
		_viewing_art = false
		%Fullscreen.hide()
		_frame.show()
	elif _detail.visible:
		_show_browse()
	else:
		hide()
		closed.emit()


func _show_browse() -> void:
	_heading.text = "My universes"
	_record = {}
	_detail.hide()
	_browse.show()
	_records = archive.list_records()
	_refresh_browse()


func _reset_page() -> void:
	_page = 0
	_refresh_browse()


func _change_page(direction: int) -> void:
	_page += direction
	_refresh_browse()


func _toggle_layout() -> void:
	_grid_mode = not _grid_mode
	_layout.text = "List" if _grid_mode else "Grid"
	_reset_page()


func _toggle_favorites() -> void:
	_favorites_only = not _favorites_only
	_update_favorites_button()
	_reset_page()


func _update_favorites_button() -> void:
	_favorites.text = "Show all" if _favorites_only else "Show favorites"
	_favorites.accessibility_name = "Show all universes" if _favorites_only else "Show favorite universes"
	_favorites.tooltip_text = _favorites.accessibility_name


func _refresh_browse() -> void:
	var filtered: Array[Dictionary] = []
	for record in _records:
		if not _favorites_only or record.get("favorite", false):
			filtered.append(record)
	filtered.sort_custom(_compare)
	for child in _items.get_children():
		_items.remove_child(child)
		child.queue_free()

	_items.columns = 2 if _grid_mode else 1
	var page_count: int = maxi(1, ceili(float(filtered.size()) / PAGE_SIZE))
	_page = clampi(_page, 0, page_count - 1)
	_pages.visible = page_count > 1
	_page_label.text = "%d / %d" % [_page + 1, page_count]
	_previous.disabled = _page == 0
	_next.disabled = _page + 1 == page_count
	_empty.visible = filtered.is_empty()
	_scroll.visible = not filtered.is_empty()
	_empty.text = "No favorites yet" if _favorites_only else "Complete a journey with a capture to create your first universe."
	for index in range(_page * PAGE_SIZE, mini(filtered.size(), (_page + 1) * PAGE_SIZE)):
		_add_tile(filtered[index])
	_scroll.set_deferred("scroll_vertical", 0)


func _compare(left: Dictionary, right: Dictionary) -> bool:
	match _sort.selected:
		1:
			if left["score"] != right["score"]:
				return left["score"] > right["score"]
		2:
			if left["precision"] != right["precision"]:
				return left["precision"] > right["precision"]
		3:
			var name_order: int = UniverseArchive.title_for(left).nocasecmp_to(UniverseArchive.title_for(right))
			if name_order != 0:
				return name_order < 0
	if left["finished_at_utc"] != right["finished_at_utc"]:
		return left["finished_at_utc"] > right["finished_at_utc"]
	return left["id"] < right["id"]


func _add_tile(record: Dictionary) -> void:
	var tile: Button = Button.new()
	tile.custom_minimum_size = Vector2(0, 148 if _grid_mode else 188)
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tile.accessibility_name = UniverseArchive.title_for(record)
	if record.get("favorite", false):
		tile.accessibility_name += ", favorite"
	_items.add_child(tile)
	if _regal:
		for state: String in ["normal", "hover", "pressed"]:
			var base: StyleBoxTexture = tile.get_theme_stylebox(state) as StyleBoxTexture
			tile.add_theme_stylebox_override(state, _regal_style(base))

	var art: UniverseArt = UniverseArt.new()
	art.corner_radius = 8.0
	art.set_record(record)
	tile.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.offset_left = 7
	art.offset_right = -7
	art.offset_top = 7
	art.offset_bottom = -52

	var caption: Label = Label.new()
	caption.text = UniverseArchive.title_for(record)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.max_lines_visible = 2
	caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tile.add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	caption.offset_left = 8
	caption.offset_right = -8
	caption.offset_top = -51
	caption.offset_bottom = -3
	ScrollHint.enable_swipe_through(tile)
	tile.pressed.connect(_select.bind(record))
	if record.get("favorite", false):
		var star: Control = Control.new()
		star.set_script(FavoriteStarScript)
		tile.add_child(star)
		star.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		star.offset_left = -28.0
		star.offset_right = -4.0
		star.offset_top = 5.0
		star.offset_bottom = 29.0
		star.call("set_favorite", true)


func _select(record: Dictionary) -> void:
	_record = record
	_heading.text = "Your universe"
	_browse.hide()
	_detail.show()
	_art.set_record(record)
	_name.text = UniverseArchive.title_for(record)
	_is_favorite = record.get("favorite", false)
	_update_favorite_button()
	_status.text = ""
	var date: String = Time.get_date_string_from_unix_time(record["finished_at_utc"])
	var best_combo: int = record["best_combo"]
	var combo: String = " · Best combo ×%d" % best_combo if best_combo >= 2 else ""
	_meta.text = "%s · %d points · %d captures\n%.1f%% precision%s\n%s · %s\n%s" % [
		record["difficulty"], record["score"], record["capture_count"],
		100.0 * float(record["precision"]), combo,
		record["palette"], record["soundscape"], date]
	%DetailScroll.set_deferred("scroll_vertical", 0)


func _rename() -> void:
	var requested: String = _name.text.strip_edges()
	if requested.is_empty():
		_status.text = "Enter a name first."
		return
	if archive.update_details(_record, requested, _is_favorite) == OK:
		_name.text = UniverseArchive.title_for(_record)
		_name.release_focus()
		_status.text = "Name saved."
		universe_named.emit()
	else:
		_status.text = "Could not save the name."


func _suggest_name() -> void:
	var random_bytes: PackedByteArray = Crypto.new().generate_random_bytes(4)
	if random_bytes.size() != 4:
		return
	var seed: int = random_bytes.decode_u32(0)
	var suggestion: String = UniverseArchive.suggested_name(seed)
	_name.text = suggestion
	_status.text = "Tap Save to keep this name."


func _toggle_favorite() -> void:
	var enabled: bool = not _is_favorite
	if archive.update_details(_record, UniverseArchive.title_for(_record), enabled) != OK:
		_status.text = "Could not update favorites."
		return
	_is_favorite = enabled
	_update_favorite_button()
	_status.text = "Added to favorites." if enabled else "Removed from favorites."


func _update_favorite_button() -> void:
	_favorite_star.call("set_favorite", _is_favorite)
	var action: String = "Remove from favorites" if _is_favorite else "Add to favorites"
	_favorite.accessibility_name = action
	_favorite.tooltip_text = action


func _show_fullscreen() -> void:
	_viewing_art = true
	_frame.hide()
	_fullscreen.set_record(_record)
	%Fullscreen.show()


func _confirm_delete() -> void:
	_delete.dialog_text = "Delete “%s” from this device?" % UniverseArchive.title_for(_record)
	_delete.popup_centered()


func _delete_selected() -> void:
	if archive.delete_record(_record) == OK:
		_show_browse()
	else:
		_status.text = "Could not delete this universe."


func _export_png() -> void:
	if _exporting:
		return
	_exporting = true
	%ExportUniverse.disabled = true
	_status.text = "Exporting image…"
	var image: Image = await UniverseExport.render(self, _record,
		UniverseExport.DIMENSIONS[_shape.selected], _signature.button_pressed, _stats.button_pressed)
	var destination: String = UniverseExport.save(image, UniverseArchive.title_for(_record)) if image != null else ""
	if not destination.is_empty():
		_finish_export(destination, true)
	elif image == null or UniverseExport.choose_destination(image, UniverseArchive.title_for(_record), _finish_export) != OK:
		_finish_export("Could not export this image.", false)


func _finish_export(message: String, saved: bool) -> void:
	if saved:
		universe_exported.emit()
	_status.text = message
	%ExportUniverse.disabled = false
	_exporting = false
