# Hướng dẫn Build & Đăng Store — Flappy Cat

- **App Name:** Flappy Cat
- **Package / Bundle ID:** `com.donutbitestudio.flappycat`
- **Godot Version:** 4.7.2
- **Quảng cáo:** Google AdMob (Poing v5.1.0) — chỉ dùng **Banner** (Menu/Pause/Game Over) + **Rewarded** (hồi sinh giữ chuỗi 1 lần/lượt)
- **Ngôn ngữ (7):** `en`, `vi`, `ja`, `zh_TW`, `zh_CN`, `ko`, `th`

> **Quan trọng trước khi nộp Store:** Hiện tại App ID trong [project.godot](project.godot) (`[admob]`) và `PROD_IDS` trong [scripts/ad_manager.gd](scripts/ad_manager.gd) đang mượn tạm từ `lofi-garden`. Hãy tạo App + Ad Unit (Banner & Rewarded) riêng cho **Flappy Cat** trên AdMob Console và thay vào trước khi build bản release nộp store.

Xem thêm bộ tài liệu phát hành đầy đủ trong `docs/` & `store/`:
- Checklist phát hành: [docs/AUDIT-PHAT-HANH.md](docs/AUDIT-PHAT-HANH.md)
- Khai báo Google Play Data Safety & App Store Privacy: [docs/KHAI-BAO-QUYEN-RIENG-TU.md](docs/KHAI-BAO-QUYEN-RIENG-TU.md)
- Ghi chú gửi người duyệt (tiếng Anh): [docs/REVIEW-NOTES.md](docs/REVIEW-NOTES.md)
- Mô tả store & bảng ảnh: [store/store_listing.md](store/store_listing.md)
- Mẫu Chính sách bảo mật: [store/privacy_policy_template.md](store/privacy_policy_template.md)
- File `app-ads.txt`: [store/app-ads.txt](store/app-ads.txt)

---

## 1. Web (`builds/web/`)

```bash
mkdir -p builds/web
/Applications/Godot.app/Contents/MacOS/Godot --headless --export-release "Web" builds/web/index.html
```

Chạy thử local:
```bash
python3 -m http.server 8080 -d builds/web
```
Mở `http://localhost:8080`. (Preset Web đã tự loại trừ `addons/*`, `store/*`, `docs/*`, `tools/*` và tắt `threads`, chạy được trên mọi static host.)

---

## 2. Google Play (Android AAB)

### Bước 1: Tạo Release Keystore (chỉ làm 1 lần, **giữ kỹ file `.jks` và mật khẩu**)
```bash
keytool -genkey -v -keystore flappycat-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias flappycat
```

### Bước 2: Cài Android Build Template (nếu chưa có `android/build`)
```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --install-android-build-template
```

### Bước 3: Điền Keystore & Xuất AAB (bỏ tick *Export With Debug*)
Mở **Project -> Export -> Android** trong Godot Editor:
- Điền `Keystore -> Release` (`flappycat-release.jks`), `Release User` (`flappycat`), `Release Password`.
- Nhấn **Export Project...** -> bỏ tick **Export With Debug** -> lưu thành `builds/android/flappy-cat.aab`.
- Cấu hình sẵn trong `export_presets.cfg`:
  - `com.donutbitestudio.flappycat`, `arm64-v8a` + `armeabi-v7a`, `min_sdk = 24`, `target_sdk = 36`
  - Adaptive Icon (`android_fg.png`, `android_bg.png`, `android_monochrome.png`)
  - Quyền `INTERNET` + `ACCESS_NETWORK_STATE`, tắt `immersive_mode` để banner nằm gọn trên thanh điều hướng

---

## 3. App Store (iOS)

### Bước 1: Xuất Xcode Project
Mở **Project -> Export -> iOS** trong Godot Editor, điền `App Store Team ID`, rồi export ra `builds/ios/flappy-cat.xcodeproj` (hoặc CLI):
```bash
mkdir -p builds/ios
/Applications/Godot.app/Contents/MacOS/Godot --headless --export-release "iOS" builds/ios/flappy-cat.xcodeproj
```

### Bước 2: Ký & Upload bằng Xcode
1. Mở `builds/ios/flappy-cat.xcodeproj` trong Xcode.
2. Kiểm tra file `PrivacyInfo.xcprivacy` đã có đủ 6 mục dữ liệu AdMob và `NSUserTrackingUsageDescription` trong `Info.plist`.
3. Trong tab **Signing & Capabilities**, chọn **Team** Apple Developer và bật **Automatically manage signing**.
4. Chọn **Any iOS Device (arm64)** -> **Product -> Archive** -> **Distribute App -> App Store Connect -> Upload**.

---

## 4. Công cụ tự động trong `tools/`
- Cập nhật lại font rút gọn CJK khi sửa bản dịch trong `scripts/i18n.gd`:
  ```bash
  python3 tools/build_fonts.py
  ```
- Chụp lại toàn bộ 30 ảnh Store (Google Play + iPhone 6.3" + iPhone 6.9", VI & EN):
  ```bash
  tools/make_store_screenshots.sh
  ```
- Tạo lại ảnh nổi bật Google Play `1024×500`:
  ```bash
  /Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --resolution 1024x500 res://tools/store_feature_graphic.tscn -- store/feature_graphic_1024x500.png
  ```
