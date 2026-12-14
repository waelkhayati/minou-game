extends SceneTree

const EXPECTED_VALUES: Array[int] = [1071229915, 1218197195, 260040046, 2616948768]


func _initialize() -> void:
	if not ClassDB.class_exists("GenesisProbe"):
		printerr("FAIL: GenesisProbe is not registered")
		quit(1)
		return

	var probe: Object = ClassDB.instantiate("GenesisProbe")
	for sample_index in range(EXPECTED_VALUES.size()):
		var actual: int = int(probe.call("deterministic_value", 7, sample_index))
		if actual != EXPECTED_VALUES[sample_index]:
			printerr("FAIL: deterministic vector %d: %d" % [sample_index, actual])
			quit(1)
			return

	print("PASS: native deterministic golden vectors")
	quit(0)