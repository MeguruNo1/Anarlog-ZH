#!/bin/bash
# Exercise first launch and migrations in a disposable profile.
set -eu
binary=stage/Anarlog.app/Contents/MacOS/Anarlog
profile="$(mktemp -d)"
"$binary" --profile "$profile" >"$profile/start.log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..60}; do
  if ! kill -0 "$pid" 2>/dev/null; then tail -15 "$profile/start.log"; exit 1; fi
  if [[ -e "$profile/library.sqlite" ]] && sqlite3 "$profile/library.sqlite" 'select count(*) from app_settings' >/dev/null 2>&1; then
    sleep 3
    kill -0 "$pid"
    test "$(sqlite3 "$profile/library.sqlite" 'pragma quick_check')" = ok
    echo 'Profile startup and SQLite checks passed'
    exit 0
  fi
  sleep 1
done
exit 1
