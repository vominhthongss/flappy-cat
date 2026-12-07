# Bảng Điền Store Console — Flappy Cat

- **App Name:** Flappy Cat
- **Package / Bundle ID:** `com.donutbitestudio.flappycat`
- **Phiên bản:** `1.0.0` (Android `versionCode = 1`, iOS `build = 1`)
- **Cập nhật:** 2026-12-07 (đã vượt qua kiểm tra kỹ thuật iOS Privacy Manifest, xóa tự động 3 khóa `Info.plist` rỗng qua `addons/ios_plist_cleanup`, và bật Android R8)
- **Tài liệu chi tiết đi kèm:** [store_listing.md](../store/store_listing.md) · [KHAI-BAO-QUYEN-RIENG-TU.md](KHAI-BAO-QUYEN-RIENG-TU.md) · [REVIEW-NOTES.md](REVIEW-NOTES.md)

---

## 1. AdMob Console (kiểm tra trước khi nộp)

- [ ] **Privacy & messaging → GDPR:** tạo và bấm **Publish** cho cả **Flappy Cat Android** và **Flappy Cat iOS**.
- [ ] **Privacy & messaging → IDFA explainer (iOS):** tạo và bấm **Publish** cho **Flappy Cat iOS** (để hiện hộp ATT trước khi tải quảng cáo).
- [ ] **Website & `app-ads.txt`:** đảm bảo các trang sau mở được công khai (HTTP 200):
  - `https://donutbitestudio.com/flappy-cat/`
  - `https://donutbitestudio.com/flappy-cat/policy.html`
  - `https://donutbitestudio.com/app-ads.txt` chứa dòng:
    ```text
    google.com, pub-4353954491556133, DIRECT, f08c47fec0942fa0
    ```
- [ ] **Test trên máy thật:** chạy bản `builds/android/flappy-cat.aab` (sau khi bật R8) và bản iOS — kiểm tra popup ATT hiện trước ads, banner chỉ hiện ở Menu/Pause/Game Over, rewarded ad hồi sinh hoạt động bình thường.

---

## 2. Google Play Console

### A. Trang cửa hàng (Main store listing)

- [ ] **Tên ứng dụng:**
  - Tiếng Việt: `Flappy Cat: Rừng Trúc Pixel`
  - English: `Flappy Cat: Bamboo Pixel Hop`
- [ ] **Mô tả ngắn (≤ 80 ký tự):**
  - Tiếng Việt: `Chạm để chú mèo pixel bay qua ống tre, ăn cá vàng +2 điểm và phá kỷ lục!`
  - English: `Tap to hop a cute pixel cat through bamboo pipes, grab gold fish & beat scores!`
- [ ] **Mô tả đầy đủ:** copy từ [store/store_listing.md](../store/store_listing.md) (hỗ trợ 9 ngôn ngữ: `en`, `vi`, `ja`, `zh_TW`, `zh_CN`, `ko`, `th`, `fr`, `de`).
- [ ] **Tài sản hình ảnh:**
  - App icon (`512×512`): `store/play_store_icon_512.png`
  - Feature graphic (`1024×500`): `store/feature_graphic_1024x500.png`
  - Phone screenshots (5 ảnh `1080×1920`): `store/screenshots/play/vi/` & `store/screenshots/play/en/`
- [ ] **Store settings (Chi tiết liên hệ):**
  - Email liên hệ công khai: điền email thật của bạn
  - Website: `https://donutbitestudio.com/flappy-cat/`
- [ ] **File build:** upload `builds/android/flappy-cat.aab`

### B. Nội dung ứng dụng (App content)

- [ ] **Privacy Policy URL:** `https://donutbitestudio.com/flappy-cat/policy.html`
- [ ] **App access (Quyền truy cập ứng dụng):** Chọn **"Tất cả chức năng đều dùng được mà không cần quyền truy cập đặc biệt"** (không có đăng nhập).
- [ ] **Ads (Quảng cáo):** Chọn **Có**, ứng dụng chứa quảng cáo.
- [ ] **Advertising ID:** Chọn **Có** → mục đích:
  - **Quảng cáo hoặc tiếp thị (Advertising or marketing)**
  - **Phân tích (Analytics)**
- [ ] **Target audience (Đối tượng mục tiêu):** Chọn **13+** (`13–15`, `16–17`, `18+`) — **không** chọn nhóm dưới 13 để không rơi vào Families Policy.
- [ ] **Content rating (IARC):** Hoàn thành bảng câu hỏi (game arcade hoạt hình nhẹ, không bạo lực, không chat/UGC, không đánh bạc/IAP).
- [ ] **Data safety (An toàn dữ liệu):**
  - Ứng dụng có thu thập hoặc chia sẻ dữ liệu người dùng không? → **Có**
  - Dữ liệu có được mã hóa khi truyền (TLS) không? → **Có**
  - Có cung cấp cách yêu cầu xóa dữ liệu không? → **Không** (không có tài khoản; dữ liệu game lưu cục bộ trên máy).
  - Khai **4 loại dữ liệu** bên dưới (tất cả chọn **Thu thập = Có**, **Chia sẻ = Có**, **Xử lý tạm thời = Không**, **Bắt buộc**):

| Loại dữ liệu (Play Console) | Mục đích |
|---|---|
| **Location → Approximate location** (Vị trí gần đúng) | Quảng cáo/tiếp thị, Phân tích, Phòng chống gian lận/bảo mật/tuân thủ |
| **App activity → App interactions** (Lượt tương tác) | Quảng cáo/tiếp thị, Phân tích, Phòng chống gian lận/bảo mật/tuân thủ |
| **App info and performance → Diagnostics** (+ **Crash logs**) | Phân tích, Phòng chống gian lận/bảo mật/tuân thủ |
| **Device or other IDs** (Mã nhận dạng thiết bị) | Quảng cáo/tiếp thị, Phân tích, Phòng chống gian lận/bảo mật/tuân thủ |

- [ ] **Trader status (EEA & UK):** Khai báo trước hạn **01/02/2027** nếu phân phối ở EEA/UK.
- [ ] **Closed testing (nếu tài khoản cá nhân mới):** Hoàn tất tối thiểu **12 tester trong 14 ngày liên tục** trước khi xin Production.

---

## 3. App Store Connect

### A. App Information

- [ ] **Category:** `Games` → Subcategory: `Arcade`
- [ ] **Privacy Policy URL:** `https://donutbitestudio.com/flappy-cat/policy.html`
- [ ] **Age Rating (bảng câu hỏi 2026):** Trả lời đủ các mục (không bạo lực, không UGC, không AI sinh nội dung, không đánh bạc/loot box, không thanh toán ngoài).
- [ ] **Content Rights:** Xác nhận quyền sở hữu / bản quyền nội dung hợp lệ.
- [ ] **Digital Services Act (DSA — EU):** Khai báo **Trader status** nếu phát hành tại EU.

### B. App Privacy (Nhãn quyền riêng tư)

- [ ] Câu mở đầu: *"Do you or your third-party partners collect data from this app?"* → **Yes**
- [ ] Khai **đủ 6 loại dữ liệu** (tất cả đều **Linked to user = No**):

| Loại dữ liệu (Apple) | Mục đích | Linked to user? | Tracking? |
|---|---|---|---|
| **Location → Coarse Location** | Third-Party Advertising, Analytics | No | No |
| **Identifiers → Device ID** | Third-Party Advertising, Analytics | No | **Yes** |
| **Usage Data → Product Interaction** | Third-Party Advertising, Analytics | No | No |
| **Usage Data → Advertising Data** | Third-Party Advertising | No | **Yes** |
| **Diagnostics → Crash Data** | Analytics | No | No |
| **Diagnostics → Performance Data** | Analytics | No | No |

### C. Trang phiên bản (iOS App `1.0.0`)

- [ ] **Name (≤ 30 ký tự):**
  - Tiếng Việt: `Flappy Cat: Rừng Trúc Pixel`
  - English: `Flappy Cat: Bamboo Pixel Hop`
- [ ] **Subtitle (≤ 30 ký tự):**
  - Tiếng Việt: `Mèo pixel bay qua rừng trúc`
  - English: `Pixel Cat Bamboo Arcade Hop`
- [ ] **Keywords (≤ 100 ký tự, phẩy không cách):**
  - Tiếng Việt: `arcade,nhảy,ống tre,cá vàng,retro,1 chạm,huy chương,thử thách,giải trí,mèo tam thể,mèo mực,kỷ lục`
  - English: `retro,one tap,gold fish,medal,tabby,calico,tuxedo,endless,casual,challenge,high score,jump,pipes`
- [ ] **Support URL & Marketing URL:** `https://donutbitestudio.com/flappy-cat/`
- [ ] **Screenshots:**
  - **iPhone 6.3" (`1206×2622`, bắt buộc):** `store/screenshots/iphone_6.3/vi/` & `store/screenshots/iphone_6.3/en/`
  - **iPhone 6.9" (`1290×2796`, tùy chọn):** `store/screenshots/iphone_6.9/vi/` & `store/screenshots/iphone_6.9/en/`
  - *(Không cần ảnh iPad vì preset iOS đang đặt chỉ hỗ trợ iPhone.)*
- [ ] **App Review Information:**
  - **Sign-in required:** Bỏ tick (không cần đăng nhập).
  - **Contact phone:** Điền định dạng quốc tế kèm mã vùng (ví dụ `+84...` hoặc `+81...`).
  - **Notes:** Dán nội dung từ [docs/REVIEW-NOTES.md](REVIEW-NOTES.md) — nhớ sửa `7 supported languages` → **`9 supported languages` (thêm French, German)** và thay `<DEMO VIDEO URL>` bằng link video quay máy thật.

### D. Pricing and Availability (Khu vực phát hành)

- [ ] **Price:** Free (`0`)
- [ ] **Availability:** **Bỏ tick Trung Quốc đại lục (China mainland)** để tránh yêu cầu giấy phép Banhao và tờ khai tuân thủ Trung Quốc (hạn **31/01/2027**).
