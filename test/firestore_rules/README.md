# Firestore Rules tests

These tests use only the local Firestore emulator and fake `demo-memory-drop`
UIDs. They do not connect to the production Firebase project.

From the repository root, install the isolated test dependencies once:

```powershell
npm --prefix test/firestore_rules install
```

Run the emulator and tests together:

```powershell
firebase emulators:exec --only firestore --project demo-memory-drop --config firebase.rules-test.json "npm --prefix test/firestore_rules test"
```

On Windows, Firebase CLI needs Java 21 on `PATH`. The test suite refuses to run
unless `FIRESTORE_EMULATOR_HOST` points to `127.0.0.1:8089`.

## Flutter Gift Capsules on Android Emulator

Start a local Android Emulator, then run the real repository integration test
against **both** local Firebase emulators:

```powershell
firebase emulators:exec --only auth,firestore --project demo-memory-drop --config firebase.rules-test.json "flutter test integration_test/gift_repository_emulator_test.dart -d emulator-5554"
```

To try the UI locally, start the emulators in one terminal:

```powershell
firebase emulators:start --only auth,firestore --project demo-memory-drop --config firebase.rules-test.json
```

Then run the debug app on the Android Emulator in another terminal:

```powershell
flutter run -d emulator-5554 --dart-define=GIFT_CAPSULES_EMULATOR=true
```

The opt-in flag directs Auth and Firestore to the local emulators before the UI
starts. Gift Capsules remain available in normal builds and use production
Firebase by default. Release builds always ignore the emulator flag. Android
debug builds alone allow local cleartext HTTP for the emulators.
