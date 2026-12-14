#!/bin/sh

set -e -o pipefail

# Valgrind sets `-fno-stack-protector`.
export CFLAGS="$(echo "${CFLAGS}" | sed 's/-fstack-protector-strong//g')"
export CXXFLAGS="$(echo "${CXXFLAGS}" | sed 's/-fstack-protector-strong//g')"

# Valgrind picks the optimisation level of each part itself, and CFLAGS come
# last on the command line. With -O3, GCC 15 vectorises the replacements of
# strnlen and others, and memcheck reports errors in correct programs.
# See https://bugs.kde.org/show_bug.cgi?id=529975
export CFLAGS="$(echo "${CFLAGS}" | sed -E 's/(^| )(-O[0-9]|-ftree-vectorize)//g')"
export CXXFLAGS="$(echo "${CXXFLAGS}" | sed -E 's/(^| )(-O[0-9]|-ftree-vectorize)//g')"

autoreconf -ivf

# Patch Valgrind to use the macOS SDK for mach headers.
if [ "$(uname)" == "Darwin" ]
then
    MACH_INC="/usr/include/mach/"
    sed -i.bak -e \
        "s@${MACH_INC}@${CONDA_BUILD_SYSROOT}/${MACH_INC}@g" \
        "${SRC_DIR}/coregrind/Makefile.in"
fi

./configure --prefix=${PREFIX} --disable-dependency-tracking --enable-only64bit

ls -l coregrind
cat coregrind/link_tool_exe_linux

make
#make check
make install
