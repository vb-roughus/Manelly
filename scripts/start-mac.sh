#!/usr/bin/env bash
# Installs what Manelly needs on macOS (via Homebrew), builds it and starts it.
#
#   ./scripts/start-mac.sh            start on port 3000
#   PORT=3001 ./scripts/start-mac.sh  start on another port
#
# Stop Manelly with Ctrl+C. Restarting and updating from Server → Allgemein in Manelly
# keep this script running: it starts Manelly again.
#
# With --background (the Manelly app of install-mac.sh starts it so, through launch-mac.sh): no terminal, the
# server's output goes to data/manelly.log and manelly-error.log, what this script says to data/manelly-start.log
# (the app shows both while Manelly starts), an existing build is used as it is, and the browser is left to the app.
# data/manelly.pid names this script's process, so «Manelly beenden» can end it.
#
# Written for the bash 3.2 that ships with macOS.
set -euo pipefail

cd "$(dirname "$0")/.."
root="$(pwd)"
# shellcheck source=scripts/mac-common.sh
. scripts/mac-common.sh

background=0
if [ "${1:-}" = "--background" ]; then background=1; fi
data="$root/data"
BUILD_LOG="${TMPDIR:-/tmp}/manelly-build.log"

if [ "$background" = 1 ]; then
  # Nobody sees this start: what this script says goes to data/manelly-start.log as well, where the Manelly app
  # (launch-mac.sh) reads it while Manelly starts – and when the start fails.
  mkdir -p "$data"
  MANELLY_LOG="$data/manelly-start.log"
  rm -f "$MANELLY_LOG"
  BUILD_LOG="$data/manelly-build.log"
  # Right away, so the app finds this start and «Manelly beenden» can end it, also while it still builds.
  echo "$$" >"$data/manelly.pid"
  forget_pid() {
    if [ "$(cat "$data/manelly.pid" 2>/dev/null)" = "$$" ]; then rm -f "$data/manelly.pid"; fi
  }
  trap forget_pid EXIT
  # An unexpected error ends this script as before; in the background it is written down first.
  trap 'logged "! Unerwarteter Fehler bei: $BASH_COMMAND"' ERR
  # The app knows only the bare PATH of macOS; git (for the updates) may come from Homebrew.
  for dir in /usr/local/bin /opt/homebrew/bin; do
    if [ -d "$dir" ]; then PATH="$dir:$PATH"; fi
  done
  export PATH
fi

assert_mac

# --- Port --------------------------------------------------------------------
port="$(manelly_port "$root")"
export PORT="$port"
url="http://localhost:$port"

if port_in_use "$port"; then
  if [ "$background" = 1 ]; then
    fail "Port $port ist schon belegt – von einem anderen Programm oder einem Manelly, das schon läuft."
  fi
  fail "Port $port ist schon belegt – läuft Manelly bereits? Dann öffne $url. Sonst starte mit: PORT=3001 $0"
fi

# --- Node.js -----------------------------------------------------------------
if [ "$background" = 1 ]; then
  # Nobody could answer Homebrew in the background: the installer sets Node.js up.
  find_node "$root" || fail "Node.js 22.12 oder neuer fehlt. Den Installer (scripts/install-mac.sh) nochmals ausführen – er richtet es ein."
else
  setup_node
fi

# --- Dependencies and build --------------------------------------------------
if [ "$background" = 1 ] && [ -f server/dist/index.js ] && [ -f web/dist/index.html ]; then
  : # Installed and built by install-mac.sh, updated by Manelly itself: starting is enough.
else
  # npm records the installed state in node_modules/.package-lock.json; reinstall
  # only when package-lock.json changed since then (e.g. after a git pull).
  if [ ! -f node_modules/.package-lock.json ] || [ package-lock.json -nt node_modules/.package-lock.json ]; then
    info "Installiere Abhängigkeiten …"
    if [ "$background" = 1 ]; then
      npm ci --no-audit --no-fund >"$BUILD_LOG" 2>&1 || {
        tail -n 8 "$BUILD_LOG" | while IFS= read -r line; do logged "! $line"; done
        fail "Die Abhängigkeiten konnten nicht installiert werden (Log: $BUILD_LOG)."
      }
    else
      npm ci --no-audit --no-fund
    fi
  fi

  info "Baue Manelly …"
  if ! npm run build >"$BUILD_LOG" 2>&1; then
    if [ "$background" = 1 ]; then
      tail -n 8 "$BUILD_LOG" | while IFS= read -r line; do logged "! $line"; done
    else
      cat "$BUILD_LOG" >&2
    fi
    fail "Der Build ist fehlgeschlagen (Log: $BUILD_LOG)."
  fi
fi

# --- Start -------------------------------------------------------------------
# Manelly asks for a restart with exit code 75 (RESTART_EXIT in server/src/manelly.ts), also after
# it updated itself; any other end, e.g. Ctrl+C, ends this script too.
export MANELLY_SUPERVISED=1
node_args=(server/dist/index.js)
if [ -f .env ]; then node_args=(--env-file=.env server/dist/index.js); fi

if [ "$background" = 1 ]; then
  info "Starte den Server …"
  child=""
  stopping=0
  # «Manelly beenden» ends this script: it ends the server and does not start it again.
  trap 'stopping=1; if [ -n "$child" ]; then kill -TERM "$child" 2>/dev/null || true; fi' TERM
  while true; do
    # The last start's output stays readable next to the current one.
    for file in "$data/manelly.log" "$data/manelly-error.log"; do
      if [ -f "$file" ]; then mv -f "$file" "$file.1"; fi
    done
    node "${node_args[@]}" </dev/null >"$data/manelly.log" 2>"$data/manelly-error.log" &
    child=$!
    code=0
    wait "$child" || code=$?
    # A signal ends wait before the server has ended: wait for that.
    while kill -0 "$child" 2>/dev/null; do
      code=0
      wait "$child" || code=$?
    done
    if [ "$stopping" = 1 ]; then exit 0; fi
    if [ "$code" != 75 ]; then
      if [ "$code" != 0 ]; then warn "Der Server hat sich mit Code $code beendet."; fi
      exit "$code"
    fi
    info "Starte Manelly neu …"
  done
fi

# Open the browser as soon as the server answers.
(
  for _ in $(seq 1 60); do
    if curl -fsS "http://127.0.0.1:$port/api/health" >/dev/null 2>&1; then
      open "$url"
      exit 0
    fi
    sleep 0.5
  done
) &

info "Starte Manelly auf $url – beenden mit Ctrl+C."
while true; do
  code=0
  node "${node_args[@]}" || code=$?
  [ "$code" = 75 ] || exit "$code"
  info "Starte Manelly neu …"
done
