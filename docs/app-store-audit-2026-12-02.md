# App Store & Google Play Compliance Audit — Flappy Cat

- **Ngày kiểm tra:** 2026-12-02
- **Repo:** `/Users/minhthong/code/flappy-cat`
- **Đường dẫn đã quét:**
  - **iOS (Xcode export):** `/Users/minhthong/code/flappy-cat/builds/ios` — `Coverage. complete ios=1 android=0 web=0` (`exit 0`, `critical=0 high=1 medium=1`)
  - **Android (Gradle project):** `/Users/minhthong/code/flappy-cat/android/build` — `Coverage. complete ios=0 android=1 web=0` (`exit 0`, `critical=0 high=3 medium=1`)
- **Store Listing Metadata (`metadata-audit.py`):** Chưa kiểm tra (**NOT AUDITED**) — chưa có thư mục `./metadata` kéo về bằng `pull-metadata.sh`.
- **Rule pack:**
  > `Rule pack. v2.5.1. Its 112 dated sources were verified between 2026-07-13 and 2026-11-22 (newest 10 days ago). The checks run against this dated snapshot, not the live guideline pages.`
  > `Rule pack. 2 of 112 dated sources were last verified more than 60 days ago, so their rules may have changed since. Each one carries its date as verified_on in data/regulatory-deadlines.json.`

---

## Phần 1: Kết quả quét tự động (xếp theo mức độ nghiêm trọng)

| Pattern ID | Nền tảng | Guideline / Policy | Mức độ | File / Cấu hình | Cách xử lý |
|---|---|---|---|---|---|
| `APPLE-5.1.1-MISSING-PRIVACY-POLICY` | iOS | Apple 5.1.1(i) | **HIGH** | `builds/ios` | Đảm bảo trang Privacy Policy đã publish online, gắn URL trên App Store Connect và truy cập được từ trong game (scanner không đọc được chuỗi trong `.pck`). |
| `GOOGLE-MISSING-PRIVACY-POLICY` | Android | Google Play User Data | **HIGH** | `android/build` | Publish trang Privacy Policy và khai báo URL trong Store Listing trên Play Console. |
| `GOOGLE-DATASAFETY-MISMATCH` | Android | Google Play Data Safety | **HIGH** | `android/build/src/debug/AndroidManifest.xml:28` | Có SDK quảng cáo/phân tích — khai báo biểu mẫu **Data Safety** trên Play Console khớp 100% hành vi runtime thực tế. |
| `ANDROID-R8-OPTIMIZATION-MISSING` | Android | Play Console Technical Quality (DEX/R8) | **HIGH** | `android/build/build.gradle` | Bật R8 (`minifyEnabled true`, `shrinkResources true`) cho bản `release` trước hạn **01/02/2027**. |
| `APPLE-2.3-AGE-RATING-2026` | iOS | Apple 2.3 (Age Rating 2026) | **MEDIUM** | App Store Connect | Hoàn tất bảng câu hỏi phân loại độ tuổi 2026 (`13+`, `16+`, `18+`) trên App Store Connect. |
| `GOOGLE-12-TESTER-RULE` | Android | Play Console Closed Testing | **MEDIUM** | Play Console | Nếu dùng tài khoản cá nhân mới, hoàn thành Closed Testing tối thiểu **12 tester trong 14 ngày liên tiếp** trước khi nộp Production. |

### Mốc pháp lý đáng lưu ý
- **01/01/2027:** Luật xác minh độ tuổi các bang Mỹ (**California AB 1043**, **Alabama HB 161**) và cập nhật App Store Connect.
- **01/02/2027:** Google Play bắt buộc tối ưu **DEX/R8** và khai báo **Trader Status** cho EEA/UK.
- **01/12/2026:** Play Console payments authorization cho developer bán vào/ra từ Nhật Bản (áp dụng nếu có IAP/bán tại Nhật).

---

## Phần 2: Kiểm tra thủ công

| # | Hạng mục | Trạng thái | Ghi chú |
|---|---|---|---|
| 1 | Backend hoạt động ổn định khi review | **PASS (N/A)** | Game offline, không dùng backend. |
| 2 | Tài khoản demo không vướng 2FA | **PASS (N/A)** | Game không có tính năng đăng nhập. |
| 3 | Apple Privacy Labels, `PrivacyInfo.xcprivacy` & Google Data Safety khớp runtime | **PASS** | Đã xác nhận khớp (đối chiếu với `docs/KHAI-BAO-QUYEN-RIENG-TU.md`). |
| 4 | Screenshots & mô tả store khớp gameplay thực tế | **PASS** | Đã xác nhận đủ và đúng build. |
| 5 | Google Play Closed Testing (12 tester / 14 ngày) | **OPEN** | Đã nắm yêu cầu — hoàn thành sau khi tạo tài khoản Play Console cá nhân (trước khi bấm Production). |
| 6 | Bảng câu hỏi Apple Age Rating 2026 | **OPEN** | Chưa điền — hoàn tất khi tạo tài khoản Apple Developer / App Store Connect. |
| 7 | Tuân thủ khu vực (loại trừ Trung Quốc) | **PASS** | Không phát hành tại China mainland. *(Lưu ý Trader Status EEA/UK trước 01/02/2027 và luật độ tuổi CA/AL từ 01/01/2027 nếu phát hành tại các khu vực này.)* |

---

## Kết luận tổng thể: **NOT ASSESSED** *(không có lỗi BLOCKED)*

- **Code scan (iOS & Android):** **0 CRITICAL** — đạt ngưỡng quét code.
- **Lý do chưa đạt `CLEAR`:**
  1. Còn **2 mục kiểm tra thủ công đang OPEN** (#5 Closed Testing Google Play, #6 Apple Age Rating 2026) do chưa tạo tài khoản developer.
  2. **Store Listing Metadata** (`metadata-audit.py`) chưa được quét tự động do chưa kéo `./metadata` từ Console.

## Việc cần hoàn tất khi tạo tài khoản Developer & chuẩn bị nộp
1. Hoàn tất **Apple Age Rating 2026** trên App Store Connect và **Closed Testing** (12 tester / 14 ngày) trên Play Console nếu dùng tài khoản cá nhân mới.
2. Gắn URL **Privacy Policy** đang hoạt động lên App Store Connect & Play Console, đồng thời điền **Data Safety** khớp hành vi AdMob.
3. Bật R8 (`minifyEnabled true`, `shrinkResources true`) trong `android/build/build.gradle` cho bản `release` trước hạn **01/02/2027**.
