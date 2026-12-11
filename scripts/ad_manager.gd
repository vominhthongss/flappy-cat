extends Node
## Lớp bọc Google AdMob (plugin "AdMob" của Poing Studios v5, nằm ở addons/admob).
##
## Thiết kế riêng cho Flappy Cat:
## - CHỈ dùng 2 định dạng quảng cáo: Banner (ở đáy) + Rewarded (hồi sinh giữ chuỗi).
##   KHÔNG dùng Interstitial để tránh gián đoạn nhịp chơi arcade.
## - KHÔNG tham chiếu trực tiếp class của plugin => project chạy/biên dịch sạch
##   trên editor, desktop và web khi không nạp binary mobile.
## - Banner thích ứng (anchored adaptive) chỉ hiện ở Title Menu / Pause / Game Over,
##   ẩn hoàn toàn lúc đang bay (READY / PLAYING) để tránh bấm nhầm và không che gameplay.
## - Xin đồng ý UMP / GDPR trước khi khởi tạo SDK; giới hạn nội dung PG.

signal rewarded_finished(tag: String, earned: bool)
signal privacy_status_changed
signal toast_requested(key: String)

## false: bản debug/editor tự dùng TEST_IDS; bản release (nộp store) dùng PROD_IDS.
## Đổi thành true nếu muốn bản release test nội bộ (TestFlight / Internal Testing) vẫn chạy ads test.
const FORCE_TEST_IDS := false
const BANNER_ENABLED := true
## Khoảng đệm (px ảo, viewport 390 ngang) giữa nút bấm gần nhất và mép trên banner (~20dp).
const BANNER_GAP := 20.0
const BANNER_FALLBACK_DP := Vector2(320, 50)
## Bản debug desktop/editor: vẽ banner giả đúng kích thước để canh bố cục (tắt trên Web).
const SIMULATE_BANNER_IN_DEBUG := true
const MAX_AD_CONTENT_RATING := "PG"

const TEST_IDS := {
	"Android": {
		"banner": "ca-app-pub-3940256099942544/6300978111",
		"rewarded": "ca-app-pub-3940256099942544/5224354917",
	},
	"iOS": {
		"banner": "ca-app-pub-3940256099942544/2934735716",
		"rewarded": "ca-app-pub-3940256099942544/1712485313",
	},
}

## Ad Unit ID riêng của Flappy Cat (AdMob Console).
const PROD_IDS := {
	"Android": {
		"banner": "ca-app-pub-4353954491556133/7424492505",
		"rewarded": "ca-app-pub-4353954491556133/3286323989",
	},
	"iOS": {
		"banner": "ca-app-pub-4353954491556133/8933015295",
		"rewarded": "ca-app-pub-4353954491556133/6107541406",
	},
}

var _classes := {}
var _plugin_ok := false
var _initialized := false
var _sdk_ready := false
var _rewarded: Variant = null
var _banner: Variant = null
var _banner_wanted := false
var _loading_rewarded := false
var _showing_rewarded := false
var _reward_tag := ""
var _reward_earned := false
var _reward_callback: Callable = Callable()
var _consent_form: Variant = null
var _keep_alive: Array = []
var _banner_dp := Vector2.ZERO
var _fake_banner: Control = null
var _safe_bottom_px := 0.0
var _stage_rect := Rect2()
var screenshot_mode := false


static func use_test_ids() -> bool:
	return FORCE_TEST_IDS or OS.is_debug_build()


static func privacy_policy_url(lang: String = "") -> String:
	return _site_page_url("app_info/privacy_policy_path", "/flappy-cat/policy.html", lang)


static func support_url(lang: String = "") -> String:
	return _site_page_url("app_info/support_path", "/flappy-cat/", lang)


## website + path, plus ?lang=xx (game language code, e.g. zh_CN) so the page opens in the same language.
static func _site_page_url(setting: String, default_path: String, lang: String) -> String:
	var site := String(ProjectSettings.get_setting("app_info/website", "https://donutbitestudio.com"))
	var path := String(ProjectSettings.get_setting(setting, default_path))
	var url := site.rstrip("/") + "/" + path.lstrip("/")
	return url + "?lang=" + lang.uri_encode() if lang != "" else url


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_plugin_ok = _detect_plugin()
	if _plugin_ok:
		_start_consent_flow()
	else:
		print("[AdManager] Chưa có plugin mobile AdMob -> chế độ giả lập (debug) / tắt ads (web release).")


