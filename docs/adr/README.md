# Architecture Decision Records (ADR) — Flappy Cat

Thư mục này lưu giữ các **Architecture Decision Records (ADR)** ghi lại những quyết định kiến trúc quan trọng của dự án **Flappy Cat** (`com.donutbitestudio.flappycat`), bối cảnh ra quyết định, các phương án đã cân nhắc và hệ quả cần lưu ý khi bảo trì hoặc mở rộng.

## Danh sách ADR

| Mã | Tiêu đề | Trạng thái | Ngày |
| --- | --- | --- | --- |
| [ADR-0000](./0000-template.md) | Mẫu tài liệu ADR | Chuẩn tham chiếu | 2026-11-29 |
| [ADR-0001](./0001-godot-4-as-primary-source.md) | Chuyển mã nguồn chính sang Godot 4 (GL Compatibility) và giữ `builds/` ngoài `.gitignore` | Đã chấp nhận | 2026-11-29 |
| [ADR-0002](./0002-decoupled-game-architecture.md) | Kiến trúc tách lớp Engine – Renderer – UI trên virtual viewport mobile-first | Đã chấp nhận | 2026-11-29 |
| [ADR-0003](./0003-admob-banner-rewarded-and-ump.md) | Tích hợp Google AdMob (chỉ Banner + Rewarded) và tuân thủ UMP/GDPR | Đã chấp nhận | 2026-11-29 |
| [ADR-0004](./0004-rewarded-continue-revive-mechanic.md) | Cơ chế hồi sinh giữ chuỗi bằng quảng cáo có thưởng (Rewarded Continue) | Đã chấp nhận | 2026-11-29 |
| [ADR-0005](./0005-i18n-7-languages-and-font-subsetting.md) | Đa ngôn ngữ 7 thứ tiếng và chiến lược subset font CJK/Thai | Đã chấp nhận | 2026-11-29 |
| [ADR-0006](./0006-store-release-pipeline-and-compliance.md) | Quy trình đóng gói App Store / Google Play và tạo ảnh store pixel-exact | Đã chấp nhận | 2026-11-29 |

## Quy ước

- **Đặt tên file:** `NNNN-tieu-de-ngan-gon.md` với số thứ tự 4 chữ số tăng dần.
- **Trạng thái hợp lệ:**
  - `Đề xuất` (*Proposed*) — đang thảo luận, chưa áp dụng.
  - `Đã chấp nhận` (*Accepted*) — đang có hiệu lực trong mã nguồn.
  - `Đã thay thế bởi ADR-XXXX` (*Superseded*) — không còn áp dụng, giữ lại để tra cứu lịch sử.
  - `Đã loại bỏ` (*Deprecated*) — tính năng/quyết định không còn tồn tại.
- **Nguyên tắc bất biến:** Không xóa ADR cũ khi thay đổi kiến trúc; hãy tạo ADR mới và cập nhật trạng thái ADR cũ thành `Đã thay thế bởi ADR-XXXX`.
- **Ảnh hưởng tới bản build:** Toàn bộ thư mục `docs/*` đã được khai báo trong `exclude_filter` của [export_presets.cfg](../../export_presets.cfg) cho cả Web, Android và iOS nên không làm tăng dung lượng ứng dụng.
