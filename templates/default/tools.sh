#!/bin/sh
# scripts/tools.sh - dependencies, docs and code checks.
set -eu

need() {
  command -v "$1" >/dev/null 2>&1 || { echo "$1 not found - install it and re-run" >&2; exit 1; }
}

cmd="${1:-}"
[ $# -gt 0 ] && shift

case "$cmd" in
@@if USE_CONAN@@
  deps)
    need conan
    conan profile path default >/dev/null 2>&1 || conan profile detect
    conan install . --output-folder=.conan --build=missing "$@"
    ;;
@@end@@
@@if USE_DOXYGEN@@
  docs)
    need doxygen
    mkdir -p docs
    doxygen Doxyfile
    ;;
@@end@@
@@if USE_FLAWFINDER@@
  flawfinder)
    need flawfinder
    flawfinder --error-level=4 src include
    ;;
@@end@@
@@if USE_ANALYZER@@
  analyze)
@@if IS_C@@
    need clang
    cc=clang
@@else@@
    need clang++
    cc=clang++
@@end@@
@@if USE_CONAN@@
    if [ -f .conan/conanautotoolsdeps.sh ]; then
      set +u
      . ./.conan/conanautotoolsdeps.sh
      set -u
    fi
@@end@@
    # -isystem, so that findings inside dependencies are not reported
    flags=$(printf ' %s' "${CPPFLAGS:-}" | sed 's/ -I/ -isystem /g')
    status=0
    for f in src/*.@@SRC_EXT@@; do
      # shellcheck disable=SC2086
      $cc --analyze -Xclang -analyzer-werror -Xclang -analyzer-output=text \
        -std=@@STD@@ -Iinclude $flags -o /dev/null "$f" || status=1
    done
    exit "$status"
    ;;
@@end@@
@@if USE_VALGRIND@@
  valgrind)
    need valgrind
    if [ $# -eq 0 ]; then
@@if HAS_EXE@@
      set -- build/@@NAME@@
@@else@@
@@if HAS_TESTS@@
@@if BUILD_CMAKE@@
      set -- build/@@NAME_CANON@@_tests
@@else@@
@@if BUILD_AUTOCONF@@
      set -- ./test_main
@@else@@
      set -- build/test_main
@@end@@
@@end@@
@@else@@
      echo "usage: scripts/tools.sh valgrind PROGRAM [ARGS]" >&2
      exit 1
@@end@@
@@end@@
    fi
    [ -x "$1" ] || { echo "$1 not built - build first" >&2; exit 1; }
    valgrind --leak-check=full --error-exitcode=1 "$@"
    ;;
@@end@@
  *)
    echo "usage: scripts/tools.sh COMMAND, one of:" >&2
@@if USE_CONAN@@
    echo "  deps" >&2
@@end@@
@@if USE_DOXYGEN@@
    echo "  docs" >&2
@@end@@
@@if USE_FLAWFINDER@@
    echo "  flawfinder" >&2
@@end@@
@@if USE_ANALYZER@@
    echo "  analyze" >&2
@@end@@
@@if USE_VALGRIND@@
    echo "  valgrind" >&2
@@end@@
    exit 1
    ;;
esac
