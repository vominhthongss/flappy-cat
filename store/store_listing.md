# Nội dung trang Store — Flappy Cat

## Bộ ảnh đã chuẩn bị

| Dùng cho                                                       | File                                                                  | Kích thước                            |
| -------------------------------------------------------------- | --------------------------------------------------------------------- | ------------------------------------- |
| Google Play: icon ứng dụng                                     | `store/play_store_icon_512.png`                                       | 512×512, PNG 32-bit, không trong suốt |
| Google Play: ảnh nổi bật (bắt buộc)                            | `store/feature_graphic_1024x500.png`                                  | 1024×500, PNG 24-bit                  |
| Google Play: ảnh điện thoại                                    | `store/screenshots/play/vi/`, `store/screenshots/play/en/`            | 5 ảnh 1080×1920 mỗi ngôn ngữ          |
| App Store: icon                                                | Lấy từ bản build (`assets/icons/icon_1024.png`), không cần upload tay | 1024×1024, RGB không alpha            |
| App Store: iPhone 6.3" (Dynamic Island cỡ trung, **bắt buộc**) | `store/screenshots/iphone_6.3/vi/`, `.../en/`                         | 5 ảnh 1206×2622                       |
| App Store: iPhone 6.9" (cỡ lớn, tùy chọn)                      | `store/screenshots/iphone_6.9/vi/`, `.../en/`                         | 5 ảnh 1290×2796                       |

Thứ tự ảnh chụp:

1. `01_title.png` — Màn hình chính & chọn giống mèo (9 ngôn ngữ)
2. `02_morning_play.png` — Rừng trúc buổi sáng + ăn Cá Vàng (+2 điểm)
3. `03_sunset_moving.png` — Hoàng hôn + ống tre di chuyển (Mèo Tam Thể)
4. `04_night_lantern.png` — Đêm trăng sao + đom đóm (Mèo Mực)
5. `05_gameover_continue.png` — Bảng điểm, huy chương & nút xem quảng cáo tiếp tục giữ chuỗi

Chụp lại bộ ảnh (sau khi sửa UI / thêm tính năng):

```bash
GODOT=/Applications/Godot.app/Contents/MacOS/Godot tools/make_store_screenshots.sh
```

Tạo lại ảnh nổi bật 1024×500:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --resolution 1024x500 res://tools/store_feature_graphic.tscn -- store/feature_graphic_1024x500.png
```

---

## Tiếng Việt

**Tên:** Flappy Cat: Rừng Trúc Pixel

**Mô tả ngắn (≤ 80 ký tự):**
Chạm để chú mèo pixel bay qua ống tre, ăn cá vàng +2 điểm và phá kỷ lục!

**Mô tả đầy đủ:**
Chào mừng đến với khu rừng trúc pixel rực rỡ của Flappy Cat!

Chạm nhẹ vào màn hình để giúp chú mèo đáng yêu vỗ nhịp bay qua từng khe ống tre xanh mướt. Luật chơi cực kỳ đơn giản nhưng đầy thử thách — càng bay xa, nhịp game càng kịch tính!

• Điều khiển 1 chạm mượt mà, độ phản hồi sắc nét chuẩn game arcade cổ điển
• Chọn 3 giống mèo dễ thương: Mèo Mướp Vàng, Mèo Tam Thể, Mèo Mực
• Săn Cá Vàng lơ lửng giữa các khe tre để cộng ngay +2 điểm thưởng
• Vượt qua các ống tre di chuyển thử thách phản xạ khi điểm ngày càng cao
• Chu kỳ 3 khung cảnh tuyệt đẹp: Rừng Trúc Bình Minh, Hoàng Hôn Vàng, Đêm Trăng Sao
• Thu thập 4 cấp huy chương: Đồng, Bạc, Vàng và Bạch Kim
• Lỡ va chạm? Xem quảng cáo ngắn tùy chọn để tiếp tục giữ nguyên chuỗi điểm (1 lần mỗi lượt)
• Hỗ trợ 9 ngôn ngữ: Tiếng Việt, English, 日本語, 繁體中文, 简体中文, 한국어, ไทย, Français, Deutsch

Chơi nhanh mọi lúc mọi nơi — không cần tài khoản, không cần đăng nhập. Bạn có thể đạt huy chương Bạch Kim không?

**Từ khóa (Google Play):** flappy cat, mèo nhảy, ống tre, game pixel art, arcade, 1 chạm, endless runner, retro, giải trí nhanh

**App Store — Phụ đề (≤ 30 ký tự):** Mèo pixel bay qua rừng trúc

**App Store — Từ khóa (≤ 100 ký tự, phẩy không cách, không lặp chữ trong tên/phụ đề):**
arcade,nhảy,ống tre,cá vàng,retro,1 chạm,huy chương,thử thách,giải trí,mèo tam thể,mèo mực,kỷ lục

---

## English

**Name:** Flappy Cat: Bamboo Pixel Hop

**Short description (≤ 80 chars):**
Tap to hop a cute pixel cat through bamboo pipes, grab gold fish & beat scores!

**Full description:**
Welcome to the vibrant pixel-art bamboo grove of Flappy Cat!

Tap anywhere to guide your nimble pixel cat through swaying bamboo pipes. Easy to pick up in a second, thrilling to master as the speed ramps up!

• Crisp one-tap arcade controls with tight, responsive jump physics
• Pick from 3 adorable cat companions: Ginger Tabby, Calico Cat, and Tuxedo Cat
• Grab shimmering Gold Fish floating in pipe gaps for an instant +2 point bonus
• Master moving bamboo pipes as your score climbs higher
• Dynamic 3-biome progression: Morning Bamboo Mist, Golden Hour Sunset, and Moonlit Lantern Night
• Earn 4 classic medals: Bronze, Silver, Gold, and Platinum
• Clip a pipe on a great run? Optionally watch a short rewarded ad to keep your streak alive (once per run)
• Available in 9 languages: English, Vietnamese, Japanese, Traditional Chinese, Simplified Chinese, Korean, Thai, French, and German

No account, no login — jump straight into the grove. Can you reach the Platinum medal?

**Keywords (Google Play):** flappy cat, pixel art, arcade, cat game, bamboo, one tap, retro, endless, casual

**App Store — Subtitle (≤ 30 chars):** Pixel Cat Bamboo Arcade Hop

**App Store — Keywords (≤ 100 chars, comma, no spaces, no words already in name/subtitle):**
retro,one tap,gold fish,medal,tabby,calico,tuxedo,endless,casual,challenge,high score,jump,pipes

---

## Thông tin liên hệ / URL (cả 2 store)

| Mục                                                  | Giá trị                                              |
| ---------------------------------------------------- | ---------------------------------------------------- |
| Email liên hệ (Google Play bắt buộc, hiện công khai) | **`<ĐIỀN EMAIL>`** — Thông chọn email muốn công khai |
| Website / Marketing URL                              | `https://donutbitestudio.com/flappy-cat/`            |
| Support URL (App Store bắt buộc)                     | `https://donutbitestudio.com/flappy-cat/`            |
| Privacy Policy URL                                   | `https://donutbitestudio.com/flappy-cat/policy.html` |
| app-ads.txt URL                                      | `https://donutbitestudio.com/app-ads.txt`            |
