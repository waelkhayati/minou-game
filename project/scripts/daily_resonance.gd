extends RefCounted

const TASKS_PER_DAY: int = 3
const TYPE_COUNT: int = 20
const VARIANTS_PER_TYPE: int = 10
const LIBRARY_SIZE: int = TYPE_COUNT * VARIANTS_PER_TYPE
const FIRST_DAY: String = "2026-12-15"
const ACCENTS: Array[Color] = [Color("#8de4fa"), Color("#d1afff"), Color("#f5cb83")]


static func today() -> String:
	return Time.get_date_string_from_system()


static func mission_for(date: String, slot: int) -> Array:
	var days: int = floori((Time.get_unix_time_from_datetime_string(date)
		- Time.get_unix_time_from_datetime_string(FIRST_DAY)) / 86400.0)
	return library_entry(posmod(days * TASKS_PER_DAY + slot, LIBRARY_SIZE))


static func library_entry(index: int) -> Array:
	var tier: int = floori(index / float(TYPE_COUNT))
	var target: int
	match index % TYPE_COUNT:
		0:
			target = 20 + tier
			return ["Resonance", "Make %d Excellent or Perfect captures in one journey." % target, "excellent", target]
		1:
			target = 5 + tier
			return ["Starlight Streak", "Make %d Excellent or Perfect captures in a row." % target, "combo", target]
		2:
			target = 10000 + tier * 350
			return ["Unbroken Sky", "Earn %d points after this task starts, with all three hearts intact." % target, "flawless_score", target]
		3:
			target = 50 + tier
			return ["Fiftyfold Resonance" if tier == 0 else "Resonance Across Journeys",
				"Make %d Excellent or Perfect captures across journeys today." % target, "daily_excellent", target]
		4:
			target = 8 + tier
			return ["Perfect Orbit", "Make %d Perfect captures in one journey." % target, "perfect", target]
		5:
			return ["Crystal Chain", "Make %d Perfect captures in a row." % (3 + tier), "perfect_chain", 3 + tier]
		6:
			return ["Untouched Skies", "Make %d captures in one journey without losing a heart." % (12 + tier), "flawless_captures", 12 + tier]
		7:
			return ["Last Light", "Make %d captures on your last heart in one journey." % (5 + tier), "last_heart", 5 + tier]
		8:
			return ["Borrowed Seconds", "Make %d captures in the final second of a round in one journey." % (2 + tier), "late", 2 + tier]
		9:
			return ["Fourfold Sky", "Make %d captures with four or more waves in one journey." % (6 + tier), "four_waves", 6 + tier]
		10:
			return ["Sixfold Harmony", "Make %d Excellent or Perfect captures with six or more waves in one journey." % (4 + tier), "six_excellent", 4 + tier]
		11:
			return ["Deep Alignment", "Make %d Perfect captures with eight or more waves in one journey." % (2 + tier), "eight_perfect", 2 + tier]
		12:
			return ["Expert Expedition", "Make %d captures in one Expert journey." % (15 + tier), "expert", 15 + tier]
		13:
			return ["Master Resonance", "Make %d Excellent or Perfect captures in one Master journey." % (8 + tier), "master_excellent", 8 + tier]
		14:
			return ["Sapphire Precision", "Make %d Perfect captures in one Classic journey." % (10 + tier), "classic_perfect", 10 + tier]
		15:
			target = 5000 + tier * 750
			return ["Astral Ascent", "Earn %d points in one journey after this task starts." % target, "score", target]
		16:
			return ["Steady Orbit", "Make %d Great-or-better captures in a row." % (8 + tier), "great_chain", 8 + tier]
		17:
			return ["Twin Stars", "Make %d Perfect captures with exactly two waves in one journey." % (4 + tier), "two_perfect", 4 + tier]
		18:
			return ["Heart of a Star", "Make %d Excellent or Perfect captures in a row on your last heart." % (3 + tier), "last_heart_chain", 3 + tier]
		_:
			return ["Quickening", "Make %d captures within the first three seconds of a round in one journey." % (8 + tier), "early", 8 + tier]
