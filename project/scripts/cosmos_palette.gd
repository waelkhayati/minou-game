extends RefCounted

const GALAXY_SHADER: Shader = preload("res://shaders/cosmos_background.gdshader")
const GALAXY_ATLAS: Texture2D = preload("res://brand/journey_galaxies.png")

const NAMES: Array[String] = ["Nebula", "Sacred", "Abyss", "Prism", "Inferno", "Silver"]
const BACKGROUNDS: Array[Color] = [
	Color("#080d19"), Color("#100d0a"), Color("#020d12"),
	Color("#090911"), Color("#130809"), Color("#08090d"),
]
const ACCENTS: Array[Color] = [
	Color("#5eead4"), Color("#fde68a"), Color("#99f6e4"),
	Color("#e879f9"), Color("#fbbf24"), Color("#e2e8f0"),
]
const TINTS: Array[Color] = [
	Color("#6366f1"), Color("#b7791f"), Color("#0891b2"),
	Color("#a855f7"), Color("#dc2626"), Color("#64748b"),
]
const WAVE_COLORS: Array[String] = [
	"60a5fa c084fc 22d3ee f472b6 818cf8 fbbf24 4ade80 fb923c e879f9 a5b4fc",
	"fbbf24 d97706 f5d0a9 f97316 fef3c7 fb7185 a3e635 fcd34d c084fc fda4af",
	"2dd4bf 38bdf8 4ade80 67e8f9 818cf8 a3e635 22d3ee c084fc 60a5fa fbbf24",
	"f472b6 a78bfa 38bdf8 facc15 4ade80 fb923c 22d3ee 818cf8 fbbf24 a3e635",
	"f97316 ef4444 fbbf24 fb7185 fda4af fdba74 fef08a e879f9 c084fc f5d0a9",
	"94a3b8 e2e8f0 64748b cbd5e1 f8fafc a5b4fc 67e8f9 d8b4fe fbcfe8 a7f3d0",
]


static func wave_colors(palette: int) -> Array[Color]:
	var colors: Array[Color] = []
	for hex in WAVE_COLORS[palette].split(" "):
		colors.append(Color("#" + hex))
	return colors


static func next_index(previous: int, rng: RandomNumberGenerator) -> int:
	var index: int = rng.randi_range(0, NAMES.size() - 2)
	return index + 1 if index >= previous else index


static func galaxy_material(index: int) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = GALAXY_SHADER
	material.set_shader_parameter("galaxy_atlas", GALAXY_ATLAS)
	material.set_shader_parameter("galaxy_index", index)
	material.set_shader_parameter("background", BACKGROUNDS[index])
	material.set_shader_parameter("tint", TINTS[index])
	return material
