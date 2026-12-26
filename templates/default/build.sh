#!/bin/sh
# POSIX build script - no make/cmake dependency required.
set -eu

CC="${CC:-@@CC@@}"
NAME="@@NAME@@"
PREFIX="${PREFIX:-/usr/local}"

@@if USE_CONAN@@
# Conan dependencies, present after: scripts/tools.sh deps
if [ -f .conan/conanautotoolsdeps.sh ]; then
  set +u
  . ./.conan/conanautotoolsdeps.sh
  set -u
fi

@@end@@
BASE="@@STD_FLAG@@ @@WARN_FLAGS@@ -Iinclude @@LIBC_CFLAGS@@ ${CPPFLAGS:-}"
LDBASE="@@LIBC_LDFLAGS@@ ${LDFLAGS:-}"
LIBS="@@LIBC_LIBS@@ ${LIBS:-}"
CRT="${LIBC_CRT:-@@LIBC_CRT@@}"
EXTRA="${@@FLAGS_VAR@@:-}"

usage() {
  cat <<EOF
Usage: ./build.sh [command]

  (none)   normal release build
  debug    build with @@DEBUG_FLAGS@@
@@if HAS_ASAN@@
  asan     build with @@ASAN_FLAGS@@
@@end@@
  test     build and run tests/
@@if HAS_EXE@@
  run      build, then run the binary
@@end@@
  install  build, then install to PREFIX (default /usr/local)
  clean    remove build/
  format   run scripts/format.sh
  lint     run scripts/lint.sh
  help     show this message
EOF
}

cmd="${1:-}"
FLAGS="$BASE"
LDX="$LDBASE"
case "$cmd" in
  debug)  FLAGS="$FLAGS @@DEBUG_FLAGS@@" ;;
@@if HAS_ASAN@@
  asan)   FLAGS="$FLAGS @@ASAN_FLAGS@@"; LDX="$LDX @@ASAN_LDFLAGS@@" ;;
@@end@@
  clean)  rm -rf build; exit 0 ;;
  format) exec ./scripts/format.sh ;;
  lint)   exec ./scripts/lint.sh ;;
  help|-h|--help) usage; exit 0 ;;
esac

if ! command -v "$CC" >/dev/null 2>&1; then
  echo "build.sh: error: compiler '$CC' not found" >&2
  exit 1
fi

mkdir -p build

objs=""
libobjs=""
for f in src/*.@@SRC_EXT@@; do
  o="build/$(basename "$f" .@@SRC_EXT@@).o"
  # shellcheck disable=SC2086
  $CC $FLAGS $EXTRA -c "$f" -o "$o"
  objs="$objs $o"
  [ "$o" = "build/main.o" ] || libobjs="$libobjs $o"
done

@@if HAS_LIB@@
# shellcheck disable=SC2086
ar rcs "build/lib$NAME.a" $libobjs
echo "built: build/lib$NAME.a"
@@end@@
@@if HAS_EXE@@
# shellcheck disable=SC2086
@@if HAS_LIB@@
$CC $FLAGS $EXTRA $LDX -o "build/$NAME" $CRT build/main.o "build/lib$NAME.a" $LIBS
@@else@@
$CC $FLAGS $EXTRA $LDX -o "build/$NAME" $CRT $objs $LIBS
@@end@@
echo "built: build/$NAME"
@@end@@

case "$cmd" in
  test)
@@if HAS_TESTS@@
    tsrc=""
    for f in tests/*.@@SRC_EXT@@ tests/vendor/*.@@SRC_EXT@@; do
      [ -f "$f" ] && tsrc="$tsrc $f"
    done
    # shellcheck disable=SC2086
    $CC $FLAGS $EXTRA -Itests -Itests/vendor $LDX -o build/test_main $tsrc $libobjs @@TEST_LIBS@@ $LIBS
    exec ./build/test_main
@@else@@
    echo "no test framework selected" >&2
    exit 1
@@end@@
    ;;
@@if HAS_EXE@@
  run)
    exec "./build/$NAME"
    ;;
@@end@@
  install)
@@if HAS_EXE@@
    install -d "${DESTDIR:-}$PREFIX/bin"
    install -m 755 "build/$NAME" "${DESTDIR:-}$PREFIX/bin/$NAME"
    echo "installed: ${DESTDIR:-}$PREFIX/bin/$NAME"
@@end@@
@@if HAS_LIB@@
    install -d "${DESTDIR:-}$PREFIX/lib" "${DESTDIR:-}$PREFIX/include"
    install -m 644 "build/lib$NAME.a" "${DESTDIR:-}$PREFIX/lib/lib$NAME.a"
    cp -R "include/$NAME" "${DESTDIR:-}$PREFIX/include/"
    echo "installed: ${DESTDIR:-}$PREFIX/lib/lib$NAME.a and include/$NAME/"
@@end@@
    ;;
esac
