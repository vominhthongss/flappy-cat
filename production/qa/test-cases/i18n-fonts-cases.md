# Bộ Test Case Manual — Đa ngôn ngữ (7 Ngôn ngữ) & Font Subsetting

- **Story Type:** `Config/Data` + `UI`
- **Output Location:** `production/qa/test-cases/i18n-fonts-cases.md`
- **Gate Level:** `BLOCKING` *(UI)*
- **Evidence Path:** `production/qa/evidence/i18n-fonts/` *(ảnh chụp Title, Pause, Game Over, Popup cho các ngôn ngữ trọng điểm: `vi`, `th`, `ja`, `zh_TW`, `zh_CN`, `ko`)*
- **Nguồn tham chiếu:** `scripts/i18n.gd`, `scripts/ui/ui_fonts.gd`, `scripts/ui/title_overlay.gd`, `docs/adr/0005-i18n-7-languages-and-font-subsetting.md`

---

## Test Case: I18N-001 — Chuyển đổi mượt cả 7 ngôn ngữ & đồng bộ tiêu đề cửa sổ

**Precondition**:
- Mở game ở `TITLE_MENU` (bắt đầu từ ngôn ngữ mặc định).

**Steps**:
1. Bấm nút ngôn ngữ (`_lang_btn`) ở góc trên phải để mở Language Picker Popup.
2. Xác nhận danh sách hiển thị đủ 7 tên bản địa: `English`, `Tiếng Việt`, `日本語`, `繁體中文`, `简体中文`, `한국어`, `ไทย`.
3. Lần lượt chọn từng ngôn ngữ trong 7 ngôn ngữ trên.
4. Sau mỗi lần chọn, quan sát: mã ngắn trên `_lang_btn` (`EN`, `VI`, `日本語`, `繁體`, `简体`, `한국어`, `ไทย`), toàn bộ chữ trên `TitleOverlay`, và tiêu đề cửa sổ Desktop/Web (`docTitle`).

**Expected Result**:
- Mọi nhãn trên `TitleOverlay` (groveTag, bestLabel, chooseCat, goldFishHint, 3 tên skin mèo, startBtn, controlsHint, privacyPolicyBtn, adOptionsBtn) cập nhật tức thời sang ngôn ngữ vừa chọn mà không cần khởi động lại game.
- Tiêu đề cửa sổ (`DisplayServer.window_set_title`) cập nhật khớp `docTitle` của ngôn ngữ đó.
- Lựa chọn ngôn ngữ được lưu vào `Storage` (`bamboo_cat_lang_v1`).

**Pass Criteria**:
- 7/7 ngôn ngữ chuyển đổi thành công không báo lỗi console, không còn sót chữ tiếng Anh ở các trường đã dịch (trừ tên thương hiệu `FLAPPY CAT`).

**Actual Result**:

**Pass/Fail**:

---

## Test Case: I18N-002 — Kiểm tra không tofu & định hình dấu Tiếng Việt (`vi`) và Tiếng Thái (`th`)

**Precondition**:
- Đang ở `TITLE_MENU`.

**Steps**:
1. Chọn ngôn ngữ **Tiếng Việt (`vi`)**. Duyệt qua đủ 5 ngữ cảnh: `TitleOverlay`, `Language Popup`, `HudOverlay (READY)`, `Pause Modal`, `Game Over Modal` (có nút Continue Ad + huy chương) và popup trong game (`+2 CÁ VÀNG!`, `10 ĐIỂM!`).
2. Quan sát kỹ các ký tự có dấu kép tiếng Việt: `Ế`, `Ể`, `Ồ`, `Ố`, `Ư`, `Ơ`, `Đ`, `Ạ`, `Ệ`, `Ữ`, `Ổ` (ví dụ: *Rừng Trúc Pixel*, *Chọn chú mèo đồng hành*, *BẮT ĐẦU CHƠI*, *Ống tre vượt qua*, *Tiếng Việt*).
3. Chuyển sang **Tiếng Thái (`th`)** và duyệt lại đủ 5 ngữ cảnh trên, quan sát kỹ các dấu thanh & nguyên âm ghép trên/dưới của tiếng Thái (ví dụ: *ป่าไผ่พิกเซล*, *เลือกน้องแมวคู่ใจ*, *แตะเพื่อเล่นต่อรักษาสถิติ!*, *ดูโฆษณาเพื่อเล่นต่อ*).
4. Chụp ảnh bằng chứng cho `vi` và `th` lưu vào `production/qa/evidence/i18n-fonts/`.