func _start_consent_flow() -> void:
	if OS.get_name() == "iOS":
		# iOS 15+: wait until UIApplication reaches Active state so ATT prompt is not silently skipped.
		await get_tree().create_timer(0.6).timeout
	_request_consent()


func _detect_plugin() -> bool:
	if OS.get_name() != "Android" and OS.get_name() != "iOS":
		return false
	for c in ProjectSettings.get_global_class_list():
		_classes[String(c["class"])] = String(c["path"])
	return _classes.has("MobileAds") and _classes.has("AdRequest") and _classes.has("RewardedAdLoader")


func _cls(cls_name: String) -> Variant:
	if not _classes.has(cls_name):
		return null
	return load(String(_classes[cls_name]))


func _unit_id(kind: String) -> String:
	var table: Dictionary = TEST_IDS if use_test_ids() else PROD_IDS
	var os_name := OS.get_name()
	if not table.has(os_name):
		return ""
	return String(table[os_name].get(kind, ""))


func _script_has(cls: Variant, fn_name: String) -> bool:
	if not (cls is Script):
		return false
	for m in (cls as Script).get_script_method_list():
		if String(m.get("name", "")) == fn_name:
			return true
	return false


func update_layout_bounds(stage_rect: Rect2, safe_bottom: float) -> void:
	_stage_rect = stage_rect
	_safe_bottom_px = safe_bottom
	if _fake_banner and is_instance_valid(_fake_banner):
		_reposition_fake_banner()


# ================================================================ Consent (UMP)
func _request_consent() -> void:
	var ump: Variant = _cls("UserMessagingPlatform")
	var params_cls: Variant = _cls("ConsentRequestParameters")
	if ump == null or params_cls == null:
		_init_sdk()
		return
	var params: Variant = params_cls.new()
	params.set("tag_for_under_age_of_consent", false)
	var info: Variant = ump.get("consent_information")
	if info == null:
		_init_sdk()
		return
	info.update(params, _on_consent_updated, _on_consent_failed)


func _on_consent_updated() -> void:
	privacy_status_changed.emit()
	var ump: Variant = _cls("UserMessagingPlatform")
	var info: Variant = ump.get("consent_information")
	_init_sdk_if_allowed()
	if info != null and info.has_method("get_is_consent_form_available") and info.get_is_consent_form_available():
		ump.load_consent_form(_on_form_loaded, _on_consent_failed)


func _on_form_loaded(form: Variant) -> void:
	_consent_form = form
	if _consent_status_is("REQUIRED"):
		form.show(_on_form_dismissed)
	else:
		_init_sdk_if_allowed()


func _on_form_dismissed(_err: Variant = null) -> void:
	privacy_status_changed.emit()
	_init_sdk_if_allowed()


func _on_consent_failed(_err: Variant = null) -> void:
	privacy_status_changed.emit()
	_init_sdk_if_allowed()


func _init_sdk_if_allowed() -> void:
	if can_request_ads():
		_init_sdk()
	else:
		print("[AdManager] Chưa được phép tải quảng cáo (chưa có đồng ý UMP).")


func can_request_ads() -> bool:
	if not _plugin_ok:
		return false
	var ump: Variant = _cls("UserMessagingPlatform")
	if ump == null:
		return true
	var info: Variant = ump.get("consent_information")
	if info == null:
		return true
	for fn in ["get_can_request_ads", "can_request_ads"]:
		if info.has_method(fn):
			return bool(info.call(fn))
	if _consent_status_known():
		return _consent_status_is("OBTAINED") or _consent_status_is("NOT_REQUIRED")
	return true


func _consent_status_known() -> bool:
	return _consent_status_is("OBTAINED") or _consent_status_is("NOT_REQUIRED") \
		or _consent_status_is("REQUIRED") or _consent_status_is("UNKNOWN")


func _consent_status_is(status_name: String) -> bool:
	var ump: Variant = _cls("UserMessagingPlatform")
	if ump == null:
		return false
	var info: Variant = ump.get("consent_information")
	if info == null or not info.has_method("get_consent_status"):
		return false
	var script: Script = info.get_script()
	if script == null:
		return false
	var consts := script.get_script_constant_map()
	if not consts.has("ConsentStatus"):
		return false
	var enum_map: Dictionary = consts["ConsentStatus"]
	return enum_map.has(status_name) and int(info.get_consent_status()) == int(enum_map[status_name])


