extends RefCounted

const EDGE_SHADER = preload("res://shaders/journey_portrait.gdshader")
const ATLAS: Texture2D = preload("res://brand/journey_illustrations.png")
const TILE_BY_NAME: Dictionary = {
	"Discovery": Vector2i(0, 0),
	"Precision": Vector2i(1, 0),
	"Combo": Vector2i(2, 0),
	"Mastery": Vector2i(0, 1),
	"Creation": Vector2i(1, 1),
	"Resilience": Vector2i(2, 1),
	"First Constellation": Vector2i(0, 2),
	"Stillpoint": Vector2i(1, 2),
	"Starlight Streak": Vector2i(2, 2),
}


const ACCENT_BY_NAME: Dictionary = {
	"Discovery": Color("#97caff"),
	"Precision": Color("#8de4fa"),
	"Combo": Color("#d1afff"),
	"Mastery": Color("#a4baff"),
	"Creation": Color("#f0b6db"),
	"Resilience": Color("#f5cb83"),
	"First Constellation": Color("#8de4fa"),
	"Stillpoint": Color("#a2eafa"),
	"Starlight Streak": Color("#d1afff"),
}


static func accent(name: String) -> Color:
	return ACCENT_BY_NAME[name]


static func illustration(name: String) -> Texture2D:
	var tile: Vector2i = TILE_BY_NAME[name]
	var cell: Vector2 = ATLAS.get_size() / 3.0
	var texture: AtlasTexture = AtlasTexture.new()
	texture.atlas = ATLAS
	texture.region = Rect2(Vector2(tile) * cell + Vector2.ONE, cell - Vector2(2.0, 2.0))
	texture.filter_clip = true
	return texture


static func add_to(parent: Container, art_name: String, edge: float) -> TextureRect:
	var portrait: TextureRect = TextureRect.new()
	portrait.texture = illustration(art_name)
	portrait.custom_minimum_size = Vector2(edge, edge)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(portrait)
	blend_edges(portrait)
	return portrait


static func blend_edges(portrait: TextureRect) -> void:
	var shader_material: ShaderMaterial = ShaderMaterial.new()
	shader_material.shader = EDGE_SHADER
	portrait.material = shader_material
	shader_material.set_shader_parameter("portrait_size", portrait.size)
	portrait.resized.connect(func() -> void:
		shader_material.set_shader_parameter("portrait_size", portrait.size))
