# Lịch sử Thay đổi (Changelog) — Flappy Cat

> **Chuẩn trình bày:** [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) · **Ngôn ngữ:** [English](../../en/05-operations-history/changelog.md) | Tiếng Việt

Mọi thay đổi quan trọng của dự án **Flappy Cat** (`com.donutbitestudio.flappycat`) được ghi nhận tại đây.

---

## [Chưa phát hành — Unreleased]

### Đã bổ sung
- Bộ tài liệu kỹ thuật song ngữ chuẩn hóa tại `docs/en/` và `docs/vi/` gồm: SRS (IEEE 29148), SDD (arc42 / IEEE 1016), Hướng dẫn Dev/Release/User (Diátaxis), Tài liệu tra cứu API & Cấu hình (Diátaxis), Sổ tay Vận hành & Tuân thủ, FAQ/Xử lý lỗi và Changelog.

### Hạng mục chờ hoàn tất trước khi nộp Store chính thức
- Thay AdMob App ID (`project.godot`) và Ad Unit ID (`scripts/ad_manager.gd`) đang mượn tạm từ `lofi-garden` bằng mã production riêng của Flappy Cat.
- Xuất bản trang Chính sách bảo mật (`policy.html`), trang giới thiệu và `app-ads.txt` lên `https://donutbitestudio.github.io/`, và gắn link video quay máy thật vào `docs/REVIEW-NOTES.md`.

---

## [1.0.0] — 2026-11-29

### Đã bổ sung
- **Hồ sơ Quyết định Kiến trúc (`docs/adr/`):** Ghi nhận đầy đủ ADR-0001 đến ADR-0006 về chuyển mã nguồn sang Godot 4, kiến trúc tách lớp, AdMob + UMP, cơ chế hồi sinh giữ chuỗi, đa ngôn ngữ 7 thứ tiếng / subset font và quy trình đóng gói Store.
- **Tích hợp Google AdMob & UMP (`scripts/ad_manager.gd`, `addons/admob/`):** Tích hợp Poing Studios AdMob v5.1.0 theo cơ chế nạp động, Anchored Adaptive Banner (chỉ hiện ở Menu/Pause/Game Over, ẩn lúc bay), tải sẵn Rewarded Ad, biểu mẫu đồng ý UMP/GDPR, sẵn sàng ATT iOS, giới hạn nội dung `PG` và giả lập quảng cáo trên desktop debug.
- **Cơ chế Hồi sinh giữ chuỗi (`scripts/game_engine.gd`, `scripts/ui/game_modal.gd`):** Cho phép hồi sinh tùy chọn tối đa 1 lần/lượt (`score >= 1`), dọn ống tre phía trước, đưa về trạng thái `READY` và cấp 1.5 s miễn nhiễm va chạm kèm hào quang và nảy nhẹ mặt đất.
- **Đa ngôn ngữ 7 thứ tiếng & Subset Font CJK tự động (`scripts/i18n.gd`, `scripts/ui/ui_fonts.gd`, `tools/build_fonts.py`):** Mở rộng lên 7 ngôn ngữ (`en`, `vi`, `ja`, `zh_TW`, `zh_CN`, `ko`, `th`), chuỗi font fallback động theo vùng chữ Hán và bộ font bổ sung siêu nhẹ (~261 KB).
- **Pipeline Đóng gói & Tuân thủ Store (`export_presets.cfg`, `STORE_RELEASE.md`, `store/`, `tools/`):**
  - Cấu hình xuất Android AAB (`target_sdk = 36`, Adaptive + monochrome icon Android 13, tắt `immersive_mode`), iOS Xcode (`min_ios_version = 14.0`, `NSUserTrackingUsageDescription`, đủ 6 nhóm `PrivacyInfo.xcprivacy`) và bản Web gọn (`builds/web/`).
  - Tự động hóa tạo icon Google Play `512×512`, Feature Graphic `1024×500` và 30 ảnh chụp offscreen chuẩn từng pixel (Play `1080×1920`, iPhone 6.3" `1206×2622`, iPhone 6.9" `1290×2796` cho VI & EN).
  - Hoàn thiện bộ tài liệu thẩm định (`docs/AUDIT-PHAT-HANH.md`), khai báo quyền riêng tư (`docs/KHAI-BAO-QUYEN-RIENG-TU.md`), Review Notes (`docs/REVIEW-NOTES.md`), nội dung store listing, mẫu chính sách bảo mật và `app-ads.txt`.

### Đã thay đổi
- **2026-11-28 — Hợp nhất mã nguồn chính sang Godot 4:** Gỡ bỏ bản prototype React/TypeScript cũ ở thư mục gốc, đưa project Godot 4.7 (`GL Compatibility`) ra root với thông số vật lý khớp 1:1 và kiến trúc tách lớp Engine – Renderer – UI.

### Khởi tạo ban đầu
- **2026-11-27 — Khởi tạo dự án:** Xây dựng game arcade pixel-art 2D Bamboo Cat / Flappy Cat với 3 giống mèo (`ginger`, `calico`, `tuxedo`), 3 bối cảnh ngày–đêm (Bình minh, Hoàng hôn, Đêm trăng), Cá Vàng thưởng `+2` điểm, ống tre di động, 4 bậc huy chương, âm thanh retro tổng hợp procedural và lưu kỷ lục cục bộ.
