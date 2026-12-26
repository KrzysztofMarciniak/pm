AM_CPPFLAGS = -Iinclude
AM_@@FLAGS_VAR@@ = @@STD_FLAG@@ @@WARN_FLAGS@@
AM_LDFLAGS =

if DEBUG
AM_@@FLAGS_VAR@@ += @@DEBUG_FLAGS@@
endif

if ASAN
AM_@@FLAGS_VAR@@ += @@ASAN_FLAGS@@
AM_LDFLAGS += @@ASAN_LDFLAGS@@
endif

@@if HAS_LIB@@
lib_LIBRARIES = lib@@NAME@@.a
lib@@NAME_CANON@@_a_SOURCES = src/@@NAME@@.@@SRC_EXT@@
@@NAME_CANON@@includedir = $(includedir)/@@NAME@@
@@NAME_CANON@@include_HEADERS = include/@@NAME@@/@@NAME@@.@@HDR_EXT@@

@@end@@
@@if HAS_EXE@@
bin_PROGRAMS = @@NAME@@
@@NAME_CANON@@_SOURCES = src/main.@@SRC_EXT@@
@@if HAS_LIB@@
@@NAME_CANON@@_LDADD = lib@@NAME@@.a
@@end@@

@@end@@
@@if HAS_TESTS@@
check_PROGRAMS = test_main
test_main_SOURCES = tests/test_main.@@SRC_EXT@@
@@if HAS_LIB@@
test_main_LDADD = lib@@NAME@@.a @@TEST_LIBS@@
@@else@@
test_main_LDADD = @@TEST_LIBS@@
@@end@@
TESTS = test_main

@@end@@
.PHONY: format lint help

# automake builds at the top level; mirror results into build/ like the other
# build modes do.
all-local: $(bin_PROGRAMS) $(lib_LIBRARIES)
	@mkdir -p build
@@if HAS_EXE@@
	@cp -f @@NAME@@$(EXEEXT) build/
@@end@@
@@if HAS_LIB@@
	@cp -f lib@@NAME@@.a build/
@@end@@

clean-local:
	rm -rf build

format:
	@./scripts/format.sh

lint:
	@./scripts/lint.sh

help:
	@echo "targets: all check install format lint clean distclean"
