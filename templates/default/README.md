# @@NAME@@

Short description of what @@NAME@@ does.

## Requirements

- A @@LANG@@ compiler (detected: @@CC@@, @@FLAVOR@@)
@@if BUILD_CMAKE@@
- CMake >= 3.15
@@end@@
@@if BUILD_AUTOCONF@@
- autoconf, automake
@@end@@

## Build

```sh
@@if BUILD_MAKE@@
make          # build
make test     # build and run tests/
make debug    # -g (run make clean first)
sudo make install  # into /usr/local/bin, /usr/local/lib, /usr/local/include
make clean
@@end@@
@@if BUILD_CONFIGURE@@
./configure                 # probe compiler, write config.mk
./configure --prefix=/usr/local
./configure --enable-debug
make
sudo make install
@@end@@
@@if BUILD_CMAKE@@
cmake -B build              # add -DCMAKE_@@CMAKE_LANG@@_COMPILER=clang to switch compiler
cmake --build build
sudo cmake --install build  # into /usr/local
@@end@@
@@if BUILD_SH@@
./build.sh          # build
./build.sh test     # build and run tests/
./build.sh debug    # -g
sudo ./build.sh install  # into /usr/local
./build.sh clean
@@end@@
@@if BUILD_AUTOCONF@@
./bootstrap
CC=clang ./configure        # prefix defaults to /usr/local
make
sudo make install
@@end@@
```

@@if HAS_LIB@@
## Library

`include/@@NAME@@/@@NAME@@.@@HDR_EXT@@` is the public interface of `lib@@NAME@@.a`: anything declared
there can be called by other programs and by `tests/`. After install:

```sh
@@if IS_C@@
cc app.c -I/usr/local/include -L/usr/local/lib -l@@NAME@@
@@else@@
c++ app.cpp -I/usr/local/include -L/usr/local/lib -l@@NAME@@
@@end@@
```

@@end@@
## Formatting & linting

```sh
scripts/format.sh   # clang-format -i
scripts/lint.sh     # clang-tidy
```

@@if HAS_TOOLS@@
## Dependencies, docs and checks

```sh
@@if USE_CONAN@@
scripts/tools.sh deps        # Conan: install what conanfile.txt requires
@@end@@
@@if USE_DOXYGEN@@
scripts/tools.sh docs        # Doxygen, into docs/api/
@@end@@
@@if USE_FLAWFINDER@@
scripts/tools.sh flawfinder  # fails on risk level 4+
@@end@@
@@if USE_ANALYZER@@
scripts/tools.sh analyze     # Clang Static Analyzer
@@end@@
@@if USE_VALGRIND@@
scripts/tools.sh valgrind    # memory check, build first
@@end@@
```

@@if USE_CONAN@@
@@if BUILD_CMAKE@@
After `deps`, configure with `-DCMAKE_TOOLCHAIN_FILE=.conan/conan_toolchain.cmake`
and add `find_package()` / `target_link_libraries()` for each dependency.

@@end@@
@@if BUILD_AUTOCONF@@
After `deps`, run `. .conan/conanautotoolsdeps.sh` before `./configure`.

@@end@@
@@end@@
@@end@@
## Project layout

```
src/        source files
include/    public headers
examples/   example programs
tests/      unit tests
docs/       documentation
```

@@if HAS_LICENSE@@
## License

Licensed under @@LICENSE@@ - see [LICENSE](LICENSE).
@@end@@
