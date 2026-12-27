#!/usr/bin/env bash
# Appends one platform's passed run to the compatibility matrix. Called by each platform pipeline, only when green.
#   record.sh <android|ios>
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
platform=${1:?platform: android or ios}
source "$root/compatibility/baseline.env"
case "$platform" in
  android) os="$ANDROID_OS" ;;
  ios)     os="iOS $IOS_OS" ;;
  *) echo "unknown platform (use android or ios)"; exit 2 ;;
esac
matrix="$root/compatibility/matrix.csv"
row=("$(date '+%Y-%m-%d %H:%M:%S')" "$RC" "$platform" "$SDK_VERSION" "$SHARED_MODULES" "$APP_VERSION" "$os" passed)
printf '"%s",' "${row[@]}" | sed 's/,$/\n/' >> "$matrix"
echo "   Recorded: $(tail -1 "$matrix")"
