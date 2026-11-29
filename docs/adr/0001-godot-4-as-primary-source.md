# ADR-0001: Chuyển mã nguồn chính sang Godot 4 (GL Compatibility) và giữ `builds/` ngoài `.gitignore`

- **Trạng thái:** Đã chấp nhận
- **Ngày:** 2026-11-29
- **Phạm vi ảnh hưởng:** `project.godot`, `.gitignore`, `builds/`, `export_presets.cfg`, cấu trúc thư mục gốc repository

## Bối cảnh

Phiên bản đầu tiên của **Flappy Cat** được phát triển bằng React/TypeScript cho web. Khi mở rộng mục tiêu phát hành đồng thời lên **Web, Google Play (Android) và App Store (iOS)** kèm tích hợp SDK quảng cáo native (Google AdMob + UMP), việc duy trì song song hai codebase (React ở thư mục gốc và Godot trong thư mục con `godot/`) gây trùng lặp logic, dễ lệch gameplay và phức tạp hóa quy trình đóng gói.

Ngoài ra, dự án cần lưu sẵn sản phẩm build tĩnh trong thư mục `builds/` (đặc biệt là `builds/web/`) ngay trên repository để phục vụ kiểm thử và triển khai nhanh.

## Quyết định

1. **Đưa Godot 4.7 làm mã nguồn duy nhất ở thư mục gốc:**
   - Gỡ bỏ mã nguồn React/TypeScript cũ ở root và chuyển toàn bộ project Godot ra thư mục gốc (`/Users/minhthong/code/flappy-cat`).
   - Toàn bộ hằng số gameplay (trọng lực, tốc độ nhảy, hitbox, độ rộng ống, nhịp tăng độ khó) được port 1:1 từ bản gốc sang GDScript.
2. **Chọn renderer `GL Compatibility` cho mọi nền tảng:**
   - Cấu hình `renderer/rendering_method="gl_compatibility"` và `renderer/rendering_method.mobile="gl_compatibility"` trong `project.godot`.
   - Đảm bảo tương thích đồng nhất trên WebGL 2, thiết bị Android tầm thấp/cũ (`min_sdk=24`) và iOS (`min_ios_version=14.0`).
3. **Không đưa `builds/` vào `.gitignore`:**
   - `.gitignore` chỉ bỏ qua cache nội bộ của engine (`.godot/`, `*.translation`), tệp khóa ký số (`*.jks`, `*.keystore`) và file rác hệ điều hành (`.DS_Store`, `Thumbs.db`).
   - Thư mục `builds/` được theo dõi trực tiếp bởi Git theo yêu cầu rõ ràng của chủ dự án; đồng thời `builds/*` được loại trừ trong `export_presets.cfg` để bản export mới không đóng gói đệ quy chính nó.

## Các phương án đã cân nhắc

1. **Godot 4 làm mã nguồn duy nhất + `GL Compatibility` (được chọn):**
   - *Ưu điểm:* Một codebase duy nhất xuất ra Web, Android và iOS; tích hợp mượt plugin AdMob native; dung lượng export Web gọn (~5.1 MB `.pck`); hỗ trợ tốt GPU đời cũ.
   - *Nhược điểm:* Không sử dụng được các hiệu ứng shader nâng cao chỉ có ở Forward+.
2. **Giữ React + bọc Capacitor/WebView cho Mobile:**
   - *Lý do không chọn:* Hiệu năng vòng lặp 60fps và độ trễ input cảm ứng trên WebView kém ổn định hơn game engine native; cầu nối AdMob/UMP trên WebView hay phát sinh lỗi Safe Area và vòng đời âm thanh.
3. **Dùng Godot Forward+ hoặc Mobile renderer:**
   - *Lý do không chọn:* Web export của Godot 4 yêu cầu `GL Compatibility`; game 2D pixel art không cần chi phí Vulkan/Metal nặng của Forward+.

## Hệ quả

### Tích cực
- Loại bỏ hoàn toàn chi phí đồng bộ giữa 2 nền tảng mã nguồn.
- Quy trình export cho Web, Android và iOS đều chạy trực tiếp từ thư mục gốc.
- Bản build web luôn sẵn sàng trong `builds/web/` ngay sau khi pull repo.

### Đánh đổi & Ràng buộc cần lưu ý
- **Ràng buộc cứng:** Tuyệt đối không thêm `builds/` vào `.gitignore` trong các lần chỉnh sửa sau.
- Vì `builds/` nằm trong Git, cần tránh đưa các file ký số (`.jks`, `.keystore`) hoặc nhị phân quá lớn không cần thiết vào repo; luôn rà `git status` trước khi commit.
- Mọi preset export phải giữ `builds/*` trong `exclude_filter` để tránh tăng kích thước gói build.

## Tài liệu & Mã nguồn liên quan

- [project.godot](../../project.godot)
- [.gitignore](../../.gitignore)
- [export_presets.cfg](../../export_presets.cfg)