**Expected Result**:
- Không xuất hiện ô vuông lỗi (tofu `□`), ký tự `?`, hoặc khoảng trắng bị rớt nét trên cả `vi` và `th`.
- Dấu tiếng Việt (font pixel `Galmuri11-subset.ttf`) rõ ràng, không dính bết; dấu thanh và nguyên âm ghép tiếng Thái (`NotoSansThai-Medium.ttf` + HarfBuzz `include_text_server_data=true`) nằm đúng vị trí trên/dưới phụ âm, không bị chồng chéo hoặc tách rời.

**Pass Criteria**:
- 0 ký tự tofu/lỗi định hình dấu trên toàn bộ 5 màn hình/ngữ cảnh của cả Tiếng Việt và Tiếng Thái.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: I18N-003 — Kiểm tra không tofu & đúng dáng chữ Hán cho 4 ngôn ngữ CJK (`ja`, `zh_TW`, `zh_CN`, `ko`)

**Precondition**:
- Đang ở `TITLE_MENU`.

**Steps**:
1. Lần lượt chọn từng ngôn ngữ: **日本語 (`ja`)**, **繁體中文 (`zh_TW`)**, **简体中文 (`zh_CN`)**, **한국어 (`ko`)**.
2. Với mỗi ngôn ngữ, duyệt qua: `TitleOverlay`, `HudOverlay (READY)`, `Pause Modal`, `Game Over Modal` (kèm huy chương, nút Continue Ad, và toast thông báo).
3. Kiểm tra ký tự đặc biệt trong nút Continue (`▶`) và chữ Hán dùng chung giữa `ja` / `zh_TW` / `zh_CN` (ví dụ: `語/语`, `選/选`, `廣/广`, `繼續/继续`).
4. Chụp ảnh bằng chứng cho ít nhất `ja`, `zh_TW`, `zh_CN`, `ko` lưu vào `production/qa/evidence/i18n-fonts/`.

**Expected Result**:
- Toàn bộ ký tự Hiragana, Katakana, Kanji, chữ Phồn thể, chữ Giản thể, Hangul và biểu tượng `▶` hiển thị đầy đủ từ bộ font subset (`NotoSansJP/TC/SC/KR-Bold-subset.ttf`), không có bất kỳ ô vuông tofu nào.
- `UiFonts.set_language(lang)` đẩy font tương ứng lên đầu mảng `fallbacks`, đảm bảo dáng chữ Hán hiển thị đúng chuẩn vùng của ngôn ngữ đang chọn.

**Pass Criteria**:
- 0 ký tự tofu trên toàn bộ 4 ngôn ngữ CJK ở mọi màn hình, modal, popup điểm và toast.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: I18N-004 — Kiểm tra không tràn khung nút, modal, popup & toast trên màn hình hẹp (`390x844`)

**Precondition**:
- Chạy game ở độ phân giải điện thoại dọc hẹp (`390x844` hoặc nhỏ hơn như `360x800`).

**Steps**:
1. Duyệt lần lượt qua các ngôn ngữ có chuỗi dài nhất: `vi` (*TIẾP TỤC (XEM QUẢNG CÁO)*, *MÀN HÌNH CHÍNH*, *Mèo Mướp Vàng*), `en` (*CONTINUE (WATCH AD)*), `th` (*เก็บคะแนนเดิมไว้เล่นต่อไหม?*), `ja` (*広告を見てコンティニュー*).
2. Trên mỗi ngôn ngữ, kiểm tra 4 khu vực dễ tràn chữ:
   - 3 thẻ chọn skin mèo trên `TitleOverlay` (tên skin có `autowrap_mode = AUTOWRAP_WORD_SMART`).
   - Hàng nút `Privacy` + `Ad Choices` và khung `controlsHint` ở đáy `TitleOverlay`.
   - Nút **CONTINUE (WATCH AD)**, dòng `continuePrompt` và hàng thống kê `Pipes cleared · Gold fish` trên `GameModal` (`card.custom_minimum_size = Vector2(320, 0)`).
   - Toast thông báo ở đầu màn hình (`adLoading`, `adPrivacyMobileOnly`) và popup điểm trong `PopupLayer`.

