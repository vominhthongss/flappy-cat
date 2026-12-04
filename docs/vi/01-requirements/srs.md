# Đặc tả Yêu cầu Phần mềm (SRS) — Flappy Cat

> **Tiêu chuẩn:** ISO/IEC/IEEE 29148 · **Ngôn ngữ:** [English](../../en/01-requirements/srs.md) | Tiếng Việt
> **Sản phẩm:** Flappy Cat (`com.donutbitestudio.flappycat`) · **Phiên bản:** `1.0.0` · **Engine:** Godot 4.7 (`GL Compatibility`)

---

## 1. Giới thiệu

### 1.1 Mục đích
Tài liệu này mô tả đầy đủ các yêu cầu chức năng, yêu cầu phi chức năng, giao diện và tiêu chuẩn tuân thủ của **Flappy Cat** — trò chơi arcade 2D pixel art đa nền tảng viết bằng Godot 4. Đây là nguồn chuẩn đối chiếu cho kỹ sư phát triển, kiểm thử (QA), bản địa hóa và thẩm định phát hành trên **Web**, **Android (Google Play)** và **iOS (App Store)**.

### 1.2 Phạm vi
Flappy Cat là game arcade một chạm (one-tap) chơi đơn, hoạt động hoàn toàn offline: người chơi điều khiển chú mèo pixel bay qua các ống tre sinh ngẫu nhiên, thu thập Cá Vàng thưởng điểm, đi qua các bối cảnh ngày–đêm và mở khóa huy chương theo điểm số.

- **Trong phạm vi:** Vòng lặp gameplay cốt lõi, vật lý và độ khó tăng tiến, 3 giống mèo (skin), 3 bối cảnh (biome), 4 bậc huy chương, âm thanh tổng hợp retro (procedural), lưu trữ cục bộ, đa ngôn ngữ 7 thứ tiếng kèm subset font CJK/Thái, kiếm tiền bằng Google AdMob (Banner thích ứng + Rewarded Continue tự chọn), tuân thủ UMP/GDPR & iOS ATT, và pipeline sinh ảnh Store tự động.
- **Ngoài phạm vi:** Tài khoản/đăng nhập, lưu đám mây, chơi mạng/bảng xếp hạng online, chat/nội dung người dùng (UGC), mua hàng trong ứng dụng (IAP), quảng cáo xen kẽ (Interstitial) hoặc App Open, máy chủ backend riêng.

### 1.3 Thuật ngữ & Chữ viết tắt
| Thuật ngữ | Ý nghĩa |
| --- | --- |
| **Virtual Resolution** | Không gian tọa độ pixel-art nội bộ (`width × 270`, trong đó vùng trời chơi được là `236` và mặt đất là `34`). |
| **Rewarded Continue** | Cơ chế xem quảng cáo có thưởng tự nguyện để hồi sinh giữ nguyên điểm, tối đa 1 lần/lượt. |
| **UMP / GDPR** | Google User Messaging Platform — công cụ xin đồng ý quyền riêng tư tại EEA/UK. |
| **ATT / IDFA** | Khung xin quyền App Tracking Transparency và mã định danh quảng cáo trên iOS. |
| **Safe Area** | Vùng màn hình an toàn không bị tai thỏ, Dynamic Island, bo góc hoặc thanh điều hướng che khuất. |

---

## 2. Mô tả Tổng quan

### 2.1 Bối cảnh sản phẩm
Flappy Cat là ứng dụng client độc lập, không phụ thuộc máy chủ riêng:
- **Dữ liệu game & tùy chọn:** Lưu cục bộ qua `ConfigFile` tại `user://flappy_cat_save.cfg` (tự động ánh xạ sang IndexedDB trên bản Web).
- **SDK bên thứ ba (chỉ trên Mobile):** Google Mobile Ads SDK (qua plugin Poing Studios AdMob v5.1.0) và Google UMP SDK cho GDPR & hộp giải thích ATT trên iOS.

### 2.2 Nhóm người dùng
1. **Người chơi di động (Android / iOS):** Nhóm chính (từ 13+ tuổi), chơi các phiên ngắn một tay ở màn hình dọc bằng thao tác chạm.
2. **Người chơi Desktop / Web:** Nhóm phụ chơi trên trình duyệt hoặc máy tính bằng bàn phím (`Space`, `Up`, `W`, `P`, `Esc`, `M`) hoặc chuột trái.
3. **Kỹ sư bảo trì / Phát hành:** Cập nhật bản dịch, tái sinh font CJK rút gọn, xuất gói đa nền tảng và nộp duyệt Store.