func privacy_options_required() -> bool:
	if not _plugin_ok:
		return false
	var ump: Variant = _cls("UserMessagingPlatform")
	var info: Variant = ump.get("consent_information") if ump != null else null
	if info == null:
		return false
	if info.has_method("get_privacy_options_requirement_status"):
		var script: Script = info.get_script()
		var consts := script.get_script_constant_map() if script else {}
		var enum_map: Dictionary = consts.get("PrivacyOptionsRequirementStatus", {})
		if enum_map.has("REQUIRED"):
			return int(info.call("get_privacy_options_requirement_status")) == int(enum_map["REQUIRED"])
	if _consent_status_known():
		return not _consent_status_is("NOT_REQUIRED")
	return true


func show_privacy_options() -> void:
	if not _plugin_ok:
		toast_requested.emit("adPrivacyMobileOnly")
		return
	var ump: Variant = _cls("UserMessagingPlatform")
	if ump == null:
		return
	if _script_has(ump, "show_privacy_options_form"):
		ump.call("show_privacy_options_form", _on_privacy_dismissed)
		return
	ump.load_consent_form(_on_privacy_form_loaded, _on_privacy_form_failed)


func _on_privacy_form_loaded(form: Variant) -> void:
	_consent_form = form
	form.show(_on_privacy_dismissed)


func _on_privacy_form_failed(_e: Variant = null) -> void:
	toast_requested.emit("adPrivacyFailed")


func _on_privacy_dismissed(_e: Variant = null) -> void:
	privacy_status_changed.emit()


# ================================================================ SDK Init
func _init_sdk() -> void:
	if _initialized:
		return
	_initialized = true
	var mobile_ads: Variant = _cls("MobileAds")
	if mobile_ads == null:
		return
	_apply_request_configuration(mobile_ads)
	var listener_cls: Variant = _cls("OnInitializationCompleteListener")
	if listener_cls == null:
		mobile_ads.initialize()
		_on_sdk_ready()
		return
	var listener: Variant = listener_cls.new()
	listener.set("on_initialization_complete", _on_sdk_ready)
	_keep_alive.append(listener)
	mobile_ads.initialize(listener)


func _on_sdk_ready(_status: Variant = null) -> void:
	if _sdk_ready:
		return
	_sdk_ready = true
	_load_rewarded()
	if _banner_wanted:
		show_banner()


func _apply_request_configuration(mobile_ads: Variant) -> void:
	var cfg_cls: Variant = _cls("RequestConfiguration")
	if cfg_cls == null or not _script_has(mobile_ads, "set_request_configuration"):
		return
	var cfg: Variant = cfg_cls.new()
	var consts: Dictionary = (cfg_cls as Script).get_script_constant_map() if cfg_cls is Script else {}
	var rating: Variant = consts.get("MAX_AD_CONTENT_RATING_" + MAX_AD_CONTENT_RATING)
	if rating != null:
		cfg.set("max_ad_content_rating", rating)
	mobile_ads.call("set_request_configuration", cfg)


# ================================================================ Rewarded Ad
## Có nên hiển thị nút "Xem quảng cáo để tiếp tục" không.
## Trên mobile (Android/iOS): luôn hiện (nếu chưa tải xong bấm vào sẽ báo đang tải).
## Trên editor/desktop debug: hiện để test luồng giả lập.
## Trên bản Web release (không có AdMob): ẩn để tránh nút không hoạt động.
func should_show_rewarded_button() -> bool:
	if _plugin_ok:
		return true
	return OS.is_debug_build() and not OS.has_feature("web")


func is_rewarded_ready() -> bool:
	if not _plugin_ok:
		return OS.is_debug_build() and not OS.has_feature("web")
	return _rewarded != null


func is_showing_rewarded() -> bool:
	return _showing_rewarded


func _load_rewarded() -> void:
	if not _plugin_ok or not _sdk_ready or _loading_rewarded or _rewarded != null:
		return
	var loader_cls: Variant = _cls("RewardedAdLoader")
	var cb_cls: Variant = _cls("RewardedAdLoadCallback")
	var req_cls: Variant = _cls("AdRequest")
	if loader_cls == null or cb_cls == null or req_cls == null:
		return
	_loading_rewarded = true
	var cb: Variant = cb_cls.new()
	cb.set("on_ad_failed_to_load", _on_rewarded_failed)
	cb.set("on_ad_loaded", _on_rewarded_loaded)
	_keep_alive.append(cb)
	var loader: Variant = loader_cls.new()
	_keep_alive.append(loader)
	loader.load(_unit_id("rewarded"), req_cls.new(), cb)


