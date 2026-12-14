extends RefCounted
## Achievement thresholds shared by the journal and result feedback.

# Each entry is [name, requirement, metric key, threshold].
const GROUPS: Dictionary = {
	"Discovery": [
		["First Light", "Complete the tutorial", "tutorial", 1],
		["First Resonance", "Capture your first wave", "captures", 1],
		["Into Infinity", "Finish a journey", "runs", 1],
		["Chromatic Explorer", "Discover all six palettes", "palettes", 6],
		["Celestial Listener", "Discover all four soundscapes", "soundscapes", 4],
		["Multiverse", "Discover all 24 palette and soundscape pairings", "pairings", 24],
		["Stellar Pilgrim", "Finish 25 journeys", "runs", 25],
		["Eternal Voyager", "Finish 100 journeys", "runs", 100],
	],
	"Precision": [
		["Perfect Harmony", "Make a Perfect capture", "perfect", 1],
		["Crystal Clarity", "Make five consecutive Perfect captures", "perfect_chain", 5],
		["Starcut", "Make ten consecutive Perfect captures", "perfect_chain", 10],
		["Absolute Harmony", "Make twenty consecutive Perfect captures", "perfect_chain", 20],
		["Near Infinity", "Finish with at least 20 captures and 95% average precision", "precision_captures", 20],
		["Flawless Perception", "Make ten Perfect captures in one journey", "perfect", 10],
		["Pure Resonance", "Make a Perfect capture with ten waves", "perfect_waves", 10],
	],
	"Combo": [
		["Ignition", "Capture three rounds in a row", "streak", 3],
		["Surge", "Capture five rounds in a row", "streak", 5],
		["Overdrive", "Capture ten rounds in a row", "streak", 10],
		["Ascension", "Capture fifteen rounds in a row", "streak", 15],
		["Transcendence", "Capture twenty rounds in a row", "streak", 20],
		["Beyond Infinity", "Capture fifty rounds in a row", "streak", 50],
		["Harmonic Chain", "Make ten consecutive Excellent or Perfect captures", "combo", 10],
		["Stellar Continuum", "Make twenty consecutive Excellent or Perfect captures", "combo", 20],
	],
	"Mastery": [
		["Stellar Score", "Score at least 1,000 points", "score", 1000],
		["Astral Score", "Score at least 5,000 points", "score", 5000],
		["Infinite Score", "Score at least 10,000 points", "score", 10000],
		["Expert Precision", "Make ten captures in Expert", "expert_captures", 10],
		["Master Precision", "Make twenty captures in Master", "master_captures", 20],
		["Master Resonance", "Capture twenty rounds in a row in Master", "master_streak", 20],
		["Expert Voyager", "Make 25 captures in one Expert journey", "expert_captures", 25],
		["Event Horizon", "Make 40 captures in one Master journey", "master_captures", 40],
	],
	"Creation": [
		["First Universe", "Collect your first universe", "created", 1],
		["Written in the Stars", "Give a universe a name", "named", 1],
		["Constellation", "Collect ten universes", "created", 10],
		["Nebula Archive", "Collect 25 universes", "created", 25],
		["Many Worlds", "Collect fifty universes", "created", 50],
		["Infinite Gallery", "Collect one hundred universes", "created", 100],
		["Cosmic Atlas", "Collect 200 universes", "created", 200],
		["Beyond the Gallery", "Export a universe as an image", "exported", 1],
	],
	"Resilience": [
		["Last Light", "Make a capture with one life remaining", "last_life_chain", 1],
		["Against the Odds", "Capture ten rounds in a row on your last life", "last_life_chain", 10],
		["At the Edge", "Capture in the final half-second of a round", "last_moment", 1],
		["Unbroken", "Capture thirty rounds before losing a life", "full_lives", 30],
		["Deep Space", "Reach level twenty", "level", 20],
		["Unshaken", "Make 50 captures before losing a life", "full_lives", 50],
		["Last Star Standing", "Capture twenty rounds in a row on your last life", "last_life_chain", 20],
	],
}

const RANKS: Array[String] = ["Observer", "Seeker", "Harmonist", "Architect", "Virtuoso", "Celestial", "Infinite"]
const RANK_THRESHOLDS: Array[int] = [0, 3, 7, 12, 18, 24, 30]

const GOALS: Array[Array] = [
	["Make your first capture", "captures", 1],
	["Make three consecutive Excellent-or-better captures", "combo", 3],
	["Make a Perfect capture", "perfect", 1],
	["Reach 1,000 points in a journey", "score", 1000],
	["Make five consecutive Excellent-or-better captures", "combo", 5],
	["Make five consecutive Perfect captures", "perfect_chain", 5],
	["Reach 5,000 points in a journey", "score", 5000],
	["Make ten consecutive Excellent-or-better captures", "combo", 10],
	["Reach 10,000 points in a journey", "score", 10000],
]


static func unlocked(metrics: Dictionary) -> PackedStringArray:
	var earned: PackedStringArray
	for entries: Array in GROUPS.values():
		for entry: Array in entries:
			if int(metrics.get(entry[2], 0)) >= int(entry[3]):
				earned.append(entry[0])
	return earned


static func next_goal(metrics: Dictionary) -> Array:
	for goal: Array in GOALS:
		if int(metrics.get(goal[1], 0)) < int(goal[2]):
			return goal
	return []


static func rank_for(total: int) -> String:
	for index in range(RANK_THRESHOLDS.size() - 1, 0, -1):
		if total >= RANK_THRESHOLDS[index]:
			return RANKS[index]
	return RANKS[0]
