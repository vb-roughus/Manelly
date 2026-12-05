#!/usr/bin/env bash
# Installs Manelly on this Mac as a program: copies it into its own folder, sets up Node.js (with Homebrew) and Git
# (for the updates), builds it, and puts the apps «Manelly» and «Manelly beenden» into the Applications folder. The
# Manelly app opens Manelly in the browser; when it is not running yet, it starts it first, in the background, while a
# small window shows how far it is. «Manelly beenden» ends it.
#
#   ./scripts/install-mac.sh                 into ~/Library/Application Support/Manelly
#   ./scripts/install-mac.sh --port 3001     on another port than 3000
#   ./scripts/install-mac.sh --in-place      this folder stays the program folder
#   ./scripts/install-mac.sh --uninstall     the apps and the program go; the settings (data) stay
#
# Or double-click scripts/install-mac.command in the Finder, which runs this script in Terminal. Running it again
# updates the installation from this folder; its settings stay.
#
# Written for the bash 3.2 that ships with macOS.
set -euo pipefail

source_dir="$(cd "$(dirname "$0")/.." && pwd -P)"
# shellcheck source=scripts/mac-common.sh
. "$source_dir/scripts/mac-common.sh"
assert_mac

port="${PORT:-}"
target=""
in_place=0
uninstall=0
while [ $# -gt 0 ]; do
  case "$1" in
    --port)
      [ $# -ge 2 ] || fail "Nach --port fehlt die Nummer des Ports, z. B. --port 3001."
      port="$2"
      shift 2
      ;;
    --port=*)
      port="${1#--port=}"
      shift
      ;;
    --target)
      [ $# -ge 2 ] || fail "Nach --target fehlt der Ordner."
      target="$2"
      shift 2
      ;;
    --in-place)
      in_place=1
      shift
      ;;
    --uninstall)
      uninstall=1
      shift
      ;;
    -h | --help)
      cat <<'USAGE'
Aufruf: ./scripts/install-mac.sh [--port 3001] [--in-place] [--uninstall]
  ohne Option   installiert Manelly nach ~/Library/Application Support/Manelly, mit den Apps «Manelly» und
                «Manelly beenden» im Ordner «Programme»
  --port 3001   auf einem anderen Port als 3000
  --in-place    dieser Ordner bleibt der Programmordner, statt kopiert zu werden
  --uninstall   beendet Manelly, entfernt die Apps und das Programm; die Einstellungen (data) bleiben
USAGE
      exit 0
      ;;
    *) fail "Unbekannte Option $1 – siehe ./scripts/install-mac.sh --help" ;;
  esac
done
case "$port" in
  "") ;;
  *[!0-9]*) fail "Der Port muss eine Zahl sein, z. B. --port 3001 (nicht «$port»)." ;;
esac
# The apps do not know the PORT of this terminal: it goes into .env, and the scripts read it from there.
unset PORT

launcher="Manelly.app"
stopper="Manelly beenden.app"
# Where the installer notes which Manelly folder an app belongs to; only apps with it are Manelly's.
marker="Contents/Resources/manelly-install"

# A Manelly folder the uninstall may empty – never anything else.
is_manelly_folder() {
  [ -n "$1" ] && [ "$1" != "/" ] && [ "$1" != "$HOME" ] && [ -f "$1/package.json" ] && [ -f "$1/scripts/mac-common.sh" ]
}

# --- Uninstall ---------------------------------------------------------------
if [ "$uninstall" = 1 ]; then
  folder="$source_dir"
  mode="inplace"
  for dir in /Applications "$HOME/Applications"; do
    if [ -f "$dir/$launcher/$marker" ]; then
      folder="$(sed -n 's/^root=//p' "$dir/$launcher/$marker")"
      mode="$(sed -n 's/^mode=//p' "$dir/$launcher/$marker")"
    fi
  done
  if [ -z "$folder" ]; then folder="$source_dir"; fi
  # Out of the folder that is about to go.
  cd /
  if stop_background "$folder"; then sleep 1; fi
  for dir in /Applications "$HOME/Applications"; do
    for app in "$launcher" "$stopper"; do
      if [ -f "$dir/$app/$marker" ]; then rm -rf "${dir:?}/$app"; fi
    done
  done
  message="Manelly ist deinstalliert: die Apps «Manelly» und «Manelly beenden» sind weg."
  if [ "$mode" = copy ] && is_manelly_folder "$folder"; then
    # The program goes; the settings (Jellyfin, agent, …) stay, in case it comes back.
    find "$folder" -mindepth 1 -maxdepth 1 ! -name data -exec rm -rf {} +
    message="$message Die Einstellungen bleiben in $folder/data. Wer sie nicht mehr braucht, löscht den Ordner $folder."
  fi
  info "$message"
  exit 0
