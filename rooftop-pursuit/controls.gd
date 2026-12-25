extends RefCounted

const ACTIONS := ["jump", "slide", "fire", "reload", "phase", "pause", "menu", "grapple"]
## "phase" is the old name. It stays in saved bindings, so nobody loses theirs.
static func title(action: String) -> String: return "ENTANGLE" if action == "phase" else action.to_upper()
const KEYS := [[KEY_SPACE, KEY_W, KEY_UP], [KEY_S, KEY_DOWN], [KEY_F, -MOUSE_BUTTON_LEFT], [KEY_R], [KEY_E, KEY_SHIFT], [KEY_ESCAPE], [KEY_M], [KEY_Q, -MOUSE_BUTTON_RIGHT]]
const PAD := [[JOY_BUTTON_A], [JOY_BUTTON_B, JOY_BUTTON_DPAD_DOWN], [-1 - JOY_AXIS_TRIGGER_RIGHT], [JOY_BUTTON_X], [JOY_BUTTON_Y], [JOY_BUTTON_START], [], [-1 - JOY_AXIS_TRIGGER_LEFT]]
const PAD_NAMES := {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_START: "Start", JOY_BUTTON_DPAD_DOWN: "D-pad Down"}
var bindings := {}
var device := "key"
var capture_action := ""
var capture_device := "key"
var status := ""
var vibration := 2
var toggle_slide := false
var slide_latched := false
var use_shake := true
var contrast := false
var hud_size := 1.0
var flash_strength := 1.0
var music_volume := 1.0
var effects_volume := 1.0
var master_volume := 1.0
var active_axes := {}

func defaults() -> void:
	bindings = {}
	for index in ACTIONS.size():
		bindings[ACTIONS[index]] = {"key": KEYS[index].duplicate(), "pad": PAD[index].duplicate()}
	slide_latched = false
	install()

func restore(config: ConfigFile) -> void:
	defaults()
	var saved: Variant = config.get_value("controls", "bindings", {})
	if saved is Dictionary:
		for family in ["key", "pad"]:
			var candidate := {}
			var used := {}
			var valid := true
			for action in ACTIONS:
				var entry: Variant = saved.get(action, {})
				var codes: Variant = entry.get(family, bindings[action][family]) if entry is Dictionary else null
				# Older profiles may already use Q, right mouse or LT for another action.
				if action == "grapple" and entry is Dictionary and not entry.has(family):
					codes = bindings[action][family].filter(func(code: int) -> bool: return not used.has(code))
					if codes.is_empty():
						var alternatives := [KEY_G, KEY_C, KEY_V, KEY_T, KEY_H, KEY_Z, KEY_X, KEY_B] if family == "key" else [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_LEFT_STICK]
						for code in alternatives:
							if not used.has(code):
								codes.append(code)
								break
				var optional: bool = action == "grapple" or (family == "pad" and action == "menu")
				if not codes is Array or codes.size() > 3 or (codes.is_empty() and not optional):
					valid = false
					break
				for code in codes:
					if not code is int or event_for(family, code) == null or used.has(code):
						valid = false
						break
					used[code] = true
				if not valid: break
				candidate[action] = codes.duplicate()
			if valid:
				for action in ACTIONS: bindings[action][family] = candidate[action]
	install()
	vibration = int(setting(config, "vibration", 2.0, 0.0, 3.0))
	hud_size = setting(config, "hud_size", 1.0, 0.85, 1.2)
	flash_strength = setting(config, "flash_strength", 1.0, 0.0, 1.0)
	music_volume = setting(config, "music_volume", 1.0, 0.0, 1.0)
	effects_volume = setting(config, "effects_volume", 1.0, 0.0, 1.0)
	master_volume = setting(config, "master_volume", 1.0, 0.0, 1.0)
	toggle_slide = config.get_value("controls", "toggle_slide", false) == true
	use_shake = config.get_value("controls", "use_shake", true) == true
	contrast = config.get_value("controls", "contrast", false) == true

