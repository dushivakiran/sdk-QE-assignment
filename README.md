# SDK automation example

One shared scenario, written once in Gherkin, runs natively against the Android SDK and the iOS SDK.

**Authorship:** files marked `# @skD` were written by me, some refined with AI; all other files were generated with AI and
reviewed by me. `sdk-tests/compatibility/matrix.csv` can't hold a comment: its format is mine, its rows are written by the scripts.

For the demo, three repos live in one folder. In real life each is its own repo: `sdk-android` gets
`sdk-tests` as a Maven jar and `sdk-ios` as a Swift package; here both point at the sibling folder instead.

| Folder | Real-life repo | Holds | Consumed as |
|---|---|---|---|
| `sdk-tests/` | test specs (not shipped) | feature files, levels, boundaries, compatibility matrix, CI scripts | jar (Android), Swift package (iOS) |
| `sdk-android/` | Android SDK (shipped) | SDK code + step definitions (Java, Cucumber) | — |
| `sdk-ios/` | iOS SDK (shipped) | SDK code + step definitions (Swift, XCTest) | — |
| `assignment/` | — | presentation: my draft and the final version (the assignment sheet is intentionally not included) | — |

## The scenario

`sdk-tests/features/L3/activation_key_generation.feature`: activating the SDK generates the device key
through secure storage. It runs at **L3**: the Activation and Secure storage modules are real, and the platform
key store (Android Keystore / iOS Keychain) is replaced by an in-memory one with real keys. The real key
stores are covered at L4 on devices.

## Run it

```bash
./run-tests.sh            # Android, then iOS; each records its own row if green
./run-tests.sh android    # or: ./run-tests.sh ios
```

Needs Xcode and the Android SDK. Gradle needs Java 17+; the script uses Android Studio's bundled JDK if the
default Java is older.

Per platform:

```bash
cd sdk-android && ./gradlew testDebugUnitTest             # Android, on the JVM
cd sdk-ios && swift test                                  # iOS, on the Mac
cd sdk-ios && xcodebuild test -scheme sdk-ios \
  -destination 'platform=iOS Simulator,name=iPhone 16'   # iOS, on the simulator
```

## Compatibility record

Compatibility is recorded per platform run, not per test. No platform waits for the other: Android and iOS can
run alone, back to back or in parallel.

1. **Baseline before the run:** `sdk-tests/compatibility/baseline.env` sets the RC, SDK version, pinned shared
   modules, app version and OS versions under test. A platform is not run if its SDK code doesn't match the
   baseline version (or, for iOS, the simulator runtime isn't installed).
2. **Run** one platform.
3. **Record only if green:** that platform appends one row (time, RC, platform, baselined versions, OS) to
   `sdk-tests/compatibility/matrix.csv`. A failed run records nothing.

An RC is compatible on both platforms when the matrix has a passed row for each.

`run-tests.sh` is a demo stand-in for the pipelines. The steps it calls live in `sdk-tests/scripts/`:
`check-features.sh` (sdk-tests CI), then per platform `check-baseline.sh`, the native tests, and `record.sh` if green.

In CI, each platform repo's pipeline records its own row: through a pull request by a service account, or
attached to the release ticket and added when the test repo is versioned for the release.
