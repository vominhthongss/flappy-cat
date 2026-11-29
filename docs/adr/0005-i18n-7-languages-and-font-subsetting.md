# ADR-0005: Đa ngôn ngữ 7 thứ tiếng và chiến lược subset font CJK/Thai

- **Trạng thái:** Đã chấp nhận
- **Ngày:** 2026-11-29
- **Phạm vi ảnh hưởng:** `scripts/i18n.gd`, `scripts/ui/ui_fonts.gd`, `scripts/ui/title_overlay.gd`, `tools/build_fonts.py`, `assets/fonts/*`, `project.godot`

## Bối cảnh

Để mở rộng tệp người chơi trên App Store và Google Play tại khu vực châu Á và quốc tế, Flappy Cat cần hỗ trợ **7 ngôn ngữ**: Tiếng Anh (`en`), Tiếng Việt (`vi`), Tiếng Nhật (`ja`), Tiếng Trung Phồn thể (`zh_TW`), Tiếng Trung Giản thể (`zh_CN`), Tiếng Hàn (`ko`) và Tiếng Thái (`th`).

Thách thức kỹ thuật gồm 3 điểm:
1. Các font gốc của game (`Chakra Petch`, `JetBrains Mono`) không có glyph CJK và tiếng Thái — nếu thiếu font fallback sẽ hiển thị ô vuông lỗi (tofu).
2. Bộ font CJK đầy đủ (Noto Sans JP/TC/SC/KR) có dung lượng hàng chục MB, làm phình to đáng kể gói tải về Web/Mobile.
3. Các ngôn ngữ dùng chữ Hán (`ja`, `zh_TW`, `zh_CN`) dùng chung nhiều mã Unicode (Han unification) nhưng khác nét chữ chuẩn theo vùng miền; nếu thứ tự fallback tĩnh cố định sẽ hiển thị sai chuẩn vùng chữ.

## Quyết định

1. **Quản lý chuỗi dịch tập trung trong `I18n` (`scripts/i18n.gd`):**
   - Lưu đầy đủ 42 khóa dịch cho cả 7 ngôn ngữ trong `I18n`, đảm bảo đối xứng 100% khóa giữa các ngôn ngữ.
   - Lần đầu mở ứng dụng tự động gọi `detect_system_language()` dựa trên `OS.get_locale()` để chọn ngôn ngữ phù hợp nhất (phân biệt rõ `zh_Hant`/`zh_TW`/`zh_HK`/`zh_MO` với `zh_Hans`/`zh_CN`/`zh_SG`), sau đó lưu lựa chọn của người dùng vào `Storage`.
   - Thay thanh chọn cũ `EN | VI` ở `TitleOverlay` bằng nút chọn ngôn ngữ gọn mở popup danh sách 7 ngôn ngữ theo tên bản địa (*English*, *Tiếng Việt*, *日本語*, *繁體中文*, *简体中文*, *한국어*, *ไทย*).
2. **Subset font CJK theo đúng ký tự thực dùng + font tiếng Thái đầy đủ:**
   - Xây dựng công cụ `tools/build_fonts.py` tự động quét toàn bộ ký tự của từng ngôn ngữ trong `scripts/i18n.gd` và tải trực tiếp file TrueType (`.ttf`) đã subset từ Google Fonts API (dùng User-Agent Android 2.2 WebKit để nhận định dạng `.ttf` trực tiếp, kiểm tra magic bytes `\x00\x01\x00\x00`, không cần cài `fontTools` bên ngoài).
   - Kết quả dung lượng gọn nhẹ (~261 KB cho cả 5 font bổ sung):
     - `NotoSansJP-Bold-subset.ttf` (~88 KB)
     - `NotoSansTC-Bold-subset.ttf` (~52 KB)
     - `NotoSansSC-Bold-subset.ttf` (~49 KB)
     - `NotoSansKR-Bold-subset.ttf` (~35 KB)
     - `NotoSansThai-Medium.ttf` (~37 KB, giữ bản đầy đủ vì dấu ghép tiếng Thái nhỏ gọn và phức tạp).
   - Bật `locale/include_text_server_data=true` trong `project.godot` để HarfBuzz/ICU định hình chuẩn dấu thanh tiếng Thái và tiếng Việt trên mọi bản export.
   - Đính kèm đầy đủ giấy phép nguồn mở OFL trong `assets/fonts/`.
3. **Chuỗi Fallback Font động theo ngôn ngữ đang chọn (`UiFonts.set_language(lang)`):**
   - Mỗi khi khởi động hoặc đổi ngôn ngữ, `UiFonts` sắp xếp lại mảng `fallbacks` sao cho font tương ứng với ngôn ngữ hiện tại đứng **đầu tiên**, áp dụng đồng bộ lên cả `ChakraPetch`, `JetBrainsMono` và `ThemeDB.fallback_font`.

## Các phương án đã cân nhắc

1. **Subset từng font CJK bằng script tự động + fallback động theo ngôn ngữ (được chọn):**
   - *Ưu điểm:* Gói build siêu nhẹ (~261 KB tổng cộng); nét chữ Hán hiển thị chuẩn theo từng vùng `ja`/`zh_TW`/`zh_CN`; tái sinh dễ dàng chỉ bằng một lệnh Python; không phụ thuộc hệ thống font của thiết bị.
   - *Nhược điểm:* Mỗi khi thêm hoặc sửa chuỗi văn bản CJK trong `scripts/i18n.gd`, bắt buộc phải chạy lại `python3 tools/build_fonts.py` để bổ sung glyph mới.
2. **Đóng gói bộ font Noto Sans CJK đầy đủ:**
   - *Lý do không chọn:* Tăng kích thước bản build thêm ~30–60 MB, đặc biệt bất lợi cho bản Web (`builds/web/index.pck`) và giới hạn tải qua mạng di động.
3. **Dùng font hệ thống (SystemFont) cho CJK/Thai:**
   - *Lý do không chọn:* Không đồng nhất trên WebGL/Android bản rút gọn; khó kiểm soát độ đậm (weight) khớp với phong cách pixel/arcade của `Chakra Petch`.

## Hệ quả

### Tích cực
- Không còn lỗi hiển thị ô vuông (tofu) trên cả 7 ngôn ngữ (đã kiểm chứng bằng render thực tế cho tiếng Việt, tiếng Nhật và tiếng Thái).
- Tổng kích thước gói Web `.pck` giữ ở mức ~5.1 MB dù hỗ trợ đầy đủ 7 ngôn ngữ.

### Đánh đổi & Ràng buộc cần lưu ý
- **Quy trình bắt buộc khi cập nhật text:** Bất cứ khi nào chỉnh sửa nội dung tiếng Nhật, Trung Phồn thể, Trung Giản thể hoặc tiếng Hàn trong `scripts/i18n.gd`, phải chạy lại `python3 tools/build_fonts.py` và re-import trong Godot để không bị thiếu ký tự mới.
- Cần giữ các tệp giấy phép `OFL-*.txt`, `NotoSansCJK-LICENSE.txt`, `NotoSans-Thai-Khmer-LICENSE.txt` trong `assets/fonts/` để tuân thủ bản quyền font SIL OFL.

## Tài liệu & Mã nguồn liên quan

- [scripts/i18n.gd](../../scripts/i18n.gd)
- [scripts/ui/ui_fonts.gd](../../scripts/ui/ui_fonts.gd)
- [scripts/ui/title_overlay.gd](../../scripts/ui/title_overlay.gd)
- [tools/build_fonts.py](../../tools/build_fonts.py)
- [project.godot](../../project.godot)
