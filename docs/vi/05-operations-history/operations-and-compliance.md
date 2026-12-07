# Sổ tay Vận hành & Tuân thủ Store — Flappy Cat

> **Nhóm:** Vận hành & Tuân thủ · **Ngôn ngữ:** [English](../../en/05-operations-history/operations-and-compliance.md) | Tiếng Việt
> **Tài liệu thẩm định chi tiết:** [AUDIT-PHAT-HANH.md](../../AUDIT-PHAT-HANH.md) · [KHAI-BAO-QUYEN-RIENG-TU.md](../../KHAI-BAO-QUYEN-RIENG-TU.md) · [REVIEW-NOTES.md](../../REVIEW-NOTES.md)

---

## 1. Mô hình Vận hành

Flappy Cat là ứng dụng client không có máy chủ backend. Trọng tâm vận hành nằm ở **kiểm soát chất lượng bản phát hành**, **tuân thủ chính sách quảng cáo AdMob**, **đồng bộ khai báo quyền riêng tư** và **theo dõi sự cố trên Store**.

---

## 2. Cổng kiểm duyệt trước khi nộp Store (Release Gates)

Thực hiện đầy đủ bảng kiểm dưới đây trước mỗi lần upload lên Google Play hoặc App Store:

| Cổng                              | Hạng mục kiểm tra                                                                                                                                                                                                           | Cách xác minh                               |
| --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------- |
| **G1. AdMob IDs**                 | Đã thay App ID riêng của Flappy Cat trong `project.godot` và Ad Unit ID trong `scripts/ad_manager.gd` (`PROD_IDS`); đảm bảo `FORCE_TEST_IDS := false`.                                                                      | Kiểm tra `PROD_IDS` & `[admob]`             |
| **G2. UMP & ATT**                 | Đã tạo và bấm **Publish** cả **GDPR message** lẫn **IDFA explainer** trong AdMob → Privacy & messaging.                                                                                                                     | AdMob Console                               |
| **G3. Liên kết Web**              | `https://donutbitestudio.com/flappy-cat/policy.html`, `/flappy-cat/` và `/app-ads.txt` trả HTTP 200, có email liên hệ thật và mã `pub-4353954491556133`.                                                                    | Trình duyệt / `curl -I`                     |
| **G4. Tăng phiên bản**            | Tăng `version/code` (Android) và `application/version` (iOS) trong `export_presets.cfg`; cập nhật `config/version` trong `project.godot`.                                                                                   | Diff `project.godot` & `export_presets.cfg` |
| **G5. Kiểm thử máy thật**         | Trên điện thoại Android & iOS thật: kiểm tra hộp ATT (iOS), banner CHỈ hiện ở Menu/Pause/Game Over, ẩn hoàn toàn ở READY/PLAYING, hồi sinh giữ nguyên điểm + 1.5 s bất tử, âm thanh tự tắt lúc chiếu ads và bật lại sau đó. | QA trên máy thật                            |
| **G6. Audit Manifest sau export** | Manifest Android cuối có `com.google.android.gms.permission.AD_ID`; `PrivacyInfo.xcprivacy` trên iOS có `NSPrivacyTracking = true` + đủ 6 mục dữ liệu AdMob.                                                                | Kiểm tra gói AAB / Xcode                    |
| **G7. Tài sản & Review Notes**    | Bộ ảnh chụp khớp UI mới nhất (`tools/make_store_screenshots.sh`), cập nhật link video máy thật vào `docs/REVIEW-NOTES.md`.                                                                                                  | Play Console & App Store Connect            |

---

## 3. Ma trận Khai báo Quyền riêng tư Store

Mã nguồn game **không tự thu thập** bất kỳ dữ liệu cá nhân nào. Mọi hạng mục khai báo đều xuất phát từ **Google Mobile Ads SDK (Poing v5.1.0)** và **Google UMP SDK** (tất cả mã hóa qua TLS):

### 3.1 Google Play Data Safety

- **Có thu thập/chia sẻ dữ liệu bắt buộc không:** Có (mã hóa khi truyền: Có; yêu cầu xóa tài khoản: Không — không có tài khoản, gỡ app là xóa toàn bộ dữ liệu cục bộ).
- **Quảng cáo:** Có chứa quảng cáo; có dùng Advertising ID (Quảng cáo/tiếp thị + Phân tích).
- **Đối tượng mục tiêu:** 13+ (không nhắm trẻ em dưới 13 tuổi).
- **Loại dữ liệu khai báo:** Vị trí gần đúng (từ IP), Lượt tương tác ứng dụng, Chẩn đoán & Nhật ký sự cố, Mã nhận dạng thiết bị (tất cả: Thu thập + Chia sẻ, không tạm thời, bắt buộc theo SDK).

### 3.2 Apple App Store Privacy & `PrivacyInfo.xcprivacy`

Đã cấu hình khớp 1:1 trong `export_presets.cfg` (`privacy/collected_data/*`):

| Loại dữ liệu (Apple) | Mục đích                           | Liên kết danh tính | Dùng để theo dõi (Tracking) |
| -------------------- | ---------------------------------- | ------------------ | --------------------------- |
| Coarse Location      | Third-Party Advertising, Analytics | No                 | No                          |
| Device ID            | Third-Party Advertising, Analytics | No                 | **Yes**                     |
| Product Interaction  | Third-Party Advertising, Analytics | No                 | No                          |
| Advertising Data     | Third-Party Advertising            | No                 | **Yes**                     |
| Crash Data           | Analytics                          | No                 | No                          |
| Performance Data     | Analytics                          | No                 | No                          |

---

## 4. Lưu ý Quản trị & Phát hành

- **Thử nghiệm kín Google Play (tài khoản cá nhân mới):** Hoàn tất tối thiểu 12 tester tham gia liên tục 14 ngày trước khi xin lên Production.
- **Khu vực App Store:** Giữ tắt storefront **Trung Quốc đại lục** trừ khi có giấy phép Banhao.
- **Theo dõi sau phát hành:** Kiểm tra tỉ lệ khớp quảng cáo (match rate) và cảnh báo tại AdMob Policy Center, tỉ lệ crash/ANR trên Google Play Android Vitals và App Store Connect sau mỗi bản cập nhật.
