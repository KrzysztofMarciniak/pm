#!/bin/sh
# scripts/lint.sh - clang-tidy over project sources. Uses compile_commands.json
# if present (cmake -B build, or bear -- make), else a plain compile line.
set -eu

if ! command -v clang-tidy >/dev/null 2>&1; then
  echo "clang-tidy not found - install it and re-run" >&2
  exit 1
fi

FILES=$(find src -type f -name '*.@@SRC_EXT@@' 2>/dev/null || true)

if [ -z "$FILES" ]; then
  echo "no source files found"
  exit 0
fi

status=0
if [ -f build/compile_commands.json ]; then
  # -p build, because -p . would pick up compile_flags.txt first
  for f in $FILES; do
    clang-tidy -p build "$f" || status=1
  done
elif [ -f compile_commands.json ]; then
  for f in $FILES; do
    clang-tidy -p . "$f" || status=1
  done
else
  for f in $FILES; do
    clang-tidy "$f" -- -std=@@STD@@ -Iinclude || status=1
  done
fi
exit "$status"
