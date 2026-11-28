# laika_deps

Prebuilt protobuf with abseil for laika_cpp, so no machine and no CI job compiles them again.

`VERSION` holds the protobuf version, the same as `PROTOC_VERSION` in `laika_cpp/CMakeLists.txt`.
A push that changes it builds every platform and publishes the release `protobuf-<version>`:

| Asset | Runner |
|---|---|
| `protobuf-<version>-linux-x64.tar.gz` | ubuntu-22.04 |
| `protobuf-<version>-macos-arm64.tar.gz` | macos-15 |
| `protobuf-<version>-macos-x64.tar.gz` | macos-15-intel |
| `protobuf-<version>-windows-x64.tar.gz` | windows-latest, Release and Debug (`d` suffix) |

Each archive is an install prefix: static, C++23, PIC, protoc and libprotoc included, macOS 13.0 and up.
`laika/bash/deps_protobuf.sh <version>` unpacks it to `~/.cache/laika-deps/protobuf-<version>`, where
laika_cpp finds it; CI passes the unpacked folder as `LAIKA_DEPS_PREFIX`.
