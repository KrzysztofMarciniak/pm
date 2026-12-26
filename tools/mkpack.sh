#!/bin/sh
# Join a template directory into one pack on stdout: sh tools/mkpack.sh <dir>
set -eu
cd "$1"
find . -type f ! -name '.*' ! -name '*~' | sed 's|^\./||' | LC_ALL=C sort |
while IFS= read -r f; do
	printf '%%%%%% %s\n' "$f"
	awk 1 "$f"
done