func setting(config: ConfigFile, name: String, fallback: float, minimum: float, maximum: float) -> float:
	var value: Variant = config.get_value("controls", name, fallback)
	return clampf(float(value), minimum, maximum) if (value is float or value is int) and is_finite(float(value)) else fallback

func save(config: ConfigFile) -> void:
	for key in ["bindings", "vibration", "hud_size", "flash_strength", "music_volume", "effects_volume", "master_volume", "toggle_slide", "use_shake", "contrast"]:
		config.set_value("controls", key, get(key))

func event_for(family: String, code: int) -> InputEvent:
	if family == "key":
		if code >= 32 and code < 0x800000:
			var key := InputEventKey.new()
			key.physical_keycode = code
			return key
		if code in [-MOUSE_BUTTON_LEFT, -MOUSE_BUTTON_RIGHT, -MOUSE_BUTTON_MIDDLE, -MOUSE_BUTTON_XBUTTON1, -MOUSE_BUTTON_XBUTTON2]:
			var mouse := InputEventMouseButton.new()
			mouse.button_index = -code
			return mouse
	else:
		if code >= 0 and code < JOY_BUTTON_MAX:
			var button := InputEventJoypadButton.new()
			button.button_index = code
			button.device = -1
			return button
		if code in [-1 - JOY_AXIS_TRIGGER_LEFT, -1 - JOY_AXIS_TRIGGER_RIGHT]:
			var axis := InputEventJoypadMotion.new()
			axis.axis = -1 - code
			axis.axis_value = 1.0
			axis.device = -1
			return axis
	return null

func install() -> void:
	for action in ACTIONS:
		var id: String = "runner_" + action
		if not InputMap.has_action(id): InputMap.add_action(id, 0.5)
		Input.action_release(id)
		InputMap.action_erase_events(id)
		for family in ["key", "pad"]:
			for code in bindings[action][family]:
				InputMap.action_add_event(id, event_for(family, code))

func event_code(event: InputEvent) -> int:
	if event is InputEventKey: return event.physical_keycode if event.physical_keycode != 0 else event.keycode
	if event is InputEventMouseButton: return -event.button_index
	if event is InputEventJoypadButton: return event.button_index
	if event is InputEventJoypadMotion: return -1 - event.axis
	return -1000

func action_for(event: InputEvent, family: String) -> String:
	var code := event_code(event)
	for action in ACTIONS:
		if code in bindings[action][family]: return action
	return ""

func bind_event(event: InputEvent, family: String) -> bool:
	var code := event_code(event)
	if (family == "key" and event is InputEventKey and event.keycode == KEY_ESCAPE) or (family == "pad" and event is InputEventJoypadButton and code == JOY_BUTTON_B):
		status = "Binding cancelled"
		capture_action = ""
		return true
	if family != capture_device: return false
	if event_for(family, code) == null:
		status = "Choose a key, mouse button, controller button or trigger"
		return true
	var existing := action_for(event, family)
	if not existing.is_empty() and existing != capture_action:
		status = "Already assigned to " + title(existing)
		return true
	bindings[capture_action][family] = [code]
	status = "Binding saved"
	capture_action = ""
	install()
	return true

func caption(action: String, family: String = "") -> String:
	if family.is_empty(): family = device
	var names := PackedStringArray()
	for code in bindings[action][family]:
		if family == "pad":
			names.append(PAD_NAMES.get(code, "RT" if code == -1 - JOY_AXIS_TRIGGER_RIGHT else ("LT" if code == -1 - JOY_AXIS_TRIGGER_LEFT else "Button %d" % (code + 1))))
		elif code < 0:
			names.append("Mouse %d" % -code)
		else:
			names.append(OS.get_keycode_string(code))
	return " / ".join(names) if not names.is_empty() else "Unbound"

func held(action: String) -> bool:
	return Input.is_action_pressed("runner_" + action)

func rumble(duration: float) -> void:
	if vibration == 0: return
	for pad in Input.get_connected_joypads():
		Input.start_joy_vibration(pad, vibration * 0.16, vibration * 0.1, duration)

func stop_rumble() -> void:
	for pad in Input.get_connected_joypads(): Input.stop_joy_vibration(pad)
