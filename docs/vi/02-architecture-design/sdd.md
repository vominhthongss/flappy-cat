# Tài liệu Thiết kế & Kiến trúc Phần mềm (SDD) — Flappy Cat

> **Tiêu chuẩn:** arc42 / IEEE 1016 · **Ngôn ngữ:** [English](../../en/02-architecture-design/sdd.md) | Tiếng Việt
> **Sản phẩm:** Flappy Cat (`com.donutbitestudio.flappycat`) · **Engine:** Godot 4.7 (`GL Compatibility`)

---

## 1. Giới thiệu & Mục tiêu Kiến trúc

Kiến trúc của Flappy Cat xoay quanh 4 mục tiêu chất lượng cốt lõi:
1. **Một mã nguồn duy nhất cho đa nền tảng:** Một project Godot 4 (`GL Compatibility`) xuất đồng bộ ra Web, Android và iOS, loại bỏ hoàn toàn chi phí đồng bộ giữa nhiều codebase.
2. **Mô phỏng tất định, tách biệt lớp:** Toàn bộ vật lý, va chạm và máy trạng thái nằm trong lớp thuần logic `RefCounted` (`GameEngine`), giúp dễ cân chỉnh thông số, kiểm thử và tự động chụp ảnh Store offscreen.
3. **Pixel Art sắc nét kết hợp chữ UI độ phân giải gốc:** Thế giới game vẽ ở độ phân giải ảo nhỏ (`width × 270`, phóng to bằng bộ lọc nearest-neighbor), trong khi HUD, modal và popup điểm vẽ ở độ phân giải gốc để dấu tiếng Việt và chữ CJK/Thái sắc nét.
4. **Kiếm tiền thân thiện & Tuân thủ Store:** Nạp động (dynamic loading) plugin AdMob giúp bản Web/Desktop biên dịch sạch không lỗi, đồng thời kiểm soát tập trung hiển thị Banner, Safe Area, tự động tắt âm khi chiếu ads, UMP/GDPR và ATT trong `AdManager` và `Main`.

---

## 2. Bối cảnh & Phạm vi Hệ thống

```mermaid
flowchart LR
    Player["Người chơi (Cảm ứng / Bàn phím / Chuột)"] --> App["Ứng dụng Flappy Cat (Godot 4)"]
    App --> LocalStore["Lưu trữ cục bộ (user://flappy_cat_save.cfg / IndexedDB)"]
    App --> AdMob["Google AdMob SDK (Banner & Rewarded - Chỉ Mobile)"]
    App --> UMP["Google UMP SDK (GDPR & iOS ATT - Chỉ Mobile)"]
    App --> PolicyWeb["Trang Chính sách bảo mật tĩnh (GitHub Pages)"]
```

- **Không có máy chủ Backend:** Ứng dụng không gửi dữ liệu gameplay của người chơi tới bất kỳ server tự vận hành nào.
- **Lưu lượng mạng bên ngoài:** Chỉ giới hạn ở Google AdMob/UMP trên Android/iOS, và mở trình duyệt hệ thống (`OS.shell_open`) khi người chơi bấm nút **Chính sách**.

---

## 3. Khung nhìn Thành phần (Building Block View)

### 3.1 Kiến trúc phân lớp
Flappy Cat tổ chức theo 4 tầng rõ ràng do `Main` ([scenes/main.tscn](../../../scenes/main.tscn)) điều phối:

