# Gift Capsules: HTTPS and Android App Links

Firebase CLI confirmed project and default Hosting site `memorydrop-abc69`,
with host `memorydrop-abc69.web.app`. The site is published. The live
`/.well-known/assetlinks.json` returns HTTP 200 and JSON; `/gift/claim/test`
returns HTTP 200 with `Cache-Control: no-store` and `Referrer-Policy:
no-referrer`. Android 15 on the Vivo reports the domain as verified for
`com.gulsezim.memorydrop`. `giftHttpsLinksVerified` is now `true`, so the
Share screen offers HTTPS actions whenever the existing Gift Capsules feature
is available. The production feature flag remains off.

## Published Hosting scope

The FlutterFire project ID in `firebase.json` is `memorydrop-abc69`. This was
confirmed against Firebase CLI, which listed one site of type `DEFAULT_SITE`:

```powershell
firebase hosting:sites:list --project memorydrop-abc69
```

The `hosting.site` property pins the deployment to `memorydrop-abc69`.
`hosting.public` contains exactly two files: `gift_claim.html` and
`.well-known/assetlinks.json`. No further Hosting deployment is needed for
this local integration. If either file changes later, publish only after a
separate review; Firebase Hosting deploy replaces the selected site's version.

`firebase.json` serves `hosting/gift_claim.html` for `/gift/claim/**` and serves
`hosting/.well-known/assetlinks.json` as an exact static file. The fallback
page has RU/EN text, Light/Dark colors, no external scripts or analytics, and
does not claim the invitation. It does not restore a token after installation.
No installation link is offered until a trusted app distribution URL exists.

The local Hosting Emulator verifies the rewrite and static assetlinks path.
The live HTTPS responses were checked separately, since the local emulator
does not reliably emit configured custom headers.

## Signing certificates

The checked Android `applicationId` and namespace are both
`com.gulsezim.memorydrop`. `apksigner verify --print-certs` on the existing
debug and release APKs matched the current Gradle `signingReport`:

| Build | SHA-256 |
| --- | --- |
| Local debug APK | `D5:F2:BF:79:97:AE:7D:D9:15:3C:18:85:04:A9:77:1E:AC:D7:40:3E:6D:FB:DA:09:87:4D:36:3E:79:1F:6D:C5` |
| Locally signed release APK | `14:34:58:AB:0D:3B:96:0B:3D:47:37:A4:AC:32:9E:D7:7E:B8:A0:95:04:56:43:0C:0F:75:85:BE:FB:A5:44:7B` |

These two fingerprints are in `hosting/.well-known/assetlinks.json`. If Google
Play App Signing is used, its **app signing certificate** may be different.
Get that fingerprint in Play Console → App integrity and add it before using a
Play-distributed build. Recheck the certificate of the exact APK you install:

```powershell
& 'C:\Users\Admin\AppData\Local\Android\Sdk\build-tools\36.0.0\apksigner.bat' verify --print-certs 'build\app\outputs\flutter-apk\app-release.apk'
```

This command reads the APK and needs no keystore password. Never commit the
keystore or `android/key.properties`.

## Android route and local test build

The existing `MainActivity` in the main Android manifest has this filter,
scoped to the verified host and claim path:

```xml
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="https"
          android:host="memorydrop-abc69.web.app"
          android:pathPrefix="/gift/claim/" />
</intent-filter>
```

`GiftShareService` now receives the real URI from `GiftHttpsLinks` when the
Share screen is available. The same 32-character token works as a manual
code. GoRouter already handles `/gift/claim/:token` and preserves it across
Login/Register; receiving the link never claims the token automatically.

The production Gift Capsules feature remains disabled. For a safe device test,
the debug-only `GIFT_CAPSULES_EMULATOR=true` build uses a **named Firebase app**
with project ID `demo-memory-drop`, local Auth/Firestore endpoints, and no
Firestore persistence. It does not use the production Auth/Firestore providers.
Run the local emulators in one PowerShell window:

```powershell
$env:PATH = 'D:\Android Studio\jbr\bin;' + $env:PATH
firebase emulators:start --only auth,firestore --project demo-memory-drop --config firebase.rules-test.json
```

On the USB-connected Vivo, forward both ports and run the debug build from a
second PowerShell window:

```powershell
adb reverse tcp:9099 tcp:9099
adb reverse tcp:8089 tcp:8089
flutter run -d 10AD3N1G6B0013C --debug --dart-define=GIFT_CAPSULES_EMULATOR=true --dart-define=GIFT_EMULATOR_HOST=127.0.0.1
```

`127.0.0.1` is the phone side of `adb reverse`, not the PC's network address.
The local Firebase connections set `automaticHostMapping: false` so FlutterFire
does not replace this address with the Android emulator-only `10.0.2.2`.
The debug flag is ignored in release mode; release never selects these local
endpoints. USB disconnection breaks the local backend and should produce a
retryable error, not a production fallback.

Check the domain and a disposable test URL on the phone:

```powershell
adb shell pm verify-app-links --re-verify com.gulsezim.memorydrop
adb shell pm get-app-links com.gulsezim.memorydrop
adb shell am start -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d 'https://memorydrop-abc69.web.app/gift/claim/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
```

The placeholder URL tests Android-to-GoRouter routing and should show Login
when signed out, then a safe invalid invitation error after sign-in. For a
valid invitation, create it in the local app and open the actual shared URL.
Do not put real invitation tokens in terminal history or logs.

## Two-account acceptance scenario

The four Gift Capsules entries in My Drops appear only when the explicit
`GIFT_CAPSULES_EMULATOR=true` debug flag is supplied. The normal debug build
keeps them hidden, as does every release build. In a personal memory's `⋯`
menu, **Close/Open memory** changes its owner-visible `locked` state; this is
an interface privacy control, not cryptographic protection or a date/location
gate. **Share as a capsule** opens the existing gift form with a copy of the
title and available text. A closed memory must be explicitly opened first.
No invitation is sent from that menu. Device-local photos stay on the source
device and are not part of the gift capsule.

For a Vivo test, keep the Auth/Firestore Emulator window running, reconnect USB
debugging if necessary, and re-run both `adb reverse` commands after every USB
reconnection. The `flutter run` command above is the exact opt-in launch; it
uses the local demo Firebase app and leaves production Gift Capsules disabled.

1. Register local test account A, create and seal a capsule with a future date,
   and create one link invitation. Copy/share the HTTPS URL shown by the app.
2. Sign out A. Register local test account B, open that URL, inspect the sender
   and preview title, and explicitly confirm receipt. The link is consumed once.
3. B sees the capsule in Received. The message remains unavailable before the
   opening date. After the date, a fresh server access check permits the read.
4. Reopening the same URL as another account reports it as used. A separate
   revoked or expired token reports the corresponding safe error.

The Auth/Firestore integration tests automate the account, one-time claim,
revocation, expiry, race, and date-gate checks. Manual device testing verifies
that Android delivers the HTTPS link to the app and that the UI follows the
same flow.

The URL token is a bearer secret. It can appear in browser history, server
access logs, message previews, and shell history. The fallback page cannot
prevent all such copies. The first signed-in person with a valid unaddressed
token can claim it. No short-code rate limiting is provided by this client.
