# Bookish Cactus adapter

The internal app uses Cactus v2.0.1 for on-device transcription. Native source
is pinned to `7e7eada40c387736dec138db003ab38f028f3a15`. The store app has
no Cactus dependency.

## Build from a clone

Install Flutter 3.47+ with Dart 3.13+, Git, and CMake. Android needs SDK 37 and
an NDK. iOS needs Xcode; its simulator build needs an Apple Silicon Mac.

```sh
git clone https://github.com/Foxpace/BookishPlayer.git
cd BookishPlayer
flutter pub get
```

Run the app build commands from the repository root. The first build fetches
the pinned commit from the official [Cactus Engine repository](https://github.com/cactus-compute/engine)
and verifies it before applying patches. Later builds reuse the package's
native checkout.

### Android arm64

Set `ANDROID_NDK_HOME` to your installed NDK. Replace `VERSION` in this macOS
example:

```sh
export ANDROID_NDK_HOME="$HOME/Library/Android/sdk/ndk/VERSION"
test -f "$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake"
(cd apps/internal && flutter build apk --debug --target-platform android-arm64)
```

Android release builds are unsigned. Use a debug build for local installation.
The GitHub release workflow signs only the store app.

### iOS arm64

```sh
(cd apps/internal && flutter build ios --simulator --no-codesign)
```

For a physical device, copy `signing/ios/Signing.local.xcconfig.example` to
`signing/ios/Signing.local.xcconfig`, enter your Apple team ID, and run the
internal app on the device. Cactus needs iOS 16.4+.

## How it works

Flutter finds `hook/build.dart` through the internal app's package dependency.
The hook checks the requested architecture, runs `hook/native/build_cactus.sh`
when needed, and registers the resulting library as a bundled code asset. Flutter
puts `libcactus_engine.so` in the Android APK or `cactus.framework` in the iOS
app. `lib/src/vendor/cactus.dart` opens that library and calls the C API.

The script checks out Cactus in this package's ignored `build/cactus-v2.0.1/`
directory, applies the patches in `hook/native/`, and builds the library.
The patches disable telemetry initialization and cloud handoff, and
export the C functions that Dart FFI calls on Android. Cactus is not packaged
through a separate Swift package or copied into Android `jniLibs` by hand.

## Caveats

- This adapter supports arm64 only. Android needs
  `--target-platform android-arm64`. The internal iOS `.xcconfig` files exclude
  x86_64 simulators; Intel Mac simulators are unsupported.
- A fresh build needs network access for the Cactus source. Speech models are
  separate downloads inside the app. Transcription runs locally afterward.
- The hook rebuilds when the binary is missing or older than the build script,
  either patch, or the C++ wrapper. If you edit the downloaded Cactus source,
  run `bash hook/native/build_cactus.sh android` or
  `bash hook/native/build_cactus.sh apple` from `packages/bookish_cactus_transcription/`
  before rebuilding the app.
- If the script reports an unexpected revision or patch failure, inspect local
  edits in `build/cactus-v2.0.1/` before removing that generated checkout.
- When upgrading Cactus, update the pinned commit, patches, hook paths, FFI
  bindings, and model format together. Keep the adapter out of `apps/store`;
  check with `bash tool/test_store_dependencies.sh`.

## Models and inference

The app offers pinned Whisper base and Parakeet TDT 0.6B v2/v3 CQ4 bundles.
Other published speech archives have not been verified with this pinned Cactus
runtime. Models live under `cactus-v2.0.1/models`; users must redownload after
migrating from the old plugin. Saved tiny selections fall back to base.

Parakeet v2 is pinned to `88c3feb72d82b345ba0514f80acff39221d78224` and
v3 to `26fa0fdba867416e6df970c517ac95c9bdce7c4b`, both transpiled for Cactus
v2.0.1. The previously pinned v2 revision `6d51da57ffd417d6418f631e453bdc2f4e29ecff`
targets Cactus v2.2.0 and fails during graph loading. Its completion marker
is rejected after this fix, so download Parakeet v2 again in Settings. Existing
v3 downloads remain valid. Do not select an archive solely by its filename;
check its target runtime and run native transcription before changing a pin.

FFmpeg decodes the selected passage to 16 kHz mono PCM. Whisper probes the
language before transcription and uses the model's configured prompt if the
probe is inconclusive; Parakeet transcribes directly. Inference runs
in an isolate, one request at a time. Each request loads and releases its
model, and temporary audio is removed afterward.

References: [Flutter native code hooks](https://docs.flutter.dev/platform-integration/bind-native-code),
[Cactus Engine v2.0.1 native source](https://github.com/cactus-compute/engine/tree/7e7eada40c387736dec138db003ab38f028f3a15).
