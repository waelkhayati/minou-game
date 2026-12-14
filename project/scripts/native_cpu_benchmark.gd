extends SceneTree

const ITERATIONS: int = 250000


func _initialize() -> void:
	if not ClassDB.class_exists("GenesisProbe"):
		printerr("FAIL: GenesisProbe is not registered")
		quit(1)
		return

	var probe: Object = ClassDB.instantiate("GenesisProbe")
	var checksum: int = 0
	var start_usec: int = Time.get_ticks_usec()
	for sample_index in range(ITERATIONS):
		checksum ^= int(probe.call("deterministic_value", 7, sample_index))
	var elapsed_usec: int = Time.get_ticks_usec() - start_usec
	var calls_per_second: float = float(ITERATIONS) * 1000000.0 / float(elapsed_usec)
	print("BENCHMARK host_cpu iterations=%d elapsed_us=%d calls_per_second=%.0f checksum=%d" % [
		ITERATIONS,
		elapsed_usec,
		calls_per_second,
		checksum,
	])
	quit(0)