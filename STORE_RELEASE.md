# Hướng dẫn Build & Đăng Store — Flappy Cat

- **App Name:** Flappy Cat
- **Package / Bundle ID:** `com.vominhthongss.flappycat`
- **Godot Version:** 4.7.2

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
Mở `http://localhost:8080`. (Preset Web tắt `threads`, nên chạy được trên mọi static host như Netlify, Vercel, Cloudflare Pages, GitHub Pages mà không cần header COOP/COEP.)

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
(Hoặc mở project bằng Godot Editor -> **Project -> Install Android Build Template...**)

### Bước 3: Điền Keystore & Xuất AAB
Mở **Project -> Export -> Android** trong Godot Editor:
- Điền `Keystore -> Release` (đường dẫn tới `flappycat-release.jks`), `Release User` (`flappycat`), `Release Password`.
- Nhấn **Export Project...** -> lưu thành `builds/android/flappy-cat.aab`.
- File `.aab` đã cấu hình sẵn:
  - `com.vominhthongss.flappycat`
  - `arm64-v8a` + `armeabi-v7a`
  - `min_sdk = 24`, `target_sdk = 35`
  - Adaptive Icon (`android_fg.png` + `android_bg.png`)
  - Khóa màn hình dọc + edge-to-edge safe area

---

## 3. App Store (iOS)

### Bước 1: Xuất Xcode Project
Mở **Project -> Export -> iOS** trong Godot Editor, điền `App Store Team ID` của bạn, rồi export ra `builds/ios/flappy-cat.xcodeproj` (hoặc chạy CLI):
```bash
mkdir -p builds/ios
/Applications/Godot.app/Contents/MacOS/Godot --headless --export-release "iOS" builds/ios/flappy-cat.xcodeproj
```

### Bước 2: Ký & Upload bằng Xcode
1. Mở `builds/ios/flappy-cat.xcodeproj` trong Xcode.
2. Trong tab **Signing & Capabilities**, chọn **Team** của tài khoản Apple Developer và bật **Automatically manage signing**.
3. Chọn target **Any iOS Device (arm64)** -> menu **Product -> Archive**.
4. Trong cửa sổ **Organizer**, chọn **Distribute App -> App Store Connect -> Upload**.

---

## 4. Khai báo Privacy trên Store
Game không dùng quảng cáo, không IAP, không analytics, không quyền camera/micro/vị trí, chỉ lưu điểm cao và cài đặt cục bộ trên máy (`user://`). Bạn có thể khai báo **"No data collected"** trên cả Google Play Data Safety và App Store Privacy.
