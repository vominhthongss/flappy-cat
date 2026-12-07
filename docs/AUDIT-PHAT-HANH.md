# Checklist phát hành trước khi nộp Store — Flappy Cat

**App Name:** Flappy Cat · **Bundle / Package ID:** `com.donutbitestudio.flappycat`
**Tài liệu đi kèm:** [KHAI-BAO-QUYEN-RIENG-TU.md](KHAI-BAO-QUYEN-RIENG-TU.md) · [REVIEW-NOTES.md](REVIEW-NOTES.md) · [store_listing.md](../store/store_listing.md) · [STORE_RELEASE.md](../STORE_RELEASE.md).

## Đã cấu hình sẵn trong repo

| #   | Hạng mục                                                                                                                                             | File                                                                                 |
| --- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| 1   | Plugin AdMob v5.1.0 (Android + iOS binaries) & cấu hình `[admob]`                                                                                    | `addons/admob/`, `addons/GMPShared/`, `project.godot`                                |
| 2   | `AdManager` chỉ dùng **Banner + Rewarded**, có UMP/GDPR, giới hạn PG, tự chọn Test ID ở debug & Prod ID ở release, tự tắt âm khi chiếu ads           | `scripts/ad_manager.gd`, `scripts/sound_fx.gd`                                       |
| 3   | Banner chỉ hiện ở Menu/Pause/Game Over (ẩn hoàn toàn khi đang bay), UI chừa sẵn khoảng trống `banner_reserved_height()`                              | `scripts/main.gd`, `scripts/ui/title_overlay.gd`, `scripts/ui/game_modal.gd`         |
| 4   | Nút **Tiếp tục giữ chuỗi (Xem quảng cáo)** tối đa 1 lần/lượt (khi điểm ≥ 1), dọn ống tre gần mèo + 1.5s bất tử khi bay lại                           | `scripts/game_engine.gd`, `scripts/world_renderer.gd`, `scripts/ui/game_modal.gd`    |
| 5   | 7 ngôn ngữ (`en`, `vi`, `ja`, `zh_TW`, `zh_CN`, `ko`, `th`) + bộ font CJK rút gọn & font Thái không lỗi ô vuông                                      | `scripts/i18n.gd`, `scripts/ui/ui_fonts.gd`, `assets/fonts/`, `tools/build_fonts.py` |
| 6   | Nút **Chính sách** & **Tùy chọn QC** (chỉ hiện ở vùng cần GDPR) ngay trên màn hình chính                                                             | `scripts/ui/title_overlay.gd`                                                        |
| 7   | Preset Android (`target_sdk=36`, `internet` + `access_network_state`, `immersive_mode=false`, monochrome icon)                                       | `export_presets.cfg`                                                                 |
| 8   | Preset iOS (`min_ios_version=14.0`, `NSUserTrackingUsageDescription`, `tracking_enabled=true` + đủ 6 loại dữ liệu AdMob cho `PrivacyInfo.xcprivacy`) | `export_presets.cfg`                                                                 |
| 9   | Preset Web loại bỏ `addons/*`, `store/*`, `docs/*`, `tools/*` cho bản xuất gọn                                                                       | `export_presets.cfg`                                                                 |
| 10  | Bộ ảnh Store: icon 512px, ảnh nổi bật 1024×500, 30 ảnh chụp đúng pixel cho Play (`1080×1920`), iPhone 6.3" (`1206×2622`), iPhone 6.9" (`1290×2796`)  | `store/`, `tools/`                                                                   |

---

## Checklist việc Thông tự làm trước khi bấm Gửi duyệt

### 1. BẮT BUỘC — Thay AdMob ID riêng cho Flappy Cat

