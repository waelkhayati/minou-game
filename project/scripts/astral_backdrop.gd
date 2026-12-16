extends ColorRect

const CosmosPalette = preload("res://scripts/cosmos_palette.gd")

@export_range(0, 5) var galaxy_index: int = 0


func _ready() -> void:
	set_galaxy(galaxy_index)
	resized.connect(_resize_galaxy)


func set_galaxy(index: int) -> void:
	if material != null and galaxy_index == index:
		return
	galaxy_index = index
	material = CosmosPalette.galaxy_material(index)
	_resize_galaxy()


func _resize_galaxy() -> void:
	(material as ShaderMaterial).set_shader_parameter("viewport_size", size.max(Vector2.ONE))
