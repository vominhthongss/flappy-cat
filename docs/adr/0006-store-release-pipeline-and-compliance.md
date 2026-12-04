# ADR-0006: Quy trình đóng gói App Store / Google Play và tạo ảnh store pixel-exact

- **Trạng thái:** Đã chấp nhận
- **Ngày:** 2026-11-29
- **Phạm vi ảnh hưởng:** `export_presets.cfg`, `STORE_RELEASE.md`, `docs/*`, `store/*`, `tools/gen_store_icons.gd`, `tools/store_feature_graphic.gd`, `tools/store_screenshots.gd`, `tools/make_store_screenshots.sh`

## Bối cảnh

Phát hành ứng dụng lên Google Play và Apple App Store đòi hỏi cấu hình đóng gói nghiêm ngặt (SDK đích mới nhất, quyền hệ thống tối thiểu, khai báo ATT & `PrivacyInfo.xcprivacy`, `app-ads.txt`, chính sách quyền riêng tư) cùng bộ ảnh chụp màn hình đúng chính xác từng pixel theo kích thước quy định của Apple/Google.

Trong quá trình tạo screenshot tự động trên macOS, việc chụp trực tiếp cửa sổ OS bị thanh menu hệ thống cắt chiều cao (ví dụ `1080×1878` thay vì `1080×1920`), dẫn tới nguy cơ bị App Store Connect từ chối khi tải lên.

## Quyết định

1. **Chuẩn hóa cấu hình `export_presets.cfg` cho 3 nền tảng:**
   - **Định danh thống nhất:** `com.donutbitestudio.flappycat`, tên ứng dụng `Flappy Cat`.
   - **Android:** `target_sdk="36"`, `min_sdk="24"`, chỉ bật 2 quyền cần thiết cho AdMob (`INTERNET`, `ACCESS_NETWORK_STATE`), tắt `immersive_mode=false`, gắn icon thích ứng đơn sắc `assets/icons/android_monochrome.png` (`432×432`).
   - **iOS:** `min_ios_version="14.0"`, khai báo `NSUserTrackingUsageDescription` song ngữ VI+EN, bật `privacy/tracking_enabled=true` và khai báo đầy đủ 6 hạng mục dữ liệu của AdMob cho `PrivacyInfo.xcprivacy` (`coarse_location`, `device_id`, `product_interaction`, `advertising_data`, `crash_data`, `performance_data`), gắn icon `assets/icons/icon_1024.png`.
   - **Bộ lọc loại trừ (Exclude filters):** Loại trừ `store/*`, `docs/*`, `tools/*`, `builds/*`, tài liệu `.md` và các thư mục sample/csharp/skills của plugin AdMob khỏi bản build (Web loại trừ toàn bộ `addons/*`).
2. **Tạo toàn bộ tài sản đồ họa Store bằng mã nguồn tái lập được (Reproducible Pipeline):**
   - `tools/gen_store_icons.gd`: tạo icon Google Play `store/play_store_icon_512.png` (`512×512` nền đặc) và icon monochrome Android `assets/icons/android_monochrome.png` (`432×432`).
   - `tools/store_feature_graphic.gd/.tscn`: tạo Feature Graphic `store/feature_graphic_1024x500.png` (`1024×500` RGB24).
   - `tools/store_screenshots.gd/.tscn` + `tools/make_store_screenshots.sh`: render cảnh game vào **offscreen `SubViewport`** có kích thước pixel chính xác tuyệt đối với `size_2d_override` theo khung nhìn 390px, bỏ qua hoàn toàn giới hạn cửa sổ macOS. Tự động xuất 30 ảnh RGB8 PNG (5 cảnh × 2 ngôn ngữ VI/EN) cho 3 chuẩn:
     - Google Play: `1080×1920` (`store/screenshots/play/`)
     - iPhone 6.3": `1206×2622` (`store/screenshots/iphone_6.3/`)
     - iPhone 6.9": `1290×2796` (`store/screenshots/iphone_6.9/`)
   - Đặt `store/.gdignore` để Godot Editor không tự import hàng chục ảnh store vào `.godot/`.
3. **Tài liệu hóa quy trình phát hành & tuân thủ:**
   - Lưu sẵn `store/app-ads.txt` (`pub-4353954491556133`), `store/privacy_policy_template.md`, `store/store_listing.md`, `STORE_RELEASE.md` và bộ tài liệu kiểm duyệt trong `docs/` (`KHAI-BAO-QUYEN-RIENG-TU.md`, `REVIEW-NOTES.md`, `AUDIT-PHAT-HANH.md`).

## Các phương án đã cân nhắc

1. **Offscreen `SubViewport` trong Godot + Script tự động hóa (được chọn):**
   - *Ưu điểm:* Xuất ảnh chính xác tuyệt đối từng pixel theo yêu cầu App Store/Google Play; tái sinh nhanh toàn bộ 30 ảnh khi đổi UI hoặc ngôn ngữ; không cần chụp tay trên nhiều máy/simulator.
   - *Nhược điểm:* Cần duy trì script setup trạng thái giả lập trong `tools/store_screenshots.gd` khi đổi cấu trúc UI chính.
2. **Chụp cửa sổ trực tiếp từ Viewport chính (`get_viewport().get_texture()`):**
   - *Lý do không chọn:* Bị macOS giới hạn chiều cao theo độ phân giải màn hình và thanh menu, gây sai kích thước pixel đầu ra.
3. **Chụp thủ công trên iOS Simulator / Android Emulator:**
   - *Lý do không chọn:* Tốn thời gian, khó đồng bộ đúng khoảnh khắc đẹp giữa các ngôn ngữ và khó lặp lại mỗi lần cập nhật giao diện.

## Hệ quả

### Tích cực
- Toàn bộ tài sản store, cấu hình quyền riêng tư và tài liệu khai báo đã đồng bộ hóa và có thể kiểm toán trước khi nộp bản build.
- Không làm tăng dung lượng ứng dụng nhờ `store/.gdignore` và `exclude_filter`.

### Đánh đổi & Ràng buộc cần lưu ý
- Trước khi nộp chính thức cần hoàn tất các mục thủ công trong `STORE_RELEASE.md` và `docs/AUDIT-PHAT-HANH.md`: thay AdMob ID thật, điền email liên hệ vào chính sách quyền riêng tư, xuất bản `policy.html` và `app-ads.txt` lên `https://donutbitestudio.github.io/`, đồng thời kiểm tra lại `AndroidManifest.xml` và `PrivacyInfo.xcprivacy` sinh ra sau khi export mobile.
- Script `tools/make_store_screenshots.sh` được viết tương thích với Bash 3.2 mặc định trên macOS (`${RUN[@]+"${RUN[@]}"}` dưới `set -u`).

## Tài liệu & Mã nguồn liên quan

- [export_presets.cfg](../../export_presets.cfg)
- [STORE_RELEASE.md](../../STORE_RELEASE.md)
- [docs/AUDIT-PHAT-HANH.md](../AUDIT-PHAT-HANH.md)
- [docs/KHAI-BAO-QUYEN-RIENG-TU.md](../KHAI-BAO-QUYEN-RIENG-TU.md)
- [docs/REVIEW-NOTES.md](../REVIEW-NOTES.md)
- [tools/store_screenshots.gd](../../tools/store_screenshots.gd)
- [tools/make_store_screenshots.sh](../../tools/make_store_screenshots.sh)
