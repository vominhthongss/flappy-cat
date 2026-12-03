# Bộ Test Case Manual — Core Gameplay & Pixel World

- **Story Type:** `Logic` + `Visual/Feel`
- **Output Location:** `production/qa/test-cases/core-gameplay-cases.md`
- **Gate Level:** `BLOCKING`
- **Evidence Path:** `production/qa/evidence/core-gameplay/` *(ảnh chụp / clip minh chứng cho visual, biome, skin, resize sắc nét)*
- **Nguồn tham chiếu:** `scripts/game_engine.gd`, `scripts/world_renderer.gd`, `scripts/sprites.gd`, `scripts/main.gd`

---

## Test Case: CG-001 — Vật lý nhảy/rơi, kẹp trần & Input Buffer 100ms

**Precondition**:
- Mở game ở màn hình chính (`TITLE_MENU`), bấm **START GAME** để vào trạng thái `READY` (mèo đang nhấp nhô tại `PLAYABLE_HEIGHT * 0.45`, chưa có ống tre).

**Steps**:
1. Chạm màn hình (hoặc nhấn `Space` / `Up` / `W`) 1 lần để bắt đầu bay (`PLAYING`).
2. Quan sát chuyển động nhảy lên (`JUMP_VELOCITY = -210.0`), nghiêng đầu lên (`-0.38 rad`), squash-and-stretch và hạt bụi/lá trúc bắn ra.
3. Nhả tay để mèo rơi tự do cho đến gần mặt đất, quan sát gia tốc rơi (`GRAVITY = 690.0`, trần `MAX_FALL_SPEED = 320.0`) và tư thế chúi đầu (`fall` frame khi `vy > 70`).
4. Bấm nhảy liên tục sát mép trên màn hình để kiểm tra kẹp trần (`cat.y < 8`).
5. Nhấn nhảy liên tiếp rất nhanh (khoảng cách < 100ms) để kiểm tra bộ đệm đầu vào (`jump_buffer_timer = 0.1`).

**Expected Result**:
- Cú chạm đầu tiên chuyển từ `READY` sang `PLAYING` và kích hoạt nhảy ngay lập tức; ống tre đầu tiên tiến vào gọn gàng.
- Khi chạm mép trên, mèo được kẹp mềm tại `y = 8` (`vy = 0`) mà không chết hoặc bay mất khỏi màn hình.
- Nhấn nhảy nhanh không bị rớt thao tác; mỗi cú nhảy đều có hiệu ứng bụi + 2 lá trúc và chuyển frame `flap` → `glide` → `fall`.

**Pass Criteria**:
- 100% cú bấm ở bước 1 và bước 5 phản hồi nhảy ngay không bị nuốt phím; chạm trần ở bước 4 không kích hoạt Game Over và mèo không vượt quá mép trên màn hình.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: CG-002 — Va chạm hitbox ống tre, mặt đất, Hitstop & khóa restart 0.35s

**Precondition**:
- Đang ở trạng thái `PLAYING`, `invincible_timer == 0.0`.

**Steps**:
1. Điều khiển mèo bay lướt sát mép khe hở của ống tre (không chạm thân ống) rồi cố ý đâm vào thân ống tre phía trên hoặc dưới.
2. Quan sát ngay khoảnh khắc va chạm: hiệu ứng đóng băng khung hình (`hitstop_timer = 0.055s`), rung màn hình (`shake_intensity = 5.5`), chớp sáng (`flash_alpha = 0.55`), sprite `bonk`, hạt sao/lá nổ ra, và mèo nảy nhẹ (`vy = -110`) rơi xuống đất trước khi hiện bảng Game Over.
3. Ngay khi bảng Game Over vừa xuất hiện (< 0.35s), nhấn nhanh `Space` hoặc `Enter` trên desktop để kiểm tra khóa chống bấm nhầm (`game_over_lock_timer = 0.35s`).
4. Chờ > 0.35s rồi nhấn `Space` hoặc `Enter` lần nữa.
5. Bắt đầu ván mới và thả mèo rơi thẳng xuống đất (`cat.y + 5.5 >= 236`).

**Expected Result**:
- Bay lọt khe (hitbox mèo `13x11` px so với thân ống co vào `1px` mỗi bên) không bị chết oan; đâm thân ống kích hoạt đủ hitstop, rung, chớp, rơi xuống đất rồi mới mở Game Over.
- Trong 0.35s đầu của Game Over, phím `Space`/`Enter` không tự restart ván mới; sau 0.35s thì restart bình thường.
- Chạm mặt đất kích hoạt Game Over ngay lập tức (không chờ rơi thêm).

