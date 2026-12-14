extends RefCounted

const MISSIONS: Array[Array] = [
	["First Constellation", "Make five captures", "captures", 5],
	["Stillpoint", "Make one Perfect capture", "perfect", 1],
	["Starlight Streak", "Get three Excellent or Perfect captures in a row", "combo", 3],
]


static func today() -> String:
	return Time.get_date_string_from_system()


static func mission_for(date: String, index: int) -> Array:
	var ordinal: int = int(Time.get_unix_time_from_datetime_string(date) / 86400.0)
	return MISSIONS[posmod(ordinal + index, MISSIONS.size())]
