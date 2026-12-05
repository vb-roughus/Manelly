#!/usr/bin/env bash
# Behind the Manelly app (see install-mac.sh): opens Manelly in the browser – and when it is not running yet, starts it
# first in the background (start-mac.sh --background). Meanwhile the app shows a window with how far it is, and when
# the start fails, why. The app only shows; this script does the rest and answers in lines, the first saying what
# happened – so updates of Manelly reach the app as well:
#
#   launch-mac.sh start            open    the address, what to show while the browser opens
#                                  started what to pass to poll, a title, what Manelly does right now
#                                  fail    a title, the log worth opening (or an empty line), the reason (lines)
#   launch-mac.sh poll <…>         open …, wait and what Manelly does right now, or fail …
#   launch-mac.sh stop             what happened («Manelly beenden»)
#
# Written for the bash 3.2 that ships with macOS.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
root="$(pwd)"
# shellcheck source=scripts/mac-common.sh
. scripts/mac-common.sh
# Lines are cut by characters, not bytes; the app starts this script without a locale.
export LC_ALL=en_US.UTF-8

port="$(manelly_port "$root")"
url="http://localhost:$port"
data="$root/data"
server_log="$data/manelly.log"
error_log="$data/manelly-error.log"
start_log="$data/manelly-start.log"
logs="Mehr dazu in:
$server_log
$error_log"
# Up to this long for the first answer: starting takes a few seconds, the media index longer, but it answers before.
wait_seconds=90

# The lines a file got since the start (seconds since 1970), without empty ones – none when it is older or missing.
fresh_lines() {
  local file="$1" since="$2" modified
  [ -f "$file" ] || return 0
  modified="$(stat -f %m "$file" 2>/dev/null || echo 0)"
  [ "$modified" -ge $((since - 2)) ] || return 0
  grep -v '^[[:space:]]*$' "$file" || true
}

# What Manelly does right now: its last log message (one JSON object per line, the text in "msg"), else what the
# starter said last.
start_status() {
  local since="$1" line message
  line="$(fresh_lines "$server_log" "$since" | tail -n 1)"
  if [ -n "$line" ]; then
    message="$(printf '%s\n' "$line" | sed -E -n 's/.*"msg":"(([^"\\]|\\.)*)".*/\1/p' | sed -E 's/\\(.)/\1/g' | cut -c 1-200)"
    if [ -n "$message" ]; then
      printf '%s' "$message"
      return
    fi
  fi
  line="$(fresh_lines "$start_log" "$since" | tail -n 1 | cut -c 1-200)"
  if [ -n "$line" ]; then
    printf '%s' "${line#[>!] }"
    return
  fi
  printf 'Starte im Hintergrund …'
}

# Why the start ended: what the starter said went wrong, and the end of Manelly's error log.
failure_reason() {
  local since="$1" said errors
  said="$(fresh_lines "$start_log" "$since" | sed -n 's/^! //p' | cut -c 1-300)"
  errors="$(fresh_lines "$error_log" "$since" | tail -n 8 | cut -c 1-300)"
  if [ -n "$said" ]; then printf '%s\n' "$said"; fi
  if [ -n "$errors" ]; then
    if [ -n "$said" ]; then printf '\n'; fi
    printf 'Aus manelly-error.log:\n%s\n' "$errors"
  fi
  if [ -z "$said$errors" ]; then printf 'Dazu gibt es keine Meldung.\n'; fi
}

# The log worth opening after a failed start: the first one that got lines since the start.
failure_log() {
  local since="$1" file
  for file in "$error_log" "$start_log" "$server_log"; do
    if [ -n "$(fresh_lines "$file" "$since" | head -n 1)" ]; then
      printf '%s' "$file"
      return
    fi
  done
}

answer_open() {
  printf 'open\n%s\nManelly läuft – der Browser öffnet sich …\n' "$url"
}

# A title, the log worth opening (may be empty) and the reason.
answer_fail() {
  printf 'fail\n%s\n%s\n%s\n' "$1" "$2" "$3"
}

case "${1:-}" in
  start)
    if manelly_running "$port"; then
      answer_open
      exit 0
    fi
    now="$(date +%s)"
    if pid="$(background_starter "$root")"; then
      # Still starting from an earlier click (its window was closed meanwhile): wait for that start.
      since="$(stat -f %m "$data/manelly.pid" 2>/dev/null || echo "$now")"
    elif port_in_use "$port"; then
      answer_fail "Port $port ist belegt" "" "Ein anderes Programm belegt Port $port – Manelly kann dort nicht starten.

Einen anderen Port wählen: im Manelly-Ordner ($root) in der Datei .env die Zeile PORT=3001 eintragen, oder den Installer mit --port 3001 nochmals ausführen."
      exit 0
    else
      since="$now"
      # Without its output, so the app does not wait for it; it goes on when the app has ended.
      nohup /bin/bash "$root/scripts/start-mac.sh" --background </dev/null >/dev/null 2>&1 &
      pid=$!
    fi
    printf 'started\n%s %s %s\nManelly wird gestartet …\n%s\n' "$pid" "$since" "$now" "$(start_status "$since")"
    ;;

  poll)
    # The starter, since when its logs count, and when the app started to wait.
    pid="${2:-0}"
    since="${3:-0}"
    launched="${4:-$since}"
    if manelly_running "$port"; then
      answer_open
      exit 0
    fi
    # Ended, also when nobody has collected its exit yet (a zombie).
    if ! kill -0 "$pid" 2>/dev/null || ps -p "$pid" -o stat= 2>/dev/null | grep -q Z; then
      answer_fail "Manelly hat sich gleich wieder beendet" "$(failure_log "$since")" "$(failure_reason "$since")

$logs"
      exit 0
    fi
    elapsed=$(($(date +%s) - launched))
    if [ "$elapsed" -ge "$wait_seconds" ]; then
      answer_fail "Manelly antwortet nicht" "$(failure_log "$since")" "Nach $wait_seconds Sekunden kam keine Antwort. Vielleicht startet es trotzdem noch – dann öffnet $url es.

$(failure_reason "$since")

$logs"
      exit 0
    fi
    printf 'wait\n%s (seit %s s)\n' "$(start_status "$since")" "$elapsed"
    ;;

  stop)
    if stop_background "$root"; then
      echo 'Manelly ist beendet. Mit dem Symbol «Manelly» startet es wieder.'
    elif manelly_running "$port"; then
      echo "Manelly lief nicht im Hintergrund. Wurde es mit scripts/start-mac.sh im Terminal gestartet, dort mit Ctrl+C beenden."
    else
      echo 'Manelly lief nicht.'
    fi
    ;;

  *)
    echo "Aufruf: $0 start | poll <…> | stop" >&2
    exit 2
    ;;
esac
