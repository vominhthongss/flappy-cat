# QA Sign-Off Report: flappy-cat-full
**Date**: 2026-12-03

- **Cấu hình**: `qa.level: minimal` | `team.size: individual` | `automation: collaborative` | `review_mode: solo`
- **Smoke Check**: `UNKNOWN` (`no report found` — không tìm thấy `production/qa/smoke-*.md`)

## Test Coverage Summary
| Story | Type | Auto Test | Manual QA | Result |
|-------|------|-----------|-----------|--------|
| `core-gameplay` | `Logic` + `Visual/Feel` | `WAIVED` (`qa.level: minimal`) | `PASS` (thiếu retained screenshots tại `production/qa/evidence/core-gameplay/`) | `NOT ASSESSED` |
| `ui-hud` | `UI` + `Visual/Feel` | `—` | `PASS` (thiếu retained screenshots tại `production/qa/evidence/ui-hud/`) | `NOT ASSESSED` |
| `admob-revive` | `Integration` + `Logic` | `WAIVED` (`qa.level: minimal`) | `PASS` | `PASS` |
| `i18n-fonts` | `Config/Data` + `UI` | `WAIVED` (`qa.level: minimal`) | `PASS` (thiếu retained screenshots tại `production/qa/evidence/i18n-fonts/`) | `NOT ASSESSED` |
| `storage-audio` | `Integration` + `Config/Data` | `WAIVED` (`qa.level: minimal`) | `PASS` | `PASS` |

## Bugs Found
| ID | Story | Severity | Status |
|----|-------|----------|--------|
| — | — | — | None (`none on file` ở Phase 1; không có bug mới mở ở Phase 5) |

## Verdict: NOT ASSESSED — NO EVIDENCE

Không có bug S1/S2 nào đang mở và không có story nào `FAIL`, tuy nhiên bản build **chưa đủ điều kiện tiên quyết** cho `APPROVED` / `APPROVED WITH CONDITIONS` (đây không phải `PASS` và cũng không phải `FAIL`, mà là QA chưa hoàn tất bằng chứng bắt buộc):

1. **Smoke Check = `UNKNOWN` (`no report found`)**: Không tìm thấy `production/qa/smoke-*.md` — sức khỏe bản build chưa được kiểm tra.
2. **Thiếu retained screenshots bắt buộc trên đĩa** (thư mục `production/qa/evidence/` không tồn tại; dù ở `qa.level: minimal`, bằng chứng ảnh chụp vẫn bắt buộc cho mọi story có yếu tố `UI` hoặc `Visual/Feel`):
   - `core-gameplay` (`Visual/Feel`): thiếu `production/qa/evidence/core-gameplay/`
   - `ui-hud` (`UI` + `Visual/Feel`): thiếu `production/qa/evidence/ui-hud/`
   - `i18n-fonts` (`UI`): thiếu `production/qa/evidence/i18n-fonts/`

**Conditions** (bằng chứng cần bổ sung & ghi chú kỹ thuật từ Phase 4 cần theo dõi):
- **Bắt buộc để hoàn tất QA Sign-Off**:
  1. Chạy `/smoke-check` và lưu báo cáo `production/qa/smoke-*.md` đạt `PASS`.
  2. Bổ sung retained screenshots trên đĩa cho `core-gameplay`, `ui-hud`, và `i18n-fonts` tại `production/qa/evidence/<story>/`.
- **Ghi chú kỹ thuật từ Phase 4 (chưa mở bug chính thức trong Phase 5, khuyến nghị xử lý trước khi phát hành)**:
  1. `i18n-fonts`: `I18n.load_saved_language()` (`scripts/i18n.gd:421-425`) hiện trả về `"en"` thay vì gọi `detect_system_language()` (lệch ADR-0005).
  2. `ui-hud`: Một số nút phụ có chiều cao `< 44px` (`_lang_btn` 36px, `_lang_popup_close` 40px, `_lang_popup_btns` 42px, `_over_menu_btn` 42px).
  3. `admob-revive` *(Release Blocker trước khi nộp Store)*: `FORCE_TEST_IDS := true` và `PROD_IDS` trong `scripts/ad_manager.gd` đang mượn mã từ `lofi-garden`, bắt buộc thay bằng Ad Unit ID riêng của Flappy Cat và tắt `FORCE_TEST_IDS` trước khi phát hành.

## Next Step
QA chưa chạy hoàn tất. Hãy tạo đầy đủ các bằng chứng còn thiếu — chạy `/smoke-check` để xác nhận sức khỏe bản build và bổ sung retained screenshots vào `production/qa/evidence/` cho `core-gameplay`, `ui-hud`, `i18n-fonts` — sau đó chạy lại `/team-qa`. **Không đưa bản build sang giai đoạn tiếp theo với phán quyết `NOT ASSESSED`.**
