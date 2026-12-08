@tool
extends EditorPlugin
## Registers the Juice autoload when the plugin is enabled.

func _enable_plugin() -> void:
	if not ProjectSettings.has_setting("autoload/Juice"):
		add_autoload_singleton("Juice", "res://addons/shipkit_juice/juice.gd")


func _disable_plugin() -> void:
	if ProjectSettings.has_setting("autoload/Juice"):
		remove_autoload_singleton("Juice")
