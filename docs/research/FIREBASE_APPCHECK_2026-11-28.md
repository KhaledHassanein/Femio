# Firebase AI Logic + App Check (Play Integrity) on Android: setup checklist and root causes

Scope: official Firebase, Android Developers and Play docs, plus Firebase Android release notes. Items marked **UNCONFIRMED** could not be confirmed from an official page. Items marked **community** come from GitHub or Stack Overflow threads and are not official.

Project under test: Firebase project "femio-app", project number 555709943798, package com.femioapp.femio.

---

## 1. Console steps for App Check + Play Integrity

**1a. Link a Cloud project in Play Console (App integrity page)**
- URL: https://firebase.google.com/docs/app-check/android/play-integrity-provider
- Quote: "You must be an **Owner** of the project you want to link." and "The project you select here must be the same Firebase project as the one in which you register your app."
- Steps: Play Console > your app > Release > **App integrity** > Play Integrity API section > **Link Cloud project**. Being in a group with the Owner role is not enough.
- Verify: On the App integrity page, the linked Cloud project must be the one with number 555709943798 (the Firebase project).

**1b. Enable the Play Integrity API in the Google Cloud project**
- URL: same page as 1a.
- Quote: "Enable the Play Integrity API:"
- Verify: Google Cloud console > APIs & Services > Enabled APIs, project femio-app, shows "Play Integrity API".

