extends RefCounted

enum Shape { SWAN, MOTH, FOX, LYRE, LEVIATHAN, CROWN, COUNT }

const FIRST_STAR_COST: int = 300
const COST_STEP: int = 100
const FIRST_SHAPE_STARS: int = 5
const LEGACY_SWAN_TOTAL: int = FIRST_STAR_COST * FIRST_SHAPE_STARS
const ATLAS_STARS: int = 45
const TOTAL: int = 112500
const NAMES: Array[String] = ["Swan", "Moth", "Fox", "Lyre", "Leviathan", "Crown"]
const REWARDS: Array[String] = [
	"Moonlit Archive", "Mothdust", "Emberlight Den", "Lullaby of the Lyre", "Aurora Deep", "Regal Frame",
]
const DESCRIPTIONS: Array[String] = [
	"My universes background", "Violet trail on Perfect captures", "My universes background",
	"A soft ambient soundscape", "My universes background", "Engraved frame for saved universes",
]


static func is_background(index: int) -> bool:
	return index in [Shape.SWAN, Shape.FOX, Shape.LEVIATHAN]


static func star_count(shape: int) -> int:
	return FIRST_SHAPE_STARS + shape


static func first_star(shape: int) -> int:
	return floori(shape * (2.0 * FIRST_SHAPE_STARS + shape - 1) * 0.5)


static func cost(star: int) -> int:
	return FIRST_STAR_COST + COST_STEP * star


static func points_before_star(star: int) -> int:
	return FIRST_STAR_COST * star + floori(COST_STEP * star * (star - 1) * 0.5)


static func points_before_shape(shape: int) -> int:
	return points_before_star(first_star(shape))


static func completed_stars(points: int) -> int:
	var low: int = 0
	var high: int = ATLAS_STARS
	while low < high:
		var middle: int = floori((low + high + 1) * 0.5)
		if points >= points_before_star(middle):
			low = middle
		else:
			high = middle - 1
	return low


static func completed_shapes(points: int) -> int:
	for index in range(Shape.COUNT):
		if points < points_before_shape(index + 1):
			return index
	return Shape.COUNT


static func active_shape(points: int) -> int:
	return mini(completed_shapes(points), Shape.COUNT - 1)


static func migrate_swan_points(points: int) -> int:
	var old_points: int = clampi(points, 0, LEGACY_SWAN_TOTAL)
	var lit: int = floori(old_points / float(FIRST_STAR_COST))
	return points_before_star(lit) + old_points % FIRST_STAR_COST