**Pass Criteria**:
- Va chạm ống tre và mặt đất đều chuyển chính xác sang `State.GAME_OVER`; phím tắt bị chặn trong 0.35s đầu và hoạt động lại sau 0.35s.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: CG-003 — Tính điểm ống tre, Cá Vàng (+2) & Mốc 10 điểm

**Precondition**:
- Bắt đầu ván mới (`score = 0`, `pipes_cleared = 0`, `fish_collected = 0`).

**Steps**:
1. Bay qua 2 ống tre đầu tiên (từ ống 1 → 2). Quan sát HUD điểm số và popup.
2. Từ `score >= 2`, tiếp tục bay và quan sát Cá Vàng (`golden_fish`) xuất hiện ngẫu nhiên (~35%) trong khe ống tre, có hiệu ứng lấp lánh (`fish_shimmer`) và nhấp nhô lên xuống.
3. Bay chạm vào 1 con Cá Vàng (khoảng cách tâm < 15px).
4. Tiếp tục chơi cho đến khi vượt qua mốc `score >= 10` (bội số của 10).
5. Để thua và đối chiếu số liệu trên bảng Game Over (`Score`, `Pipes cleared`, `Gold fish`).

**Expected Result**:
- Mỗi ống tre vượt qua tâm (`pipe.x + 13 < cat.x`) cộng `+1` điểm và tăng `pipes_cleared` thêm 1.
- Ăn Cá Vàng cộng ngay `+2` điểm, tăng `fish_collected` thêm 1, phát hiệu ứng 10 ngôi sao và hiện popup `+2 GOLD FISH!` (hoặc bản dịch tương ứng).
- Khi vượt mốc 10 điểm (`score / 10` tăng), hiện popup mốc điểm (`10 PTS!` / `10 ĐIỂM!`) màu xanh chuối `#a3e635` và phát âm thanh milestone.
- Công thức tổng điểm luôn khớp: `score == pipes_cleared + fish_collected * 2`.

**Pass Criteria**:
- `score`, `pipes_cleared`, `fish_collected` trên Game Over khớp tuyệt đối công thức `pipes_cleared + 2 * fish_collected`; cả 2 loại popup (Cá Vàng và mốc 10 điểm) đều hiển thị rõ ràng.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: CG-004 — Độ khó tăng dần & Chu kỳ 3 Biome mỗi 12 điểm

**Precondition**:
- Bắt đầu ván mới ở `score = 0` (Biome 0: Morning Bamboo Mist — trời sáng, mặt trời, không sao).

**Steps**:
1. Chơi từ `score = 0` đến `score = 6` và quan sát sự xuất hiện của ống tre di chuyển lên xuống (`is_moving`, có đèn tín hiệu nhấp nháy vàng/xanh trên miệng ống).
2. Chơi đạt `score = 12` và chụp ảnh bằng chứng vào `production/qa/evidence/core-gameplay/`.
3. Chơi đạt `score = 24` và chụp ảnh bằng chứng vào `production/qa/evidence/core-gameplay/`.
4. Chơi đạt `score = 36` và quan sát nền trời.

**Expected Result**:
- Trước `score = 6`: không có ống di chuyển. Từ `score >= 6`: xuất hiện ống di chuyển với marker vàng/xanh nhấp nháy ở miệng ống; tốc độ cuộn tăng dần (92 → 148 px/s), khe hở hẹp dần (76 → 58 px).
- `score = 0..11`: Biome 0 (Morning — mặt trời, không sao).
- `score = 12..23`: Biome 1 (Sunset — hoàng hôn, mặt trời lặn thấp `y = 112`, sao mờ `starAlpha = 0.25`).
- `score = 24..35`: Biome 2 (Night — mặt trăng, sao sáng `starAlpha = 0.9`, đom đóm chuyển sang vàng `#fef08a`).
- `score >= 36`: Quay vòng mượt về Biome 0 (`floor(score / 12) % 3 == 0`).

**Pass Criteria**:
- Đủ 3 biome chuyển đổi đúng ngưỡng điểm 0 / 12 / 24 / 36; ống di chuyển chỉ xuất hiện khi `score >= 6` và có marker báo hiệu rõ ràng.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: CG-005 — Chọn và hiển thị đồng bộ 3 Skin Mèo

**Precondition**:
- Đang ở màn hình chính (`TITLE_MENU`).

