# Bộ Test Case Manual — AdMob (Banner / Rewarded / UMP) & Cơ chế Hồi sinh

- **Story Type:** `Integration` + `Logic`
- **Output Location:** `production/qa/test-cases/admob-revive-cases.md`
- **Gate Level:** `BLOCKING` _(automated tests WAIVED at `qa.level: minimal`; manual AC walk bắt buộc trước khi phát hành)_
- **Nguồn tham chiếu:** `scripts/ad_manager.gd`, `scripts/game_engine.gd`, `scripts/world_renderer.gd`, `scripts/main.gd`, `docs/adr/0003-admob-banner-rewarded-and-ump.md`, `docs/adr/0004-rewarded-continue-revive-mechanic.md`

---

## Test Case: AD-001 — Vòng đời hiển thị Banner theo trạng thái game (Ẩn tuyệt đối khi bay)

**Precondition**:

- Chạy bản Android/iOS debug (dùng `TEST_IDS`) hoặc Desktop debug (fake banner bật `SIMULATE_BANNER_IN_DEBUG = true`).

**Steps**:

1. Mở game ở `TITLE_MENU` và quan sát đáy màn hình.
2. Bấm **START GAME** chuyển sang `READY` và quan sát đáy màn hình.
3. Chạm màn hình chuyển sang `PLAYING`, bay trong 10 giây và quan sát đáy màn hình.
4. Bấm nút **Pause** chuyển sang `PAUSED` và quan sát đáy màn hình.
5. Bấm **RESUME** quay lại `PLAYING`, sau đó để thua chuyển sang `GAME_OVER` và quan sát đáy màn hình.
6. Thực hiện chơi lại 5 ván liên tiếp để xác nhận không có Interstitial Ad nào tự bật chen ngang.

**Expected Result**:

- Anchored Adaptive Banner hiển thị ở đáy màn hình tại đúng 3 trạng thái: `TITLE_MENU`, `PAUSED`, `GAME_OVER`.
- Banner **ẩn hoàn toàn** tại `READY` và `PLAYING` (không còn vùng chạm quảng cáo ở đáy màn hình).
- Tuyệt đối không có Interstitial Ad xuất hiện giữa các ván chơi.

**Pass Criteria**:

- 100% lần chuyển trạng thái hiển thị/ẩn banner chính xác theo bảng `Menu/Pause/Game Over = HIỆN`, `Ready/Playing = ẨN`; 0 Interstitial xuất hiện trong 5 ván liên tiếp.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: AD-002 — UMP Consent, nút Privacy Policy & Ad Choices

**Precondition**:

- Cài mới ứng dụng trên Android/iOS (hoặc xóa dữ liệu app để đặt lại trạng thái UMP).
- Kiểm tra cả 2 trường hợp: khu vực EEA/UK (hoặc bật test geography EEA) và ngoài EEA, cộng thêm kiểm tra trên Desktop/Web.

**Steps**:

1. Khởi chạy ứng dụng lần đầu trên thiết bị di động (vùng EEA) và quan sát biểu mẫu đồng ý UMP (`UserMessagingPlatform`) trước khi tải quảng cáo.
2. Hoàn tất chọn đồng ý trên biểu mẫu UMP, quay lại `TITLE_MENU` và kiểm tra nút **Ad Choices** ở chân trang.
3. Bấm nút **Ad Choices** (`_ad_options_btn`) để mở lại biểu mẫu tùy chọn quyền riêng tư.
4. Bấm nút **Privacy** (`_privacy_btn`) ở chân trang khi game đang đặt ở một ngôn ngữ cụ thể (ví dụ `vi` hoặc `zh_TW`).
5. Trên Desktop/Web (không có plugin mobile): xác nhận nút **Ad Choices** ẩn (`privacy_options_required() == false`) và kiểm tra nút **Privacy** vẫn hoạt động.

**Expected Result**:

- Trên mobile EEA: UMP consent form xuất hiện trước khi khởi tạo MobileAds SDK; sau khi xong, nút **Ad Choices** hiển thị và mở lại được form khi bấm.
- Nút **Privacy** mở trình duyệt ngoài tới đúng URL `https://donutbitestudio.com/flappy-cat/policy.html#<lang>` (với `_` đổi thành `-`, ví dụ `#zh-TW`).
- Trên Desktop/Web: `Ad Choices` không hiển thị thừa; nếu gọi `show_privacy_options()` khi không có plugin sẽ phát toast `adPrivacyMobileOnly`.

