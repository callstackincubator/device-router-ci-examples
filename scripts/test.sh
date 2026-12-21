#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
  android)
    command -v adb >/dev/null || { echo 'Add Android platform-tools to PATH before booking' >&2; exit 1; }
    app=build/Smoke.apk
    ;;
  ios)
    unzip -qo build/Smoke.app.zip -d build
    app=build/Smoke.app
    test -x "$app/Smoke"
    ;;
  *) echo 'Usage: ./scripts/test.sh android|ios' >&2; exit 2 ;;
esac
test -e "$app"
: "${AGENT_DEVICE_CLOUD_API_KEY:?Provide a dedicated DeviceRouter CI key}"
cli=./node_modules/.bin/agent-device
session="smoke-$1-$(node -p "require('node:crypto').randomUUID()")"
device() { "$cli" "$@" --session "$session"; }

opened=false
cleanup() {
  result=$?
  set +e
  if [[ $result != 0 && $opened == true ]]; then
    mkdir -p artifacts
    timeout 15s "$cli" screenshot artifacts/failure.png --session "$session"
    timeout 15s "$cli" snapshot --session "$session" >artifacts/snapshot.txt
  fi
  echo "Disconnecting $session"
  device disconnect || result=1
  exit "$result"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

echo "Connecting $session"
# Keep the connection details (including any viewer link) out of public logs.
device connect cloud --platform "$1" --max-minutes 5 --max-usd 0.50 --no-login >/dev/null
device install "$app"
device open dev.example.smoke
opened=true
device wait text Continue 15000
device find Continue click
device wait text Success 10000
echo "Passed on $1"
