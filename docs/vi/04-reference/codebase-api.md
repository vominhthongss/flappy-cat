# Tài liệu Tra cứu Mã nguồn & API — Flappy Cat

> **Nhóm Diátaxis:** Reference · **Ngôn ngữ:** [English](../../en/04-reference/codebase-api.md) | Tiếng Việt

Tài liệu này liệt kê đầy đủ các class, Autoload singleton, signal, phương thức và hằng số cân chỉnh gameplay trong thư mục `scripts/`.

---

## 1. Các Autoload Singleton (`project.godot`)

### 1.1 `Storage` ([scripts/storage.gd](../../../scripts/storage.gd))
Lớp bọc lưu trữ key/value bền vững dùng `ConfigFile` (`user://flappy_cat_save.cfg`, mục `"save"`).
| Phương thức | Chữ ký | Mô tả |
| --- | --- | --- |
| `get_value` | `(key: String, default_value: Variant = null) -> Variant` | Đọc giá trị đã lưu hoặc trả về `default_value`. |
| `set_value` | `(key: String, value: Variant) -> void` | Ghi giá trị và lưu ngay ra `SAVE_PATH`. |

### 1.2 `SoundFX` ([scripts/sound_fx.gd](../../../scripts/sound_fx.gd))
Bộ tổng hợp âm thanh retro procedural (`44100 Hz`, 16-bit mono `AudioStreamWAV`, pool 10 `AudioStreamPlayer` xoay vòng, render dần 1 hiệu ứng mỗi khung hình).
| Phương thức | Chữ ký | Mô tả |
| --- | --- | --- |
| `is_muted` | `() -> bool` | Trả về trạng thái tắt âm của người dùng. |
| `set_muted` | `(mute: bool) -> void` | Lưu trạng thái tắt âm vào khóa `bamboo_cat_muted`. |
| `toggle_mute` | `() -> bool` | Đảo trạng thái tắt âm; phát `click` nếu bật lại; trả về trạng thái mới. |
| `set_ad_mute` | `(mute: bool) -> void` | Tắt âm tạm khi chiếu quảng cáo toàn màn hình (dừng các player đang phát khi `true`; không ghi đè mute người dùng). |
| `play_jump` / `play_fish_bonus` / `play_milestone` / `play_crash` / `play_click` | `() -> void` | Phát hiệu ứng âm thanh tổng hợp tương ứng. |
| `play_score` | `(streak_score: int) -> void` | Phát nốt ghi điểm theo âm giai ngũ cung (`PENTATONIC[streak_score % 6]`). |

### 1.3 `AdManager` ([scripts/ad_manager.gd](../../../scripts/ad_manager.gd))
Lớp bọc nạp động plugin Poing Studios AdMob v5.1.0 & UMP.
- **Signals:**
  - `rewarded_finished(tag: String, earned: bool)`
  - `privacy_status_changed`
  - `toast_requested(key: String)`
- **Hằng số chính:** `FORCE_TEST_IDS := false`, `BANNER_ENABLED := true`, `BANNER_GAP := 20.0`, `BANNER_FALLBACK_DP := Vector2(320, 50)`, `SIMULATE_BANNER_IN_DEBUG := true`, `MAX_AD_CONTENT_RATING := "PG"`.
- **Phương thức chính:**
  | Phương thức | Chữ ký | Mô tả |
  | --- | --- | --- |
  | `use_test_ids` | `static () -> bool` | Trả về `FORCE_TEST_IDS or OS.is_debug_build()`. |
  | `privacy_policy_url` | `static () -> String` | Ghép `app_info/website` + `app_info/privacy_policy_path`. |
  | `update_layout_bounds` | `(stage_rect: Rect2, safe_bottom: float) -> void` | Cập nhật vùng stage để đặt vị trí banner giả debug. |
  | `can_request_ads` | `() -> bool` | Kiểm tra quyền tải quảng cáo theo trạng thái đồng ý UMP. |
  | `privacy_options_required` | `() -> bool` | Xác định có cần hiện nút **Tùy chọn QC** ở chân trang không (EEA/UK). |
  | `show_privacy_options` | `() -> void` | Mở biểu mẫu tùy chọn quyền riêng tư UMP (bắn toast nếu không phải mobile/lỗi). |
  | `should_show_rewarded_button` | `() -> bool` | `true` trên mobile hoặc desktop debug; `false` trên Web release. |
  | `is_rewarded_ready` | `() -> bool` | Kiểm tra Rewarded Ad đã tải sẵn chưa (hoặc giả lập trên desktop debug). |
  | `is_showing_rewarded` | `() -> bool` | `true` khi đang chiếu quảng cáo có thưởng / giả lập. |
  | `show_rewarded` | `(tag: String, callback := Callable(), lang := "en") -> void` | Chiếu Rewarded Ad; luôn gọi `callback(earned: bool)` đúng 1 lần. |
  | `banner_size_dp` | `() -> Vector2` | Kích thước Anchored Adaptive Banner theo đơn vị dp. |
  | `banner_reserved_height` | `() -> float` | Chiều cao px ảo cần chừa ở đáy UI (`banner_dp.y -> px ảo + BANNER_GAP`). |
  | `show_banner` / `hide_banner` | `() -> void` | Hiện hoặc ẩn banner ở đáy (hoặc fake banner debug). |

