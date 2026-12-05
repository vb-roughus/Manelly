#!/bin/bash
# Installs Manelly on this Mac as a program with the apps «Manelly» and «Manelly beenden»: double-click this file in
# the Finder (it runs in Terminal), or run it with options, e.g. "scripts/install-mac.command --port 3001". The
# details are in install-mac.sh.
exec /bin/bash "$(dirname "$0")/install-mac.sh" "$@"