fi

# --- Where to ----------------------------------------------------------------
if [ -z "$target" ]; then
  if [ "$in_place" = 1 ]; then target="$source_dir"; else target="$HOME/Library/Application Support/Manelly"; fi
fi
mkdir -p "$target"
target="$(cd "$target" && pwd -P)"
copy=1
mode="copy"
if [ "$target" = "$source_dir" ]; then
  copy=0
  mode="inplace"
fi
# The apps go where all programs are; without the right to write there, into the user's own Applications folder.
if [ -w /Applications ]; then apps="/Applications"; else apps="$HOME/Applications"; fi
for app in "$launcher" "$stopper"; do
  if [ -e "$apps/$app" ] && [ ! -f "$apps/$app/$marker" ]; then
    fail "In $apps gibt es schon «${app%.app}», aber nicht von diesem Installer – zuerst wegräumen."
  fi
done
info "Installiere Manelly nach $target …"

# --- Node.js and Git ---------------------------------------------------------
setup_node
node_dir="$(cd "$(dirname "$(command -v node)")" && pwd)"

# /usr/bin/git stands in for Git until the command line tools of Xcode are installed – and then asks to install them.
git_works() {
  local git_path
  git_path="$(command -v git 2>/dev/null)" || return 1
  if [ "$git_path" = /usr/bin/git ]; then xcode-select -p >/dev/null 2>&1 || return 1; fi
  return 0
}
if ! git_works; then
  warn "Git fehlt: Manelly läuft, aber «Aktualisieren» in Manelly geht erst mit Git. macOS fragt gleich, ob es die Befehlszeilenwerkzeuge installieren soll – sie bringen Git mit."
  xcode-select --install >/dev/null 2>&1 || true
fi
if [ ! -d "$source_dir/.git" ]; then
  warn "In $source_dir fehlt .git (z. B. als ZIP heruntergeladen): «Aktualisieren» in Manelly geht nur mit einem Ordner aus «git clone»."
fi

# --- Program files -----------------------------------------------------------
# A Manelly the app started keeps running on the old files.
if stop_background "$target"; then
  info "Das laufende Manelly ist beendet – es startet nach der Installation wieder."
  sleep 1
fi
if [ "$copy" = 1 ]; then
  # Everything but the dependencies (installed anew below) and the settings of the installation, which stay.
  (
    cd "$source_dir"
    for entry in * .[!.]* ..?*; do
      [ -e "$entry" ] || continue
      case "$entry" in node_modules | data) continue ;; esac
      if [ "$entry" = .env ] && [ -f "$target/.env" ]; then continue; fi
      rsync -a --exclude=node_modules "$entry" "$target/" || exit 1
    done
  ) || fail "Das Kopieren nach $target ist fehlgeschlagen (siehe oben)."
  # Settings of a Manelly that ran in this folder come along – the first time only.
  if [ -d "$source_dir/data" ] && [ ! -d "$target/data" ]; then cp -Rp "$source_dir/data" "$target/data"; fi
fi
cd "$target"

# PORT=… in .env, where the scripts and Manelly read it.
if [ -n "$port" ]; then
  kept=""
  if [ -f .env ]; then kept="$(grep -v '^PORT=' .env || true)"; fi
  {
    if [ -n "$kept" ]; then printf '%s\n' "$kept"; fi
    printf 'PORT=%s\n' "$port"
  } >.env.new
  mv -f .env.new .env
