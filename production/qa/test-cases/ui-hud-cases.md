# Bộ Test Case Manual — UI, HUD, Modal & Responsive Safe-Area

- **Story Type:** `UI` + `Visual/Feel`
- **Output Location:** `production/qa/test-cases/ui-hud-cases.md`
- **Gate Level:** `BLOCKING`
- **Evidence Path:** `production/qa/evidence/ui-hud/` *(ảnh chụp Title, HUD, Pause, Game Over trên màn hình dọc có notch/safe-area & banner)*
- **Nguồn tham chiếu:** `scripts/ui/title_overlay.gd`, `scripts/ui/hud_overlay.gd`, `scripts/ui/game_modal.gd`, `scripts/ui/popup_layer.gd`, `scripts/ui/ui_styles.gd`, `scripts/main.gd`

---

## Test Case: UI-001 — Bố cục TitleOverlay, thanh trên cùng & Popup chọn ngôn ngữ

**Precondition**:
- Mở game ở trạng thái `TITLE_MENU` (có cả trường hợp `high_score == 0` và `high_score > 0`).

**Steps**:
1. Kiểm tra hàng trên cùng của `TitleOverlay`: thẻ `groveTag` (+ `Best: N` khi `high_score > 0`), nút chọn ngôn ngữ (`_lang_btn` có mũi tên tam giác vẽ tay bên phải) và nút Mute của `HudOverlay` ở góc trên bên phải.
2. Kiểm tra cột giữa: logo `TitleLockup`, bảng chọn 3 skin mèo (preview pixel sắc nét + tên skin), nút CTA **START GAME** (`220x52`).
3. Kiểm tra chân trang: gợi ý điều khiển (`controlsHint`) và hàng nút pháp lý (`Privacy`, `Ad Choices` nếu được yêu cầu).
4. Bấm nút ngôn ngữ (`_lang_btn`) để mở Language Picker Popup, kiểm tra lớp phủ tối chặn bấm xuyên xuống dưới, lưới 2 cột gồm 7 ngôn ngữ và nút **CLOSE**.
5. Chụp ảnh màn hình Title và Language Popup lưu vào `production/qa/evidence/ui-hud/`.

**Expected Result**:
- Nút ngôn ngữ chừa khoảng `margin_right = 52` nên không bao giờ chồng lấn lên nút Mute (`44x44`) của `HudOverlay`.
- Khi `high_score == 0`, dấu `·` và chữ `Best` ẩn hoàn toàn; khi `high_score > 0`, hiển thị đúng giá trị.
- Popup chọn ngôn ngữ tô xanh lá (`#4d7c0f`) cho ngôn ngữ hiện tại, chặn thao tác nền (`MOUSE_FILTER_STOP`) và đóng ngay khi chọn ngôn ngữ hoặc bấm **CLOSE**.

**Pass Criteria**:
- Không có thành phần nào chồng lấn, che khuất hoặc lệch khung ở cả 2 trạng thái `high_score == 0` và `high_score > 0`.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: UI-002 — Hiển thị HudOverlay theo từng trạng thái game

**Precondition**:
- Bắt đầu từ `TITLE_MENU`.

**Steps**:
1. Ở `TITLE_MENU`: quan sát các phần tử trên `HudOverlay` (Best badge, Score giữa trên, nút Mute, nút Pause, khung Ready Prompt).
2. Bấm **START GAME** để vào `READY`: quan sát các phần tử trên `HudOverlay`.
3. Chạm màn hình để vào `PLAYING` và ghi ít nhất 1 điểm: quan sát cập nhật điểm số lớn (`font_size = 48`), nút Pause và Best badge.
4. Bấm nút Mute rồi bấm lại lần nữa: quan sát icon đổi giữa loa bật (`VOLUME`) và loa tắt (`VOLUME_X`).
5. Bấm nút Pause để vào `PAUSED`: quan sát icon Pause đổi thành `PLAY`.

**Expected Result**:
- `TITLE_MENU`: chỉ hiện nút Mute (Best badge, Score, nút Pause, Ready Prompt đều ẩn).
- `READY`: hiện Best badge, Score = `0`, nút Mute và khung `TAP TO JUMP!` (hoặc `TAP TO KEEP YOUR STREAK!` nếu vừa hồi sinh); nút Pause ẩn.
- `PLAYING`: ẩn Ready Prompt, hiện nút Pause; Score cập nhật tức thời mỗi khi ghi điểm.
- `PAUSED`: giữ nguyên Score và Best badge, icon nút Pause chuyển sang `PLAY`.

**Pass Criteria**:
- Trạng thái ẩn/hiện và biểu tượng của cả 5 thành phần HUD khớp 100% quy tắc trên ở mọi trạng thái `TITLE_MENU` / `READY` / `PLAYING` / `PAUSED`.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: UI-003 — GameModal (Pause & Game Over) và hệ thống 4 cấp Huy chương

