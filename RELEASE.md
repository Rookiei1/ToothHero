# ToothHero Release Guide

Single-target iPhone & iPad application (`ToothHero.xcodeproj` / scheme `ToothHero`):

- **App Store Name**: `ToothHero: Kids Dentist Game` (or `ToothHero`, `CFBundleDisplayName = ToothHero`)
- **Bundle ID**: `com.rookiei1.toothhero` (Apple Developer ID `C44J4KY3H2`, registered via `Rookiei1/pocketsky` run `52753425088`)
- **SKU**: `toothhero-ios-001`
- **Apple Team ID**: `NGV55K28X8`
- **Pricing & Distribution**: Free download (first 3 animal cases + full Tooth Lab + 2-Min Brushing Buddy) + StoreKit 2 non-consumable one-time purchase (`com.rookiei1.toothhero.pro`) behind Kids-compliant Parental Gate; global distribution excluding China mainland (`CHN`)
- **Localization**: Native 9 languages (`en`, `zh-Hans`, `zh-Hant`, `ja`, `ko`, `ar` RTL, `es`, `fr`, `de`) via `Localizable.xcstrings` and `InfoPlist.xcstrings` (259 keys × 9 locales)
- **Privacy**: `PrivacyInfo.xcprivacy` (`NSPrivacyTracking = false`, zero collected data), `ITSAppUsesNonExemptEncryption = false`
- **Support & Privacy URLs**: `https://kuris.cloud/toothhero/` and `https://kuris.cloud/toothhero/privacy.html` (`support@kuris.cloud`)
- **Toolchain**: `macos-15`, Xcode 26.x, Fastlane `2.241.0`, Ruby `3.3`
- **Public code repo**: `https://github.com/Rookiei1/ToothHero`
- **TestFlight publish bridge**: `Rookiei1/pocketsky` → `.github/workflows/publish-toothhero.yml` (zero extra Secrets needed; reuses existing 7 Secrets & `Rookiei1/nofap-signing` `signing-assets-v2`, Distribution certificate `WUS3HDT696`)

## Release Operations (via `Rookiei1/pocketsky` → `Publish ToothHero (iOS)`)

1. **Register/Verify Bundle ID**: `operation = register_bundle_id` (Completed: `C44J4KY3H2`)
2. **Pre-flight check**: `operation = diagnose` (requires App Store Connect App record created first)
3. **First-time App Store provisioning profile**: `operation = bootstrap`
4. **Build, sign, verify IPA & upload to TestFlight**: `operation = release`
