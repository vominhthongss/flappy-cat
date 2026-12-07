# Tài liệu Tra cứu Cấu hình, Dữ liệu & Tài nguyên — Flappy Cat

> **Nhóm Diátaxis:** Reference · **Ngôn ngữ:** [English](../../en/04-reference/configuration-and-data.md) | Tiếng Việt

---

## 1. Cấu hình Engine ([project.godot](../../../project.godot))

| Mục / Khóa                                             | Giá trị hiện tại                    | Mục đích                                                                                 |
| ------------------------------------------------------ | ----------------------------------- | ---------------------------------------------------------------------------------------- |
| `application/config/name`                              | `"Flappy Cat"`                      | Tên hiển thị ứng dụng                                                                    |
| `application/config/version`                           | `"1.0.0"`                           | Phiên bản SemVer                                                                         |
| `application/run/main_scene`                           | `"res://scenes/main.tscn"`          | Scene khởi chạy chính                                                                    |
| `application/config/quit_on_go_back`                   | `false`                             | Xử lý nút Back thủ công trong `Main._notification()` (`NOTIFICATION_WM_GO_BACK_REQUEST`) |
| `application/config/features`                          | `["4.7", "GL Compatibility"]`       | Phiên bản Godot & renderer đích                                                          |
| `display/window/size/viewport_width` × `height`        | `390 × 844`                         | Viewport chuẩn dọc ưu tiên di động                                                       |
| `display/window/stretch/mode` / `aspect`               | `"canvas_items"` / `"expand"`       | Co giãn UI sắc nét trên mọi tỉ lệ dọc                                                    |
| `display/window/handheld/orientation`                  | `1` (Portrait)                      | Khóa xoay dọc trên thiết bị cầm tay                                                      |
| `internationalization/locale/fallback`                 | `"en"`                              | Ngôn ngữ dự phòng                                                                        |
| `internationalization/locale/include_text_server_data` | `true`                              | Nhúng dữ liệu ICU/HarfBuzz để định hình chuẩn dấu Thái/Việt                              |
| `rendering/renderer/rendering_method` (+ `.mobile`)    | `"gl_compatibility"`                | Renderer OpenGL ES 3 / WebGL 2 thống nhất                                                |
| `rendering/environment/defaults/default_clear_color`   | `#122117`                           | Màu nền rừng tối bên ngoài khung chơi                                                    |
| `app_info/developer`                                   | `"donutbitestudio"`                 | Định danh nhà phát triển                                                                 |
| `app_info/website`                                     | `"https://donutbitestudio.com"`     | Tên miền gốc cho Chính sách bảo mật & `app-ads.txt`                                      |
| `app_info/privacy_policy_path`                         | `"/flappy-cat/policy.html"`         | Đường dẫn tương đối tới Chính sách bảo mật                                               |
| `editor_plugins/enabled`                               | `["res://addons/admob/plugin.cfg"]` | Bật plugin Poing AdMob                                                                   |
| `admob/general/android/enabled` & `ios/enabled`        | `true`                              | Bật tích hợp AdMob native trên mobile                                                    |

---

## 2. Schema Lưu trữ Cục bộ (`user://flappy_cat_save.cfg`)

Lưu dưới định dạng `ConfigFile` trong section `[save]` (tự động ánh xạ vào IndexedDB trên bản Web):

| Khóa                       | Kiểu     | Mặc định        | Quản lý bởi  | Giá trị hợp lệ                                               |
| -------------------------- | -------- | --------------- | ------------ | ------------------------------------------------------------ |
| `bamboo_cat_high_score_v1` | `int`    | `0`             | `GameEngine` | Số nguyên không âm (`>= 0`)                                  |
| `bamboo_cat_skin_v1`       | `String` | `"ginger"`      | `GameEngine` | `"ginger"`, `"calico"`, `"tuxedo"`                           |
| `bamboo_cat_lang_v1`       | `String` | Tự nhận diện OS | `I18n`       | `"en"`, `"vi"`, `"ja"`, `"zh_TW"`, `"zh_CN"`, `"ko"`, `"th"` |
| `bamboo_cat_muted`         | `String` | `"false"`       | `SoundFX`    | `"true"` hoặc `"false"`                                      |

---

## 3. Tóm tắt Export Presets ([export_presets.cfg](../../../export_presets.cfg))

