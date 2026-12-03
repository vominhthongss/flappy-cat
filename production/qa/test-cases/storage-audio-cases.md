# Bộ Test Case Manual — Lưu trữ Dữ liệu (Storage) & Âm thanh (SoundFX)

- **Story Type:** `Integration` + `Config/Data`
- **Output Location:** `production/qa/test-cases/storage-audio-cases.md`
- **Gate Level:** `BLOCKING` *(automated tests WAIVED at `qa.level: minimal`; manual AC walk bắt buộc trước khi phát hành)*
- **Nguồn tham chiếu:** `scripts/storage.gd`, `scripts/sound_fx.gd`, `scripts/game_engine.gd`, `scripts/i18n.gd`, `scripts/ad_manager.gd`

---

## Test Case: SA-001 — Lưu và khôi phục 4 khóa dữ liệu qua Restart & Reload Web

**Precondition**:
- Xóa sạch file save `user://flappy_cat_save.cfg` (Desktop/Mobile) hoặc xóa Site Data/IndexedDB (Web) để bắt đầu từ trạng thái trắng.

**Steps**:
1. Mở game, xác nhận trạng thái mặc định: `high_score = 0`, `skin = ginger`, `muted = false`.
2. Đổi ngôn ngữ sang `vi` (`bamboo_cat_lang_v1 = "vi"`).
3. Đổi skin mèo sang `calico` (`bamboo_cat_skin_v1 = "calico"`).
4. Bấm nút Mute để tắt tiếng (`bamboo_cat_muted = "true"`).
5. Chơi 1 ván đạt `score = 5` rồi để thua (`bamboo_cat_high_score_v1 = 5`).
6. Đóng hoàn toàn ứng dụng rồi mở lại (trên Web: nhấn F5 / Reload tab trình duyệt).

**Expected Result**:
- Sau khi mở lại / reload: ngôn ngữ vẫn là Tiếng Việt (`vi`), skin đang chọn là `Mèo Tam Thể` (`calico`), biểu tượng loa vẫn ở trạng thái tắt tiếng (`VOLUME_X`), và `Kỷ lục: 5` hiển thị đúng trên `TitleOverlay` và `HudOverlay`.

**Pass Criteria**:
- 4/4 giá trị (`high_score`, `skin`, `lang`, `muted`) được khôi phục chính xác 100% sau khi restart app và sau khi reload trình duyệt Web.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: SA-002 — Ghi đè dữ liệu save hiện có (Overwrite Existing Save)

**Precondition**:
- Đã tồn tại file save hợp lệ từ `SA-001` (`high_score = 5`, `skin = "calico"`, `lang = "vi"`, `muted = "true"`).

**Steps**:
1. Mở game, kiểm tra `high_score = 5`.
2. Chơi 1 ván mới đạt `score = 3` (< 5) rồi để thua.
3. Chơi ván tiếp theo đạt `score = 8` (> 5) rồi để thua.
4. Đổi skin sang `tuxedo`, đổi ngôn ngữ sang `ja`, và bật lại âm thanh (`muted = false`).
5. Đóng ứng dụng hoàn toàn và mở lại.

**Expected Result**:
- Ván đạt 3 điểm không ghi đè làm giảm `high_score` (vẫn giữ 5).
- Ván đạt 8 điểm cập nhật ngay `high_score = 8` và bật nhãn `NEW!`.
- Sau khi mở lại game, file `flappy_cat_save.cfg` phản ánh đúng bộ giá trị mới nhất (`high_score = 8`, `skin = "tuxedo"`, `lang = "ja"`, `muted = "false"`), không bị kẹt dữ liệu cũ hoặc tạo bản ghi trùng lặp.

**Pass Criteria**:
- Điểm thấp hơn không ghi đè kỷ lục; điểm cao hơn và mọi thay đổi skin/lang/mute đều ghi đè thành công và tồn tại bền vững sau restart.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: SA-003 — Đọc dữ liệu bản cũ / thiếu key / giá trị không hợp lệ (Older Version & Partial Save)

**Precondition**:
- Đóng game. Mở trực tiếp file `user://flappy_cat_save.cfg` trên máy test (Desktop/Android adb).

**Steps**:
1. Chỉnh nội dung file save để mô phỏng dữ liệu bản cũ chỉ có 1–2 key hoặc có kiểu dữ liệu/giá trị không hợp lệ:
   ```ini
   [save]
   bamboo_cat_high_score_v1=-10
   bamboo_cat_skin_v1="unknown_cat"
   bamboo_cat_lang_v1="fr"
   ```
   *(Cố tình bỏ thiếu khóa `bamboo_cat_muted`).*
2. Mở game và quan sát quá trình khởi động cũng như log console.
3. Thử chỉnh tiếp trường hợp `bamboo_cat_high_score_v1=12` (hợp lệ) nhưng bỏ trống hoàn toàn 3 key còn lại (`skin`, `lang`, `muted`), rồi mở game lại.

**Expected Result**:
- Ở bước 2: game không crash; `high_score` âm bị bỏ qua về `0`, skin không hợp lệ rơi về mặc định `"ginger"`, ngôn ngữ không hỗ trợ `"fr"` rơi về `"en"`, key `muted` bị thiếu rơi về `false`.
- Ở bước 3: `high_score = 12` được giữ nguyên vẹn; 3 key thiếu tự dùng giá trị mặc định an toàn.

