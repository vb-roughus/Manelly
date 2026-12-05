# Shared by the macOS scripts (start-mac.sh, install-mac.sh, launch-mac.sh); source it.
# Written for the bash 3.2 that ships with macOS.

NODE_FORMULA="node@22"

# A file that info, warn and fail write to as well – for a start nobody sees (start-mac.sh --background sets it).
MANELLY_LOG=""

logged() {
  if [ -n "$MANELLY_LOG" ]; then printf '%s\n' "$*" >>"$MANELLY_LOG" 2>/dev/null; fi
  return 0
}
info() {
  printf '\033[1;35m▸\033[0m %s\n' "$*"
  logged "> $*"
}
warn() {
  printf '\033[1;33m!\033[0m %s\n' "$*" >&2
  logged "! $*"
}
fail() {
  printf '\033[1;31m✗\033[0m %s\n' "$*" >&2
  logged "! $*"
  exit 1
}

assert_mac() {
  [ "$(uname -s)" = "Darwin" ] || fail "Dieses Skript ist für macOS gedacht. Für andere Systeme siehe README."
}

# The build tools (Vite) need Node.js 22.12 or newer; node_ok asks the node on the PATH, node_ok_at a given one.
node_ok_at() {
  "$1" -e 'const [major, minor] = process.versions.node.split(".").map(Number);
           process.exit(major > 22 || (major === 22 && minor >= 12) ? 0 : 1)' >/dev/null 2>&1
}
node_ok() {
  command -v node >/dev/null 2>&1 && node_ok_at node
}

load_brew() {
  command -v brew >/dev/null 2>&1 && return 0
  # A fresh Homebrew is not on the PATH until the shell profile is reloaded.
  local candidate
  for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$candidate" ]; then
      eval "$("$candidate" shellenv)"
      return 0
    fi
  done
  return 1
}

install_brew() {
  info "Homebrew ist nicht installiert."
  printf 'Jetzt von https://brew.sh installieren? [j/N] '
  local answer=""
  read -r answer || true
  case "$answer" in
    j | J | ja | Ja | y | Y | yes) ;;
    *) fail "Abgebrochen. Installiere Homebrew von https://brew.sh und starte das Skript danach erneut." ;;
  esac
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew || fail "Homebrew wurde nicht gefunden. Öffne ein neues Terminal und starte das Skript erneut."
}

# Node.js 22.12 or newer on the PATH: the one there, else node@22 from Homebrew (installs it, and asks before
# installing Homebrew itself).
setup_node() {
  if node_ok; then
    info "Node.js $(node --version) ist vorhanden."
    return 0
  fi
  load_brew || install_brew
  if ! brew list --versions "$NODE_FORMULA" >/dev/null 2>&1; then
    info "Installiere Node.js 22 mit Homebrew …"
    brew install "$NODE_FORMULA"
  fi
  # node@22 is keg-only, Homebrew does not put it on the PATH by itself.
  local node_prefix
  node_prefix="$(brew --prefix "$NODE_FORMULA")"
  export PATH="$node_prefix/bin:$PATH"
  node_ok || fail "Node.js aus Homebrew ($NODE_FORMULA) funktioniert nicht: $(node --version 2>&1 || true)"
  info "Verwende Node.js $(node --version) aus Homebrew."
}

# Started from the Manelly app, the scripts get the bare PATH of macOS, without Node.js from Homebrew, nvm or the
# installer of nodejs.org. The installer notes where it found Node.js (data/node-path); the usual places come after it.
find_node() {
  local root="$1" noted="" dir
  node_ok && return 0
  if [ -f "$root/data/node-path" ]; then noted="$(head -n 1 "$root/data/node-path")"; fi
  for dir in "$noted" /opt/homebrew/opt/node@22/bin /usr/local/opt/node@22/bin /opt/homebrew/bin /usr/local/bin; do
    if [ -n "$dir" ] && [ -x "$dir/node" ] && node_ok_at "$dir/node"; then
      export PATH="$dir:$PATH"
      return 0
    fi
  done
  return 1
}

# The port Manelly runs on: PORT from the environment or from .env, else 3000.
manelly_port() {
  local port="${PORT:-}"
  if [ -z "$port" ] && [ -f "$1/.env" ]; then
    port="$(sed -n 's/^PORT=\([0-9][0-9]*\)[[:space:]]*$/\1/p' "$1/.env" | tail -n 1)"
  fi
  printf '%s' "${port:-3000}"
}

port_in_use() {
  lsof -nP -iTCP:"$1" -sTCP:LISTEN >/dev/null 2>&1
}

# Whether Manelly itself answers on this port – not just anything that listens there.
manelly_running() {
  port_in_use "$1" || return 1
  curl -fsS --max-time 3 "http://127.0.0.1:$1/api/health" 2>/dev/null | grep -q '"status"[[:space:]]*:[[:space:]]*"ok"'
}

# The starter that runs Manelly in the background (start-mac.sh --background), from data/manelly.pid – only while that
# process really is the starter: a PID file left over (e.g. after the Mac restarted) may name another program by now.
background_starter() {
  local pid_file="$1/data/manelly.pid" pid
  [ -f "$pid_file" ] || return 1
  pid="$(tr -cd '0-9' <"$pid_file")"
  [ -n "$pid" ] || return 1
  case "$(ps -p "$pid" -o command= 2>/dev/null)" in
    *start-mac.sh*--background*) printf '%s' "$pid" ;;
    *) return 1 ;;
  esac
}

# Ends a Manelly started in the background (Manelly app): its starter, which ends the server first and does not start
# it again. Succeeds when one ran.
stop_background() {
  local root="$1" pid children waited=0
  pid="$(background_starter "$root")" || {
    rm -f "$root/data/manelly.pid"
    return 1
  }
  children="$(pgrep -P "$pid" 2>/dev/null || true)"
  kill -TERM "$pid" 2>/dev/null || true
  # Manelly takes a moment to end; after five seconds it is ended without waiting.
  while [ "$waited" -lt 50 ] && kill -0 "$pid" 2>/dev/null; do
    sleep 0.1
    waited=$((waited + 1))
  done
  if kill -0 "$pid" 2>/dev/null; then
    # shellcheck disable=SC2086 # one PID per word
    kill -KILL "$pid" $children 2>/dev/null || true
  fi
  rm -f "$root/data/manelly.pid"
  return 0
}
