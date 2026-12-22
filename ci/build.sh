#!/usr/bin/env bash
# Builds and tests the package in a container with the given version of Fedora:
# ci/build.sh 45 | ci/build.sh rawhide
set -euo pipefail

if [ "${1:-}" != "--inside" ]; then
    engine=$(command -v podman || command -v docker)
    exec "$engine" run --rm --security-opt label=disable -v "$(cd "$(dirname "$0")/.." && pwd)":/repo:ro \
        "registry.fedoraproject.org/fedora:${1:?version of Fedora}" bash /repo/ci/build.sh --inside
fi

export LC_ALL=C.UTF-8
name=asus-numberpad-driver
out=$(mktemp -d)

echo "== build"
dnf -y -q install make rpm-build rpmdevtools rpmlint dnf-plugins-core systemd systemd-udev
make -f /repo/.copr/Makefile srpm outdir="$out"
dnf -y -q builddep "$out"/*.src.rpm
rpmbuild --rebuild --define "_rpmdir $out" "$out"/*.src.rpm

echo "== rpmlint (informative)"
rpmlint "$out"/*.src.rpm "$out"/noarch/*.rpm || true

echo "== install"
dnf -y -q install "$out"/noarch/*.rpm
rpm -V "$name"

echo "== udev rules and service"
udevadm verify "/usr/lib/udev/rules.d/70-$name.rules"
XDG_RUNTIME_DIR=$(mktemp -d) systemd-analyze --user --man=no verify "/usr/lib/systemd/user/$name.service"

echo "== layout detection"
python3 - <<'PYTHON'
import sys
sys.path.insert(0, "/usr/share/asus-numberpad-driver")
from layout_detection import detect_layout
layout = detect_layout("/usr/share/asus-numberpad-driver", "ASUS EXPERTBOOK B7402FEA_B7402FEA", ("04F3", "3230"))
assert layout == "b7402", layout
PYTHON

echo "== start"
# Without a desktop the driver has to get up to connecting to it, i.e. all required modules are available
log=$(XDG_RUNTIME_DIR=/tmp XDG_SESSION_TYPE=wayland WAYLAND_DISPLAY=none \
    timeout 30 python3 "/usr/share/$name/numberpad.py" "" 2>&1 || true)
echo "$log"
grep -q "Failed to connect to Wayland display" <<<"$log"
if grep -q "Traceback" <<<"$log"; then exit 1; fi

echo "== remove"
dnf -y -q remove "$name"
test ! -e "/usr/share/$name"
echo "OK: $(basename "$out"/noarch/*.rpm)"
