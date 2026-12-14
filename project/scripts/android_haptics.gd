extends RefCounted
## Reads the Android setting and opens Settings without changing it.

enum State { UNSET = -1, OFF = 0, ON = 1 }

const PREFERENCE_PATH: String = "user://haptics-v1.cfg"


static func supported() -> bool:
	if not Engine.has_singleton("AndroidRuntime"):
		return false
	var runtime: Object = Engine.get_singleton("AndroidRuntime")
	if runtime == null:
		return false
	var context: JavaObject = runtime.getApplicationContext()
	if context == null:
		return false
	var vibrator: JavaObject = context.getSystemService("vibrator")
	return vibrator != null and vibrator.hasVibrator()


static func system_state() -> State:
	if not Engine.has_singleton("AndroidRuntime"):
		return State.UNSET
	var runtime: Object = Engine.get_singleton("AndroidRuntime")
	if runtime == null:
		return State.UNSET
	var context: JavaObject = runtime.getApplicationContext()
	if context == null:
		return State.UNSET
	var settings_system: JavaClass = JavaClassWrapper.wrap("android.provider.Settings$System")
	if settings_system == null:
		return State.UNSET
	var state: Variant = settings_system.getInt(context.getContentResolver(), "haptic_feedback_enabled", -1)
	if JavaClassWrapper.get_exception() != null or typeof(state) != TYPE_INT:
		return State.UNSET
	return State.OFF if state == 0 else (State.ON if state == 1 else State.UNSET)


static func open_system_settings() -> bool:
	if not Engine.has_singleton("AndroidRuntime"):
		return false
	var runtime: Object = Engine.get_singleton("AndroidRuntime")
	if runtime == null:
		return false
	var activity: JavaObject = runtime.getActivity()
	var intent_class: JavaClass = JavaClassWrapper.wrap("android.content.Intent")
	if activity == null or intent_class == null:
		return false
	var intent: JavaObject = intent_class.Intent()
	intent.setAction("android.settings.SOUND_SETTINGS")
	activity.startActivity(intent)
	if JavaClassWrapper.get_exception() == null:
		return true
	intent.setAction("android.settings.SETTINGS")
	activity.startActivity(intent)
	return JavaClassWrapper.get_exception() == null


static func load_preference(path: String = PREFERENCE_PATH) -> State:
	var config: ConfigFile = ConfigFile.new()
	if config.load(path) != OK or config.get_value("haptics", "version", 0) != 1:
		return State.UNSET
	var enabled: Variant = config.get_value("haptics", "enabled", null)
	if typeof(enabled) != TYPE_BOOL:
		return State.UNSET
	return State.ON if enabled else State.OFF


static func save_preference(enabled: bool, path: String = PREFERENCE_PATH) -> Error:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("haptics", "version", 1)
	config.set_value("haptics", "enabled", enabled)
	var staged_path: String = path + ".tmp"
	var result: Error = config.save(staged_path)
	if result != OK:
		return result
	return DirAccess.rename_absolute(staged_path, path)
