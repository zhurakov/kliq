#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
MODE="${1:-run}"
# Stop only this fork, if running, before replacing its build.
for PID in $(pgrep -x Kliq || true); do
  BIN=$(ps -p "$PID" -o comm=)
  case "$BIN" in "$PWD/build/Kliq.app/Contents/MacOS/Kliq") kill "$PID" ;; esac
done
CODESIGN_IDENTITY="${CODESIGN_IDENTITY:--}" ./build.sh
case "$MODE" in
  run) open -n build/Kliq.app ;;
  --verify) open -n build/Kliq.app; sleep 2; pgrep -x Kliq ;;
  --debug) lldb -- build/Kliq.app/Contents/MacOS/Kliq ;;
  --logs|--telemetry) open -n build/Kliq.app; /usr/bin/log stream --info --predicate 'process == "Kliq"' ;;
  *) echo "usage: $0 [run|--verify|--debug|--logs|--telemetry]" >&2; exit 2 ;;
esac
