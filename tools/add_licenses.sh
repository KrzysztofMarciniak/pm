#!/bin/sh
# Download license texts (SPDX license-list-data) and save them as
# <dir>/licenses/<ID>, with @@YEAR@@ / @@AUTHOR@@ placeholders.
# Existing files are overwritten. Nothing is written if any download fails.
#
#   sh tools/add_licenses.sh [dir] [ID ...]
#
# No IDs = refresh every license already in the directory.
# LICENSE_URL=<base url> overrides the source (file:// works too).
set -u

DIR=${1:-templates/default}
[ $# -gt 0 ] && shift
BASE=${LICENSE_URL:-https://raw.githubusercontent.com/spdx/license-list-data/main/text}
TMP=$(mktemp -d "${TMPDIR:-/tmp}/pm-add.XXXXXX") || exit 2
trap 'rm -rf "$TMP"' EXIT HUP INT TERM

[ -d "$DIR" ] || { echo "no such directory: $DIR" >&2; exit 2; }
command -v curl >/dev/null 2>&1 || { echo "curl is required" >&2; exit 2; }

if [ $# -gt 0 ]; then
	IDS="$*"
else
	IDS=$(ls "$DIR/licenses" 2>/dev/null)
fi
[ -n "$IDS" ] || { echo "no license IDs given and none in $DIR" >&2; exit 2; }

remote_name() {
	case $1 in
	GPL-3.0) echo deprecated_GPL-3.0 ;;
	*)       echo "$1" ;;
	esac
}

# no CR, no trailing blanks, no leading/trailing blank lines
clean() {
	tr -d '\r' | sed 's/[[:space:]]*$//' | awk '
		NF { on = 1 }
		on { buf[++n] = $0 }
		END { while (n > 0 && buf[n] == "") n--
		      for (i = 1; i <= n; i++) print buf[i] }'
}

# SPDX placeholders -> pm placeholders
subst() {
	sed -e 's/<year>/@@YEAR@@/g' \
	    -e 's/\[yyyy\]/@@YEAR@@/g' \
	    -e 's/<copyright holders>/@@AUTHOR@@/g' \
	    -e 's/<copyright holder>/@@AUTHOR@@/g' \
	    -e 's/<owner>/@@AUTHOR@@/g' \
	    -e 's/<name of author>/@@AUTHOR@@/g' \
	    -e 's/\[name of copyright owner\]/@@AUTHOR@@/g' \
	    -e 's/@@AUTHOR@@ \./@@AUTHOR@@./g'
}

mkdir "$TMP/new"
for id in $IDS; do
	url="$BASE/$(remote_name "$id").txt"
	if ! curl -fsSL --retry 2 --max-time 30 -o "$TMP/raw" "$url"; then
		echo "download failed: $url (nothing changed)" >&2
		exit 1
	fi
	clean < "$TMP/raw" > "$TMP/body"
	[ -s "$TMP/body" ] || { echo "empty download: $url (nothing changed)" >&2; exit 1; }

	hdr=
	body_sub=0
	case $id in
	Unlicense)
		;;
	Apache-2.0)
		hdr='Copyright @@YEAR@@ @@AUTHOR@@' ;;
	GPL-*|LGPL-*|AGPL-*|MPL-*|CC0-*)
		hdr=$(printf '@@NAME@@\nCopyright (C) @@YEAR@@ @@AUTHOR@@') ;;
	*)
		if grep -q -E '<year>|\[yyyy\]' "$TMP/body"; then
			body_sub=1
		else
			hdr='Copyright (c) @@YEAR@@ @@AUTHOR@@'
		fi ;;
	esac

	{
		[ -n "$hdr" ] && printf '%s\n\n' "$hdr"
		if [ "$body_sub" -eq 1 ]; then subst < "$TMP/body"; else cat "$TMP/body"; fi
	} > "$TMP/new/$id"
done

mkdir -p "$DIR/licenses"
updated= added=
for id in $IDS; do
	if [ -f "$DIR/licenses/$id" ]; then updated="$updated $id"; else added="$added $id"; fi
	cp "$TMP/new/$id" "$DIR/licenses/$id" || exit 1
done

[ -n "$updated" ] && echo "updated:$updated"
[ -n "$added" ]   && echo "added:$added"
exit 0