**Steps**:
1. Lần lượt chọn từng skin trong khung chọn mèo: `Ginger Tabby` (`ginger`), `Calico Cat` (`calico`), `Tuxedo Cat` (`tuxedo`).
2. Với mỗi skin, quan sát mèo bay idle ở nền, vào chơi (`PLAYING`) kiểm tra các frame `flap`, `glide`, `fall`, `blink`, `bonk`.
3. Bấm Pause (`PAUSED`) và kiểm tra ảnh đại diện mèo trên Pause Modal.
4. Chụp ảnh minh chứng ít nhất 1 skin thay đổi lưu vào `production/qa/evidence/core-gameplay/`.

**Expected Result**:
- Khung chọn mèo tô nổi bật skin đang chọn (nền `#fde68a`, viền đậm `#2b1d12`).
- Nhân vật trong thế giới game và ảnh mèo trong Pause Modal cập nhật đúng sprite của cả 3 skin (`cat_ginger.png`, `cat_calico.png`, `cat_tuxedo.png`), đủ 5 trạng thái không bị lệch khung atlas (`22x16`, `gap = 2`).

**Pass Criteria**:
- Cả 3 skin hiển thị đúng màu lông ở Title, Gameplay (đủ 5 frame không cắt xén/lệch pixel) và Pause Modal.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: CG-006 — Auto-pause khi mất focus hoặc chuyển ứng dụng sang nền

**Precondition**:
- Đang trong trạng thái `PLAYING`, mèo đang bay giữa không trung.

**Steps**:
1. **Trên Desktop/Web:** Nhấp sang cửa sổ ứng dụng khác hoặc chuyển tab trình duyệt để kích hoạt `NOTIFICATION_APPLICATION_FOCUS_OUT`.
2. **Trên Mobile (Android/iOS):** Bấm nút Home hoặc mở trình đa nhiệm / nhận cuộc gọi để kích hoạt `NOTIFICATION_APPLICATION_PAUSED`.
3. Chờ 3 giây rồi quay lại game.
4. Kiểm tra trạng thái game và bấm **RESUME** để tiếp tục.

**Expected Result**:
- Ngay khi mất focus / xuống nền, `engine.pause_if_playing()` chuyển game sang `State.PAUSED`.
- Trong thời gian ở nền, mèo không rơi, ống tre không di chuyển, không xảy ra Game Over ngầm.
- Khi quay lại game, Pause Modal đang hiển thị nguyên vẹn với đúng điểm số trước khi rời đi; bấm Resume tiếp tục bay mượt từ vị trí cũ.

**Pass Criteria**:
- 100% trường hợp mất focus/xuống nền khi đang `PLAYING` đều tự động dừng ở `PAUSED` và không bị mất điểm hoặc chết oan khi quay lại.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: CG-007 — Độ sắc nét Pixel-Art & Khung 9:16 khi Resize cửa sổ / đổi tỉ lệ màn hình

**Precondition**:
- Mở bản build Desktop hoặc Web ở màn hình chính và trong trạng thái `PLAYING`.

**Steps**:
1. Kéo đổi kích thước cửa sổ từ khung dọc điện thoại (tỉ lệ `<= 0.62`, ví dụ `390x844`) sang khung ngang rộng desktop (ví dụ `1280x720`, tỉ lệ `> 0.62`) và ngược lại.
2. Quan sát phần nền ngoài (`#122117`), kích thước sân chơi (`_stage`), vị trí mèo (`cat.x`), ống tre và viền pixel của sprite.
3. Chụp ảnh phóng cận sprite mèo và ống tre lưu vào `production/qa/evidence/core-gameplay/`.

**Expected Result**:
- Khi `aspect > 0.62`: `_stage` được căn giữa với tỉ lệ dọc `9:16` (`PORTRAIT_MAX_ASPECT = 0.5625`), hai bên phủ nền rừng tối `#122117`.
- Khi `aspect <= 0.62`: `_stage` phủ tràn mép màn hình (edge-to-edge), `virtual_width` nằm gọn trong `[110, 660]`, `virtual_height = 270`.
- Mọi sprite và tile trong `SubViewport` giữ lọc `NEAREST` sắc nét, không bị mờ (blur/bilinear), không méo tỉ lệ hình học, không bị đen màn hình sau khi resize.

**Pass Criteria**:
- Ảnh chụp ở cả hai tỉ lệ (dọc và ngang) không có hiện tượng nhòe pixel, không kéo giãn méo nhân vật, và khung stage luôn căn giữa chính xác trên màn hình rộng.

**Actual Result**:

**Pass/Fail**:
