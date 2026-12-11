#!/bin/sh
set -eu
pkg=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
t=$(mktemp -d)
trap 'rm -rf -- "$t"' EXIT
mkdir -m 700 "$t/run"
install -Dm755 "$pkg/sticky.py" "$t/bin/sticky-panel"
env -i PATH="$t/bin:$PATH" HOME="$t" XDG_RUNTIME_DIR="$t/run" XDG_CONFIG_HOME="$t/config" XDG_DATA_HOME="$t/data" XDG_CACHE_HOME="$t/cache" GSETTINGS_BACKEND=memory LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1 GIO_USE_VFS=local GIO_USE_VOLUME_MONITOR=unix GDK_DEBUG=no-portals NO_AT_BRIDGE=1 timeout 30 dbus-run-session --config-file="$pkg/test-bus.conf" -- xvfb-run -a /usr/bin/python3 "$pkg/test-session.py" "$pkg/panel-entry.json"
