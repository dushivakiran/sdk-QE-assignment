#!/usr/bin/env bash
# Demo stand-in for the CI pipelines. In real life:
#   sdk-tests CI        runs scripts/check-features.sh on every PR
#   each platform CI    runs check-baseline.sh, its native tests, then record.sh if green
# No platform waits for the other.
#   ./run-tests.sh            Android, then iOS
#   ./run-tests.sh android    Android only
#   ./run-tests.sh ios        iOS only
set -uo pipefail
cd "$(dirname "$0")"
scripts=sdk-tests/scripts
platforms=${1:-all}
[[ "$platforms" == all ]] && platforms="android ios"

echo "== sdk-tests CI"
$scripts/check-features.sh || { echo "RESULT: not run, nothing recorded"; exit 2; }

android_tests() {
  # Gradle needs Java 17+. Use Android Studio's bundled JDK if the current one is older.
  local jdk="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
  local major=$("${JAVA_HOME:-/usr}/bin/java" -version 2>&1 | awk -F'"' '/version/ {split($2, v, "."); print (v[1] == "1") ? v[2] : v[1]}')
  if [[ "${major:-0}" -lt 17 && -d "$jdk" ]]; then export JAVA_HOME="$jdk"; fi
  (cd sdk-android && ./gradlew --console=plain testDebugUnitTest --rerun)
}

ios_tests() {
  source sdk-tests/compatibility/baseline.env
  (cd sdk-ios && xcodebuild test -quiet -scheme sdk-ios \
    -destination "platform=iOS Simulator,name=$IOS_SIMULATOR,OS=$IOS_OS")
}

status=0
for p in $platforms; do
  [[ "$p" == android || "$p" == ios ]] || { echo "Unknown platform: $p (use android, ios or all)"; exit 2; }
  echo
  echo "== sdk-$p CI"
  if $scripts/check-baseline.sh "$p" "sdk-$p" && "${p}_tests" && $scripts/record.sh "$p"; then
    echo "RESULT $p: passed, recorded"
  else
    echo "RESULT $p: failed or not run, nothing recorded"; status=1
  fi
done
exit $status