**Pass Criteria**:

- Biểu mẫu UMP hoạt động trước khi tải ad ở vùng yêu cầu; nút **Privacy** mở đúng URL kèm mã ngôn ngữ; nút **Ad Choices** chỉ hiển thị khi `privacy_options_required() == true`.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: AD-003 — Điều kiện hiển thị nút Rewarded Continue (`score >= 1`, tối đa 1 lần/lượt, ẩn trên Web)

**Precondition**:

- Chuẩn bị 2 môi trường: (A) Mobile hoặc Desktop debug; (B) Bản Web release (`OS.has_feature("web")`).

**Steps**:

1. Trên môi trường (A), bắt đầu ván mới và cố ý chết ngay ở `score == 0`. Quan sát `GameModal` (Game Over).
2. Bắt đầu ván mới, ghi ít nhất `score >= 1` rồi để thua. Quan sát `GameModal`.
3. Bấm nút **▶ CONTINUE (WATCH AD)**, xem hết quảng cáo để hồi sinh, sau đó tiếp tục bay và để thua lần thứ 2 trong cùng lượt chơi. Quan sát `GameModal`.
4. Trên bản Web release (B), chơi đạt `score >= 1` rồi để thua. Quan sát `GameModal`.

**Expected Result**:

- Bước 1 (`score == 0`): `can_revive() == false` → nút **CONTINUE (WATCH AD)** và dòng gợi ý ẩn hoàn toàn.
- Bước 2 (`score >= 1`, `revives_used == 0`): nút **CONTINUE (WATCH AD)** màu xanh nổi bật hiện ngay phía trên nút **PLAY AGAIN**.
- Bước 3 (`revives_used == 1`): `can_revive() == false` → nút **CONTINUE (WATCH AD)** biến mất, không cho hồi sinh lần 2 trong cùng lượt.
- Bước 4 (Web release): `AdManager.should_show_rewarded_button() == false` → nút **CONTINUE (WATCH AD)** luôn ẩn dù `score >= 1`.

**Pass Criteria**:

- Nút hồi sinh chỉ xuất hiện khi đồng thời thỏa 3 điều kiện: `score >= 1`, `revives_used < 1`, và không phải bản Web release.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: AD-004 — Luồng hồi sinh thành công: giữ điểm, dọn ống vùng `+115.0`, READY & 1.5s bất tử

**Precondition**:

- Trên Mobile (Test Ad) hoặc Desktop debug (Simulated Rewarded Ad), đang ở `GAME_OVER` với `score >= 3` và có ít nhất 1 ống tre đang nằm sát phía trước mèo.

**Steps**:

1. Ghi nhận giá trị `score`, `pipes_cleared`, `fish_collected` trên Game Over Modal.
2. Bấm nút **▶ CONTINUE (WATCH AD)** và xem hết quảng cáo (hoặc chờ 1.4s trên bản debug giả lập).
3. Trong lúc quảng cáo đang phát, thử nhấn `Space` / `Enter` để kiểm tra chặn input bàn phím (`AdManager.is_showing_rewarded()`).
4. Ngay khi quảng cáo đóng xong (`earned == true`), quan sát: trạng thái game, thông điệp trên `HudOverlay`, vị trí các ống tre phía trước mèo và vòng hào quang quanh mèo.
5. Chạm màn hình để bắt đầu bay lại; trong vòng 1.5 giây đầu (`REVIVE_INVINCIBLE_DURATION = 1.5`), thử thả mèo chạm đất hoặc lướt qua vật cản.
6. Chờ hết 1.5 giây, xác nhận vòng hào quang biến mất và va chạm hoạt động bình thường trở lại.

**Expected Result**:

