#!/usr/bin/env bash
# Checks the shared feature files before any platform uses them. Real life: sdk-tests' own CI, on every PR.
#   check-features.sh
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
fail() { echo "FEATURE CHECK FAILED: $1"; exit 2; }

# Parity: every shared scenario must be tagged for both platforms.
for f in "$root"/features/*/*.feature; do
  tags=$(grep -m1 '^@' "$f")
  [[ "$tags" == *@android* && "$tags" == *@ios* ]] || fail "${f#$root/} is not tagged for both @android and @ios"
done
echo "   Parity: every feature is tagged for Android and iOS"

# Boundaries: every @B tag must exist in boundaries.yml, and be listed there for the feature's level.
for f in "$root"/features/*/*.feature; do
  tags=$(grep -m1 '^@' "$f")
  level=$(grep -o '@L[0-9]' <<<"$tags" | head -1 | tr -d @)
  for b in $(grep -o '@B[0-9]*' <<<"$tags" | tr -d @); do
    levels=$(awk -v id="$b" '$0 ~ "id: " id "$" {found=1; next} found && /levels:/ {print; exit}' "$root/boundaries.yml")
    [[ -n "$levels" ]] || fail "${f#$root/}: @$b is not in boundaries.yml"
    [[ "$levels" == *"$level"* ]] || fail "${f#$root/}: @$b is not tested at $level in boundaries.yml"
  done
done
echo "   Boundaries: every boundary tag is in boundaries.yml at the right level"