```mermaid
flowchart TD
    subgraph Orchestration["Tầng Điều phối & Giao diện (Độ phân giải gốc)"]
        Main["Main (scripts/main.gd)"]
        Title["TitleOverlay + TitleLockup"]
        HUD["HudOverlay"]
        Modal["GameModal"]
        Popup["PopupLayer"]
        UiKit["UiFonts / UiStyles / PixelStyleBox / PixelIcon"]
    end

    subgraph Rendering["Tầng Vẽ Thế giới Pixel-Art (SubViewport: W x 270)"]
        World["WorldRenderer (Node2D)"]
        Sprites["Sprites (Cache ImageTexture)"]
    end

    subgraph Core["Tầng Lõi Mô phỏng (RefCounted)"]
        Engine["GameEngine (Máy trạng thái, Vật lý, Pool)"]
        I18n["I18n (7 Ngôn ngữ)"]
    end

    subgraph Autoloads["Dịch vụ Autoload Singleton"]
        Storage["Storage (ConfigFile)"]
        SoundFX["SoundFX (Tổng hợp WAV Procedural)"]
        AdManager["AdManager (Bọc động AdMob & UMP)"]
    end

    Main --> Engine
    Main --> World
    Main --> Popup
    Main --> Title
    Main --> HUD
    Main --> Modal
    Main --> AdManager
    Main --> SoundFX
    World --> Engine
    World --> Sprites
    Popup --> Engine
    Engine --> Storage
    Engine --> SoundFX
    Engine --> I18n
    AdManager --> SoundFX
    Title --> UiKit
    HUD --> UiKit
    Modal --> UiKit
```

### 3.2 Trách nhiệm từng thành phần
| Thành phần | Loại | Trách nhiệm chính |
| --- | --- | --- |
| `Main` (`scripts/main.gd`) | `Control` | Bộ điều phối gốc: dựng cây scene bằng code, tính khung chơi dọc & Safe Area + khoảng đệm banner, xử lý input bàn phím/cảm ứng/vòng đời app, đồng bộ UI qua `GameEngine.snapshot_changed` và signal từ `AdManager`. |
| `GameEngine` (`scripts/game_engine.gd`) | `RefCounted` | Lõi gameplay thuần logic: máy 5 trạng thái, vật lý, sinh ống tre & Cá Vàng, tăng độ khó, va chạm AABB/bán kính, particle pool cố định 120 phần tử, cơ chế hồi sinh và phát snapshot một chiều (`snapshot_changed`). |
| `WorldRenderer` (`scripts/world_renderer.gd`) | `Node2D` | Lớp vẽ chỉ đọc trong `SubViewport` (`W × 270`, lọc nearest): 3 biome bầu trời/parallax, mặt trời/trăng, chùa bóng mờ, ống tre chia đốt, đèn báo ống di động, mặt đất cuộn, chú mèo & hào quang bất tử, hiệu ứng hạt. |
| `PopupLayer` (`scripts/ui/popup_layer.gd`) | `Control` | Vẽ popup điểm bay lên (`+2 CÁ VÀNG!`, `10 ĐIỂM!`) và lớp chớp va chạm ở độ phân giải gốc, ánh xạ từ tọa độ ảo qua `world_scale`. |
| `Sprites` (`scripts/sprites.gd`) | `RefCounted` | Biên dịch ma trận pixel ASCII (5 frame mèo × 3 bảng màu skin + Cá Vàng) thành `Image` và `ImageTexture` có cache. |
| `I18n` (`scripts/i18n.gd`) | `RefCounted` | Chứa từ điển 7 ngôn ngữ (42 khóa/ngôn ngữ), tự nhận diện ngôn ngữ hệ thống (`detect_system_language`) và lưu tùy chọn. |
| `Storage` (`scripts/storage.gd`) | Autoload `Node` | Lớp bọc lưu trữ key/value trên `ConfigFile` (`user://flappy_cat_save.cfg`). |
| `SoundFX` (`scripts/sound_fx.gd`) | Autoload `Node` | Bộ tổng hợp âm thanh retro offline (sóng triangle, square/sawtooth chống răng cưa polyBLEP, nhiễu lọc thông thấp biquad) render dần từng hiệu ứng vào `AudioStreamWAV` 44.1 kHz 16-bit mono, phát qua pool 10 player; tách riêng mute người dùng và `_ad_muted`. |
| `AdManager` (`scripts/ad_manager.gd`) | Autoload `Node` | Lớp bọc nạp động Poing AdMob v5.1.0 & UMP: xin đồng ý/ATT, giới hạn PG, vòng đời Anchored Adaptive Banner & tính chiều cao an toàn, tải sẵn/tự thử lại Rewarded Ad (30 s), giả lập banner/rewarded trên desktop debug. |
| `scripts/ui/*` | `Control` / `StyleBox` | Bộ UI pixel-art dựng bằng code (`TitleOverlay`, `TitleLockup`, `HudOverlay`, `GameModal`, `UiFonts`, `UiStyles`, `PixelStyleBox`, `PixelIcon`). |