### 2.3 Môi trường vận hành
| Nền tảng | Yêu cầu tối thiểu | Hướng màn hình / Viewport | Renderer |
| --- | --- | --- | --- |
| **Android** | API 24 (Android 7.0), `target_sdk = 36`, `arm64-v8a` & `armeabi-v7a` | Dọc (`orientation = 1`), edge-to-edge, `immersive_mode = false` | GL Compatibility |
| **iOS** | iOS 14.0+, `arm64`, chỉ iPhone (`targeted_device_family = 0`) | Dọc (`orientation = 1`), hỗ trợ Safe Area | GL Compatibility |
| **Web** | Trình duyệt hiện đại hỗ trợ WebGL 2 & IndexedDB (`threads = false`) | Tự co giãn; giới hạn khung dọc 9:16 căn giữa trên màn hình rộng | GL Compatibility |

### 2.4 Ràng buộc thiết kế & phát hành
- **CON-01:** Godot 4 (`GL Compatibility`) là nguồn mã nguồn duy nhất của dự án (xem [ADR-0001](../../adr/0001-godot-4-as-primary-source.md)).
- **CON-02:** Chỉ dùng **Banner** và **Rewarded**; tuyệt đối không dùng **Interstitial** hoặc **App Open** (xem [ADR-0003](../../adr/0003-admob-banner-rewarded-and-ump.md)).
- **CON-03:** Nhóm tuổi mục tiêu là **13+** (không nhắm trẻ em dưới 13 tuổi); giới hạn nội dung quảng cáo ở mức `PG`.
- **CON-04:** Thư mục `builds/` phải được giữ theo dõi bởi Git (không đưa vào `.gitignore`), nhưng `export_presets.cfg` phải loại trừ `builds/*`, `docs/*`, `store/*`, `tools/*` khỏi gói xuất.
- **CON-05:** Không phát hành trên App Store Trung Quốc đại lục (yêu cầu giấy phép Banhao).

---

## 3. Yêu cầu Chức năng

### 3.1 Vòng đời trạng thái trò chơi
| Mã | Mức độ | Yêu cầu |
| --- | --- | --- |
| **FR-001** | Bắt buộc | Trò chơi hoạt động theo máy trạng thái 5 trạng thái xác định: `TITLE_MENU`, `READY`, `PLAYING`, `PAUSED`, `GAME_OVER`. |
| **FR-002** | Bắt buộc | Khi khởi động, game vào `TITLE_MENU` hiển thị chú mèo đang lơ lửng, nền rừng trúc cuộn chậm, bảng chọn giống mèo, nút đổi ngôn ngữ, huy hiệu kỷ lục (khi `high_score > 0`) và nút `BẮT ĐẦU CHƠI`. |
| **FR-003** | Bắt buộc | Nhấn `BẮT ĐẦU CHƠI` (hoặc `Space`/`Enter` ở `TITLE_MENU`) sẽ đặt lại điểm lượt chơi và chuyển sang `READY`, chờ cú chạm/nhấn đầu tiên trước khi bắt đầu sinh ống tre. |
| **FR-004** | Bắt buộc | Trong `PLAYING`, người chơi có thể tạm dừng/tiếp tục qua nút Pause trên HUD, phím `P`/`Esc` hoặc nút Back Android; khi mất focus hoặc ẩn ứng dụng (`NOTIFICATION_APPLICATION_FOCUS_OUT`, `NOTIFICATION_APPLICATION_PAUSED`), game tự động tạm dừng. |
| **FR-005** | Bắt buộc | Khi va chạm, game thực hiện hiệu ứng dừng khung va chạm (`55 ms` hitstop), rung màn hình, chớp sáng, hạt nổ và hoạt ảnh mèo rơi trước khi hiện `GAME_OVER`, kèm khóa phím khởi động lại `0.35 s` để tránh bấm nhầm. |