---

## 2. Các Lớp Lõi Gameplay & Vẽ Thế giới

### 2.1 `GameEngine` ([scripts/game_engine.gd](../../../scripts/game_engine.gd))
- **Kế thừa:** `RefCounted`
- **Signal:** `snapshot_changed(snap: Dictionary)`
- **Enums:**
  - `State { TITLE_MENU, READY, PLAYING, PAUSED, GAME_OVER }`
  - `PK { DUST, LEAF, SPARKLE, STAR, FIREFLY }`
- **Hằng số cân chỉnh gameplay:**
  | Hằng số | Giá trị | Ý nghĩa |
  | --- | --- | --- |
  | `VIRTUAL_HEIGHT` | `270` | Chiều cao khung vẽ ảo cố định (px) |
  | `GROUND_HEIGHT` | `34` | Chiều cao phần mặt đất (px) |
  | `PLAYABLE_HEIGHT` | `236` | Chiều cao vùng trời bay được (`270 - 34`) |
  | `MIN_VIRTUAL_WIDTH` / `MAX_VIRTUAL_WIDTH` | `110` / `660` | Giới hạn chiều rộng ảo theo tỉ lệ màn hình |
  | `GRAVITY` | `690.0` | Gia tốc trọng trường (px/s²) |
  | `JUMP_VELOCITY` | `-210.0` | Vận tốc nhảy lên (px/s) |
  | `MAX_FALL_SPEED` | `320.0` | Tốc độ rơi cực đại (px/s) |
  | `PIPE_WIDTH` | `26` | Bề rộng thân ống tre (px) |
  | `CAT_HITBOX_HALF_W` / `CAT_HITBOX_HALF_H` | `6.5` / `5.5` | Nửa kích thước hitbox mèo (px) |
  | `PARTICLE_POOL_SIZE` | `120` | Kích thước pool hạt cố định |
  | `MAX_REVIVES_PER_RUN` | `1` | Số lần hồi sinh tối đa mỗi lượt |
  | `REVIVE_INVINCIBLE_DURATION` | `1.5` | Thời gian bất tử sau khi hồi sinh (giây) |
- **Công thức tăng độ khó:**
  - Tốc độ cuộn: `92 + min(1.0, score / 38.0) * 56` (`92` → `148` px/s)
  - Chiều cao khe ống: `round(76 - min(1.0, score / 35.0) * 18)` (`76` → `58` px)
  - Khoảng cách ngang giữa các ống: `round(142 - min(1.0, score / 35.0) * 18)` (`142` → `124` px)
  - Xác suất ống di động (`score >= 6`): `min(0.5, 0.2 + (score - 6) * 0.018)`
  - Biên độ ống di động: `12.0 + min(12, floor(score / 5.0))` px
  - Sinh Cá Vàng (`score >= 2`): xác suất `35%` mỗi ống, bán kính ăn `15` px (`+2` điểm)
- **Phương thức công khai:** `resize(w, h)`, `update(dt)`, `start_new_game()`, `return_to_title()`, `can_revive()`, `revive_current_run()`, `toggle_pause()`, `pause_if_playing()`, `trigger_jump_input()`, `can_restart_from_game_over()`, `get_cat_skin()`, `set_cat_skin(skin)`, `set_language(lang)`, `get_game_state()`, `get_snapshot()`.
- **Cấu trúc Dictionary Snapshot (`get_snapshot()`):**
  ```gdscript
  {
    "gameState": GameEngine.State,
    "score": int,
    "highScore": int,
    "fishCollected": int,
    "pipesCleared": int,
    "isNewBest": bool,
    "canRevive": bool,
    "revivesUsed": int,
  }
  ```

### 2.2 `WorldRenderer` ([scripts/world_renderer.gd](../../../scripts/world_renderer.gd))
- **Kế thừa:** `Node2D`
- **Thuộc tính:** `engine: GameEngine`
- **Bối cảnh (`BIOMES`):** 3 bảng màu xoay vòng theo `BIOMES[int(floor(engine.score / 12.0)) % 3]` (`0`: Bình minh rừng trúc, `1`: Hoàng hôn, `2`: Đêm trăng lồng đèn).