---

## 4. Khung nhìn Thực thi (Runtime View)

### 4.1 Máy trạng thái trò chơi
```mermaid
stateDiagram-v2
    [*] --> TITLE_MENU
    TITLE_MENU --> READY : "start_new_game()"
    READY --> PLAYING : "trigger_jump_input()"
    READY --> TITLE_MENU : "Nút Back Android"
    PLAYING --> PAUSED : "toggle_pause() / mất focus"
    PAUSED --> PLAYING : "toggle_pause()"
    PAUSED --> READY : "start_new_game()"
    PAUSED --> TITLE_MENU : "return_to_title()"
    PLAYING --> GAME_OVER : "va chạm -> rơi -> _finish_game_over()"
    GAME_OVER --> READY : "revive_current_run() (tối đa 1/lượt) HOẶC start_new_game()"
    GAME_OVER --> TITLE_MENU : "return_to_title()"
```

**Bất biến hiển thị Banner (kiểm soát tại `Main._sync_ui()`):**
- `TITLE_MENU`, `PAUSED`, `GAME_OVER` → `AdManager.show_banner()`
- `READY`, `PLAYING` → `AdManager.hide_banner()`

### 4.2 Luồng hồi sinh giữ chuỗi (Rewarded Continue)
```mermaid
sequenceDiagram
    actor Player as Người chơi
    participant Modal as GameModal
    participant Main
    participant Ad as AdManager
    participant Audio as SoundFX
    participant Engine as GameEngine

    Player->>Modal: Bấm "TIẾP TỤC (XEM QUẢNG CÁO)"
    Modal->>Main: emit continue_ad_pressed
    Main->>Engine: can_revive() -> true
    Main->>Ad: show_rewarded("continue_run", callback, lang)
    alt Quảng cáo sẵn sàng (Mobile) hoặc Giả lập Debug
        Ad->>Audio: set_ad_mute(true)
        Ad-->>Player: Chiếu quảng cáo toàn màn hình
        Player-->>Ad: Xem đủ điều kiện (on_user_earned_reward)
        Ad-->>Ad: FullScreenContentCallback đóng quảng cáo
        Ad->>Audio: set_ad_mute(false)
        Ad->>Ad: Tải sẵn Rewarded Ad tiếp theo
        Ad->>Main: callback(earned = true)
        Main->>Engine: revive_current_run()
        Note over Engine: revives_used += 1, invincible_timer = 1.5s,<br/>dọn ống/cá < anchor_x + 115, state = READY
        Engine->>Main: emit snapshot_changed
        Main->>Ad: hide_banner()
    else Chưa sẵn sàng / Đóng sớm
        Ad->>Main: toast_requested("adLoading" / "adNotReady")
        Ad->>Main: callback(earned = false)
        Note over Main: Giữ nguyên màn hình GAME_OVER
    end
```

