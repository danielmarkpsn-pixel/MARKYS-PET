@tool
extends EditorPlugin
# Export plugin do EncanticsShare (Godot 4.x, Android plugin v2).
# So entra no APK quando o .aar compilado existir em bin/ e o export
# Android usar Gradle (gradle_build/use_gradle_build=true). Sem isso o
# jogo usa o fallback honesto: arquivo salvo + legenda copiada.

var export_plugin: AndroidExportPlugin

func _enter_tree() -> void:
	export_plugin = AndroidExportPlugin.new()
	add_export_plugin(export_plugin)

func _exit_tree() -> void:
	remove_export_plugin(export_plugin)
	export_plugin = null

class AndroidExportPlugin:
	extends EditorExportPlugin

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_name() -> String:
		return "EncanticsShare"

	func _get_android_libraries(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		if debug:
			return PackedStringArray(["encantics_share/bin/debug/EncanticsShare-debug.aar"])
		return PackedStringArray(["encantics_share/bin/release/EncanticsShare-release.aar"])

	func _get_android_dependencies(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		return PackedStringArray(["androidx.core:core:1.13.1"])
