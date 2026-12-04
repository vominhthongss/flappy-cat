# ADR-0003: Tích hợp Google AdMob (chỉ Banner + Rewarded) và tuân thủ UMP/GDPR

- **Trạng thái:** Đã chấp nhận
- **Ngày:** 2026-11-29
- **Phạm vi ảnh hưởng:** `scripts/ad_manager.gd`, `scripts/sound_fx.gd`, `scripts/main.gd`, `scripts/ui/title_overlay.gd`, `scripts/ui/game_modal.gd`, `project.godot`, `addons/admob/`, `addons/GMPShared/`, `export_presets.cfg`

## Bối cảnh

Dự án cần kiếm tiền bằng Google AdMob trên Android và iOS theo chuẩn kiến trúc đã chứng minh hiệu quả từ `lofi-garden`, đồng thời giữ trải nghiệm arcade gọn gàng và tuân thủ chặt chính sách của Google AdMob, Google Play và Apple App Store (không gây bấm nhầm, có biểu mẫu đồng ý UMP/GDPR, không phá vỡ bản build Desktop/Web).

## Quyết định

1. **Chỉ dùng 2 định dạng quảng cáo: Banner + Rewarded (KHÔNG dùng Interstitial):**
   - **Anchored Adaptive Banner** đặt ở cạnh dưới (`AdPosition.BOTTOM`): chỉ hiển thị khi ở `TITLE_MENU`, `PAUSED`, `GAME_OVER`; **ẩn hoàn toàn** ở `READY` và `PLAYING` để tránh bấm nhầm khi chạm màn hình bay và không che tầm nhìn gameplay.
   - **Rewarded Ad**: tải sẵn nền và chỉ hiển thị khi người chơi chủ động bấm nút hồi sinh (xem [ADR-0004](./0004-rewarded-continue-revive-mechanic.md)).
   - Tuyệt đối không chèn quảng cáo xen kẽ (Interstitial) tự động bật giữa các ván chơi.
2. **Dùng plugin Poing Studios AdMob v5.1.0 kèm cơ chế Dynamic Class Loading:**
   - Cài đặt `addons/admob` và `addons/GMPShared`; bổ sung `.gdignore` trong `addons/admob/internal/translations/` và `addons/admob/gdscript/sample/` để tránh lỗi crash reimport CSV trên Godot 4.7 headless và loại bỏ mã mẫu thừa.
   - `AdManager` nạp các class SDK (`MobileAds`, `AdRequest`, `RewardedAdLoader`, UMP) động qua `ProjectSettings.get_global_class_list()` + `load(...)` thay vì tham chiếu kiểu tĩnh. Nhờ đó bản build Desktop/Web biên dịch sạch không lỗi dù `addons/*` bị loại trừ khi export Web.
3. **Chính sách an toàn giao diện & âm thanh:**
   - Dành khoảng đệm tối thiểu `BANNER_GAP = 20.0` px ảo (~20dp trên viewport 390px) giữa mép trên banner và nút bấm gần nhất tại `TitleOverlay` và `GameModal`.
   - Tắt `screen/immersive_mode=false` trên Android trong `export_presets.cfg` để thanh điều hướng hệ thống không đè lên banner ở đáy màn hình.
   - Tự động gọi `SoundFX.set_ad_mute(true)` khi mở quảng cáo toàn màn hình và khôi phục `false` khi đóng, tách biệt hoàn toàn với trạng thái mute do người dùng lưu.
   - Chặn input bàn phím/chơi game khi `AdManager.is_showing_rewarded()` đang `true`.
4. **Tuân thủ quyền riêng tư (UMP/GDPR & xếp hạng nội dung):**
   - Yêu cầu đồng ý UMP trước khi khởi tạo SDK; đặt `MAX_AD_CONTENT_RATING = "PG"`.
   - Hiển thị nút **Privacy** (mở `https://donutbitestudio.github.io/flappy-cat/policy.html`) và nút **Ad Choices** (chỉ hiện khi `AdManager.privacy_options_required()` đúng, cho phép người dùng EEA/UK thay đổi tùy chọn bất cứ lúc nào).
5. **Tách biệt Test IDs và Production IDs:**
   - `AdManager.use_test_ids()` tự động trả về `true` trên bản debug/editor (dùng Google `TEST_IDS`), và dùng `PROD_IDS` trên bản release (có công tắc `FORCE_TEST_IDS` cho TestFlight / Internal Testing).
   - Trên debug desktop/editor có vẽ fake banner (`SIMULATE_BANNER_IN_DEBUG = true`) và giả lập Rewarded Ad để kiểm tra bố cục nhanh; tắt hoàn toàn trên Web release và khi bật `screenshot_mode`.

## Các phương án đã cân nhắc

1. **Poing Studios AdMob v5 + Dynamic Loading + chỉ Banner & Rewarded (được chọn):**
   - *Ưu điểm:* Hỗ trợ chuẩn cả Android/iOS, UMP và Anchored Adaptive Banner; không phụ thuộc cứng trên Web/Editor; thân thiện với nhịp chơi nhanh của arcade.
   - *Nhược điểm:* Không có doanh thu từ Interstitial tự động; gọi method động cần kiểm tra tồn tại (`_script_has`) cẩn thận khi nâng cấp phiên bản plugin.
2. **Thêm Interstitial sau mỗi N lượt thua:**
   - *Lý do không chọn:* Chủ dự án yêu cầu rõ chỉ dùng Banner và Rewarded để tránh làm khó chịu người chơi và tăng tỉ lệ gỡ app.
3. **Tham chiếu trực tiếp class `MobileAds` bằng static typing:**
   - *Lý do không chọn:* Khi exclude `addons/*` cho bản Web export hoặc mở project không có binary plugin sẽ phát sinh lỗi parse/compile.

## Hệ quả

### Tích cực
- Giữ trải nghiệm bay hoàn toàn sạch sẽ, không có quảng cáo bất ngờ.
- Dễ kiểm thử giao diện vùng an toàn banner ngay trên macOS/Editor mà không cần thiết bị thật ở giai đoạn đầu.
- Sẵn sàng vượt qua kiểm duyệt quyền riêng tư của Google Play và App Store.

### Đánh đổi & Ràng buộc cần lưu ý
- **Việc bắt buộc trước khi upload bản chính thức lên Store:** Các mã `app_id` trong [project.godot](../../project.godot) (`[admob]`) và `PROD_IDS` trong [scripts/ad_manager.gd](../../scripts/ad_manager.gd) hiện đang mượn tạm từ `lofi-garden` (đã đánh dấu `TODO`). Phải thay bằng App ID và Ad Unit ID riêng của **Flappy Cat** trên AdMob Console trước khi phát hành chính thức.
- Không xóa `.gdignore` trong `addons/admob/internal/translations/` nếu vẫn dùng Godot 4.7.x để tránh tái phát lỗi reimport headless.

## Tài liệu & Mã nguồn liên quan

- [scripts/ad_manager.gd](../../scripts/ad_manager.gd)
- [scripts/sound_fx.gd](../../scripts/sound_fx.gd)
- [project.godot](../../project.godot)
- [docs/KHAI-BAO-QUYEN-RIENG-TU.md](../KHAI-BAO-QUYEN-RIENG-TU.md)
- [store/app-ads.txt](../../store/app-ads.txt)
