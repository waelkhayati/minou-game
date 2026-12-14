extends Control

@onready var status_label: Label = $Status


func _ready() -> void:
	var rendering_method: String = RenderingServer.get_current_rendering_method()
	var adapter_name: String = RenderingServer.get_video_adapter_name()
	var probe_status: String = "native extension unavailable"

	if ClassDB.class_exists("GenesisProbe"):
		var probe: Object = ClassDB.instantiate("GenesisProbe")
		var sample: int = int(probe.call("deterministic_value", 7, 0))
		probe_status = "native PASS (%d)" % sample

	status_label.text = "%s\nGPU: %s" % [probe_status, adapter_name]
	print("GENESIS renderer=%s adapter=%s %s" % [rendering_method, adapter_name, probe_status])
	if OS.has_feature("android"):
		_measure_android_render_time()


func _measure_android_render_time() -> void:
	const WARMUP_FRAMES: int = 60
	const SAMPLE_FRAMES: int = 120
	var viewport_rid: RID = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport_rid, true)
	for frame in range(WARMUP_FRAMES):
		await RenderingServer.frame_post_draw

	var measured_frames: int = 0
	var total_ms: float = 0.0
	var max_ms: float = 0.0
	for frame in range(SAMPLE_FRAMES):
		await RenderingServer.frame_post_draw
		var gpu_ms: float = RenderingServer.viewport_get_measured_render_time_gpu(viewport_rid)
		if gpu_ms > 0.0:
			measured_frames += 1
			total_ms += gpu_ms
			max_ms = maxf(max_ms, gpu_ms)
	RenderingServer.viewport_set_measure_render_time(viewport_rid, false)

	if measured_frames == 0:
		print("BENCHMARK android_gpu unavailable (no positive GPU timings)")
		return
	print("BENCHMARK android_gpu measured_frames=%d/%d mean_ms=%.3f max_ms=%.3f" % [
		measured_frames, SAMPLE_FRAMES, total_ms / measured_frames, max_ms,
	])
