@tool
extends EditorExportPlugin

const EMPTY_USAGE_KEYS := [
	"NSCameraUsageDescription",
	"NSPhotoLibraryUsageDescription",
	"NSMicrophoneUsageDescription",
]

var _pending_export_path := ""
var _cleaned := false


func _get_name() -> String:
	return "IOSPlistCleanup"


func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform.get_os_name() == "iOS"


func _export_begin(features: PackedStringArray, _is_debug: bool, path: String, _flags: int) -> void:
	_cleaned = false
	_pending_export_path = path if features.has("ios") else ""


func _end_generate_apple_embedded_project(path: String, _will_build_archive: bool) -> void:
	_strip_empty_usage_descriptions(path)


func _export_end() -> void:
	if _cleaned or _pending_export_path.is_empty():
		return
	_strip_empty_usage_descriptions.call_deferred(_pending_export_path)


func _strip_empty_usage_descriptions(export_path: String) -> void:
	if export_path.is_empty():
		return
	_cleaned = true

	var export_dir := export_path.get_base_dir()
	var project_name := export_path.get_file().get_basename()
	var app_dir := export_dir.path_join(project_name)
	var plist_path := app_dir.path_join(project_name + "-Info.plist")
	if FileAccess.file_exists(plist_path):
		var content := FileAccess.get_file_as_string(plist_path)
		if not content.is_empty():
			var updated := content
			for key in EMPTY_USAGE_KEYS:
				var regex := RegEx.new()
				regex.compile("(?m)^[ \\t]*<key>" + key + "</key>\\r?\\n[ \\t]*<string>\\s*</string>\\r?\\n?")
				updated = regex.sub(updated, "", true)
			if updated != content:
				var file := FileAccess.open(plist_path, FileAccess.WRITE)
				if file:
					file.store_string(updated)
					file.close()
					print("[IOSPlistCleanup] Removed empty unused NS*UsageDescription keys from: ", plist_path)

	var dir := DirAccess.open(app_dir)
	if dir == null:
		return
	for subdir in dir.get_directories():
		if not subdir.ends_with(".lproj"):
			continue
		var strings_path := app_dir.path_join(subdir).path_join("InfoPlist.strings")
		if not FileAccess.file_exists(strings_path):
			continue
		var strings_content := FileAccess.get_file_as_string(strings_path)
		if strings_content.is_empty():
			continue
		var strings_updated := strings_content
		for key in EMPTY_USAGE_KEYS:
			var regex := RegEx.new()
			regex.compile("(?m)^[ \\t]*\"?" + key + "\"?[ \\t]*=[ \\t]*\"\\s*\";\\r?\\n?")
			strings_updated = regex.sub(strings_updated, "", true)
		if strings_updated != strings_content:
			var sfile := FileAccess.open(strings_path, FileAccess.WRITE)
			if sfile:
				sfile.store_string(strings_updated)
				sfile.close()
				print("[IOSPlistCleanup] Removed empty unused NS*UsageDescription keys from: ", strings_path)