func _on_rewarded_failed(_e: Variant = null) -> void:
	_loading_rewarded = false
	get_tree().create_timer(30.0).timeout.connect(_load_rewarded)


func _on_rewarded_loaded(ad: Variant) -> void:
	_loading_rewarded = false
	_rewarded = ad
	ad.set("full_screen_content_callback", _make_fullscreen_cb())


func _on_user_earned(_item: Variant = null) -> void:
	_reward_earned = true


## Hiện quảng cáo có thưởng. callback(earned: bool) luôn được gọi đúng 1 lần.
func show_rewarded(tag: String, callback: Callable = Callable(), lang: String = "en") -> void:
	if _showing_rewarded:
		return
	_reward_tag = tag
	_reward_earned = false
	_reward_callback = callback

	if not _plugin_ok:
		if OS.is_debug_build() and not OS.has_feature("web"):
			_showing_rewarded = true
			_simulate_rewarded(lang)
		else:
			toast_requested.emit("adNotReady")
			_finish_reward(false)
		return

	if _rewarded == null:
		toast_requested.emit("adLoading")
		_load_rewarded()
		_finish_reward(false)
		return

	var listener_cls: Variant = _cls("OnUserEarnedRewardListener")
	var listener: Variant = listener_cls.new() if listener_cls != null else null
	if listener != null:
		listener.set("on_user_earned_reward", _on_user_earned)
		_keep_alive.append(listener)

	_showing_rewarded = true
	SoundFX.set_ad_mute(true)
	_rewarded.show(listener)


func _make_fullscreen_cb() -> Variant:
	var cls: Variant = _cls("FullScreenContentCallback")
	if cls == null:
		return null
	var cb: Variant = cls.new()
	cb.set("on_ad_dismissed_full_screen_content", _on_fs_dismissed)
	cb.set("on_ad_failed_to_show_full_screen_content", _on_fs_failed)
	_keep_alive.append(cb)
	return cb


func _on_fs_dismissed() -> void:
	_on_fullscreen_closed()


func _on_fs_failed(_e: Variant = null) -> void:
	_on_fullscreen_closed()


func _on_fullscreen_closed() -> void:
	SoundFX.set_ad_mute(false)
	if _rewarded != null:
		_rewarded.destroy()
	_rewarded = null
	call_deferred("_finish_reward", _reward_earned)
	_load_rewarded()


func _finish_reward(earned: bool) -> void:
	_showing_rewarded = false
	SoundFX.set_ad_mute(false)
	var cb := _reward_callback
	_reward_callback = Callable()
	rewarded_finished.emit(_reward_tag, earned)
	if cb.is_valid():
		cb.call(earned)


func _simulate_rewarded(lang: String) -> void:
	SoundFX.set_ad_mute(true)
	var layer := CanvasLayer.new()
	layer.layer = 120
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.13, 0.09, 0.94)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	var lbl := Label.new()
	lbl.text = I18n.t(lang, "adSimulated")
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_override("font", UiFonts.chakra(700))
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", Color("#fef6e0"))
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.add_child(lbl)
	layer.add_child(bg)
	get_tree().root.add_child(layer)
	await get_tree().create_timer(1.4).timeout
	if is_instance_valid(layer):
		layer.queue_free()
	_reward_earned = true
	_finish_reward(true)


# ================================================================ Banner Ad
func _simulating_banner() -> bool:
	if screenshot_mode:
		return false
	return SIMULATE_BANNER_IN_DEBUG and not _plugin_ok and OS.is_debug_build() and not OS.has_feature("web")


func _screen_width_dp() -> float:
	var dpi := float(DisplayServer.screen_get_dpi())
	var px := float(DisplayServer.window_get_size().x)
	return px * 160.0 / maxf(dpi, 120.0)


func banner_size_dp() -> Vector2:
	if _banner_dp != Vector2.ZERO:
		return _banner_dp
	var w := _screen_width_dp()
	return Vector2(w, clampf(roundf(w * 0.15), 50.0, 90.0))


