#!/bin/sh
# usage: configure.sh <src-dir> <build-dir> [extra compile flags]
#   LLVM         clang 22 for AIX            (default /opt/llvm-22)
#   LIBCXX       libc++ 22, built for AIX    (required)
#   MALLOC0_OBJ  see compat/README.md        (required)
# Add -mno-mma to the flags for a build without MMA.
set -e
. "$(dirname "$0")/env.sh"
[ $# -ge 2 ] || { echo "usage: $0 <src-dir> <build-dir> [extra compile flags]" >&2; exit 2; }
S=$1; B=$2; shift 2; X="$*"
LLVM=${LLVM:-/opt/llvm-22}
: "${LIBCXX:?set LIBCXX to the libc++ directory}" "${MALLOC0_OBJ:?set MALLOC0_OBJ, see compat/README.md}"
cmake -S "$S" -B "$B" -G Ninja \
 -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
 -DCMAKE_C_COMPILER="$LLVM/bin/clang" -DCMAKE_CXX_COMPILER="$LLVM/bin/clang++" \
 -DCMAKE_C_FLAGS="-m64 $X" \
 -DCMAKE_CXX_FLAGS="-m64 -D__LIBC_NO_CPP_MATH_OVERLOADS__ -nostdinc++ -isystem $LIBCXX/include/c++/v1 $X" \
 -DCMAKE_EXE_LINKER_FLAGS="-m64 -nostdlib++ -L$LIBCXX/lib -Wl,-blibpath:$LIBCXX/lib:/usr/lib:/lib -Wl,-bbigtoc $MALLOC0_OBJ" \
 -DCMAKE_CXX_STANDARD_LIBRARIES="-lc++ -lc++abi -lunwind -lpthread" \
 -DGGML_NATIVE=OFF -DGGML_CPU_POWERPC_CPUTYPE=power10 \
 -DGGML_OPENMP=OFF -DGGML_CCACHE=OFF \
 -DSD_WEBP=OFF -DSD_WEBM=OFF -DSD_OPENSSL=OFF