### 4.3 Luồng khởi tạo UMP & AdMob (Mobile)
```mermaid
sequenceDiagram
    participant Ad as AdManager
    participant UMP as Google UMP
    participant SDK as Google MobileAds
    participant Main

    Ad->>Ad: _detect_plugin() qua global_class_list
    Ad->>UMP: consent_information.update(params)
    UMP-->>Ad: _on_consent_updated()
    Ad->>Main: emit privacy_status_changed
    alt Cần hiển thị biểu mẫu đồng ý
        Ad->>UMP: load_consent_form() & form.show()
        UMP-->>Ad: _on_form_dismissed()
        Ad->>Main: emit privacy_status_changed
    end
    Ad->>Ad: can_request_ads() == true
    Ad->>SDK: set_request_configuration(PG) & initialize()
    SDK-->>Ad: _on_sdk_ready()
    Ad->>SDK: _load_rewarded()
    opt _banner_wanted == true
        Ad->>SDK: show_banner() (Anchored Adaptive BOTTOM)
    end
```

---

## 5. Khung nhìn Triển khai (Deployment View)

| Nền tảng | Đường dẫn xuất | Đặc điểm bản build |
| --- | --- | --- |
| **Web** | `builds/web/index.html` | Loại trừ `addons/*`, tắt `thread_support = false` (không cần header COOP/COEP), chạy được trên mọi static host (GitHub Pages, Netlify, HTTP local). |
| **Android** | `builds/android/flappy-cat.aab` | Gradle build, định dạng AAB (`export_format = 1`), `arm64-v8a` + `armeabi-v7a`, `min_sdk = 24`, `target_sdk = 36`, quyền `INTERNET` & `ACCESS_NETWORK_STATE`, `immersive_mode = false`. |
| **iOS** | `builds/ios/flappy-cat.xcodeproj` | Xuất Xcode project (`export_project_only = true`), `arm64`, `min_ios_version = 14.0`, chỉ iPhone (`targeted_device_family = 0`), tự sinh `PrivacyInfo.xcprivacy` + `NSUserTrackingUsageDescription`. |

Cả 3 preset đều loại trừ `tools/*`, `store/*`, `docs/*`, `builds/*` và `*.md`.

---

## 6. Khái niệm Xuyên suốt (Crosscutting Concepts)

### 6.1 Viewport hai độ phân giải & Bố cục Safe Area
- **Khung chuẩn cửa sổ:** `390×844` với `stretch/mode = "canvas_items"` và `stretch/aspect = "expand"`.
- **Kẹp khung chơi:** Trên điện thoại/màn hình dọc (`aspect <= 0.62`), `_stage` tràn viền. Trên màn hình rộng (`aspect > 0.62`), `_stage` kẹp về khung dọc `9:16` (`0.5625`) căn giữa trên nền `#122117`.
- **Co giãn thế giới pixel:** `GameEngine.resize()` giữ cố định `virtual_height = 270` và tính `virtual_width = clamp(round(270 * aspect), 110, 660)`. `SubViewport` render ở `(virtual_width, 270)` rồi phóng lên bằng `TextureRect` lọc `TEXTURE_FILTER_NEAREST`.
- **Safe Area + Chừa chỗ Banner:** `Main._apply_safe_area()` quy đổi `DisplayServer.get_display_safe_area()` sang tọa độ viewport và cộng `AdManager.banner_reserved_height()` (`banner_dp.y -> px ảo + 20.0`) vào lề dưới của `TitleOverlay` và `GameModal`.

### 6.2 Chuỗi Font Fallback CJK/Thái động
- Font chính cho Latin/Tiếng Việt: `ChakraPetch` (500/600/700) và `JetBrainsMono-Variable`.
- 4 font CJK rút gọn (`NotoSansJP/TC/SC/KR-Bold-subset.ttf`) + bản đầy đủ `NotoSansThai-Medium.ttf` (tổng ~261 KB) được `UiFonts.set_language(lang)` sắp xếp lại thứ tự ưu tiên mỗi khi đổi ngôn ngữ để nét chữ Hán hiển thị đúng chuẩn vùng miền.
- Bật `locale/include_text_server_data = true` để HarfBuzz/ICU định hình chuẩn dấu tiếng Thái và tiếng Việt.

