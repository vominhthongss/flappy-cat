# Câu hỏi thường gặp (FAQ) & Xử lý lỗi — Flappy Cat

> **Nhóm:** FAQ & Xử lý lỗi · **Ngôn ngữ:** [English](../../en/05-operations-history/troubleshooting-faq.md) | Tiếng Việt

---

## 1. Quảng cáo & Quyền riêng tư (AdMob / UMP / ATT)

### Hỏi: Tại sao trong Editor thấy thanh đen `AdMob Banner (debug) ...` còn trên Web thì không có?

- Ở bản debug desktop/editor (`OS.is_debug_build() == true` và không phải Web), `AdManager` vẽ banner giả (`SIMULATE_BANNER_IN_DEBUG = true`) và giả lập quảng cáo có thưởng 1.4 giây để kiểm tra bố cục UI mà chưa cần máy thật.
- Trên bản **Web release**, `addons/*` bị loại bỏ và `AdManager` tự tắt quảng cáo (`should_show_rewarded_button() == false`, không chừa khoảng trống banner).

### Hỏi: Tại sao nút Tiếp tục (Xem quảng cáo) không hiện ở màn hình Thua rồi?

Kiểm tra đủ 3 điều kiện của `GameEngine.can_revive()` và `GameModal.refresh()`:

1. `score >= 1` (chủ ý ẩn khi điểm bằng `0`).
2. `revives_used < 1` (tối đa 1 lần hồi sinh mỗi lượt).
3. `AdManager.should_show_rewarded_button()` bằng `true` (tự động `false` trên Web release).

### Hỏi: Quảng cáo thật không tải hoặc báo "Đang tải quảng cáo" trên bản release Android/iOS.

1. Kiểm tra đã thay App ID mượn tạm từ `lofi-garden` trong `project.godot` (`[admob]`) và `PROD_IDS` trong `scripts/ad_manager.gd` bằng mã riêng của **Flappy Cat** chưa.
2. Kiểm tra `FORCE_TEST_IDS := false` trong `scripts/ad_manager.gd`, và khi export đã **bỏ tick `Export With Debug`**.
3. Đảm bảo `https://donutbitestudio.com/app-ads.txt` truy cập được; Ad Unit mới tạo có thể mất vài giờ mới bắt đầu phân phối quảng cáo thật.
4. Kiểm tra thiết bị có mạng và đã hoàn tất bước đồng ý UMP (`AdManager.can_request_ads() == true`).

### Hỏi: App Store từ chối duyệt vì mục 5.1.2 (ATT / Tracking).

- Kiểm tra trong **AdMob → Privacy & messaging → IDFA explainer** đã tạo và bấm **Publish** cho app iOS Flappy Cat để hộp ATT hệ thống hiện trước khi gọi quảng cáo.
- Kiểm tra `Info.plist` có `NSUserTrackingUsageDescription` và `PrivacyInfo.xcprivacy` có `NSPrivacyTracking = true` kèm đủ 6 nhóm dữ liệu AdMob (tự sinh từ `export_presets.cfg`).

### Hỏi: Tại sao nút "Tùy chọn QC" không hiện ở chân trang Màn hình chính?

Đây là hành vi đúng ngoài khu vực EEA/UK. Nút này gắn với `AdManager.privacy_options_required()` và chỉ tự động hiển thị khi UMP xác định khu vực người dùng yêu cầu mục tùy chọn quyền riêng tư.

---

## 2. Font chữ, Đa ngôn ngữ & Hiển thị

### Hỏi: Một số chữ Nhật, Trung hoặc Hàn bị hiện ô vuông (tofu `□`).

Do Flappy Cat dùng font CJK rút gọn (`NotoSans*-Bold-subset.ttf`) trích từ `scripts/i18n.gd`, mỗi khi thêm ký tự CJK mới bắt buộc phải chạy lại:

```bash
python3 tools/build_fonts.py
```

Sau đó mở Godot Editor để cập nhật lại tệp `.import`.

### Hỏi: Dấu thanh tiếng Thái hoặc dấu tiếng Việt bị lệch hoặc cắt xén.

Đảm bảo `internationalization/locale/include_text_server_data=true` vẫn bật trong `project.godot` và file `assets/fonts/NotoSansThai-Medium.ttf` còn nguyên vẹn.

---

## 3. Build, Export & Công cụ

### Hỏi: Godot 4.7 headless bị crash khi reimport `addons/admob/`.

Kiểm tra các tệp `.gdignore` vẫn tồn tại trong `addons/admob/internal/translations/` và `addons/admob/gdscript/sample/`. Chúng giúp tránh lỗi crash reimport CSV trên Godot 4.7 headless (xem [ADR-0003](../../adr/0003-admob-banner-rewarded-and-ump.md)).

### Hỏi: Banner đáy trên Android bị thanh điều hướng hệ thống che mất.

Kiểm tra `screen/immersive_mode=false` vẫn giữ nguyên trong `export_presets.cfg` mục `[preset.1.options]`.

### Hỏi: `tools/make_store_screenshots.sh` báo lỗi trên macOS hoặc ra sai kích thước pixel.

- Nếu cài Godot ở đường dẫn khác `/Applications/Godot.app`, truyền biến `GODOT`:
  ```bash
  GODOT=/duong/dan/Godot tools/make_store_screenshots.sh
  ```
- Không thay kỹ thuật chụp `SubViewport` offscreen bằng chụp cửa sổ hệ điều hành, vì thanh menu macOS sẽ cắt bớt chiều cao ảnh dọc (ra `1080×1878` thay vì `1080×1920`).

### Hỏi: Bản Web mở trực tiếp bằng `file://` bị lỗi không chạy.

Bản export WebAssembly của Godot yêu cầu chạy qua giao thức HTTP/HTTPS. Khởi chạy server cục bộ:

```bash
python3 -m http.server 8080 -d builds/web
```

và truy cập `http://localhost:8080`.