- Input bàn phím bị chặn hoàn toàn trong lúc quảng cáo đang chiếu; âm thanh game bị tắt tạm (`set_ad_mute(true)`) và bật lại khi đóng quảng cáo.
- Sau khi xem hết: game chuyển về `State.READY` (không rơi tự do ngay), giữ nguyên 100% `score`, `pipes_cleared`, `fish_collected`; HUD hiện `TAP TO KEEP YOUR STREAK!` (`reviveReadyPrompt`).
- Toàn bộ ống tre và cá trong vùng `x < cat_anchor_x + 115.0` đã bị dọn sạch; phát âm thanh milestone và nổ 12 hạt sao.
- Khi bắt đầu bay lại: vòng hào quang vàng (`invincible_ring`) nhấp nháy + thân mèo chớp alpha trong đúng `1.5s`; nếu chạm đất trong lúc bất tử, mèo nảy nhẹ (`vy = -135.0`) thay vì chết. Sau `1.5s`, va chạm gây Game Over bình thường.

**Pass Criteria**:

- Điểm/chuỗi được bảo toàn 100%; không có ống tre nào nằm trong vùng nguy hiểm trước mặt mèo khi hồi sinh; 1.5s bất tử có đủ hiệu ứng hình ảnh, nảy đất an toàn và hết hiệu lực đúng hạn.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: AD-005 — Đóng quảng cáo sớm hoặc quảng cáo chưa sẵn sàng / mất mạng

**Precondition**:

- Thiết bị Mobile có cài bản build AdMob (Test IDs), đang ở `GAME_OVER` với `score >= 1`.

**Steps**:

1. **Trường hợp đóng sớm:** Bấm **▶ CONTINUE (WATCH AD)**, khi video Test Rewarded Ad vừa mở, bấm nút đóng (X) trước khi hết thời gian nhận thưởng (xác nhận thoát bỏ thưởng).
2. **Trường hợp mất mạng / chưa tải xong:** Tắt Wi-Fi & 4G trước khi mở game (hoặc bấm ngay trước khi ad kịp load), chơi đạt `score >= 1`, thua và bấm **▶ CONTINUE (WATCH AD)**.

**Expected Result**:

- Trường hợp 1 (`earned == false`): đóng quảng cáo quay về nguyên màn hình `GAME_OVER`, không gọi `revive_current_run()`, `revives_used` vẫn bằng `0` (nút tiếp tục vẫn còn nếu người chơi muốn thử xem lại đầy đủ), âm thanh được khôi phục bình thường.
- Trường hợp 2 (`_rewarded == null`): hiển thị toast `adLoading` ("Ad is loading, please try again..."), kích hoạt `_load_rewarded()`, giữ nguyên màn hình `GAME_OVER` và không bị kẹt trạng thái `_showing_rewarded = true`.

**Pass Criteria**:

- Không trao hồi sinh khi `earned == false`; không treo/đơ nút khi mất mạng; toast báo trạng thái hiển thị rõ ràng và các nút `PLAY AGAIN` / `MAIN MENU` vẫn bấm được bình thường.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: AD-006 — Kiểm tra cấu hình Test IDs vs Production IDs & Chế độ Screenshot

**Precondition**:

- Truy cập mã nguồn `scripts/ad_manager.gd` và chạy bản debug Android/iOS hoặc Desktop.

**Steps**:

1. Kiểm tra giá trị `AdManager.use_test_ids()` trên bản debug và kiểm tra hằng `FORCE_TEST_IDS` trong `scripts/ad_manager.gd`.
2. Trên bản Android/iOS debug, xác nhận banner và rewarded hiển thị nhãn "Test Ad" của Google AdMob (không phục vụ quảng cáo thật bằng Production ID khi test).
3. Kiểm tra `PROD_IDS` trong `scripts/ad_manager.gd` và `[admob]` trong `project.godot` trước khi tạo bản phát hành Store.

**Expected Result**:

- Bản debug luôn chạy `TEST_IDS` (nhãn "Test Ad"), xếp hạng nội dung đặt `MAX_AD_CONTENT_RATING = "PG"`.
- Trước khi nộp bản chính thức lên App Store / Google Play: `PROD_IDS` và `app_id` phải là mã riêng của Flappy Cat (không còn TODO mượn từ `lofi-garden`) và `FORCE_TEST_IDS` phải đặt `false`.

**Pass Criteria**:

- Bản debug hiển thị đúng Google Test Ads; mọi TODO về `PROD_IDS` / `FORCE_TEST_IDS` được xác nhận rõ trạng thái trước release gate.

**Actual Result**:

**Pass/Fail**:
