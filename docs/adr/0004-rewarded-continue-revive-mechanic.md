# ADR-0004: Cơ chế hồi sinh giữ chuỗi bằng quảng cáo có thưởng (Rewarded Continue)

- **Trạng thái:** Đã chấp nhận
- **Ngày:** 2026-11-29
- **Phạm vi ảnh hưởng:** `scripts/game_engine.gd`, `scripts/world_renderer.gd`, `scripts/main.gd`, `scripts/ui/game_modal.gd`, `scripts/ui/hud_overlay.gd`, `scripts/i18n.gd`

## Bối cảnh

Trong game kiểu Flappy arcade, khoảnh khắc người chơi vừa va chạm khi đang đạt điểm cao hoặc sắp phá kỷ lục là thời điểm có động lực lớn nhất để tiếp tục lượt chơi. Cung cấp tùy chọn xem quảng cáo có thưởng để giữ nguyên chuỗi giúp tăng doanh thu tự nguyện mà không ép buộc, nhưng nếu không kiểm soát chặt sẽ gây mất cân bằng điểm số (hồi sinh vô hạn) hoặc gây ức chế nếu người chơi hồi sinh ngay vào thân ống tre và chết lập tức.

## Quyết định

Thiết kế cơ chế **Rewarded Continue ("Giữ chuỗi")** với các quy tắc sau:

1. **Điều kiện hiển thị & giới hạn số lần (`GameEngine.can_revive()`):**
   - Chỉ cho phép hồi sinh khi đang ở trạng thái `State.GAME_OVER`, `revives_used < MAX_REVIVES_PER_RUN` (`1` lần/lượt) và `score >= 1` (tránh mời xem quảng cáo vô nghĩa khi chưa ghi được điểm nào).
   - Nút **Tiếp tục giữ chuỗi** màu xanh nổi bật chỉ xuất hiện trong `GameModal` phía trên nút *Chơi lại* khi đồng thời thỏa `can_revive()` và `AdManager.should_show_rewarded_button()`.
2. **Bảo toàn trạng thái lượt chơi (`GameEngine.revive_current_run()`):**
   - Tăng `revives_used += 1`, giữ nguyên `score`, `pipes_cleared`, `fish_collected` và cờ `is_new_best`.
   - Chỉ trao phần thưởng và gọi `revive_current_run()` khi callback từ `AdManager` xác nhận người chơi đã xem đủ điều kiện nhận thưởng (`earned == true`). Nếu quảng cáo chưa sẵn sàng hoặc bị đóng sớm, hiển thị thông báo toast tương ứng và giữ nguyên màn hình Game Over.
3. **Bảo vệ người chơi khi quay lại bay:**
   - Xóa toàn bộ ống tre và cá nằm trong vùng nguy hiểm trước mặt mèo (`x < _get_cat_anchor_x() + 115.0`) và đặt lại `_distance_since_last_pipe = 24.0` để tránh va chạm tức thì.
   - Đưa mèo về trạng thái `State.READY` (chờ người chơi chủ động chạm để nhảy lại, kèm gợi ý riêng `reviveReadyPrompt` trên `HudOverlay`) thay vì rơi tự do ngay khi quảng cáo vừa tắt.
   - Cấp **1.5 giây bất tử** (`REVIVE_INVINCIBLE_DURATION = 1.5`) với hiệu ứng vòng hào quang vàng nhấp nháy + chớp thân mèo trong `WorldRenderer`, kèm cơ chế nảy nhẹ nếu chạm đất trong lúc đang bất tử.

## Các phương án đã cân nhắc

1. **Tối đa 1 lần hồi sinh/lượt + đưa về `READY` + dọn ống + 1.5s bất tử (được chọn):**
   - *Ưu điểm:* Giữ tính công bằng cho điểm kỷ lục; tạo trải nghiệm công bằng, không bị "chết oan" sau khi đã bỏ thời gian xem quảng cáo; giảm xung đột tâm lý khi quay lại game.
   - *Nhược điểm:* Tỉ lệ xem Rewarded Ad trên mỗi lượt chơi bị trần ở mức 1.
2. **Cho phép hồi sinh không giới hạn số lần:**
   - *Lý do không chọn:* Phá hỏng ý nghĩa của điểm cao (`Best Score`) và bị chính chủ dự án từ chối để giữ tính thử thách của game.
3. **Hồi sinh trực tiếp vào trạng thái `PLAYING` kèm đếm ngược 3-2-1:**
   - *Lý do không chọn:* Trạng thái `READY` (chờ cú chạm đầu tiên) đã quen thuộc sẵn với người chơi Flappy Cat, an toàn hơn khi người chơi vừa chuyển tay từ nút đóng (X) của quảng cáo về màn hình game.

## Hệ quả

### Tích cực
- Tối ưu hóa chuyển đổi Rewarded Ad đúng thời điểm người chơi có nhu cầu cao nhất.
- Đảm bảo trải nghiệm sau quảng cáo mượt mà, công bằng và minh bạch (có dòng gợi ý rõ ràng tối đa 1 lần mỗi lượt).

### Đánh đổi & Ràng buộc cần lưu ý
- Nếu bổ sung thêm nguồn hồi sinh khác trong tương lai (ví dụ dùng cá thưởng), cần cập nhật lại cách tính `revives_used` và thông điệp gợi ý trong cả 7 ngôn ngữ tại `scripts/i18n.gd`.
- Trên bản Web release (không có AdMob), `AdManager.should_show_rewarded_button()` trả về `false` nên nút hồi sinh tự động ẩn để không gây cụt luồng.

## Tài liệu & Mã nguồn liên quan

- [scripts/game_engine.gd](../../scripts/game_engine.gd)
- [scripts/world_renderer.gd](../../scripts/world_renderer.gd)
- [scripts/ui/game_modal.gd](../../scripts/ui/game_modal.gd)
- [scripts/ui/hud_overlay.gd](../../scripts/ui/hud_overlay.gd)
- [ADR-0003](./0003-admob-banner-rewarded-and-ump.md)