**Precondition**:
- Người chơi có thể đạt các mốc điểm: `< 5`, `5..14`, `15..29`, `30..49`, `>= 50` (hoặc kiểm thử trên bản debug).

**Steps**:
1. Khi đang `PLAYING`, bấm nút Pause để mở **Pause Modal**. Kiểm tra: sprite mèo đúng skin, tiêu đề `PAUSED`, điểm hiện tại và 3 nút (`RESUME`, `PLAY AGAIN`, `MAIN MENU`).
2. Kiểm tra lần lượt nút `RESUME` (quay lại bay), `PLAY AGAIN` (chơi ván mới ở `READY`), `MAIN MENU` (về `TITLE_MENU`).
3. Để thua ở các mốc điểm khác nhau để mở **Game Over Modal** và chụp ảnh lưu vào `production/qa/evidence/ui-hud/`:
   - Điểm `0–4`: không có huy chương (`NO_MEDAL`), ẩn tên huy chương.
   - Điểm `5–14`: huy chương Đồng (`Bronze`).
   - Điểm `15–29`: huy chương Bạc (`Silver`).
   - Điểm `30–49`: huy chương Vàng (`Gold`).
   - Điểm `>= 50`: huy chương Bạch Kim (`Platinum`).
4. Phá kỷ lục hiện tại để kiểm tra nhãn đỏ `NEW!` xuất hiện cạnh `Best`.

**Expected Result**:
- Pause Modal và Game Over Modal có lớp nền mờ `Color(0, 0, 0, 0.5)` chặn thao tác xuyên xuống sân chơi (`MOUSE_FILTER_STOP`).
- Mọi giá trị `Score`, `Best`, `Pipes cleared`, `Gold fish` và 4 mốc huy chương hiển thị chính xác; huy hiệu `NEW!` chỉ hiện khi `is_new_best == true`.

**Pass Criteria**:
- Cả 3 nút ở Pause Modal và các nút ở Game Over Modal điều hướng đúng trạng thái; 5 mức hiển thị huy chương (`<5`, `>=5`, `>=15`, `>=30`, `>=50`) và nhãn `NEW!` hiển thị chính xác 100%.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: UI-004 — PopupLayer khớp tọa độ `world_scale` và hiệu ứng Hit-Flash

**Precondition**:
- Mở game ở cả 2 kích thước cửa sổ khác nhau (ví dụ `390x844` và `1280x720`).

**Steps**:
1. Vào `PLAYING`, ăn 1 con Cá Vàng để sinh popup `+2 GOLD FISH!` và vượt mốc 10 điểm để sinh popup `10 PTS!`.
2. Quan sát vị trí xuất hiện, độ sắc nét font và chuyển động bay lên mờ dần của chữ popup so với vị trí cá / mèo trong `SubViewport`.
3. Đâm vào ống tre để kích hoạt `flash_alpha` (`0.55`) và `shake_x / shake_y`.
4. Kiểm tra trong lúc màn hình rung, chữ popup có rung đồng bộ theo thế giới và lớp flash trắng ấm có phủ kín toàn bộ `_stage` hay không.

**Expected Result**:
- Popup chữ hiển thị ở độ phân giải gốc (không vỡ hạt như pixel canvas), kích thước tỷ lệ theo `world_scale = stage_h / 270.0`, nằm đúng ngay phía trên vị trí cá/mèo.
- Hiệu ứng flash phủ kín 100% khung `_stage` (`clip_contents = true`), không tràn ra vùng nền tối bên ngoài trên màn hình desktop rộng và tắt dần mượt mà.

**Pass Criteria**:
- Popup hiển thị sắc nét, đúng vị trí tương đối với mèo/cá ở cả 2 độ phân giải; hit-flash không bị lệch khung hoặc rò ra ngoài `_stage`.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: UI-005 — Safe-Area / Notch & Khoảng đệm Banner (`BANNER_GAP = 20.0`)

**Precondition**:
- Thiết bị Mobile có tai thỏ/Dynamic Island và thanh điều hướng đáy (hoặc bản debug desktop có bật fake banner `SIMULATE_BANNER_IN_DEBUG = true`).

**Steps**:
1. Mở màn hình `TITLE_MENU`, quan sát phần đỉnh màn hình (vùng notch/status bar) và phần đáy màn hình (vùng thanh điều hướng + AdMob Banner).
2. Đo/quan sát khoảng cách giữa nút thấp nhất ở footer (`Privacy` / `Ad Choices`) với mép trên của AdMob Banner.
3. Vào `PAUSED` và `GAME_OVER` (bao gồm trường hợp Game Over có đủ nút `CONTINUE (WATCH AD)`, `PLAY AGAIN`, `MAIN MENU`).
4. Quan sát khoảng cách giữa cạnh dưới của `GameModal` card với mép trên của Banner; kiểm tra toast thông báo (`_toast_panel`) đặt tại `_safe_top + 68`.
5. Chụp ảnh bằng chứng cả 3 màn hình (`Title`, `Pause`, `Game Over`) lưu vào `production/qa/evidence/ui-hud/`.