### 3.2 Điều khiển, Vật lý & Cơ chế Gameplay
| Mã | Mức độ | Yêu cầu |
| --- | --- | --- |
| **FR-010** | Bắt buộc | Chạm/click vào vùng chơi hoặc nhấn `Space` / `Up` / `W` ở `READY`/`PLAYING` sẽ kích hoạt nhảy (`JUMP_VELOCITY = -210.0` px ảo/s) kèm bộ đệm thao tác `100 ms` (`jump_buffer_timer = 0.1`). |
| **FR-011** | Bắt buộc | Chú mèo chịu trọng lực cố định (`690.0` px/s²), tốc độ rơi tối đa `MAX_FALL_SPEED = 320.0` px/s, có hiệu ứng co giãn squash-and-stretch và xoay góc nghiêng theo vận tốc dọc. |
| **FR-012** | Bắt buộc | Ống tre (`width = 26` px ảo) sinh liên tục với độ khó tăng mượt theo điểm: tốc độ cuộn từ `92` lên `148` px/s (điểm 0–38), khe hở hẹp dần từ `76` xuống `58` px (điểm 0–35), khoảng cách ngang giảm từ `142` xuống `124` px (điểm 0–35). |
| **FR-013** | Bắt buộc | Từ `score >= 6`, ống tre mới có xác suất tăng dần (20% đến 50%) dao động lên xuống (`is_moving`), kèm đèn báo nhấp nháy ở miệng ống để người chơi nhận biết sớm. |
| **FR-014** | Bắt buộc | Từ `score >= 2`, mỗi khe ống mới có xác suất `35%` xuất hiện **Cá Vàng** thưởng `+2` điểm khi mèo bay vào bán kính `15` px. |
| **FR-015** | Bắt buộc | Bay qua tâm ống tre cộng `+1` điểm và tăng `pipes_cleared`. Mỗi mốc bội số của 10 điểm phát âm thanh milestone và hiện popup chúc mừng. |
| **FR-016** | Bắt buộc | Hitbox mèo dạng hình chữ nhật nới nhẹ (`half_w = 6.5`, `half_h = 5.5`), kiểm tra va chạm với ống tre (nới 1 px mỗi cạnh ngang) và mặt đất (`y >= 236`). Chạm trần (`y < 8`) chỉ giữ vị trí nhẹ, không gây thua. |

### 3.3 Bối cảnh, Giống mèo & Huy chương
| Mã | Mức độ | Yêu cầu |
| --- | --- | --- |
| **FR-020** | Bắt buộc | Bối cảnh luân phiên qua 3 biome mỗi 12 điểm (`floor(score / 12) % 3`): **Rừng trúc bình minh** (0), **Hoàng hôn rực rỡ** (1) và **Đêm trăng lồng đèn** (2). |
| **FR-021** | Bắt buộc | Người chơi chọn được 3 giống mèo pixel trên màn hình chính: `ginger` (Mèo Mướp Vàng), `calico` (Mèo Tam Thể), `tuxedo` (Mèo Mực). Lựa chọn được lưu giữa các phiên. |
| **FR-022** | Bắt buộc | Ở `GAME_OVER`, bảng điểm hiển thị điểm lượt chơi, kỷ lục (kèm nhãn `MỚI!` nếu phá kỷ lục), số ống vượt qua, số Cá Vàng và huy chương: **Đồng** (`>= 5`), **Bạc** (`>= 15`), **Vàng** (`>= 30`), **Bạch Kim** (`>= 50`). |

### 3.4 Hồi sinh giữ chuỗi (Rewarded Continue)
| Mã | Mức độ | Yêu cầu |
| --- | --- | --- |
| **FR-030** | Bắt buộc | Ở `GAME_OVER`, nút **Tiếp tục (Xem quảng cáo)** chỉ hiển thị khi đồng thời thỏa `revives_used < 1`, `score >= 1` và nền tảng hỗ trợ quảng cáo có thưởng (`AdManager.should_show_rewarded_button()`). |
| **FR-031** | Bắt buộc | Khi xem đủ quảng cáo (`earned == true`), game hồi sinh lượt hiện tại: tăng `revives_used`, giữ nguyên `score`, `pipes_cleared`, `fish_collected`, `is_new_best`; dọn ống/cá ngay trước mèo (`x < cat_anchor_x + 115`); đưa về trạng thái `READY` với câu nhắc riêng; và cấp `1.5 s` miễn nhiễm va chạm (có vòng sáng nhấp nháy và nảy nhẹ nếu chạm đất). |
| **FR-032** | Bắt buộc | Nếu quảng cáo chưa tải xong, lỗi tải hoặc người chơi đóng sớm trước khi nhận thưởng, game hiện toast đã dịch (`adLoading` / `adNotReady`) và giữ nguyên màn hình `GAME_OVER`. |