func _dp_to_virtual(dp: float) -> float:
	var dpi := float(DisplayServer.screen_get_dpi())
	var px := dp * maxf(dpi, 120.0) / 160.0
	var win := float(DisplayServer.window_get_size().x)
	var vp := get_viewport().get_visible_rect().size.x if get_viewport() else 390.0
	return px * vp / maxf(win, 1.0)


## Chiều cao (pixel ảo) cần chừa ở đáy UI cho banner + khoảng trống BANNER_GAP.
func banner_reserved_height() -> float:
	if not BANNER_ENABLED:
		return 0.0
	if not _plugin_ok and not _simulating_banner():
		return 0.0
	return _dp_to_virtual(banner_size_dp().y) + BANNER_GAP


func show_banner() -> void:
	_banner_wanted = true
	if _simulating_banner():
		_show_fake_banner()
		return
	if not BANNER_ENABLED or not _plugin_ok or not _sdk_ready:
		return
	if _banner != null:
		if _banner.has_method("show"):
			_banner.show()
		return
	var view_cls: Variant = _cls("AdView")
	var size_cls: Variant = _cls("AdSize")
	var pos_cls: Variant = _cls("AdPosition")
	var req_cls: Variant = _cls("AdRequest")
	if view_cls == null or size_cls == null or pos_cls == null or req_cls == null:
		return

	var ad_size: Variant = null
	if _script_has(size_cls, "get_current_orientation_anchored_adaptive_banner_ad_size"):
		ad_size = size_cls.call("get_current_orientation_anchored_adaptive_banner_ad_size", int(_screen_width_dp()))
	if ad_size == null:
		ad_size = size_cls.get("BANNER")
	if ad_size == null:
		ad_size = size_cls.new(int(BANNER_FALLBACK_DP.x), int(BANNER_FALLBACK_DP.y))

	var ad_pos: Variant = pos_cls.get("BOTTOM")
	if ad_pos == null:
		var values: Variant = pos_cls.get("Values")
		if values is Dictionary:
			ad_pos = (values as Dictionary).get("BOTTOM")
	if ad_size == null or ad_pos == null:
		return

	if ad_size is Object and (ad_size as Object).get("height") != null:
		_banner_dp = Vector2(float((ad_size as Object).get("width")), float((ad_size as Object).get("height")))
	_banner = view_cls.new(_unit_id("banner"), ad_size, ad_pos)
	_banner.load_ad(req_cls.new())


func hide_banner() -> void:
	_banner_wanted = false
	if _fake_banner and is_instance_valid(_fake_banner):
		_fake_banner.queue_free()
		_fake_banner = null
	if _banner == null:
		return
	if _banner.has_method("hide"):
		_banner.hide()
	else:
		_banner.destroy()
		_banner = null


func _show_fake_banner() -> void:
	if _fake_banner and is_instance_valid(_fake_banner):
		_reposition_fake_banner()
		return
	var layer := CanvasLayer.new()
	layer.layer = 96
	var bar := ColorRect.new()
	bar.name = "Bar"
	bar.color = Color(0.11, 0.16, 0.12, 0.9)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lb := Label.new()
	lb.name = "Label"
	lb.text = "AdMob Banner (debug) %dx%d dp" % [int(banner_size_dp().x), int(banner_size_dp().y)]
	lb.add_theme_color_override("font_color", Color("#fef6e0"))
	lb.add_theme_font_override("font", UiFonts.chakra(600))
	lb.add_theme_font_size_override("font_size", 12)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(lb)
	layer.add_child(bar)
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(layer)
	add_child(holder)
	_fake_banner = holder
	_reposition_fake_banner()


func _reposition_fake_banner() -> void:
	if _fake_banner == null or not is_instance_valid(_fake_banner):
		return
	var layer := _fake_banner.get_child(0)
	if layer == null:
		return
	var bar: ColorRect = layer.get_node_or_null("Bar")
	if bar == null:
		return
	var vs := get_viewport().get_visible_rect().size
	var h := _dp_to_virtual(banner_size_dp().y)
	var x := _stage_rect.position.x if _stage_rect.size.x > 0 else 0.0
	var w := _stage_rect.size.x if _stage_rect.size.x > 0 else vs.x
	bar.position = Vector2(x, vs.y - _safe_bottom_px - h)
	bar.size = Vector2(w, h)
	var lb: Label = bar.get_node_or_null("Label")
	if lb != null:
		lb.size = bar.size