fi
port="$(manelly_port "$target")"
url="http://localhost:$port"
if manelly_running "$port"; then
  warn "Auf $url läuft schon ein Manelly in einem Terminal (scripts/start-mac.sh) – dort mit Ctrl+C beenden, sonst öffnet die App jenes."
fi

# npm records the installed state in node_modules/.package-lock.json; reinstall
# only when package-lock.json changed since then.
if [ ! -f node_modules/.package-lock.json ] || [ package-lock.json -nt node_modules/.package-lock.json ]; then
  info "Installiere Abhängigkeiten …"
  npm ci --no-audit --no-fund || fail "Die Abhängigkeiten konnten nicht installiert werden (siehe oben)."
fi
info "Baue Manelly …"
npm run build --silent || fail "Der Build ist fehlgeschlagen (siehe oben)."

# The apps start Manelly with the bare PATH of macOS: where Node.js is, for start-mac.sh --background.
mkdir -p data
printf '%s\n' "$node_dir" >data/node-path

# --- The apps «Manelly» and «Manelly beenden» --------------------------------
version="$(node -p 'require("./package.json").version')"
work="$(mktemp -d "${TMPDIR:-/tmp}/manelly-apps.XXXXXX")"
trap 'rm -rf "$work"' EXIT

# An AppleScript app from scripts/<script>, with its icon, its own identifier and the Manelly folder it belongs to.
build_app() {
  local script="$1" name="$2" icon="$3" identifier="$4" app plist
  app="$work/$name"
  osacompile -o "$app" "$target/scripts/$script" || fail "Die App «${name%.app}» liess sich nicht erstellen (osacompile)."
  plist="$app/Contents/Info.plist"
  cp "$target/scripts/$icon" "$app/Contents/Resources/applet.icns"
  # Newer macOS versions take the icon from the asset catalog first: without it, applet.icns counts.
  rm -f "$app/Contents/Resources/Assets.car"
  /usr/libexec/PlistBuddy -c 'Delete :CFBundleIconName' "$plist" >/dev/null 2>&1 || true
  plutil -replace CFBundleIconFile -string applet "$plist"
  plutil -replace CFBundleIdentifier -string "$identifier" "$plist"
  plutil -replace CFBundleName -string "${name%.app}" "$plist"
  plutil -replace CFBundleShortVersionString -string "$version" "$plist"
  printf 'root=%s\nmode=%s\n' "$target" "$mode" >"$app/$marker"
}

build_app launch-mac.applescript "$launcher" manelly.icns local.manelly.launcher
# Manelly connects to Jellyfin and the agent: macOS asks once whether it may, in the name of the app that started it.
plutil -replace NSLocalNetworkUsageDescription -string "Manelly verbindet sich mit Jellyfin und dem Agent in deinem Netzwerk." "$work/$launcher/Contents/Info.plist"
build_app stop-mac.applescript "$stopper" manelly-stop.icns local.manelly.stop

mkdir -p "$apps"
for app in "$launcher" "$stopper"; do
  # Changed after osacompile signed it: signed anew for this Mac (ad hoc), as Apple silicon wants it.
  codesign --force --sign - "$work/$app" >/dev/null 2>&1 || warn "Die App «${app%.app}» liess sich nicht signieren; auf Macs mit Apple-Chip startet sie dann eventuell nicht."
  if [ -e "$apps/$app" ]; then rm -rf "${apps:?}/$app"; fi
  mv "$work/$app" "$apps/$app"
done

# --- Start -------------------------------------------------------------------
# The Finder shows the app, so it is one move into the Dock; then the app starts Manelly and opens the browser.
open -R "$apps/$launcher" || true
info "Starte Manelly …"
open -W "$apps/$launcher" || warn "Die App liess sich nicht öffnen – im Finder auf «Manelly» doppelklicken."
info "Fertig: Manelly ist installiert ($target). Die App «Manelly» (in $apps, Launchpad und Spotlight) öffnet es im Browser und startet es, wenn es nicht läuft; «Manelly beenden» beendet es. Tipp: «Manelly» aus dem Finder-Fenster ins Dock ziehen."
exit 0
