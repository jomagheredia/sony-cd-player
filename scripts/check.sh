#!/usr/bin/env bash
# Every check that must pass before a PR. Used by CI and by people.
cd "$(dirname "$0")/.." || exit 1
[ -d node_modules ] || npm ci || exit 1

failed=()
run() { echo "== $1"; "${@:2}" || failed+=("$1"); }
none() { ! grep -rnE "$@"; } # passes when nothing matches

run "format and lint"  npm run lint
run "types"            npm run check
run "OKLCH colors only" none '#([0-9a-fA-F]{3,4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})\b|\b(hsl|rgb)a?\(' src --include=*.svelte --include=*.css
run "deployed build"   npm run build
run "artifact build"   npm run build:artifact

if [ ${#failed[@]} -gt 0 ]; then
  echo; echo "FAILED:"; printf ' - %s\n' "${failed[@]}"; exit 1
fi
echo; echo "All checks passed"