### 2.3 `Sprites` ([scripts/sprites.gd](../../../scripts/sprites.gd))
- **Kế thừa:** `RefCounted`
- **API tĩnh:**
  - `get_cat_image(skin: String, frame: String) -> Image`
  - `get_cat_sprite(skin: String, frame: String) -> ImageTexture`
  - `get_golden_fish_sprite() -> ImageTexture`
- **Skin hợp lệ:** `"ginger"`, `"calico"`, `"tuxedo"`.
- **Frame mèo hợp lệ:** `"flap"`, `"glide"`, `"fall"`, `"blink"`, `"bonk"`.

### 2.4 `I18n` ([scripts/i18n.gd](../../../scripts/i18n.gd))
- **Kế thừa:** `RefCounted`
- **Mã ngôn ngữ hỗ trợ:** `["en", "vi", "ja", "zh_TW", "zh_CN", "ko", "th"]`
- **API tĩnh:** `detect_system_language()`, `load_saved_language()`, `save_language(lang)`, `t(lang, key)`, `milestone_popup(lang, score)`, `medal(lang, id)`, `cat_skin(lang, id)`, `native_name(lang)`, `short_code(lang)`.

---

## 3. Các Lớp Giao diện & Điều phối (`scripts/main.gd`, `scripts/ui/*`)

| Lớp | Tệp | Signals / Phương thức chính |
| --- | --- | --- |
| `Main` | [scripts/main.gd](../../../scripts/main.gd) | Bộ điều phối gốc (`PORTRAIT_MAX_ASPECT := 0.5625`, `DESKTOP_CLAMP_THRESHOLD := 0.62`); kết nối `GameEngine`, `WorldRenderer`, `PopupLayer`, `TitleOverlay`, `HudOverlay`, `GameModal` và toast. |
| `TitleOverlay` | [scripts/ui/title_overlay.gd](../../../scripts/ui/title_overlay.gd) | Signals: `language_selected(lang)`, `skin_selected(skin)`, `start_pressed`, `privacy_policy_pressed`, `ad_options_pressed`. Phương thức: `set_safe_margins(...)`, `update_state(...)`, `close_popups()`, `refresh()`. |
| `HudOverlay` | [scripts/ui/hud_overlay.gd](../../../scripts/ui/hud_overlay.gd) | Signals: `mute_toggled`, `pause_toggled`. Phương thức: `set_safe_margins(...)`, `update_state(...)`, `refresh()`. |
| `GameModal` | [scripts/ui/game_modal.gd](../../../scripts/ui/game_modal.gd) | Signals: `resume_pressed`, `continue_ad_pressed`, `restart_pressed`, `return_title_pressed`. Phương thức: `set_safe_margins(...)`, `update_state(...)`, `refresh()`. Mốc huy chương: `>=5` Đồng, `>=15` Bạc, `>=30` Vàng, `>=50` Bạch Kim. |
| `PopupLayer` | [scripts/ui/popup_layer.gd](../../../scripts/ui/popup_layer.gd) | Thuộc tính: `engine: GameEngine`, `world_scale: float`. Vẽ popup điểm và chớp va chạm ở độ phân giải gốc. |
| `TitleLockup` | [scripts/ui/title_lockup.gd](../../../scripts/ui/title_lockup.gd) | Thuộc tính: `text`, `font_px`. Vẽ biểu trưng cuộn trúc (viewBox 360×88). |
| `UiFonts` | [scripts/ui/ui_fonts.gd](../../../scripts/ui/ui_fonts.gd) | API tĩnh: `set_language(lang)`, `chakra(weight := 500)`, `mono(weight := 700)`. Tự sắp xếp lại chuỗi font fallback CJK/Thái theo ngôn ngữ. |
| `UiStyles` | [scripts/ui/ui_styles.gd](../../../scripts/ui/ui_styles.gd) | Hàm tạo stylebox: `panel_box`, `badge_light`, `badge_dark`, `apply_primary_btn`, `apply_secondary_btn`, `apply_ghost_btn`, `make_label`. |
| `PixelStyleBox` | [scripts/ui/pixel_style_box.gd](../../../scripts/ui/pixel_style_box.gd) | `StyleBox` pixel art tùy biến: `make(...)`, `with_shadow(...)`, `with_insets(...)`, `with_ring(...)`. |
| `PixelIcon` | [scripts/ui/pixel_icon.gd](../../../scripts/ui/pixel_icon.gd) | `Kind { VOLUME, VOLUME_X, PAUSE, PLAY, MEDAL, NO_MEDAL }`; phương thức `setup(p_kind, p_medal := {})`. |
