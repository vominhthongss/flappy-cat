# ADR-0002: Kiến trúc tách lớp Engine – Renderer – UI trên virtual viewport mobile-first

- **Trạng thái:** Đã chấp nhận
- **Ngày:** 2026-11-29
- **Phạm vi ảnh hưởng:** `scripts/game_engine.gd`, `scripts/world_renderer.gd`, `scripts/main.gd`, `scripts/sound_fx.gd`, `scripts/storage.gd`, `scripts/sprites.gd`, `scripts/ui/*`, `project.godot`

## Bối cảnh

Flappy Cat là game 2D pixel art chạy trên nhiều tỉ lệ màn hình khác nhau: điện thoại dọc hiện đại (`9:19.5` như iPhone 6.9"), màn hình chuẩn `9:16` (`1080×1920`), và cửa sổ trình duyệt ngang/dọc. Nếu trộn lẫn logic vật lý, code vẽ và UI trong cùng một node, gameplay sẽ khó kiểm thử, dễ vỡ bố cục theo tỉ lệ màn hình và khó tích hợp thêm tính năng (như hồi sinh quảng cáo, đa ngôn ngữ hay chế độ chụp ảnh store).

## Quyết định

Áp dụng kiến trúc tách lớp rõ ràng gồm 4 tầng:

1. **Lõi gameplay thuần logic (`GameEngine` — `RefCounted`):**
   - Không phụ thuộc vào cây scene hay kích thước pixel vật lý; quản lý máy trạng thái (`TITLE_MENU`, `READY`, `PLAYING`, `PAUSED`, `GAME_OVER`), vật lý nhảy/rơi (`GRAVITY = 690.0`, `JUMP_VELOCITY = -210.0`), sinh ống tre, cá thưởng, va chạm, particle pool cố định (`PARTICLE_POOL_SIZE = 120`) và điểm số.
   - Hoạt động trong không gian ảo cố định chiều cao `VIRTUAL_HEIGHT = 270` (`PLAYABLE_HEIGHT = 236`, `GROUND_HEIGHT = 34`), chiều rộng linh hoạt theo tỉ lệ màn hình trong khoảng `[110, 660]` (`MIN_VIRTUAL_WIDTH = 110` để vừa khít điện thoại dọc mà không méo hình).
   - Giao tiếp ra ngoài bằng dữ liệu bất biến một chiều qua signal `snapshot_changed(snap: Dictionary)` và `get_snapshot()`.
2. **Lớp vẽ thế giới 2D (`WorldRenderer`):**
   - Chỉ đọc trạng thái từ `GameEngine` và dữ liệu pixel từ `Sprites` để vẽ nền rừng tre, ống, cá, mèo và hiệu ứng hạt/nhấp nháy bất tử; không tự thay đổi trạng thái gameplay.
3. **Lớp điều phối & giao diện (`Main` + `scripts/ui/*`):**
   - Cấu hình UI theo khung nhìn chuẩn dọc `390×844` với `window/stretch/mode="canvas_items"` và `window/stretch/aspect="expand"` (khóa hướng dọc trên di động `orientation=1`).
   - Chia nhỏ UI theo trách nhiệm: `TitleOverlay`, `HudOverlay`, `GameModal`, `TitleLockup`, `PopupLayer`, `UiFonts`, `UiStyles`, `PixelStyleBox`, `PixelIcon`.
   - `Main` là điểm nối duy nhất lắng nghe `GameEngine`, `AdManager` và các signal từ UI để cập nhật giao diện, quản lý khoảng trống an toàn cho banner và điều khiển vòng đời quảng cáo.
4. **Dịch vụ dùng chung dạng Autoload Singleton:**
   - `Storage` (`scripts/storage.gd`): lưu điểm cao, skin, ngôn ngữ và trạng thái tắt tiếng vào `user://`.
   - `SoundFX` (`scripts/sound_fx.gd`): tổng hợp hiệu ứng âm thanh nhẹ bằng procedural audio, hỗ trợ tách biệt mute của người dùng và mute tạm thời khi quảng cáo phát (`_ad_muted`).
   - `AdManager` (`scripts/ad_manager.gd`): bọc toàn bộ vòng đời AdMob & UMP.

## Các phương án đã cân nhắc

1. **Tách `GameEngine` (`RefCounted`) + `WorldRenderer` + UI điều phối qua snapshot (được chọn):**
   - *Ưu điểm:* Dễ giữ đúng thông số 1:1 từ bản gốc; dễ tái sử dụng cho tool chụp screenshot tự động (`tools/store_screenshots.gd`) bằng cách tiêm trạng thái trực tiếp vào engine; không rò rỉ phụ thuộc vòng tròn giữa UI và gameplay.
   - *Nhược điểm:* Cần duy trì cấu trúc `Dictionary` của `get_snapshot()` đồng bộ giữa engine và UI.
2. **Dùng PhysicsBody2D / Area2D và mỗi ống tre là một Scene Node riêng:**
   - *Lý do không chọn:* Khó khớp 100% cảm giác điều khiển và hitbox chính xác từng nửa pixel (`CAT_HITBOX_HALF_W = 6.5`, `CAT_HITBOX_HALF_H = 5.5`) của bản gốc; phát sinh thêm chi phí cấp phát/hủy node liên tục trên thiết bị yếu.

## Hệ quả

### Tích cực
- Gameplay mượt, ít cấp phát bộ nhớ (particle pool cố định), nhất quán trên mọi mật độ điểm ảnh.
- Dễ dàng mở rộng trạng thái mới (ví dụ thêm `canRevive`, `invincible_timer`) mà không phải sửa lại cấu trúc scene phức tạp.
- Cho phép render offscreen ở bất kỳ độ phân giải nào (`1080×1920`, `1206×2622`, `1290×2796`) phục vụ chụp ảnh store.

### Đánh đổi & Ràng buộc cần lưu ý
- Khi chạy script độc lập qua `godot --script` (không khởi chạy scene chính), các autoload (`Storage`, `SoundFX`, `AdManager`) không tự gắn vào cây; kiểm thử tích hợp nên chạy qua `scenes/main.tscn` hoặc scene harness riêng.
- Mọi thay đổi khóa trong `GameEngine.get_snapshot()` phải được kiểm tra đồng bộ tại `Main`, `HudOverlay` và `GameModal`.

## Tài liệu & Mã nguồn liên quan

- [scripts/game_engine.gd](../../scripts/game_engine.gd)
- [scripts/world_renderer.gd](../../scripts/world_renderer.gd)
- [scripts/main.gd](../../scripts/main.gd)
- [scripts/sound_fx.gd](../../scripts/sound_fx.gd)
- [scripts/storage.gd](../../scripts/storage.gd)
