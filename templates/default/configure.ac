AC_INIT([@@NAME@@], [1.0])
@@if HAS_EXE@@
AC_CONFIG_SRCDIR([src/main.@@SRC_EXT@@])
@@else@@
AC_CONFIG_SRCDIR([src/@@NAME@@.@@SRC_EXT@@])
@@end@@
AM_INIT_AUTOMAKE([-Wall -Werror foreign subdir-objects])
AC_PREFIX_DEFAULT([/usr/local])
@@if IS_C@@
AC_PROG_CC
@@else@@
AC_PROG_CXX
@@end@@
@@if HAS_LIB@@
AM_PROG_AR
AC_PROG_RANLIB
@@end@@
AC_ARG_ENABLE([debug], AS_HELP_STRING([--enable-debug], [Build with debug symbols]), [DEBUG=$enableval], [DEBUG=no])
AC_ARG_ENABLE([asan], AS_HELP_STRING([--enable-asan], [Build with ASAN/UBSAN]), [ASAN=$enableval], [ASAN=no])
AM_CONDITIONAL([DEBUG], [test "x$DEBUG" = "xyes"])
AM_CONDITIONAL([ASAN], [test "x$ASAN" = "xyes"])
AC_CONFIG_FILES([Makefile])
AC_OUTPUT
