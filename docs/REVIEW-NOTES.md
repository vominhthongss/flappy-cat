# Ghi chú gửi người duyệt (Review Notes) — Flappy Cat

Dán khối tiếng Anh bên dưới vào:
- **App Store Connect** → trang phiên bản → **App Review Information** → **Notes**.
- **Google Play Console** → **Nội dung ứng dụng** → **Quyền truy cập ứng dụng**: chọn *"Tất cả chức năng đều dùng được mà không cần quyền truy cập đặc biệt"*.

**Trước khi dán:** quay 1 video chơi thử trên **máy thật** (khoảng 1 phút: mở game, đổi ngôn ngữ, chọn giống mèo, bay qua vài ống tre & ăn cá vàng, va chạm -> bấm xem quảng cáo có thưởng để tiếp tục giữ chuỗi, và mở nút Privacy ở đáy màn hình chính), upload (YouTube không công khai / Google Drive) rồi thêm liên kết video vào App Review Information.

```text
1. SCREEN RECORDING
The recording (physical device) shows: launching the game, switching language (9 supported
languages), choosing a cat skin, active one-tap bamboo-pipe gameplay with Gold Fish bonus,
colliding and using the optional rewarded ad button to continue the current score streak
(1x per run), and opening Privacy from the title screen footer.

2. APP PURPOSE
Flappy Cat is a 2D pixel-art one-tap arcade game. Players guide a cat through bamboo pipes,
collect Gold Fish (+2 bonus points), progress through 3 visual biomes (Morning, Sunset, Night),
and earn medals (Bronze, Silver, Gold, Platinum). There is no account, no login, no chat,
no user-generated content, and no in-app purchases.

3. ACCESS INSTRUCTIONS AND TEST CREDENTIALS
No login or account is required. All features are available immediately on launch:
- Title screen: tap the top-right language button (e.g., "EN ▾") to choose from 9 languages
  (English, Vietnamese, Japanese, Traditional Chinese, Simplified Chinese, Korean, Thai, French, German),
  pick one of 3 cat skins (Ginger Tabby, Calico Cat, Tuxedo Cat), and tap "START GAME".
- Gameplay: tap anywhere on screen to jump through bamboo pipes and collect Gold Fish (+2 pts).
  Tap the top-right icons to mute audio or pause.
- Game Over & Optional Rewarded Continue: after colliding with a pipe or ground (with score >= 1),
  an optional green button "CONTINUE (WATCH AD)" appears above "PLAY AGAIN". Watching the
  rewarded ad revives the cat with the current score streak intact (limited to 1 continue per run)
  and grants a brief 1.5s invincibility window after resuming.
- Title screen footer: "Support" opens the support page. "Privacy" opens the Privacy Policy webpage; "Ad Choices" appears in
  regions where GDPR privacy options are required (EEA/UK).

4. EXTERNAL SERVICES
Service / Purpose
Google AdMob (Google Mobile Ads SDK) / Anchored adaptive banner and optional rewarded ads only
Google User Messaging Platform (UMP) / GDPR consent and iOS ATT (IDFA) explainer
The game has no backend server; high score and preferences are stored locally on the device.

5. ADS AND TRACKING
- Only two ad formats are used: Banner and Rewarded. There are NO interstitial ads and NO
  app-open ads.
- Banner ads are shown ONLY on the Title Menu, Pause dialog, and Game Over dialog (with
  reserved layout spacing above the banner). Banner ads are completely hidden during active
  gameplay (READY and PLAYING states) to prevent accidental taps.
- Rewarded ads are strictly opt-in and player-initiated to continue a run once after a crash.
- App Tracking Transparency: the system ATT prompt is presented via Google UMP (IDFA explainer)
  before requesting personalized ads.
- Maximum ad content rating is capped at PG.

6. REGIONAL DIFFERENCES
The app functions identically in all regions. The GDPR consent form and "Ad Choices" button
are shown only where required by regional privacy regulations.
```
