#!/usr/bin/env bash
set -euo pipefail

VERSION=${1:?protobuf version, e.g. 36.2}
PLATFORM=${2:?platform, e.g. linux-x64}
HERE=$(cygpath -m "$(pwd)" 2>/dev/null || pwd)
ROOT=$HERE/work
SRC=$ROOT/src/protobuf-$VERSION
PREFIX=$ROOT/protobuf-$VERSION
ARCHIVE=protobuf-$VERSION-$PLATFORM.tar.gz

git clone -q --depth 1 --branch "v$VERSION" https://github.com/protocolbuffers/protobuf.git "$SRC"
ABSL_VERSION=$(sed -n 's/^set(abseil-cpp-version "\(.*\)")/\1/p' "$SRC/cmake/dependencies.cmake")
git clone -q --depth 1 --branch "$ABSL_VERSION" https://github.com/abseil/abseil-cpp.git "$ROOT/src/abseil-cpp-$ABSL_VERSION"

# Same switches as laika/bash/deps_protobuf.sh: C++23, PIC, static, protoc and libprotoc included.
# Debug libraries carry a d suffix, so on Windows one prefix holds Release and Debug.
CONFIGS=(Release)
[[ $PLATFORM == windows-* ]] && CONFIGS=(Release Debug)
for CONFIG in "${CONFIGS[@]}"; do
    BUILD=$ROOT/build-$CONFIG
    cmake -S "$SRC" -B "$BUILD" \
        -DCMAKE_BUILD_TYPE="$CONFIG" \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DCMAKE_CXX_STANDARD=23 \
        -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
        -DCMAKE_DEBUG_POSTFIX=d \
        -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 \
        -DABSL_PROPAGATE_CXX_STD=ON \
        -Dprotobuf_BUILD_TESTS=OFF \
        -Dprotobuf_BUILD_EXAMPLES=OFF \
        -Dprotobuf_WITH_ZLIB=OFF \
        -Dprotobuf_MSVC_STATIC_RUNTIME=OFF \
        -Dprotobuf_BUILD_SHARED_LIBS=OFF \
        -Dprotobuf_BUILD_PROTOC_BINARIES=ON \
        -Dprotobuf_BUILD_LIBPROTOC=ON \
        -Dprotobuf_INSTALL=ON \
        -Dprotobuf_FORCE_FETCH_DEPENDENCIES=ON \
        -DFETCHCONTENT_SOURCE_DIR_ABSL="$ROOT/src/abseil-cpp-$ABSL_VERSION"
    cmake --build "$BUILD" --config "$CONFIG" --parallel 4
    cmake --install "$BUILD" --config "$CONFIG"
done

touch "$PREFIX/.laika-deps-ok"
# relative paths: GNU tar on Windows reads D:/ as a remote host
tar -czf "$ARCHIVE" -C "work/protobuf-$VERSION" .

# description: build protobuf <version> with abseil and pack the install for one platform.
#
# directory: cd laika_deps
# run: bash build.sh 36.2 linux-x64
# result: protobuf-36.2-linux-x64.tar.gz, the prefix laika/bash/deps_protobuf.sh unpacks to ~/.cache/laika-deps/protobuf-36.2.