**1c. Register the app in App Check with the Play Integrity provider, and add the SHA-256**
- URL: https://firebase.google.com/docs/app-check/android/play-integrity-provider
- Quote: "You'll need to provide the SHA-256 fingerprint of your app's signing certificate." and "You usually need to register all of your project's apps, because once enforcement is enabled, only registered apps can access backend resources."
- Where: Firebase console > Security > App Check > **Apps** tab > the Android app > Play Integrity > SHA-256.
- Upload key or app signing key: the Firebase page does not say which one (**UNCONFIRMED** from Firebase). The Android docs say: "**App signing key:** The key that is used to sign APKs that are installed on a user's device." and "**Upload key:** The key you use to sign the app bundle or APK before you upload it for app signing with Google Play." (https://developer.android.com/studio/publish/app-signing). Apps installed from a Play track, including internal testing, are signed with the app signing key. So the app signing key SHA-256 is the one that must match the installed build. Registering the upload key as well is harmless. The SHA-256 values are on Release > Setup > App signing in Play Console (same page, quote: "The MD5, SHA-1 and SHA-256 fingerprints of the upload and app signing certificates can be found on the app signing page of the Play Console.")
- Verify: Play Console App signing SHA-256 (app signing certificate) equals the SHA-256 listed under App Check > Apps > Play Integrity.

**1d. Token TTL**
- URL: https://firebase.google.com/docs/app-check/android/play-integrity-provider
- Quote: "You can set the TTL to any value between 30 minutes and 7 days." and "The default TTL of 1 hour is reasonable for most apps."
- Verify: App Check > Apps > app settings shows the TTL. Default is 1 hour.

**1e. Verdict settings**
- URL: same page.
- Quote: "By default, App Check does not explicitly check the device integrity verdict." and PLAY_RECOGNIZED: "Apps not published on Google Play are not eligible to receive this label." LICENSED is not required by default.
- Basic/Device/Strong integrity can be required in App Check, but the Basic and Strong labels must first be enabled in Play Console (same page).
- Verify: Play Console > App integrity > Play Integrity API > Settings (the "Responses" tab). Check that the device integrity decisions are set to what App Check expects.

**1f. Dependency**
- URL: same page.
- With BoM: `implementation(platform("com.google.firebase:firebase-bom:35.2.0"))` and `implementation("com.google.firebase:firebase-appcheck-playintegrity")`
- Without BoM: `implementation("com.google.firebase:firebase-appcheck-playintegrity:20.1.0")`
- Release note: App Check Play Integrity 20.1.0 (Nov 11, 2026) is only "Updated to keep App Check SDK versions aligned." It is not a fix for this error. (https://firebase.google.com/support/release-notes/android)

**1g. Initialisation**
- URL: https://firebase.google.com/docs/app-check/android/play-integrity-provider
- Quote (Kotlin): `Firebase.appCheck.installAppCheckProviderFactory(PlayIntegrityAppCheckProviderFactory.getInstance())`, called right after `Firebase.initialize(context = this)`. The docs say this must run "before any other Firebase SDK calls".
- The official snippets use the default app only (see item 3).

---

## 2. Firebase AI Logic requirements with App Check

**2a. App Check is enforced automatically for AI Logic since 2 Nov 2026**
- URL: https://firebase.google.com/docs/ai-logic/production-checklist
- Quote: "On November 2, 2026, Firebase automatically enforced Firebase App Check for Firebase AI Logic in all projects."
- URL: https://firebase.google.com/docs/ai-logic/get-started (Android tab)
- Quote: "Firebase automatically enforces Firebase App Check for Firebase AI Logic" and "If it says Unenforced, then follow the instructions to enforce App Check yourself."
- Enforcement rule: https://firebase.google.com/docs/app-check/enable-enforcement
- Quote: "Once you enable enforcement for a product, all *unverified* requests to that product will be rejected."
- Verify: Security > App Check > APIs tab > Firebase AI Logic shows "Enforced". The per-request counts are on the same tab.

**2b. Console categories for AI Logic requests**
- URL: https://firebase.google.com/docs/app-check/monitor-metrics
- Categories: "Verified" (valid token), "Outdated client" (missing token), "Unknown origin" (missing token, not from the Firebase SDK), "Invalid" (invalid token, "from emulated environments" or impersonation), "Reused token".
- Verify: a spike in "Invalid" or "Outdated client" on the APIs tab, with enforcement on, means requests reach the backend without a valid token.

**2c. Limited-use tokens and replay protection (beta)**
- URL: https://firebase.google.com/docs/app-check/android/custom-resource
- Quote: "wrap the request in a call to getLimitedUseAppCheckToken() instead of getAppCheckToken()" (for endpoints with replay protection enabled).
- URL: https://firebase.google.com/docs/ai-logic/production-checklist
- Quote: "Enforce Firebase App Check with limited-use tokens"; replay protection makes "tokens are *one-time-use only*".
- URL: https://firebase.google.com/docs/app-check/enable-enforcement
- Quote: "For standard Google services, replay protection is currently only available for Firebase AI Logic." Replay protection can be set to "Unenforced (monitoring only)" or "Enforced".
- Note: the REST exchange has a `limitedUse` flag, default false (https://firebase.google.com/docs/reference/appcheck/rest/v1beta/projects.apps/exchangePlayIntegrityToken).
- **UNCONFIRMED**: whether the AI Logic SDK uses limited-use tokens automatically when replay protection is enforced. If replay protection is enforced and the SDK sends a normal token, that may cause rejections. Check whether "Replay protection" is set to "Enforced" or "Unenforced (monitoring only)" on the App Check APIs tab.

**2d. API key restrictions**
- URL: https://firebase.google.com/docs/ai-logic/production-checklist
- Quote: "Ensure that Firebase AI Logic API (`firebasevertexai.googleapis.com`) is in the allowlist." and for Android: "package name and SHA-1 fingerprint (Android)".
- URL: https://firebase.google.com/docs/projects/api-keys
- Quote: "API keys for Firebase services only identify your Firebase project and app to those services."
- Note: the page says Android keys can be restricted by package name and SHA-1, but a restriction mismatch shows as an API-key error, not as "App Check token is invalid". Still, check the key (Google Cloud > APIs & Services > Credentials) lists firebasevertexai.googleapis.com and the correct package and SHA-1.
- **UNCONFIRMED**: whether the Generative Language API must be enabled. The Firebase page names only the Firebase AI Logic API (firebasevertexai.googleapis.com) and says to check the allowlist. The page does not say to enable "Generative Language API".

**2e. Other production checklist items** (https://firebase.google.com/docs/ai-logic/production-checklist)
- "Set up AI monitoring in the Firebase console" (request counts, latency, token usage, error rates).
- "Set rate limits per user" (default 100 RPM). Quotas in Google Cloud console.
- "Avoid surprise bills with alerts and spend caps" if on the Blaze plan.
- App Check platform support: "Android (Play Integrity or reCAPTCHA Enterprise)".

---

## 3. Named FirebaseApp (not DEFAULT), Play Integrity, and the request type

**3a. Named apps: no official statement either way (UNCONFIRMED)**
- The official Play Integrity snippets call `Firebase.initialize`, `Firebase.appCheck` and `FirebaseApp.initializeApp(this)`. They all use the default app. No page mentions a named app for App Check or AI Logic.
- The debug-provider page does show a named app in test code: `FirebaseApp.getInstance("nonDefaultApp")` with the debug provider (https://firebase.google.com/docs/app-check/android/debug-provider). So named apps are used in Firebase's own test code, but that page does not say how the named app's App Check instance should be used in production.
- Practical implication: the App Check provider factory must be installed on the same FirebaseApp instance that `Firebase.ai(app, ...)` uses. Verify in code that both use the same named app object.

**3b. applicationId value (UNCONFIRMED from fetched docs)**
- The Firebase docs fetched here did not show `FirebaseOptions.Builder` fields. In Firebase's Android config, `setApplicationId()` expects the Firebase App ID (format `1:555709943798:android:...`, from google-services.json `mobilesdk_app_id`), not the package name. Check this against google-services.json.

**3c. gcmSenderId / project number**
- The Play Integrity doc does not mention gcmSenderId or a project number in code. **UNCONFIRMED** whether App Check needs it.
- The Standard API doc says: "Your app calls the integrity token provider with your Google Cloud project number." (https://developer.android.com/google/play/integrity/standard). That is the Play Integrity side, not Firebase.
- Community log evidence (not official): an App Check failure log shows `requestIntegrityToken(IntegrityTokenRequest{nonce=..., cloudProjectNumber=<project number>, ...})` (https://stackoverflow.com/questions/78171576/firebase-appcheck-error-403-app-attestation-failed). This suggests the SDK passes a cloud project number from the Firebase project, but that is not confirmed officially.

**3d. Standard vs classic Play Integrity request in firebase-appcheck-playintegrity 20.x**
- **UNCONFIRMED**: which request type the SDK uses. No official page names it. The Play Integrity docs list two types: standard requests return StandardIntegrityErrorCode, classic requests return IntegrityErrorCode (https://developer.android.com/google/play/integrity/error-codes).
- Not fetchable: firebase-android-sdk source (raw.githubusercontent.com returned 404 for the appcheck source path I tried).

**3e. Known issues found**
- firebase-android-sdk #7110, open since July 2025 (https://github.com/firebase/firebase-android-sdk/issues/7110). Symptom: "code: 403 body: App attestation failed." on certified devices, with "Too many attempts" reported after retries. No fix. Maintainer labelled "api: app-check". This is a device-side problem, not a named-app problem. It is relevant because it shows the same 403-then-throttle cascade.
- No GitHub issue found linking a named FirebaseApp to Play Integrity failure.

---

## 4. "Too many attempts" in the App Check Android SDK

- **UNCONFIRMED**: the class that throws it, the backoff rule and its duration. I could not fetch the firebase-android-sdk source (404 and 401 on the GitHub URLs tried).
- Official docs do not define it. The debug-provider, enforcement and Play Integrity pages do not mention it.
- Community evidence (not official):
  - FlutterFire #17288: "[firebase_app_check/unknown] ... Too many attempts. Underlying error ... HTTP status code: 403 ... App attestation failed." (https://github.com/firebase/flutterfire/issues/17288)
  - Stack Overflow 78171576: the same two errors, "FirebaseException: Error returned from API. code: 403 body: App attestation failed" followed by "FirebaseException: Too many attempts". The poster fixed it in Play Console > App Integrity > Settings > Responses by setting "Meets basic device integrity" to true (https://stackoverflow.com/questions/78171576/firebase-appcheck-error-403-app-attestation-failed). This is one person's experience, not a documented fix.
- Interpretation (inference): "Too many attempts" follows repeated failed attestation attempts. Forcing `getAppCheckToken(true)` during the lockout cannot succeed. Fix the first 403 and let the lockout expire.
- How to see the original error: filter logcat for `AppCheck`, `PlayCore` / `IntegrityService` and `DebugAppCheckProvider` (debug builds). The first failure in the log is the root cause. Do not read the later "Too many attempts" entries as the cause.
- Duration: **UNCONFIRMED**.

---

## 5. Play Integrity error codes

From https://developer.android.com/google/play/integrity/error-codes. Quotes are from the page.

| Code | Name | Meaning for this setup |
|---|---|---|
| -1 | API_NOT_AVAILABLE | "The Play Store version installed on the device might be old and the Integrity API not available. Another possibility is that Integrity API is not enabled in Google Play Console." Check Play Console and the Play Store version. Do not retry automatically. |
| -2 | PLAY_STORE_NOT_FOUND | Play Store missing on device. |
| -3 | NETWORK_ERROR | Retry with backoff. |
| -5 | APP_NOT_INSTALLED | "The calling app is not installed. Something is wrong (possibly an attack)." "Non-actionable. Treat the outcome as if the client has failed all integrity checks." |
| -6 | PLAY_SERVICES_NOT_FOUND | Play services missing or outdated. |
| -7 | APP_UID_MISMATCH | "Non-actionable." |
| -8 | TOO_MANY_REQUESTS | Quota or throttle. "Retry with an exponential backoff." |
| -9 | CANNOT_BIND_TO_SERVICE | Old Play Store. |
| -12 | GOOGLE_SERVER_UNAVAILABLE | "Unknown internal Google server error." Retry with backoff. |
| -14 / -15 | PLAY_STORE / PLAY_SERVICES_VERSION_OUTDATED | Update the component. |
| -16 | CLOUD_PROJECT_NUMBER_IS_INVALID | "The provided cloud project number is invalid." Fix: "Use the Cloud project number for the Cloud project for which you enabled Play Integrity API." |
| -18 (standard) / -17 (classic) | CLIENT_TRANSIENT_ERROR | Retry. |
| -19 | INTEGRITY_TOKEN_PROVIDER_INVALID | Standard API only. Request a new token provider. |
| -100 | INTERNAL_ERROR | Retry; report if it persists. |

- These codes are the Play client's errors. Your app sees the Firebase error "App Check token is invalid" from the AI Logic backend, and the App Check exchange error "403 App attestation failed" in logcat. So a Play code (-16, -1 or -5) only appears if the client-side Play call itself fails. Check logcat for these codes.
- Internal-test install: **UNCONFIRMED** from official docs that an internal-test install passes app recognition. The docs say APP_NOT_INSTALLED means the app is "not installed" and does not discuss test tracks. Community (not official): "if your app is already on Play console you can use the testing tracks and download the app from the Play store because they sign your app" (Stack Overflow 78171576). This matches the app-signing page, so the internal-test build should carry the app signing key certificate. That is why 1c matters.

---

## 6. Hybrid on-device inference (Gemini Nano via AICore)

- **Status**: Experimental. Quote: "Using the Firebase AI Logic SDK to build hybrid experiences is an Experimental feature" and it is "not subject to any SLA or deprecation policy." (https://firebase.google.com/docs/ai-logic/hybrid/android/configuration-options). The Prompt API from ML Kit is beta: "the Prompt API from ML Kit, which is in beta and only available on specific devices." (https://firebase.google.com/docs/ai-logic/hybrid/android/get-started)
- **Requirements** (https://firebase.google.com/docs/ai-logic/hybrid/android/get-started):
  - "Android apps using Firebase AI Logic SDK v17.10.0+ (BoM v34.10.0+)" on specific devices (ML Kit device list linked from the page).
  - `firebase-ai-ondevice` requires minimum API level 26. `firebase-ai` requires 24.
  - AICore: "an Android system service" that "manages for you which model and version is downloaded."
  - The SDK does not automatically start the model download when a model is unavailable.
- **Dependencies** (from the get-started page): `firebase-ai:18.2.0`, `firebase-ai-ondevice:16.0.0-beta08`, `firebase-appcheck-debug:20.1.0`. The on-device SDK is "not yet included in the Firebase Android BoM."
- **Modes** (https://firebase.google.com/docs/ai-logic/hybrid/android/configuration-options):
  - PREFER_ON_DEVICE: on-device if available; otherwise log an error and fall back to cloud.
  - ONLY_ON_DEVICE: on-device or throw.
  - PREFER_IN_CLOUD: cloud if online and available; if offline, on-device; else throw.
  - ONLY_IN_CLOUD: cloud or throw.
- **App Check for on-device**: **UNCONFIRMED**. The get-started page says App Check protects "the Gemini API when it's directly accessed from your app", which covers cloud calls. It does not say whether on-device calls need App Check.
- **Set-up items easy to miss**: "review the list of not-yet-supported features" before implementing; AICore model category; `modelOption` defaults to AICore's stable model if omitted; the `enableThinking` option (release 18.1.0).

---

## 7. Other official checklist items commonly missed

- Production checklist (https://firebase.google.com/docs/ai-logic/production-checklist): App Check with limited-use tokens (replay protection) is recommended; API key restrictions; AI monitoring; per-user rate limits; budget alerts on Blaze.
- Get-started (Android): "Firebase automatically enforces Firebase App Check for Firebase AI Logic." Check the APIs tab for "Unenforced".
- Android SDK release notes (https://firebase.google.com/support/release-notes/android), Nov 11, 2026: AI Logic 18.2.0 (on-device function calling and multiple text/image parts); google-services 4.6.0 "Added automatic injection of App Check debug tokens from firebase-appcheck.json". No release in the fetched notes changes Play Integrity behaviour.
- Play Integrity: retry only transient codes; for non-transient codes do not retry (https://developer.android.com/google/play/integrity/error-codes).

---

## 8. Five most likely root causes, ranked

1. **Wrong signing certificate registered (most likely).** The Play-installed build is signed with the Play app signing key. If App Check's Play Integrity entry holds only the upload key or a local debug key SHA-256, attestation fails with 403 "App attestation failed", and repeated tries produce "Too many attempts".
   - Confirm: Play Console > Release > Setup > App signing: copy the **app signing key certificate** SHA-256. Compare with Firebase console > Security > App Check > Apps > Play Integrity. Also check the logcat 403 body.

2. **Play Integrity API not enabled, or the Cloud project not linked to the same Firebase project.** Symptoms: Play -16 (CLOUD_PROJECT_NUMBER_IS_INVALID) or -1 (API_NOT_AVAILABLE) in logcat.
   - Confirm: Play Console > App integrity shows "Link Cloud project" done for project 555709943798. Google Cloud > APIs & Services > Enabled APIs lists "Play Integrity API". Only Owners can link.

3. **Named FirebaseApp wiring.** App Check's provider factory is installed on one FirebaseApp instance and `Firebase.ai(app, ...)` uses another. Or `setApplicationId()` holds the package name instead of the Firebase App ID. Either way the AI request is sent with no valid token.
   - Confirm: log `System.identityHashCode(app)` in both places; check that `installAppCheckProviderFactory` is called before the first Firebase call on that app; compare `setApplicationId` with `mobilesdk_app_id` in google-services.json. (UNCONFIRMED against official docs; check in code.)

4. **Device integrity verdict fails on the test device.** Play returns a verdict the App Check exchange rejects, so attestation returns 403 "App attestation failed" on some devices (firebase-android-sdk #7110, community reports of the same 403). The Play Console verdict settings may be too strict.
   - Confirm: try a certified, non-rooted device with Play Store and Play services up to date. Check Play Console > App integrity > Settings > Responses and what device-integrity labels App Check requires (section 1e). Test with a second device.

5. **Enforcement and token type mismatch.** AI Logic enforcement has been automatic since 2 Nov 2026, so any unverified request is rejected. If replay protection is enforced and the SDK sends a normal token (or an endpoint expects a limited-use token), requests fail with "invalid".
   - Confirm: Security > App Check > APIs tab for Firebase AI Logic: check the counts for "Invalid", "Outdated client", "Reused token", and whether replay protection is "Enforced" or "Unenforced (monitoring only)".

Note on "Too many attempts": it is the lockout that follows repeated failures, not an independent cause (section 4). Fix the first 403 and wait for the lockout to clear. Forcing `getAppCheckToken(true)` during the lockout will keep failing.
