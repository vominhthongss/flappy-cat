@tool
extends EditorExportPlugin
## Strips empty NS*UsageDescription keys that Godot writes by default into *-Info.plist
## and *.lproj/InfoPlist.strings, and appends localized NSUserTrackingUsageDescription
## to every <lang>.lproj/InfoPlist.strings of the iOS export.

const KEY := "NSUserTrackingUsageDescription"

const TEXTS := {
	"en": "This identifier will be used to deliver more relevant ads to you.",
	"vi": "Mã định danh này sẽ được dùng để hiển thị quảng cáo phù hợp hơn với bạn.",
	"ja": "この識別子は、あなたに合った広告を表示するために使用されます。",
	"fr": "Cet identifiant sera utilisé pour vous proposer des publicités plus pertinentes.",
	"de": "Diese Kennung wird verwendet, um dir relevantere Werbung anzuzeigen.",
	"zh_Hans": "此标识符将用于向您展示更相关的广告。",
	"zh_Hant": "此識別碼將用於向您顯示更相關的廣告。",
	"ko": "이 식별자는 회원님에게 더 관련성 높은 광고를 제공하는 데 사용됩니다.",
	"th": "ตัวระบุนี้จะใช้เพื่อแสดงโฆษณาที่ตรงกับความสนใจของคุณมากขึ้น",
}

const EMPTY_USAGE_KEYS := [
	"NSCameraUsageDescription",
	"NSPhotoLibraryUsageDescription",
	"NSMicrophoneUsageDescription",
]

var _pending_export_path := ""
var _cleaned := false


func _get_name() -> String:
	return "IosTrackingL10n"


func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform.get_os_name() == "iOS"


func _export_begin(features: PackedStringArray, _is_debug: bool, path: String, _flags: int) -> void:
	_cleaned = false
	_pending_export_path = path if features.has("ios") else ""


func _end_generate_apple_embedded_project(path: String, _will_build_archive: bool) -> void:
	_run_cleanup(path)


func _export_end() -> void:
	if _cleaned or _pending_export_path.is_empty():
		return
	_run_cleanup.call_deferred(_pending_export_path)


func _run_cleanup(export_path: String) -> void:
	if export_path.is_empty():
		return
	_cleaned = true
	var binary_dir := export_path.get_base_dir().path_join(export_path.get_file().get_basename())
	strip_empty_usage_descriptions(binary_dir)
	apply_to_dir(binary_dir)


static func text_for(lang: String) -> String:
	var code := lang.replace("-", "_")
	if TEXTS.has(code):
		return TEXTS[code]
	if code.begins_with("zh"):
		var traditional := "Hant" in code or "TW" in code or "HK" in code or "MO" in code
		return TEXTS["zh_Hant" if traditional else "zh_Hans"]
	var base := code.get_slice("_", 0)
	return TEXTS.get(base, TEXTS["en"])


## Appends the localized key to every *.lproj/InfoPlist.strings under binary_dir.
## Returns how many files were updated.
static func apply_to_dir(binary_dir: String) -> int:
	var dir := DirAccess.open(binary_dir)
	if dir == null:
		push_warning("[IosTrackingL10n] Export folder not found: %s" % binary_dir)
		return 0
	var updated := 0
	for sub in dir.get_directories():
		if not sub.ends_with(".lproj"):
			continue
		var file_path := binary_dir.path_join(sub).path_join("InfoPlist.strings")
		if not FileAccess.file_exists(file_path):
			continue
		var content := FileAccess.get_file_as_string(file_path)
		if KEY in content:
			continue
		var value := text_for(sub.trim_suffix(".lproj")).replace("\\", "\\\\").replace("\"", "\\\"")
		var sep := "" if (content.is_empty() or content.ends_with("\n")) else "\n"
		var next_text := "%s%s\"%s\" = \"%s\";\n" % [content, sep, KEY, value]
		var f := FileAccess.open(file_path, FileAccess.WRITE)
		if f == null:
			push_warning("[IosTrackingL10n] Cannot write %s" % file_path)
			continue
		f.store_string(next_text)
		f.close()
		updated += 1
	return updated


## Strips empty NS*UsageDescription keys that Godot writes by default into *-Info.plist
## and *.lproj/InfoPlist.strings so unused permission keys do not trigger App Store Connect ITMS-90683 warnings.
static func strip_empty_usage_descriptions(binary_dir: String) -> int:
	var dir := DirAccess.open(binary_dir)
	if dir == null:
		return 0
	var removed := 0
	for fname in dir.get_files():
		if not fname.ends_with("-Info.plist") and fname != "Info.plist":
			continue
		var plist_path := binary_dir.path_join(fname)
		var content := FileAccess.get_file_as_string(plist_path)
		var updated := content
		for usage_key in EMPTY_USAGE_KEYS:
			var rx := RegEx.new()
			rx.compile("[ \\t]*<key>%s</key>\\r?\\n[ \\t]*<string>\\s*</string>\\r?\\n?" % usage_key)
			var next_text := rx.sub(updated, "", true)
			if next_text != updated:
				updated = next_text
				removed += 1
		if updated != content:
			var f := FileAccess.open(plist_path, FileAccess.WRITE)
			if f != null:
				f.store_string(updated)
				f.close()
	for sub in dir.get_directories():
		if not sub.ends_with(".lproj"):
			continue
		var strings_path := binary_dir.path_join(sub).path_join("InfoPlist.strings")
		if not FileAccess.file_exists(strings_path):
			continue
		var content := FileAccess.get_file_as_string(strings_path)
		var updated := content
		for usage_key in EMPTY_USAGE_KEYS:
			var rx := RegEx.new()
			rx.compile("(?m)^[ \\t]*\"?%s\"?[ \\t]*=[ \\t]*\"\\s*\";\\r?\\n?" % usage_key)
			var next_text := rx.sub(updated, "", true)
			if next_text != updated:
				updated = next_text
				removed += 1
		if updated != content:
			var f := FileAccess.open(strings_path, FileAccess.WRITE)
			if f != null:
				f.store_string(updated)
				f.close()
	return removed
