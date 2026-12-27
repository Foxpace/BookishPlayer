#!/usr/bin/env bash
set -euo pipefail

native_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
package_root="$(cd "$native_dir/../.." && pwd)"
platform="${1:?Usage: bash hook/native/build_cactus.sh android|apple}"
case "$platform" in android|apple) ;; *) exit 2 ;; esac

# Cactus Engine v2.0.1
revision=7e7eada40c387736dec138db003ab38f028f3a15
source_dir="$package_root/build/cactus-v2.0.1"
if [[ ! -d "$source_dir/.git" ]]; then
  git init -q "$source_dir"
fi
if ! git -C "$source_dir" rev-parse --verify --quiet HEAD >/dev/null; then
  git -C "$source_dir" fetch --depth 1 --no-tags https://github.com/cactus-compute/engine.git "$revision"
  git -C "$source_dir" checkout --detach "$revision"
fi
[[ "$(git -C "$source_dir" rev-parse HEAD)" == "$revision" ]] || {
  echo 'Unexpected Cactus revision.' >&2; exit 1;
}
for patch in "$native_dir/cactus-v2-local-only.patch" "$native_dir/cactus-v2-ffi-exports.patch"; do
  if ! git -C "$source_dir" apply --reverse --check "$patch" 2>/dev/null; then
    git -C "$source_dir" apply "$patch"
  fi
done

if [[ "$platform" == android ]]; then
  if [[ ! -f "${ANDROID_NDK_HOME:-}/build/cmake/android.toolchain.cmake" ]]; then
    echo "Set ANDROID_NDK_HOME to an installed Android NDK directory." >&2
    exit 1
  fi
  BOOKISH_CACTUS_FFI_SOURCE="$native_dir/cactus_ffi_exports.cpp" bash -e "$source_dir/android/build.sh"
  binary="$source_dir/android/libcactus_engine.so"
  nm_tool=("$ANDROID_NDK_HOME"/toolchains/llvm/prebuilt/*/bin/llvm-nm)
  exported_symbols="$("${nm_tool[0]}" -D --defined-only "$binary")"
  for symbol in bookish_cactus_init bookish_cactus_destroy bookish_cactus_transcribe bookish_cactus_get_last_error; do
    if ! grep -q " $symbol$" <<< "$exported_symbols"; then
      echo "Missing Android FFI export: $symbol" >&2
      exit 1
    fi
  done
else
  BUILD_STATIC=false bash -e "$source_dir/apple/build.sh"
  for slice in ios-arm64 ios-arm64-simulator; do
    binary="$source_dir/apple/cactus-ios.xcframework/$slice/cactus.framework/cactus"
    exported_symbols="$(nm -gU "$binary")"
    for symbol in cactus_init cactus_destroy cactus_transcribe cactus_get_last_error; do
      if ! grep -q " _$symbol$" <<< "$exported_symbols"; then
        echo "Missing iOS FFI export in $slice: $symbol" >&2
        exit 1
      fi
    done
  done
fi