### 6.3 Cô lập Plugin AdMob bằng Nạp động
`AdManager` không tham chiếu tĩnh tới `MobileAds`, `AdView` hay `UserMessagingPlatform`. Thay vào đó, `_detect_plugin()` tra `ProjectSettings.get_global_class_list()` và nạp script bằng `load(path)` chỉ trên `Android`/`iOS`. Nhờ vậy codebase biên dịch sạch trên Web và Editor ngay cả khi loại bỏ `addons/*`.

---

## 7. Hồ sơ Quyết định Kiến trúc (ADR)

Toàn bộ các quyết định kiến trúc và đánh đổi đã được ghi nhận tại [docs/adr/README.md](../../adr/README.md):

| ADR | Tóm tắt quyết định |
| --- | --- |
| [ADR-0001](../../adr/0001-godot-4-as-primary-source.md) | Godot 4 (`GL Compatibility`) là mã nguồn chính; giữ `builds/` trong Git. |
| [ADR-0002](../../adr/0002-decoupled-game-architecture.md) | Kiến trúc tách lớp `GameEngine` – `WorldRenderer` – UI trên virtual viewport mobile-first. |
| [ADR-0003](../../adr/0003-admob-banner-rewarded-and-ump.md) | Google AdMob (chỉ Banner + Rewarded), nạp động và tuân thủ UMP/GDPR. |
| [ADR-0004](../../adr/0004-rewarded-continue-revive-mechanic.md) | Cơ chế hồi sinh giữ chuỗi (1 lần/lượt, dọn ống, về `READY`, 1.5 s bất tử). |
| [ADR-0005](../../adr/0005-i18n-7-languages-and-font-subsetting.md) | Đa ngôn ngữ 7 thứ tiếng và chiến lược subset font CJK/Thái tự động. |
| [ADR-0006](../../adr/0006-store-release-pipeline-and-compliance.md) | Quy trình đóng gói App Store / Google Play và chụp ảnh Store offscreen chuẩn từng pixel. |

---

## 8. Rủi ro & Nợ kỹ thuật

| Rủi ro / Nợ kỹ thuật | Ảnh hưởng | Biện pháp xử lý / Lưu ý |
| --- | --- | --- |
| **AdMob ID đang mượn tạm** | `project.godot` (`[admob]`) và `scripts/ad_manager.gd` (`PROD_IDS`) đang mượn ID từ `lofi-garden`. | Bắt buộc thay bằng App ID và Ad Unit ID riêng của **Flappy Cat** (Android & iOS) trước khi nộp Store. |
| **Gọi phương thức động trong `AdManager`** | Khi nâng cấp plugin Poing AdMob có thể đổi tên hàm mà không báo lỗi lúc biên dịch. | Đã bảo vệ bằng `_script_has()`; luôn kiểm thử trên máy Android & iOS thật sau khi nâng cấp plugin. |
| **Lệch glyph khi sửa bản dịch CJK** | Thêm ký tự Nhật/Trung/Hàn mới vào `scripts/i18n.gd` mà quên tạo lại font sẽ gây lỗi ô vuông (tofu). | Luôn chạy `python3 tools/build_fonts.py` sau khi sửa chuỗi CJK. |
| **Hợp đồng Dictionary Snapshot** | `GameEngine.get_snapshot()` dùng khóa chuỗi cho `Main`. | Đối chiếu danh sách khóa trong [Tài liệu tra cứu API](../04-reference/codebase-api.md) và cập nhật đồng bộ `Main._sync_ui()`. |
| **Workaround reimport headless Godot 4.7** | File `.gdignore` trong `addons/admob/internal/translations/` và `addons/admob/gdscript/sample/` tránh lỗi crash reimport CSV headless. | Không xóa các file `.gdignore` này khi vẫn dùng phiên bản Godot/plugin hiện tại. |