**Pass Criteria**:
- 0 lỗi crash hoặc runtime error khi thiếu key/sai giá trị; mọi giá trị hợp lệ được giữ lại và mọi giá trị không hợp lệ đều fallback đúng mặc định.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: SA-004 — Xử lý file save hỏng / không đọc được (Corrupt Save File Recovery)

**Precondition**:
- Đóng game. Xác định đường dẫn `user://flappy_cat_save.cfg`.

**Steps**:
1. Ghi đè nội dung file `flappy_cat_save.cfg` bằng dữ liệu rác/hỏng cấu trúc INI (ví dụ: `{{{CORRUPT_BINARY_\x00\xFF_DATA!!!` hoặc `[save` thiếu dấu đóng ngoặc).
2. Khởi chạy game và quan sát màn hình `TITLE_MENU` cùng log lỗi.
3. Thực hiện đổi skin sang `tuxedo`, chơi ghi 2 điểm để kích hoạt `Storage.set_value(...)`.
4. Đóng game và mở lại lần nữa.

**Expected Result**:
- Khi nạp file hỏng, `ConfigFile.load()` thất bại an toàn mà không làm treo hoặc crash game; game khởi động về trạng thái mặc định (`high_score = 0`, `skin = ginger`, `lang = en`, `muted = false`).
- Khi người chơi lưu mới ở bước 3, `Storage.set_value()` ghi đè lại file `flappy_cat_save.cfg` hợp lệ; lần mở lại ở bước 4 khôi phục đúng `skin = tuxedo` và `high_score = 2`.

**Pass Criteria**:
- Game khởi động bình thường khi file save hỏng (0 crash) và tự phục hồi khả năng lưu trữ ở lần chơi tiếp theo.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: SA-005 — Progressive SFX Pool & Phản hồi bấm liên tục ngay khi mở game

**Precondition**:
- Trạng thái âm thanh đang bật (`muted = false`), âm lượng thiết bị ở mức nghe rõ.

**Steps**:
1. Khởi chạy game và ngay trong 0.5 giây đầu tiên khi vừa hiện `TITLE_MENU`, bấm nhanh liên tiếp nút đổi skin → **START GAME** → chạm nhảy liên tục 12 lần thật nhanh (vượt `POOL_SIZE = 10`).
2. Bay qua liên tiếp 7 ống tre để lắng nghe chuỗi âm ghi điểm ngũ cung (`PENTATONIC`: 6 cao độ xoay vòng `score0`..`score5`).
3. Ăn 1 con Cá Vàng (`fish`), vượt mốc 10 điểm (`milestone`), và đâm ống (`crash`).

**Expected Result**:
- Không bị giật khung hình (startup hitch) khi mở game; các hiệu ứng chưa kịp pre-render trong `_pending` vẫn được render tức thì theo yêu cầu (`_play` tự gọi `_render_effect`) mà không im tiếng.
- Khi bấm nhảy > 10 lần liên tiếp, pool 10 `AudioStreamPlayer` xoay vòng (`_next_player`) mượt mà, không bị méo tiếng (clipping) hay crash.
- Đủ 6 loại âm thanh (`click`, `jump`, `score0..5`, `fish`, `milestone`, `crash`) phát đúng thời điểm và rõ nét.

**Pass Criteria**:
- 100% thao tác ngay sau khi mở game đều có âm thanh phản hồi; bấm liên tục > 10 lần không gây lỗi hoặc mất tiếng hoàn toàn.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: SA-006 — Tách biệt User Mute và Ad Mute (`set_ad_mute(true/false)`)

**Precondition**:
- Chạy bản Mobile (Test Rewarded Ad) hoặc Desktop debug (Simulated Rewarded Ad).

**Steps**:
1. **Kịch bản A (User đang BẬT tiếng):** Đảm bảo `SoundFX.is_muted() == false`. Chơi đạt `score >= 1`, thua và bấm **▶ CONTINUE (WATCH AD)**.
2. Quan sát âm thanh game trong lúc quảng cáo đang phát (`set_ad_mute(true)`), và sau khi quảng cáo đóng xong (`set_ad_mute(false)`).
3. **Kịch bản B (User đang TẮT tiếng):** Bấm nút Mute trên HUD (`SoundFX.is_muted() == true`, icon loa tắt). Chơi ván mới đạt `score >= 1`, thua và bấm **▶ CONTINUE (WATCH AD)**.
4. Sau khi quảng cáo đóng xong (`set_ad_mute(false)`), chạm nhảy và bấm các nút UI để kiểm tra âm thanh.
5. Khởi động lại game để xác nhận trạng thái `bamboo_cat_muted` trong Storage không bị quảng cáo ghi đè sai.

**Expected Result**:
- Kịch bản A: toàn bộ SFX đang phát bị dừng ngay khi mở quảng cáo; sau khi đóng quảng cáo, âm thanh hồi sinh (`milestone`) và âm thanh nhảy phát lại bình thường; icon Mute vẫn ở trạng thái bật tiếng.
- Kịch bản B: sau khi đóng quảng cáo (`set_ad_mute(false)`), game **vẫn giữ im lặng** vì `_muted` của người dùng vẫn là `true`; Storage vẫn giữ `bamboo_cat_muted = "true"` sau khi restart.

**Pass Criteria**:
- `set_ad_mute(true/false)` dừng và mở lại âm thanh đúng vòng đời quảng cáo mà 0 lần làm thay đổi trạng thái user mute (`_muted`) hay dữ liệu lưu trong `Storage`.

**Actual Result**:

**Pass/Fail**:
