# Build & Store Release Guide — Flappy Cat

> **Diátaxis Quadrant:** How-to Guide · **Language:** English | [Tiếng Việt](../../vi/03-guides/build-and-release.md)
> **Related Source Docs:** [STORE_RELEASE.md](../../../STORE_RELEASE.md) · [AUDIT-PHAT-HANH.md](../../AUDIT-PHAT-HANH.md)

---

## 1. Pre-Release Mandatory Step: Switch AdMob Production IDs

Before producing any public release binary for Google Play or App Store, replace the temporary `lofi-garden` IDs with dedicated **Flappy Cat** IDs:

1. Create two apps in **Google AdMob Console**: **Flappy Cat (Android)** and **Flappy Cat (iOS)**, each with 1 **Banner** Ad Unit and 1 **Rewarded** Ad Unit.
2. Update `[admob]` App IDs in [project.godot](../../../project.godot):
   - `general/android/app_id`
   - `general/ios/app_id`
3. Update `PROD_IDS` in [scripts/ad_manager.gd](../../../scripts/ad_manager.gd) (`Android.banner`, `Android.rewarded`, `iOS.banner`, `iOS.rewarded`).
4. Confirm `FORCE_TEST_IDS := false` in [scripts/ad_manager.gd](../../../scripts/ad_manager.gd) (keep `true` only for internal TestFlight / Internal Testing builds if you want test ads on release-signed binaries).
5. In **AdMob → Privacy & messaging**, create and **Publish** both the **GDPR message** and the **IDFA explainer** (iOS ATT) for Flappy Cat.
6. Verify public URLs are live:
   - Privacy Policy: `https://donutbitestudio.github.io/flappy-cat/policy.html`
   - Support / Landing: `https://donutbitestudio.github.io/flappy-cat/`
   - `app-ads.txt`: `https://donutbitestudio.github.io/app-ads.txt` (containing `google.com, pub-4353954491556133, DIRECT, f08c47fec0942fa0`).

---

## 2. Export for Web (`builds/web/`)

```bash
mkdir -p builds/web
/Applications/Godot.app/Contents/MacOS/Godot --headless --export-release "Web" builds/web/index.html
```

Test locally:
```bash
python3 -m http.server 8080 -d builds/web
```

- Excludes `addons/*`, `store/*`, `docs/*`, `tools/*`, `builds/*`, `*.md`.
- `variant/thread_support=false`, so it runs on any standard static host (GitHub Pages, Netlify, Cloudflare Pages) without requiring `COOP`/`COEP` headers.

---

## 3. Export for Google Play (Android `.aab`)

### Step 1: Generate Release Keystore (one-time)
Keep the `.jks` file and passwords in a secure password manager — **never commit them to Git**:
```bash
keytool -genkey -v -keystore flappycat-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias flappycat
```

### Step 2: Install Android Build Template (if `android/build` is missing)
```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --install-android-build-template
```

### Step 3: Bump Version & Export Release AAB
1. In **Project → Export → Android**, increment `version/code` (integer) and update `version/name` (SemVer) for every new upload.
2. Fill `Keystore → Release` (`flappycat-release.jks`), `Release User` (`flappycat`), and `Release Password`.
3. Click **Export Project...**, **uncheck `Export With Debug`**, and save to `builds/android/flappy-cat.aab`.

### Pre-configured Android Preset Highlights (`export_presets.cfg`)
- Package: `com.donutbitestudio.flappycat`, ABI: `arm64-v8a` + `armeabi-v7a`, `min_sdk = 24`, `target_sdk = 36`.
- Adaptive Icons: `android_fg.png`, `android_bg.png`, `android_monochrome.png` (Android 13+ themed icons).
- Permissions: `INTERNET` and `ACCESS_NETWORK_STATE`; `screen/immersive_mode=false` so system navigation bars never overlap the bottom banner.

---

## 4. Export for App Store (iOS Xcode Project)

### Step 1: Export Xcode Project
1. In **Project → Export → iOS**, set `application/app_store_team_id`, increment `application/version` (build number), and update `application/short_version`.
2. Export to `builds/ios/flappy-cat.xcodeproj` via Godot Editor or CLI:
   ```bash
   mkdir -p builds/ios
   /Applications/Godot.app/Contents/MacOS/Godot --headless --export-release "iOS" builds/ios/flappy-cat.xcodeproj
   ```

### Step 2: Verify Privacy Manifest, Sign & Upload in Xcode
1. Open `builds/ios/flappy-cat.xcodeproj` in Xcode (latest App Store SDK).
2. Confirm `PrivacyInfo.xcprivacy` contains `NSPrivacyTracking = true` and all 6 AdMob collected data types, and `Info.plist` includes `NSUserTrackingUsageDescription`.
3. Under **Signing & Capabilities**, select your Apple Developer Team and enable **Automatically manage signing**.
4. Select **Any iOS Device (arm64)** → **Product → Archive** → **Distribute App → App Store Connect → Upload**.
5. Test on a physical iPhone to confirm the ATT prompt appears before ads, the banner hides during gameplay, and Rewarded Continue revives properly.

> **Storefront Restriction:** Do **not** enable Mainland China on App Store Connect (requires a Banhao game license).
