#!/usr/bin/env bash
# Fetch and build third-party deps into vendor/ if anything is missing.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="https://gitlab.com/L-4/odin-imgui.git"
REV="a116eb1ceaa6acde60219efdd56bf6c2e1aedf4c"
BACKENDS='["glfw", "opengl3"]'
DIR="$ROOT/vendor/odin-imgui"
LIB="$DIR/imgui_$(uname -s | tr A-Z a-z)_$(uname -m).a"

if [ ! -d "$DIR/.git" ]; then
	echo ">> cloning odin-imgui"
	mkdir -p "$ROOT/vendor"
	git clone "$REPO" "$DIR"
fi
git -C "$DIR" checkout --quiet "$REV" 2>/dev/null || {
	git -C "$DIR" fetch --quiet origin && git -C "$DIR" checkout --quiet "$REV"
}

if [ -f "$LIB" ]; then
	echo ">> vendor is up to date ($LIB)"
	exit 0
fi

# build.py needs Python >= 3.10; PATH order differs between shells and make.
PY=""
for c in python3.14 python3.13 python3.12 python3.11 python3.10 python3 python; do
	if command -v "$c" >/dev/null && "$c" -c 'import sys; sys.exit(sys.version_info < (3, 10))' 2>/dev/null; then
		PY="$c"; break
	fi
done
[ -n "$PY" ] || { echo "Python >= 3.10 required (try: brew install python)" >&2; exit 1; }

cd "$DIR"
# Only build the backends we use.
"$PY" - "$BACKENDS" <<'PY'
import re, sys
s = open("build.py").read()
s = re.sub(r"wanted_backends = \[.*?\]", "wanted_backends = " + sys.argv[1], s, count=1, flags=re.S)
open("build.py", "w").write(s)
PY

# build.py clones imgui in full, which fails on flaky networks; pre-seed a shallow clone.
if [ ! -d imgui ]; then
	TAG="$(sed -n 's/^imgui_version *= *"\(.*\)"/\1/p' build.py)"
	echo ">> cloning imgui $TAG (shallow)"
	for i in 1 2 3; do
		rm -rf imgui
		git clone --quiet --depth 1 --branch "$TAG" https://github.com/ocornut/imgui.git imgui && break
		[ "$i" = 3 ] && { echo "imgui clone failed" >&2; exit 1; }
	done
fi

echo ">> building odin-imgui"
"$PY" build.py
