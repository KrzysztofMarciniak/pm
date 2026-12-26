cmake_minimum_required(VERSION 3.15)

# Pick the compiler pm detected unless -DCMAKE_@@CMAKE_LANG@@_COMPILER=... was given.
if(NOT DEFINED CMAKE_@@CMAKE_LANG@@_COMPILER)
  set(CMAKE_@@CMAKE_LANG@@_COMPILER "@@CC@@")
endif()

project(@@NAME@@ LANGUAGES @@CMAKE_LANG@@)

@@if STD_FLAG@@
set(CMAKE_@@CMAKE_STD_VAR@@_STANDARD @@CMAKE_STD_NUM@@)
set(CMAKE_@@CMAKE_STD_VAR@@_STANDARD_REQUIRED ON)

@@end@@
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
  set(CMAKE_INSTALL_PREFIX "/usr/local" CACHE PATH "install prefix" FORCE)
endif()

if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

option(ENABLE_ASAN "Build with sanitizers / bounds checking" OFF)

# Must be set before targets are defined, or compile_commands.json is not emitted.
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

file(GLOB ALL_SOURCES "src/*.@@SRC_EXT@@")
set(LIB_SOURCES ${ALL_SOURCES})
list(FILTER LIB_SOURCES EXCLUDE REGEX "/main\\.@@SRC_EXT@@$")

set(PROJECT_TARGETS)

@@if HAS_LIB@@
add_library(@@NAME_CANON@@_lib STATIC ${LIB_SOURCES})
set_target_properties(@@NAME_CANON@@_lib PROPERTIES
  OUTPUT_NAME @@NAME@@
  ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")
list(APPEND PROJECT_TARGETS @@NAME_CANON@@_lib)

@@end@@
@@if HAS_EXE@@
@@if HAS_LIB@@
add_executable(@@NAME@@ src/main.@@SRC_EXT@@)
target_link_libraries(@@NAME@@ PRIVATE @@NAME_CANON@@_lib)
@@else@@
add_executable(@@NAME@@ ${ALL_SOURCES})
@@end@@
set_target_properties(@@NAME@@ PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")
list(APPEND PROJECT_TARGETS @@NAME@@)

@@end@@
foreach(t ${PROJECT_TARGETS})
  target_include_directories(${t} PRIVATE include)
  target_compile_options(${t} PRIVATE @@WARN_FLAGS@@ @@LIBC_CFLAGS@@)
@@if HAS_ASAN@@
  if(ENABLE_ASAN)
    target_compile_options(${t} PRIVATE @@ASAN_FLAGS@@)
    target_link_options(${t} PRIVATE @@ASAN_LDFLAGS@@)
  endif()
@@end@@
endforeach()

# Symlink compile_commands.json into the source root so clangd finds it.
if(NOT CMAKE_HOST_WIN32)
  file(CREATE_LINK "${CMAKE_BINARY_DIR}/compile_commands.json"
       "${CMAKE_SOURCE_DIR}/compile_commands.json" SYMBOLIC)
endif()

# Install into /usr/local unless --prefix says otherwise.
@@if HAS_EXE@@
install(TARGETS @@NAME@@ RUNTIME DESTINATION bin)
@@end@@
@@if HAS_LIB@@
install(TARGETS @@NAME_CANON@@_lib ARCHIVE DESTINATION lib)
install(DIRECTORY include/@@NAME@@ DESTINATION include)
@@end@@

add_custom_target(format COMMAND ${CMAKE_SOURCE_DIR}/scripts/format.sh)
add_custom_target(lint COMMAND ${CMAKE_SOURCE_DIR}/scripts/lint.sh)

@@if HAS_TESTS@@
enable_testing()
file(GLOB TEST_SOURCES "tests/*.@@SRC_EXT@@" "tests/vendor/*.@@SRC_EXT@@")
add_executable(@@NAME_CANON@@_tests ${TEST_SOURCES} ${LIB_SOURCES})
target_include_directories(@@NAME_CANON@@_tests PRIVATE include tests tests/vendor)
target_compile_options(@@NAME_CANON@@_tests PRIVATE @@WARN_FLAGS@@ @@LIBC_CFLAGS@@)
@@if TEST_LIBS@@
target_link_libraries(@@NAME_CANON@@_tests PRIVATE @@TEST_LIBS@@)
@@end@@
set_target_properties(@@NAME_CANON@@_tests PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")
add_test(NAME @@NAME@@ COMMAND @@NAME_CANON@@_tests)
@@end@@
