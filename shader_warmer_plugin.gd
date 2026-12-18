@tool
extends EditorPlugin

const AUTOLOAD_NAME := "ShaderWarmer"
const AUTOLOAD_PATH := "res://addons/shader_warmer/shader_warmer.tscn"

const SETTINGS := {
	"addons/shader_warmer/shader_list_path": {
		"default": "res://addons/shader_warmer/shader_list.tres",
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_FILE,
		"hint_string": "*.tres,*.res",
	},
	"addons/shader_warmer/loading_screen_path": {
		"default": "res://addons/shader_warmer/loading_screen/shader_loading_screen.tscn",
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_FILE,
		"hint_string": "*.tscn,*.scn",
	},
}

func _enable_plugin() -> void:
	_register_settings()
	_register_autoload()
	# _initialize_addon()


func _disable_plugin() -> void:
	# _cleanup_addon()
	_remove_autoload()
	_remove_settings()


func _register_settings() -> void:
	var changed := false
	for setting_path: String in SETTINGS:
		var spec: Dictionary = SETTINGS[setting_path]
		var default_val: Variant = spec["default"]

		if not ProjectSettings.has_setting(setting_path):
			ProjectSettings.set_setting(setting_path, default_val)
			changed = true

		# Re-apply property info and initial value each activation so the Inspector
		# shows proper hints and reset-to-default behavior.
		ProjectSettings.set_initial_value(setting_path, default_val)
		ProjectSettings.add_property_info({
			"name": setting_path,
			"type": spec["type"],
			"hint": spec["hint"],
			"hint_string": spec["hint_string"],
		})

	if changed:
		ProjectSettings.save()


func _remove_settings() -> void:
	var changed := false
	for setting_path: String in SETTINGS:
		if ProjectSettings.has_setting(setting_path):
			ProjectSettings.set_setting(setting_path, null)
			changed = true

	if changed:
		ProjectSettings.save()


func _register_autoload() -> void:
	if not ProjectSettings.has_setting("autoload/" + AUTOLOAD_NAME):
		add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)


func _remove_autoload() -> void:
	if ProjectSettings.has_setting("autoload/" + AUTOLOAD_NAME):
		remove_autoload_singleton(AUTOLOAD_NAME)
