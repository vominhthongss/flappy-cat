# Operations & Store Compliance Runbook — Flappy Cat

> **Section:** Operations & Compliance · **Language:** English | [Tiếng Việt](../../vi/05-operations-history/operations-and-compliance.md)
> **Detailed Store Artifacts:** [AUDIT-PHAT-HANH.md](../../AUDIT-PHAT-HANH.md) · [KHAI-BAO-QUYEN-RIENG-TU.md](../../KHAI-BAO-QUYEN-RIENG-TU.md) · [REVIEW-NOTES.md](../../REVIEW-NOTES.md)

---

## 1. Operational Model

Flappy Cat is a serverless client application. Operational responsibilities center on **release integrity**, **ad monetization compliance**, **privacy manifest parity**, and **storefront maintenance**.

---

## 2. Pre-Submission Release Gate Checklist

Execute this checklist before every Google Play or App Store upload:

| Gate                            | Check                                                                                                                                                                                                                                                 | Verification                                |
| ------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------- |
| **G1. AdMob IDs**               | Dedicated Flappy Cat Android & iOS App IDs in `project.godot` and Ad Unit IDs in `scripts/ad_manager.gd` (`PROD_IDS`); `FORCE_TEST_IDS := false`.                                                                                                     | Grep `PROD_IDS` and `[admob]`               |
| **G2. UMP & ATT**               | Both **GDPR message** and **IDFA explainer** are created and **Published** in AdMob → Privacy & messaging.                                                                                                                                            | AdMob Console                               |
| **G3. Web Endpoints**           | `https://donutbitestudio.com/flappy-cat/policy.html`, `/flappy-cat/`, and `/app-ads.txt` return HTTP 200 with real contact email and publisher ID `pub-4353954491556133`.                                                                             | Browser / `curl -I`                         |
| **G4. Versioning**              | Increment `version/code` (Android) and `application/version` (iOS) in `export_presets.cfg`; update `config/version` in `project.godot`.                                                                                                               | Diff `project.godot` & `export_presets.cfg` |
| **G5. Hardware Smoke Test**     | On physical Android & iOS devices: verify ATT prompt (iOS), banner appears ONLY on Menu/Pause/Game Over, banner hides in READY/PLAYING, Rewarded Continue preserves score + grants 1.5 s invincibility, audio mutes during ad and restores afterward. | Physical device QA                          |
| **G6. Exported Manifest Audit** | Android final manifest includes `com.google.android.gms.permission.AD_ID`; iOS `PrivacyInfo.xcprivacy` includes `NSPrivacyTracking = true` + all 6 AdMob data categories.                                                                             | Inspect AAB / Xcode output                  |
| **G7. Store Assets & Notes**    | Screenshots match current UI (`tools/make_store_screenshots.sh`), Review Notes (`docs/REVIEW-NOTES.md`) updated with physical-device demo video URL.                                                                                                  | Play Console & App Store Connect            |

---

## 3. Store Privacy Disclosure Matrix

First-party game code collects **zero** personal data. All declared data types originate from **Google Mobile Ads SDK (Poing v5.1.0)** and **Google UMP SDK** (all transmitted over TLS):

### 3.1 Google Play Data Safety

- **Collects or shares required data:** Yes (encrypted in transit: Yes; account deletion UI: No — no accounts, local data erased on uninstall).
- **Advertising:** Contains ads = Yes; Advertising ID = Yes (Advertising/Marketing + Analytics).
- **Target Audience:** 13+ (not directed at children under 13).
- **Declared Types:** Approximate Location (from IP), App Interactions, Diagnostics & Crash Logs, Device or Other IDs (all Collected + Shared, non-ephemeral, required by SDK).

### 3.2 Apple App Store Privacy & `PrivacyInfo.xcprivacy`

Configured 1:1 in `export_presets.cfg` (`privacy/collected_data/*`):

| Apple Data Type     | Purpose                            | Linked to User | Used for Tracking |
| ------------------- | ---------------------------------- | -------------- | ----------------- |
| Coarse Location     | Third-Party Advertising, Analytics | No             | No                |
| Device ID           | Third-Party Advertising, Analytics | No             | **Yes**           |
| Product Interaction | Third-Party Advertising, Analytics | No             | No                |
| Advertising Data    | Third-Party Advertising            | No             | **Yes**           |
| Crash Data          | Analytics                          | No             | No                |
| Performance Data    | Analytics                          | No             | No                |

---

## 4. Storefront Governance & Rollout Notes

- **Google Play Closed Testing (Personal Accounts):** Complete ≥ 12 opted-in testers for 14 consecutive days before requesting Production access.
- **App Store Storefronts:** Keep **Mainland China** disabled unless a valid Banhao license is obtained.
- **Post-Release Monitoring:** Monitor AdMob match rate / policy center alerts, Google Play Android Vitals crash/ANR rates, and App Store Connect crash reports after each release.