| Thông số                   | Web (`preset.0`)                                     | Android (`preset.1`)                                                                             | iOS (`preset.2`)                                                                                      |
| -------------------------- | ---------------------------------------------------- | ------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------- |
| **Đường dẫn xuất**         | `builds/web/index.html`                              | `builds/android/flappy-cat.aab`                                                                  | `builds/ios/flappy-cat.xcodeproj`                                                                     |
| **Bundle / Package ID**    | Không áp dụng                                        | `com.donutbitestudio.flappycat`                                                                  | `com.donutbitestudio.flappycat`                                                                       |
| **Phiên bản**              | Không áp dụng                                        | `code=1`, `name="1.0.0"`                                                                         | `version="1"`, `short_version="1.0.0"`                                                                |
| **Kiến trúc**              | WebAssembly (tắt threads)                            | `armeabi-v7a`, `arm64-v8a`                                                                       | `arm64`                                                                                               |
| **Hệ điều hành**           | Trình duyệt WebGL 2                                  | `min_sdk=24`, `target_sdk=36`                                                                    | `min_ios_version=14.0`, chỉ iPhone (`family=0`)                                                       |
| **Thư mục loại trừ**       | `tools/*, store/*, docs/*, builds/*, *.md, addons/*` | `tools/*, store/*, docs/*, builds/*, *.md`, sample/csharp/skills/music của AdMob, menu GMPShared | Tương tự Android                                                                                      |
| **Quyền / Quyền riêng tư** | Không áp dụng                                        | `INTERNET`, `ACCESS_NETWORK_STATE`; `immersive_mode=false`, `edge_to_edge=true`                  | `NSUserTrackingUsageDescription`, `tracking_enabled=true`, đủ 6 mục `PrivacyInfo.xcprivacy` của AdMob |

---

## 4. Cấu hình AdMob: Test ID vs Production ID

- **Test IDs (Mã thử nghiệm chính thức của Google — tự dùng khi `FORCE_TEST_IDS == true` hoặc `OS.is_debug_build()`):**
  - Android Banner: `ca-app-pub-3940256099942544/6300978111`
  - Android Rewarded: `ca-app-pub-3940256099942544/5224354917`
  - iOS Banner: `ca-app-pub-3940256099942544/2934735716`
  - iOS Rewarded: `ca-app-pub-3940256099942544/1712485313`
- **Production IDs (`PROD_IDS` trong `scripts/ad_manager.gd` & `[admob]` trong `project.godot`):**
  > **Cảnh báo:** Giá trị hiện tại đang mượn tạm từ `lofi-garden` (`pub-4353954491556133`). Phải thay toàn bộ 2 App ID và 4 Ad Unit ID bằng mã riêng của Flappy Cat trước khi nộp Store chính thức.
- **Tệp `app-ads.txt` ([store/app-ads.txt](../../../store/app-ads.txt)):**
  ```text
  google.com, pub-4353954491556133, DIRECT, f08c47fec0942fa0
  ```

---

## 5. Tra cứu Font & Tài nguyên Đồ họa

### 5.1 Font nhúng (`assets/fonts/`)

| Tệp                                                    | Vai trò                            | Ghi chú                                                        |
| ------------------------------------------------------ | ---------------------------------- | -------------------------------------------------------------- |
| `ChakraPetch-Medium.ttf` / `SemiBold.ttf` / `Bold.ttf` | Font UI chính (Latin + Tiếng Việt) | SIL OFL (`OFL-ChakraPetch.txt`)                                |
| `JetBrainsMono-Variable.ttf`                           | Chữ số điểm & huy hiệu kỷ lục      | Trục biến thiên `wght`; SIL OFL (`OFL-JetBrainsMono.txt`)      |
| `NotoSansJP-Bold-subset.ttf`                           | Fallback tiếng Nhật (~88 KB)       | Tạo bởi `tools/build_fonts.py`                                 |
| `NotoSansTC-Bold-subset.ttf`                           | Fallback Trung Phồn thể (~52 KB)   | Tạo bởi `tools/build_fonts.py`                                 |
| `NotoSansSC-Bold-subset.ttf`                           | Fallback Trung Giản thể (~49 KB)   | Tạo bởi `tools/build_fonts.py`                                 |
| `NotoSansKR-Bold-subset.ttf`                           | Fallback tiếng Hàn (~35 KB)        | Tạo bởi `tools/build_fonts.py`                                 |
| `NotoSansThai-Medium.ttf`                              | Fallback tiếng Thái (~37 KB)       | Bộ glyph tiếng Thái đầy đủ (`NotoSans-Thai-Khmer-LICENSE.txt`) |

### 5.2 Icon & Tài sản Store

| Đường dẫn                                                                   | Kích thước          | Mục đích                                  |
| --------------------------------------------------------------------------- | ------------------- | ----------------------------------------- |
| `assets/icons/icon_1024.png`                                                | `1024×1024`         | Icon project & App Store iOS              |
| `assets/icons/icon_192.png`                                                 | `192×192`           | Icon launcher Android đời cũ              |
| `assets/icons/android_fg.png` / `android_bg.png` / `android_monochrome.png` | `432×432`           | Icon Adaptive & đơn sắc Android 13+       |
| `store/play_store_icon_512.png`                                             | `512×512` (đặc nền) | Icon trang cửa hàng Google Play           |
| `store/feature_graphic_1024x500.png`                                        | `1024×500`          | Ảnh nổi bật Google Play                   |
| `store/screenshots/play/{vi,en}/`                                           | `1080×1920` (5×2)   | Ảnh chụp điện thoại Google Play           |
| `store/screenshots/iphone_6.3/{vi,en}/`                                     | `1206×2622` (5×2)   | Ảnh chụp App Store iPhone 6.3" (bắt buộc) |
| `store/screenshots/iphone_6.9/{vi,en}/`                                     | `1290×2796` (5×2)   | Ảnh chụp App Store iPhone 6.9" (tùy chọn) |