**Expected Result**:
- Thanh HUD đỉnh (`_hud`) và hàng trên của `TitleOverlay` nằm hoàn toàn dưới vùng notch (`_safe_top + 16`).
- Ở `TITLE_MENU`, `PAUSED`, `GAME_OVER`: `TitleOverlay` và `GameModal` được cộng thêm `bottom = _safe_bottom + banner_reserved_height()` (gồm chiều cao banner + `BANNER_GAP = 20.0` px ảo).
- Không có nút bấm nào bị banner che khuất hoặc dính sát mép banner (< 20px ảo); toast không bị notch che.

**Pass Criteria**:
- 0 phần tử UI bị che bởi tai thỏ/thanh điều hướng/banner; khoảng trống giữa nút thấp nhất và mép trên banner đạt `>= 20px` ảo trên cả `Title`, `Pause` và `Game Over`.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: UI-006 — Kiểm tra vùng chạm tối thiểu (≥ 44px) trên các nút tương tác

**Precondition**:
- Chạy game trên điện thoại (hoặc viewport `390x844`).

**Steps**:
1. Kiểm tra kích thước thực tế và độ dễ bấm bằng ngón tay của các nút chính:
   - HUD: nút Mute (`44x44`), nút Pause (`44x44`).
   - TitleOverlay: 3 nút chọn skin (`height = 74`), nút **START GAME** (`220x52`), nút chọn ngôn ngữ (`_lang_btn`: `56x36`), các nút trong popup ngôn ngữ (`122x42`, nút Close `h=40`), nút footer `Privacy` / `Ad Choices`.
   - Pause Modal: `RESUME` (`h=46`), `PLAY AGAIN` (`h=44`), `MAIN MENU` (`h=44`).
   - Game Over Modal: `CONTINUE (WATCH AD)` (`h=48`), `PLAY AGAIN` (`h=46`), `MAIN MENU` (`h=42`).
2. Thử chạm nhanh vào các nút ở góc và cạnh dưới để phát hiện trường hợp khó bấm hoặc bấm nhầm sang nút kế cận / banner.

**Expected Result**:
- Các nút gameplay & CTA chính (`Mute`, `Pause`, `Skin`, `START GAME`, `RESUME`, `PLAY AGAIN`, `CONTINUE AD`) đều đạt vùng chạm `>= 44px`.
- Ghi nhận rõ mọi nút phụ chưa đạt chuẩn `44px` (nếu có: `_lang_btn` 36px, `_lang_popup_btns` 42px, `_lang_popup_close` 40px, `_over_menu_btn` 42px, footer links) để đánh giá UX/bug nếu gây bấm hụt trên thiết bị thật.

**Pass Criteria**:
- 100% nút chính đạt chiều cao `>= 44px` và phản hồi chính xác trong 1 lần chạm; không xảy ra bấm nhầm sang banner hoặc nút bên cạnh.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: UI-007 — Hành vi nút Back phần cứng/cử chỉ Android (`NOTIFICATION_WM_GO_BACK_REQUEST`)

**Precondition**:
- Chạy bản build Android trên thiết bị thật hoặc giả lập Android (có cử chỉ vuốt Back hoặc nút Back hệ thống).

**Steps**:
1. Ở `TITLE_MENU`, mở Language Picker Popup, sau đó nhấn nút Back.
2. Đóng popup xong, vào `READY`, sau đó nhấn nút Back.
3. Vào `PLAYING`, sau đó nhấn nút Back.
4. Khi đang ở `PAUSED`, nhấn nút Back lần nữa.
5. Để thua vào `GAME_OVER`, sau đó nhấn nút Back.
6. Khi đang ở `TITLE_MENU` (không có popup nào mở), nhấn nút Back.

**Expected Result**:
- Bước 1: Đóng Language Popup, vẫn ở `TITLE_MENU` (không thoát app).
- Bước 2: Quay về `TITLE_MENU`.
- Bước 3: Chuyển `PLAYING` → `PAUSED` (mở Pause Modal).
- Bước 4: Chuyển `PAUSED` → `PLAYING` (đóng Pause Modal, tiếp tục chơi).
- Bước 5: Quay về `TITLE_MENU`.
- Bước 6: Thoát ứng dụng sạch sẽ (`get_tree().quit()`).

**Pass Criteria**:
- Cả 6 tình huống nút Back Android thực hiện đúng hành động tương ứng, không treo màn hình và không thoát ứng dụng ngoài ý muốn khi đang chơi hoặc đang mở popup.

**Actual Result**:

**Pass/Fail**:
