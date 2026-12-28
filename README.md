# Investee mobile app

This Flutter project contains the iPhone and Android clients. The app shows published recommendations, weekly reports, lessons and desk notes. It connects to the existing server and uses Firebase Authentication and Cloud Messaging (FCM).

## Project structure

[main.dart](lib/main.dart) starts the app. The [app root](lib/app/app.dart) prepares services and account state. The [startup gate](lib/app/startup_gate.dart) chooses the initial screen, and [HomeShell](lib/app/navigation/home_shell.dart) owns the four tab navigators.

| Directory | What belongs here |
| --- | --- |
| [lib/app](lib/app) | Startup, navigation and the cross-tab tutorial |
| [lib/core](lib/core) | HTTP transport, reachability, Firebase setup, device information and lifecycle |
| [lib/data/market](lib/data/market) | Market data models, remote reads, persistence and access checks shared by several features |
| [lib/features](lib/features) | Screens, widgets and state owned by one feature |
| [lib/shared](lib/shared) | Theme, controls, layout, icons, motion, feedback and formatting used across features |
| [test](test) | Widget and unit tests grouped by feature, plus app navigation tests |

Start in the feature that owns the change. For example, [recommendations](lib/features/recommendations) owns the board, access gate and seen signals. [Subscriptions](lib/features/subscriptions) owns plans, checkout, entitlement data and the [paywall testing controls](lib/features/subscriptions/testing). [Learn](lib/features/learning) separates the catalogue, reader, labs, journal, glossary and practice material.

Use package imports across directories and relative imports for siblings. Import a Dart library through its entry file when its private widgets live in `part` files. For example, import [app_theme.dart](lib/shared/theme/app_theme.dart) for theme values and [lesson_screen.dart](lib/features/learning/lessons/lesson_screen.dart) for the lesson reader.

Run `flutter analyze` and `flutter test` from the project root. To run just one feature's tests, use a path such as `flutter test test/features/recommendations`.

Design and release notes cover [Learn](docs/LEARN_REVIEW.md), [motion](docs/MOTION_REVIEW.md), [subscriptions](docs/PAYWALL_REVIEW.md) and [legal content](docs/LEGAL_NOTES.md).

## Prepare a test build

- Use Flutter 3.47 or newer with Dart 3.13 or newer. The Android project uses Java 17 and built-in Kotlin. The iOS deployment target is 15.0.
- The Firebase client files are ignored by Git. Supply them on **each build machine**, including the Mac. Both apps must use the project that issues the sign-in tokens and sends the messages.
- The default API is the production Railway deployment. For a separate test deployment use `--dart-define=INVESTEE_API_BASE_URL=https://your-test-host` with a trusted HTTPS origin and no trailing slash. The Firebase project and server credentials must match that environment. Use a disposable account for deletion checks.
- Do not include APNs private keys, service account credentials or a signing keystore in the app or repository.

| Platform | Current testing identity | Local Firebase configuration |
| --- | --- | --- |
| iOS | `com.example.Investee` in `ios/Flutter/AppConfig.xcconfig` | `ios/Runner/GoogleService-Info.plist` with the exact same bundle ID |
| Android | `com.example.ayre_scanner` in `android/app/build.gradle.kts` | `android/app/google-services.json` with a matching client |

Both IDs are provisional. If either platform already has a published build, confirm its identity and signing history before changing it. Changing an ID creates a separate installation and can leave the previous app and its local data on the device.

## iPhone notifications

