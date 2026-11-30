# Hướng dẫn Cài đặt & Quy trình Phát triển — Flappy Cat

> **Nhóm Diátaxis:** Tutorial & How-to Guide · **Ngôn ngữ:** [English](../../en/03-guides/developer-setup.md) | Tiếng Việt

---

## 1. Công cụ cần thiết

| Công cụ | Phiên bản khuyến nghị | Mục đích |
| --- | --- | --- |
| **Godot Engine** | `4.7.x` (bản GDScript chuẩn, đã kiểm thử `4.7.2`) | Chạy, chỉnh sửa và export game |
| **Python 3** | `3.9+` (chỉ dùng thư viện chuẩn, không cần `pip`) | Tái tạo font CJK rút gọn (`tools/build_fonts.py`) & chạy HTTP server thử bản Web |
| **JDK 17 + Android SDK** | Android API 36 (cho `target_sdk = 36`), `keytool` | Xuất gói ký số Android `.aab` |
| **Xcode** | SDK App Store mới nhất (chỉ macOS) | Ký số và tải bản dựng iOS lên App Store Connect |
| **Bash** | Bash 3.2+ mặc định macOS hoặc Linux (+ `xvfb-run` nếu headless) | Chạy `tools/make_store_screenshots.sh` |

---

## 2. Mở project & Chạy thử trên máy

1. **Mở bằng Godot 4.7:**
   - Mở Godot 4.7 và import file `project.godot` ở thư mục gốc repository.
   - Hoặc chạy trực tiếp từ terminal (macOS):
     ```bash
     /Applications/Godot.app/Contents/MacOS/Godot --path .
     ```
2. **Kiểm tra chế độ giả lập quảng cáo trên Debug:**
   - Khi chạy debug trong Editor/Desktop, `AdManager` tự vẽ banner giả ở đáy (`AdMob Banner (debug)`) tại Menu/Pause/Game Over và giả lập quảng cáo có thưởng 1.4 giây để kiểm tra bố cục và luồng hồi sinh mà chưa cần điện thoại thật.
   - Phím tắt: `Space`/`Up`/`W` để nhảy, `P`/`Esc` để tạm dừng, `M` để tắt/bật tiếng.

3. **Chạy thử bản build Web có sẵn:**
   ```bash
   python3 -m http.server 8080 -d builds/web
   ```
   Mở `http://localhost:8080` trên trình duyệt.

---

## 3. Cấu trúc thư mục dự án

```text
flappy-cat/
├── project.godot          # Cấu hình engine, autoload, viewport, [admob], [app_info]
├── export_presets.cfg     # Preset export cho Web, Android (AAB), iOS (Xcode)
├── scenes/main.tscn       # Scene gốc Control gắn scripts/main.gd
├── scripts/               # Lõi engine, renderer, autoload, i18n, sprites
│   └── ui/                # Overlay pixel-art, modal, font fallback, stylebox
├── assets/
│   ├── fonts/             # ChakraPetch, JetBrainsMono, font CJK subset, font Thái & license
│   └── icons/             # Icon app (1024/192) & Adaptive icon Android (fg/bg/monochrome)
├── addons/                # Poing Studios AdMob v5.1.0 + GMPShared
├── tools/                 # Script subset font, tạo icon/feature graphic/screenshot store
├── store/                 # Mô tả store, mẫu chính sách bảo mật, app-ads.txt, 30 ảnh chụp
├── builds/                # Sản phẩm export (theo dõi trong Git; loại trừ khỏi gói xuất)
└── docs/                  # Tài liệu song ngữ (en/, vi/), ADR (adr/), checklist phát hành
```

> **Quy tắc dự án quan trọng:**
> - **Không thêm `builds/` vào `.gitignore`** (xem [ADR-0001](../../adr/0001-godot-4-as-primary-source.md)).
> - **Không xóa `.gdignore`** trong `store/`, `addons/admob/internal/translations/` và `addons/admob/gdscript/sample/`.
> - **Không commit file `.jks` hoặc `.keystore`** (đã được `.gitignore` bỏ qua).

---

## 4. Các quy trình làm việc thường gặp

### 4.1 Sửa hoặc thêm chuỗi đa ngôn ngữ
1. Cập nhật từ điển `TRANSLATIONS` trong [scripts/i18n.gd](../../../scripts/i18n.gd) cho đủ cả 7 ngôn ngữ (`en`, `vi`, `ja`, `zh_TW`, `zh_CN`, `ko`, `th`), đảm bảo 100% đối xứng khóa.
2. **Bắt buộc khi sửa nội dung tiếng Nhật, Trung hoặc Hàn:** chạy lại script subset font để tránh lỗi ô vuông (tofu) do thiếu ký tự mới:
   ```bash
   python3 tools/build_fonts.py
   ```
   Script sẽ tự quét ký tự trong `scripts/i18n.gd`, tải bản `.ttf` rút gọn từ Google Fonts về `assets/fonts/` và kiểm tra magic bytes hợp lệ.
3. Mở lại Godot Editor để engine cập nhật `.import` cho các file font mới.

### 4.2 Tái tạo Icon Store & Ảnh nổi bật (Feature Graphic)
- **Icon Google Play `512×512` + Icon đơn sắc Android 13+ `432×432`:**
  ```bash
  /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script res://tools/gen_store_icons.gd
  ```
- **Ảnh nổi bật Google Play (`1024×500`):**
  ```bash
  /Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --resolution 1024x500 res://tools/store_feature_graphic.tscn -- store/feature_graphic_1024x500.png
  ```

### 4.3 Chụp lại toàn bộ 30 ảnh Store chuẩn từng pixel
Chạy script chụp bằng `SubViewport` offscreen (5 cảnh × 2 ngôn ngữ VI/EN cho Google Play `1080×1920`, iPhone 6.3" `1206×2622`, iPhone 6.9" `1290×2796`):
```bash
GODOT=/Applications/Godot.app/Contents/MacOS/Godot tools/make_store_screenshots.sh
```
Chỉ chụp riêng một nhóm thiết bị (`play`, `iphone_6.3`, hoặc `iphone_6.9`):
```bash
ONLY=play tools/make_store_screenshots.sh
```

### 4.4 Cân chỉnh thông số gameplay
Toàn bộ hằng số vật lý, đường cong độ khó ống tre, hitbox và thời gian hồi sinh nằm tập trung ở đầu [scripts/game_engine.gd](../../../scripts/game_engine.gd). Do `GameEngine` tách biệt hoàn toàn khỏi renderer và UI, mọi thay đổi áp dụng ngay lập tức cho Desktop, Web và Mobile.