### 3.5 Âm thanh & Lưu trữ cục bộ
| Mã | Mức độ | Yêu cầu |
| --- | --- | --- |
| **FR-040** | Bắt buộc | Toàn bộ hiệu ứng âm thanh (`jump`, chuỗi ngũ cung `score`, `fish`, `milestone`, `crash`, `click`) được tổng hợp procedural thành bộ đệm `AudioStreamWAV` 44.1 kHz 16-bit mono, render dần từng hiệu ứng mỗi khung hình để tránh giật lúc khởi động. |
| **FR-041** | Bắt buộc | Người chơi bật/tắt âm thanh qua nút trên góc phải HUD hoặc phím `M`; trạng thái mute của người dùng được lưu cục bộ. |
| **FR-042** | Bắt buộc | Tự động tắt âm (`set_ad_mute(true)`) khi mở quảng cáo toàn màn hình và khôi phục khi đóng mà không ghi đè lựa chọn mute của người dùng. |
| **FR-043** | Bắt buộc | Kỷ lục, giống mèo, ngôn ngữ và trạng thái tắt âm được lưu cục bộ tại `user://flappy_cat_save.cfg`. |

### 3.6 Đa ngôn ngữ (i18n)
| Mã | Mức độ | Yêu cầu |
| --- | --- | --- |
| **FR-050** | Bắt buộc | Hỗ trợ đầy đủ 7 ngôn ngữ với 100% đối xứng khóa dịch: `en`, `vi`, `ja`, `zh_TW`, `zh_CN`, `ko`, `th`. |
| **FR-051** | Bắt buộc | Lần chạy đầu tiên tự nhận diện locale hệ điều hành (phân biệt Trung Phồn thể `TW`/`HK`/`MO`/`Hant` với Trung Giản thể), mặc định về `en` nếu không khớp. |
| **FR-052** | Bắt buộc | Đổi ngôn ngữ trong popup màn hình chính cập nhật tức thì toàn bộ giao diện, tiêu đề cửa sổ và thứ tự chuỗi font fallback CJK/Thái mà không cần khởi động lại. |

### 3.7 Quảng cáo & Tuân thủ Quyền riêng tư
| Mã | Mức độ | Yêu cầu |
| --- | --- | --- |
| **FR-060** | Bắt buộc | Trên mobile, Anchored Adaptive Banner đặt ở cạnh dưới **chỉ hiển thị** ở `TITLE_MENU`, `PAUSED`, `GAME_OVER`, và **ẩn hoàn toàn** ở `READY` và `PLAYING`. |
| **FR-061** | Bắt buộc | Các nút tương tác trên `TITLE_MENU` và `GameModal` phải chừa khoảng trống dưới đáy bằng `safe_bottom + banner_height + 20 px` (`BANNER_GAP`) để tránh bấm nhầm quảng cáo. |
| **FR-062** | Bắt buộc | Trước khi khởi tạo Google Mobile Ads SDK, ứng dụng phải chạy luồng đồng ý UMP (GDPR + hộp giải thích ATT trên iOS) và đặt `MAX_AD_CONTENT_RATING = "PG"`. |
| **FR-063** | Bắt buộc | Chân trang màn hình chính luôn có nút **Chính sách** mở URL chính sách bảo mật, và tự động hiện thêm nút **Tùy chọn QC** ở khu vực yêu cầu quyền chọn GDPR (`AdManager.privacy_options_required()`). |
| **FR-064** | Bắt buộc | Bản debug/editor tự dùng `TEST_IDS` chính thức của Google; bản release nộp Store (`FORCE_TEST_IDS = false`, non-debug) dùng `PROD_IDS`. |

---

## 4. Yêu cầu Phi chức năng