1. Open `ios/Runner.xcworkspace` on the Mac. Select the correct signing team for Runner. Confirm that its Apple App ID supports Push Notifications and the provisioning profile includes the capability. The project references the plist once, enables remote notifications and background fetch, and uses `Runner/Runner.entitlements` for Debug, Profile and Release. Leave Firebase delegate swizzling enabled.
2. Check the **signed app** for the [APS environment entitlement](https://developer.apple.com/documentation/bundleresources/entitlements/aps-environment). Development builds use the sandbox. TestFlight and store distribution use production. Confirm that Firebase's [Apple push configuration](https://firebase.google.com/docs/cloud-messaging/flutter/get-started) includes a valid APNs key for the relevant environment and Apple team.
3. Sign in on a physical iPhone, allow notifications and open **Profile → Settings → Notifications**. If access is blocked or quiet, use **Open device settings**. Check banners, Lock Screen, Focus and Scheduled Summary. Return to the app to recheck registration.
4. In a debug build, use **Show Firebase test token** to target this device only in Firebase's test-message dialog. Keep the token private. Use a general notification with a title and body, first with the app in the background and then in the foreground. A background alert should appear through iOS. A foreground message should appear once inside the app. Tap a notification from a cold launch and again with the app already running.
5. Repeat with a properly signed distribution build. Use the token for that specific installation through a trusted testing channel. The debug token viewer is absent from profile and release builds.

| Status or symptom | Next check |
| --- | --- |
| Waiting for Apple push registration | Signed APS entitlement, provisioning, network and APNs connectivity |
| Firebase cannot obtain a messaging token | Matching client configuration and connectivity. On Android also check Google Play services. |
| Server refused registration | Check email verification, the device limit and the configured API. A Firebase test send can still isolate the transport. |
| Registered, but no direct test message | Check the exact installation token, APNs key, Firebase project, OS notification settings and any device restrictions. |
| Direct test succeeds but app alerts fail | Check authorized server diagnostics at `/api/push/status`, including `configured`, device counts and last send errors. A successful registration or accepted send does not confirm delivery. |

Signal alerts depend on the existing subscription gate and the Signal alerts switch. Test general messages separately. For eligible accounts, check a new pick, a revision and an exit. A new pick or revision opens Home and refreshes recommendations. An exit opens Alerts. In-app history records messages received while open or tapped, plus newly detected picks. Dismissing a system notification does not import it. Daily lesson reminders use local scheduling and are a separate check.

## Android APK installation

The previous local release metadata described one unfiltered APK targeting API 36 with a minimum API of 24. Android 17 is above that minimum. This metadata cannot establish what bytes arrived on the other phone. [Android 17 compatibility](https://developer.android.com/about/versions/17/migration) can be checked without changing the target SDK.

1. For direct installation use the complete universal `build/app/outputs/flutter-apk/app-release.apk`. Avoid sending a bundle, a single extracted split or a renamed archive. Download the same file directly to the second phone as a control for the WhatsApp copy.
2. Compare byte counts and SHA-256 digests for the original and the actual received file. If they differ, transfer a fresh copy. On Windows use `Get-FileHash -Algorithm SHA256 -LiteralPath .\app-release.apk` for each file.
3. Check signing with [apksigner](https://developer.android.com/tools/apksigner) and inspect the device and installer result using Android SDK tools. Only use ADB on a trusted computer and an authorized test phone. The last command installs the APK.

```text
apksigner verify --verbose --print-certs app-release.apk
adb shell getprop ro.build.version.sdk
adb shell getprop ro.product.cpu.abilist
adb shell getconf PAGE_SIZE
adb install -r app-release.apk
```

| Installer result | Investigation |
| --- | --- |
| `INSTALL_PARSE_FAILED_*` or `INSTALL_FAILED_INVALID_APK` | Keep the complete error. Recheck the actual archive, manifest, signature and native libraries. |
| `INSTALL_FAILED_NO_MATCHING_ABIS` or `INSTALL_FAILED_MISSING_SPLIT` | Check CPU architectures and use the complete universal APK. |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` or `INSTALL_FAILED_VERSION_DOWNGRADE` | Check the existing signer and version code, including work profiles and secondary users. Preserve any local data before removing an installation. |
| ADB succeeds but opening the file fails | Check the download location, file handler, permitted install source and device management policies. Keep device protections enabled. |

For a 16 KB device, verify both APK alignment and ELF segment alignment for all native libraries using the [Android page size guide](https://developer.android.com/guide/practices/page-sizes). Check notification permission and the **Signals and alerts** channel independently after installation.

## Signing and release checks

- For local sideloads, absence of `android/key.properties` retains debug signing with a Gradle warning. Debug keys can differ between computers. Use the same signer for upgrades. For distribution, configure the [Android signing key](https://developer.android.com/studio/publish/app-signing) with `storeFile`, `storePassword`, `keyAlias` and `keyPassword` in that ignored file. Use an absolute path with forward slashes or a path relative to `android/app`. Set `ORG_GRADLE_PROJECT_requireReleaseSigning=true` in the release environment to forbid the fallback. Verify the resulting certificate against the intended one.
- Confirm final identifiers, increment the build number before uploads, and confirm store products, paywall test controls, legal details, disclosures and privacy declarations before release.
- Check permission denial and recovery, network loss during sign-in, switching accounts, disabling notifications, account deletion, local reminder cancellation, and a server response that withdraws the final pick. Check small screens, keyboard focus, large text and Android back navigation.
- The server must enforce access for every recipient, including exits, and set appropriate message lifetimes. An OS-rendered background notification can be visible before any Dart filter runs. Confirm server-side authorization, token revocation and recent authentication for account deletion separately.
