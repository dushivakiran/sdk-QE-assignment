#!/usr/bin/env bash
# Checks that a platform repo matches the baseline before its tests run. Called by each platform pipeline.
#   check-baseline.sh <android|ios> <path to the platform repo>
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
platform=${1:?platform: android or ios}; repo=${2:?path to the platform repo}
source "$root/compatibility/baseline.env"
fail() { echo "BASELINE CHECK FAILED ($platform): $1"; exit 2; }

case "$platform" in
  android)
    grep -q "VERSION = \"$SDK_VERSION\"" "$repo/src/main/java/com/example/sdk/SecureSdk.java" \
      || fail "sdk-android is not version $SDK_VERSION"
    api=${ANDROID_OS#API }
    grep -Eq "compileSdk = $api\b" "$repo/build.gradle.kts" \
      || fail "sdk-android does not compile against $ANDROID_OS (compileSdk in build.gradle.kts)" ;;
  ios)
    grep -q "version = \"$SDK_VERSION\"" "$repo/Sources/SecureSDK/SecureSDK.swift" \
      || fail "sdk-ios is not version $SDK_VERSION"
    xcrun simctl list runtimes | grep -q "iOS $IOS_OS " || fail "iOS $IOS_OS simulator runtime is not installed" ;;
  *) fail "unknown platform (use android or ios)" ;;
esac
echo "   Baseline ($platform): $RC, SDK $SDK_VERSION, shared modules $SHARED_MODULES"