**Expected Result**:
- Mọi chuỗi chữ nằm gọn bên trong viền `PixelStyleBox` của nút/card/toast; không bị cắt xén chữ (clipping), không đẩy khung card vượt quá chiều rộng màn hình `390px`, không làm nút bị chồng lên nhau.
- Các chữ dài trên thẻ skin hoặc dòng gợi ý tự xuống dòng gọn gàng nếu cần.

**Pass Criteria**:
- 0 lỗi tràn viền, cắt chữ hoặc vỡ layout trên cả 7 ngôn ngữ ở màn hình dọc `390x844`.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: I18N-005 — Kiểm tra đối xứng khóa dịch & nội suy `%d` trên Popup mốc điểm

**Precondition**:
- Bắt đầu ván mới ở từng ngôn ngữ (tối thiểu `en`, `vi`, `ja`, `ko`, `th`).

**Steps**:
1. Chơi đạt mốc `score = 10` (hoặc `20`) để kích hoạt `I18n.milestone_popup(language, score)`.
2. Chơi ăn Cá Vàng để kích hoạt `I18n.t(language, "fishPopup")`.
3. Kiểm tra bảng Game Over để xác nhận tất cả các nhãn có tham số/ghép chuỗi: `Best: N`, `Current score: N`, `Pipes cleared: N`, `Gold fish: N`.

**Expected Result**:
- Popup mốc điểm thay thế đúng `%d` bằng số điểm hiện tại (ví dụ: `10 PTS!`, `10 ĐIỂM!`, `10 点！`, `10점!`, `10 คะแนน!`), không hiện nguyên chuỗi `%d` hay tên key thô (`milestonePopup`).
- Không có bất kỳ chuỗi nào rơi về tên key thô trên toàn bộ 7 ngôn ngữ.

**Pass Criteria**:
- 100% chuỗi nội suy hiển thị đúng định dạng số + đơn vị theo ngôn ngữ; 0 key thô xuất hiện trên giao diện.

**Actual Result**:

**Pass/Fail**:

---

## Test Case: I18N-006 — Ngôn ngữ mặc định lần đầu mở app (đối chiếu ADR-0005)

**Precondition**:
- Xóa sạch file save (`user://flappy_cat_save.cfg` hoặc xóa IndexedDB trên Web) để mô phỏng lần cài mới đầu tiên.
- Đặt ngôn ngữ hệ thống thiết bị sang Tiếng Việt (`vi_VN`) hoặc Tiếng Nhật (`ja_JP`).

**Steps**:
1. Khởi chạy game lần đầu tiên (chưa có key `bamboo_cat_lang_v1` trong Storage).
2. Quan sát ngôn ngữ hiển thị trên `TitleOverlay`.
3. Đổi thủ công sang 1 ngôn ngữ khác (ví dụ `ko`), đóng game và mở lại.

**Expected Result**:
- Theo ADR-0005: lần đầu mở app nên nhận diện ngôn ngữ hệ thống qua `detect_system_language()`. *(Lưu ý QA: trong `scripts/i18n.gd` hiện tại, `load_saved_language()` đang trả về `"en"` khi chưa có key lưu thay vì gọi `detect_system_language()` — cần ghi nhận rõ kết quả thực tế và đối chiếu với chủ dự án/ADR).*
- Sau khi người chơi chọn thủ công `ko` và mở lại game, ngôn ngữ đã lưu (`ko`) được ưu tiên khôi phục chính xác.

**Pass Criteria**:
- Ngôn ngữ do người dùng chọn thủ công luôn được khôi phục sau restart; hành vi lần đầu mở app khớp với quyết định thiết kế (hoặc được log thành bug/concern nếu lệch ADR-0005).

**Actual Result**:

**Pass/Fail**:
