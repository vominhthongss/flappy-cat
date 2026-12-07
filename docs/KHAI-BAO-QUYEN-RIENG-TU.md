# Khai báo quyền riêng tư: Data Safety (Google Play) + App Privacy (Apple) — Flappy Cat

**Trạng thái:** bản nháp đối chiếu cho **Flappy Cat** (`com.donutbitestudio.flappycat`), soạn ngày 2026-11-29 theo tài liệu công khai của Google Mobile Ads SDK. Mở lại 2 trang nguồn cuối bài để đối chiếu lần cuối trước khi bấm Gửi.

## Game tự thu thập gì?

**Không có dữ liệu nào rời khỏi thiết bị từ phía game.** Điểm cao nhất, giống mèo đã chọn, ngôn ngữ và trạng thái âm thanh đều được lưu cục bộ trong `user://flappy_cat_save.cfg`. Game không có tài khoản, không có máy chủ riêng, không có mua hàng trong ứng dụng (IAP) và không gắn SDK analytics riêng.

Dữ liệu cần khai báo **đến từ SDK bên thứ ba**:

| SDK                                  | Phiên bản (theo `addons/admob`)              | Ghi chú                                                                                                   |
| ------------------------------------ | -------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| Google Mobile Ads (AdMob)            | Poing v5.1.0 (iOS 13.9.0 / Android Next-Gen) | Chỉ dùng **Banner** (menu/pause/game over) & **Rewarded** (hồi sinh 1 lần/lượt). Không dùng Interstitial. |
| Google User Messaging Platform (UMP) | iOS 3.1.0 / Android UMP                      | Xin đồng ý GDPR/EEA/UK và hiện hộp ATT (IDFA) trên iOS                                                    |

Theo Google, Mobile Ads SDK tự động thu thập: **địa chỉ IP** (ước tính vị trí gần đúng), **tương tác sản phẩm** (mở app, xem/chạm quảng cáo), **thông tin chẩn đoán** (hiệu suất, sự cố), **mã định danh thiết bị** (Android Advertising ID / App Set ID; iOS IDFA khi người dùng cho phép). Toàn bộ dữ liệu được **mã hóa khi truyền (TLS)**.

---

## Google Play Console → Nội dung ứng dụng → An toàn dữ liệu (Data safety)

| Câu hỏi                                                            | Trả lời                                                                              |
| ------------------------------------------------------------------ | ------------------------------------------------------------------------------------ |
| Ứng dụng có thu thập hoặc chia sẻ loại dữ liệu bắt buộc nào không? | **Có**                                                                               |
| Mọi dữ liệu người dùng có được mã hóa khi truyền không?            | **Có**                                                                               |
| Bạn có cung cấp cách để người dùng yêu cầu xóa dữ liệu không?      | **Không** (không có tài khoản; dữ liệu game lưu cục bộ trên máy, gỡ app là xóa sạch) |

| Loại dữ liệu (Play)                                                      | Thu thập | Chia sẻ | Xử lý tạm thời? | Bắt buộc / Tùy chọn | Mục đích                                                       |
| ------------------------------------------------------------------------ | -------- | ------- | --------------- | ------------------- | -------------------------------------------------------------- |
| Vị trí → **Vị trí gần đúng** (suy từ IP)                                 | Có       | Có      | Không           | Bắt buộc            | Quảng cáo/tiếp thị, Phân tích, Chống gian lận/bảo mật/tuân thủ |
| Hoạt động trong ứng dụng → **Lượt tương tác với ứng dụng**               | Có       | Có      | Không           | Bắt buộc            | Quảng cáo/tiếp thị, Phân tích, Chống gian lận/bảo mật/tuân thủ |
| Thông tin và hiệu suất ứng dụng → **Chẩn đoán** (+ **Nhật ký sự cố**)    | Có       | Có      | Không           | Bắt buộc            | Phân tích, Chống gian lận/bảo mật/tuân thủ                     |
| Mã nhận dạng thiết bị hoặc mã nhận dạng khác → **Mã nhận dạng thiết bị** | Có       | Có      | Không           | Bắt buộc            | Quảng cáo/tiếp thị, Phân tích, Chống gian lận/bảo mật/tuân thủ |

**Kèm theo trên Play Console (mục Nội dung ứng dụng):**

- **Quảng cáo:** Có, ứng dụng có chứa quảng cáo.
- **Mã nhận dạng quảng cáo (Advertising ID):** Có dùng — mục đích **Quảng cáo hoặc tiếp thị** + **Phân tích**.
- **Chính sách quyền riêng tư:** `https://donutbitestudio.com/flappy-cat/policy.html`.
- **Đối tượng mục tiêu:** 13+ (không nhắm trẻ em dưới 13 tuổi; nếu mở cho nhóm dưới 13 phải tuân thủ Google Play Families Policy).

---

## App Store Connect → App Privacy (Nhãn quyền riêng tư)

Khớp 100% với cấu hình `privacy/...` trong [export_presets.cfg](../export_presets.cfg) (file `PrivacyInfo.xcprivacy` được Godot tự sinh khi export iOS với `NSPrivacyTracking = true` và đủ 6 mục sau):

**Bước đầu:** "Do you or your third-party partners collect data from this app?" → **Yes**.

| Loại dữ liệu (Apple)                 | Mục đích                           | Liên kết danh tính? | Dùng để theo dõi (Tracking)? |
| ------------------------------------ | ---------------------------------- | ------------------- | ---------------------------- |
| Location → **Coarse Location**       | Third-Party Advertising, Analytics | No                  | No                           |
| Identifiers → **Device ID**          | Third-Party Advertising, Analytics | No                  | **Yes**                      |
| Usage Data → **Product Interaction** | Third-Party Advertising, Analytics | No                  | No                           |
| Usage Data → **Advertising Data**    | Third-Party Advertising            | No                  | **Yes**                      |
| Diagnostics → **Crash Data**         | Analytics                          | No                  | No                           |
| Diagnostics → **Performance Data**   | Analytics                          | No                  | No                           |

Kết quả hiển thị trên App Store: **"Data Used to Track You"** (Device ID, Advertising Data) và **"Data Not Linked to You"** (4 mục còn lại).

**Bắt buộc đi kèm trên iOS vì có Tracking:**

- Phải vào **AdMob → Privacy & messaging → IDFA explainer** tạo và bấm **Publish** cho app iOS của Flappy Cat để hộp xin phép ATT hiện trước khi gửi request quảng cáo (thiếu bước này sẽ bị Apple từ chối theo mục 5.1.2).
- `NSUserTrackingUsageDescription` (Việt + Anh) đã được cấu hình sẵn trong `export_presets.cfg`.

## Nguồn tham chiếu

- [Google Play data disclosure — Mobile Ads SDK (Android)](https://developers.google.com/admob/android/privacy/play-data-disclosure)
- [App Store data disclosure — Mobile Ads SDK (iOS)](https://developers.google.com/admob/ios/privacy/data-disclosure)
- [Apple — App privacy details](https://developer.apple.com/app-store/app-privacy-details/)
- [Google Play — Data safety section](https://support.google.com/googleplay/android-developer/answer/10787469)