- [ ] Tạo 2 app mới trên AdMob Console (**Flappy Cat Android** & **Flappy Cat iOS**), mỗi app tạo 2 Ad Unit: **Banner** và **Rewarded**.
- [ ] Thay **App ID** (Android & iOS) trong `project.godot` mục `[admob]` (hiện đang mượn tạm ID của `lofi-garden`).
- [ ] Thay **Ad Unit ID** (`banner` & `rewarded` cho Android & iOS) trong `scripts/ad_manager.gd` mục `PROD_IDS`.
- [ ] Kiểm tra `FORCE_TEST_IDS := false` trong `scripts/ad_manager.gd` trước khi export bản release nộp store (để bản debug vẫn dùng Test ID, bản release dùng Prod ID).
- [ ] Trong AdMob → **Privacy & messaging**: tạo & bấm **Publish** cả **GDPR message** và **IDFA explainer** (cho hộp ATT trên iOS) cho app Flappy Cat.

### 2. Website & Link công khai

- [ ] Publish trang chính sách bảo mật (dựa trên `store/privacy_policy_template.md`, nhớ điền email liên hệ) tại `https://donutbitestudio.com/flappy-cat/policy.html`.
- [ ] Publish trang Support/Giới thiệu tại `https://donutbitestudio.com/flappy-cat/`.
- [ ] Đảm bảo `https://donutbitestudio.com/app-ads.txt` mở được và có dòng `google.com, pub-4353954491556133, DIRECT, f08c47fec0942fa0`.
- [ ] Điền email liên hệ thật vào `store/store_listing.md` và Google Play Console.

### 3. Build & kiểm tra trên máy thật

- [ ] **Android**: cài build template (`--install-android-build-template` nếu chưa có `android/build`), điền release keystore, export release `.aab`. Kiểm tra manifest cuối có `com.google.android.gms.permission.AD_ID` và chạy thử trên điện thoại thật: banner chỉ hiện ngoài lúc bay, xem rewarded ad hồi sinh giữ nguyên điểm.
- [ ] **iOS**: điền `application/app_store_team_id` trong `export_presets.cfg`, export Xcode project, mở bằng Xcode (SDK mới nhất), kiểm tra `PrivacyInfo.xcprivacy` có đủ 6 mục + `NSPrivacyTracking = true`, chạy thử trên iPhone thật kiểm tra hộp hỏi ATT hiện trước quảng cáo.
- [ ] Tăng `version/code` (Android) và `application/version` (iOS) mỗi lần upload bản mới.

### 4. Google Play Console

- [ ] Upload `.aab`, điền tên/mô tả từ `store/store_listing.md`, upload `store/play_store_icon_512.png`, `store/feature_graphic_1024x500.png` và 5 ảnh `store/screenshots/play/<vi|en>/`.
- [ ] Mục **Nội dung ứng dụng**: Quảng cáo (Có), Advertising ID (Có), **Data safety** (theo `docs/KHAI-BAO-QUYEN-RIENG-TU.md`), Privacy Policy URL, nhóm tuổi (13+), bảng câu hỏi IARC, quyền truy cập ứng dụng (không cần đăng nhập).
- [ ] Tài khoản cá nhân mới: hoàn tất thử nghiệm kín ≥ 12 tester trong 14 ngày liên tục trước khi xin Production.

### 5. App Store Connect

- [ ] Mục **App Information**: thể loại Games (Arcade), Privacy Policy URL, bảng câu hỏi độ tuổi.
- [ ] Mục **App Privacy**: khai đủ 6 loại dữ liệu theo `docs/KHAI-BAO-QUYEN-RIENG-TU.md`.
- [ ] Trang phiên bản: dán phụ đề & từ khóa từ `store/store_listing.md`, Support URL, upload bộ ảnh **iPhone 6.3" (bắt buộc)** từ `store/screenshots/iphone_6.3/` (và tùy chọn 6.9"). Note: preset iOS đang để `targeted_device_family=0` (chỉ iPhone) nên không cần upload ảnh iPad.
- [ ] Mục **App Review Information**: dán `docs/REVIEW-NOTES.md` kèm link video quay máy thật.
- [ ] Không bật storefront **Trung Quốc đại lục** (game cần giấy phép Banhao).
