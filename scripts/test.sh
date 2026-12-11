#!/usr/bin/env bash
# Runs the test layers of docs/spec.md §7.
#
#   scripts/test.sh               unit and API tests of both apps, then the automated run
#   scripts/test.sh unit          backend PHPUnit; Flutter analyze and test
#   scripts/test.sh e2e [device]  the whole app against a fresh API (device: macos by default)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
E2E_PORT="${E2E_PORT:-8001}"
E2E_DB="$ROOT/backend/database/e2e.sqlite"

unit() {
  echo "▶ Backend: unit (logic) and API tests"
  (cd "$ROOT/backend" && php artisan test)
  echo "▶ Flutter: analyze, then unit (logic and API) and widget tests"
  (cd "$ROOT/frontend" && flutter analyze && flutter test)
}

# `serve` runs PHP's built-in server as a child: stop both, even if one already quit.
stop_e2e_api() {
  kill "$E2E_SERVER" 2>/dev/null || true
  pkill -f "127.0.0.1:$E2E_PORT" 2>/dev/null || true
  rm -f "$E2E_DB"
}

e2e() {
  local device="${1:-macos}"
  local api="http://127.0.0.1:$E2E_PORT"

  # Its own SQLite file, rebuilt every run, so the development database is never touched.
  # The array cache empties with every request: rate limits (tested by the API tests)
  # never carry over from an earlier run.
  export DB_CONNECTION=sqlite DB_DATABASE="$E2E_DB" CACHE_STORE=array
  rm -f "$E2E_DB" && touch "$E2E_DB"
  echo "▶ Automated: fresh database at backend/database/e2e.sqlite"
  (cd "$ROOT/backend" && php artisan migrate:fresh --seed --force --no-interaction >/dev/null)

  # --no-reload: otherwise `serve` drops the variables above and reads .env instead.
  (cd "$ROOT/backend" && exec php artisan serve --port="$E2E_PORT" --no-reload >/dev/null 2>&1) &
  E2E_SERVER=$!
  trap stop_e2e_api EXIT

  for _ in $(seq 50); do
    curl -s -o /dev/null "$api/api/auth/me" && break
    sleep 0.2
  done

  echo "▶ Automated: the app on $device against $api"
  (cd "$ROOT/frontend" && flutter test integration_test -d "$device" \
    --dart-define=API_BASE_URL="$api/api")
}

case "${1:-all}" in
  unit) unit ;;
  e2e) e2e "${2:-}" ;;
  all) unit && e2e ;;
  *) echo "Usage: scripts/test.sh [unit | e2e [device] | all]" >&2; exit 64 ;;
esac