| Mã | Nhóm | Yêu cầu |
| --- | --- | --- |
| **NFR-001** | Hiệu năng | Duy trì 60 FPS ổn định trên WebGL 2, Android tầm trung/thấp (API 24+) và iOS 14+. Kẹp `dt` trong `[0.0, 0.05] s` để tránh nhảy xuyên vật thể khi giật khung hình. |
| **NFR-002** | Bộ nhớ | Cấp phát sẵn pool cố định `120` hạt (`PARTICLE_POOL_SIZE`), cache `ImageTexture` sprite và `AudioStreamWAV` để hạn chế cấp phát rác trong lúc chơi. |
| **NFR-003** | Dung lượng gói | Subset font CJK/Thái gọn nhẹ (~261 KB cho cả 5 font), loại trừ `docs/*`, `store/*`, `tools/*`, `builds/*` khi export để giữ gói Web `.pck` nhỏ gọn (~5 MB). |
| **NFR-004** | Tương thích màn hình | Hỗ trợ đầy đủ màn hình dọc từ 9:16 (`1080×1920`) đến 9:19.5 (`1290×2796`) có Safe Area; trên màn hình rộng (`aspect > 0.62`) tự kẹp khung chơi vào tỉ lệ dọc `9:16` căn giữa (`0.5625`). |
| **NFR-005** | Hoạt động offline | Toàn bộ gameplay, đổi skin, lưu kỷ lục và đa ngôn ngữ hoạt động 100% không cần mạng. Mất mạng hoặc lỗi tải ads phải hạ cấp an toàn, không crash hay chặn gameplay. |
| **NFR-006** | Trải nghiệm chạm & Hiển thị | Nút HUD chính (Mute, Pause) đạt vùng chạm tối thiểu `44×44` px ảo; thế giới pixel art lọc `TEXTURE_FILTER_NEAREST`, còn chữ UI và popup điểm vẽ ở độ phân giải gốc để dấu tiếng Việt và chữ CJK sắc nét. |
| **NFR-007** | Quyền riêng tư & Bảo mật | Mã nguồn game không thu thập dữ liệu cá nhân. Mọi truyền tải của AdMob/UMP mã hóa TLS; `PrivacyInfo.xcprivacy` (iOS) và Data Safety (Google Play) khớp 1:1 với hành vi SDK. |

---

## 5. Ma trận Truy vết Yêu cầu

| Nhóm yêu cầu | Mã nguồn triển khai chính | ADR / Tài liệu liên quan |
| --- | --- | --- |
| FR-001 – FR-016 (Trạng thái, Vật lý, Ống, Cá) | [scripts/game_engine.gd](../../../scripts/game_engine.gd), [scripts/main.gd](../../../scripts/main.gd) | [ADR-0002](../../adr/0002-decoupled-game-architecture.md) |
| FR-020 – FR-022 (Biome, Skin, Huy chương) | [scripts/world_renderer.gd](../../../scripts/world_renderer.gd), [scripts/sprites.gd](../../../scripts/sprites.gd), [scripts/ui/game_modal.gd](../../../scripts/ui/game_modal.gd) | [ADR-0002](../../adr/0002-decoupled-game-architecture.md) |
| FR-030 – FR-032 (Hồi sinh giữ chuỗi) | [scripts/game_engine.gd](../../../scripts/game_engine.gd), [scripts/ad_manager.gd](../../../scripts/ad_manager.gd), [scripts/ui/game_modal.gd](../../../scripts/ui/game_modal.gd) | [ADR-0004](../../adr/0004-rewarded-continue-revive-mechanic.md) |
| FR-040 – FR-043 (Âm thanh & Lưu trữ) | [scripts/sound_fx.gd](../../../scripts/sound_fx.gd), [scripts/storage.gd](../../../scripts/storage.gd) | [ADR-0002](../../adr/0002-decoupled-game-architecture.md) |
| FR-050 – FR-052 (Đa ngôn ngữ 7 thứ tiếng) | [scripts/i18n.gd](../../../scripts/i18n.gd), [scripts/ui/ui_fonts.gd](../../../scripts/ui/ui_fonts.gd), [tools/build_fonts.py](../../../tools/build_fonts.py) | [ADR-0005](../../adr/0005-i18n-7-languages-and-font-subsetting.md) |
| FR-060 – FR-064 (AdMob & Quyền riêng tư) | [scripts/ad_manager.gd](../../../scripts/ad_manager.gd), [scripts/ui/title_overlay.gd](../../../scripts/ui/title_overlay.gd), [export_presets.cfg](../../../export_presets.cfg) | [ADR-0003](../../adr/0003-admob-banner-rewarded-and-ump.md), [ADR-0006](../../adr/0006-store-release-pipeline-and-compliance.md) |
