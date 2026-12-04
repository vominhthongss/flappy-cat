# Hướng dẫn Build & Phát hành lên Store — Flappy Cat

> **Nhóm Diátaxis:** How-to Guide · **Ngôn ngữ:** [English](../../en/03-guides/build-and-release.md) | Tiếng Việt
> **Tài liệu gốc liên quan:** [STORE_RELEASE.md](../../../STORE_RELEASE.md) · [AUDIT-PHAT-HANH.md](../../AUDIT-PHAT-HANH.md)

---

## 1. Bước bắt buộc trước khi phát hành: Thay AdMob Production IDs

Trước khi xuất bản build chính thức nộp Google Play hoặc App Store, cần thay các ID đang mượn tạm từ `lofi-garden` bằng ID riêng của **Flappy Cat**:

1. Tạo 2 app mới trên **Google AdMob Console**: **Flappy Cat (Android)** và **Flappy Cat (iOS)**, mỗi app tạo 1 Ad Unit **Banner** và 1 Ad Unit **Rewarded**.
2. Cập nhật App ID trong [project.godot](../../../project.godot) mục `[admob]`:
   - `general/android/app_id`
   - `general/ios/app_id`
3. Cập nhật `PROD_IDS` trong [scripts/ad_manager.gd](../../../scripts/ad_manager.gd) (`Android.banner`, `Android.rewarded`, `iOS.banner`, `iOS.rewarded`).
4. Kiểm tra `FORCE_TEST_IDS := false` trong [scripts/ad_manager.gd](../../../scripts/ad_manager.gd) (chỉ bật `true` nếu muốn bản release thử nội bộ trên TestFlight / Internal Testing vẫn hiện quảng cáo thử nghiệm).
5. Trong **AdMob → Privacy & messaging**, tạo và bấm **Publish** cả **GDPR message** và **IDFA explainer** (cho hộp ATT trên iOS) cho Flappy Cat.
6. Kiểm tra các đường dẫn công khai hoạt động:
   - Chính sách bảo mật: `https://donutbitestudio.github.io/flappy-cat/policy.html`
   - Trang hỗ trợ / Giới thiệu: `https://donutbitestudio.github.io/flappy-cat/`
   - `app-ads.txt`: `https://donutbitestudio.github.io/app-ads.txt` (có dòng `google.com, pub-4353954491556133, DIRECT, f08c47fec0942fa0`).

---

## 2. Xuất bản Web (`builds/web/`)

```bash
mkdir -p builds/web
/Applications/Godot.app/Contents/MacOS/Godot --headless --export-release "Web" builds/web/index.html
```

Chạy thử cục bộ:
```bash
python3 -m http.server 8080 -d builds/web
```

- Tự động loại trừ `addons/*`, `store/*`, `docs/*`, `tools/*`, `builds/*`, `*.md`.
- Tắt `variant/thread_support=false` nên chạy trực tiếp trên mọi static host (GitHub Pages, Netlify, Cloudflare Pages) không cần header `COOP`/`COEP`.

---

## 3. Xuất bản Google Play (Android `.aab`)

### Bước 1: Tạo Release Keystore (chỉ làm 1 lần)
Lưu trữ file `.jks` và mật khẩu thật kỹ — **tuyệt đối không commit lên Git**:
```bash
keytool -genkey -v -keystore flappycat-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias flappycat
```

### Bước 2: Cài Android Build Template (nếu chưa có `android/build`)
```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --install-android-build-template
```

### Bước 3: Tăng phiên bản & Xuất AAB Release
1. Mở **Project → Export → Android**, tăng `version/code` (số nguyên) và cập nhật `version/name` (SemVer) cho mỗi lần tải lên mới.
2. Điền `Keystore → Release` (`flappycat-release.jks`), `Release User` (`flappycat`), `Release Password`.
3. Nhấn **Export Project...**, **bỏ tick `Export With Debug`** và lưu thành `builds/android/flappy-cat.aab`.

### Thông số Android đã cấu hình sẵn (`export_presets.cfg`)
- Package: `com.donutbitestudio.flappycat`, kiến trúc: `arm64-v8a` + `armeabi-v7a`, `min_sdk = 24`, `target_sdk = 36`.
- Adaptive Icon: `android_fg.png`, `android_bg.png`, `android_monochrome.png` (hỗ trợ themed icon Android 13+).
- Quyền: `INTERNET` và `ACCESS_NETWORK_STATE`; tắt `screen/immersive_mode=false` để thanh điều hướng không che banner ở đáy.

---

## 4. Xuất bản App Store (iOS Xcode Project)

### Bước 1: Xuất Xcode Project
1. Mở **Project → Export → iOS**, điền `application/app_store_team_id`, tăng `application/version` (build number) và cập nhật `application/short_version`.
2. Xuất ra `builds/ios/flappy-cat.xcodeproj` qua Godot Editor hoặc CLI:
   ```bash
   mkdir -p builds/ios
   /Applications/Godot.app/Contents/MacOS/Godot --headless --export-release "iOS" builds/ios/flappy-cat.xcodeproj
   ```

### Bước 2: Kiểm tra Privacy Manifest, Ký & Upload trên Xcode
1. Mở `builds/ios/flappy-cat.xcodeproj` bằng Xcode (SDK App Store mới nhất).
2. Kiểm tra `PrivacyInfo.xcprivacy` có `NSPrivacyTracking = true` kèm đủ 6 mục dữ liệu AdMob và `Info.plist` có `NSUserTrackingUsageDescription`.
3. Trong tab **Signing & Capabilities**, chọn Apple Developer Team và bật **Automatically manage signing**.
4. Chọn **Any iOS Device (arm64)** → **Product → Archive** → **Distribute App → App Store Connect → Upload**.
5. Chạy thử trên iPhone thật để xác nhận hộp ATT hiện trước quảng cáo, banner ẩn hoàn toàn lúc bay và nút hồi sinh hoạt động đúng.

> **Lưu ý khu vực phát hành:** Không bật storefront **Trung Quốc đại lục** trên App Store Connect (game cần giấy phép Banhao).
