#!/usr/bin/env bash
set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
store_root="$repository_root/apps/store"

cd "$store_root"
bash "$repository_root/tool/verify_store_dependencies.sh"

verify_archive() {
  local artifact="$1"
  local contents
  contents="$(unzip -Z1 "$artifact")"
  if grep -Eiq 'cactus|ffmpeg|libav(codec|device|filter|format|util)|libsw(resample|scale)|whisper' <<< "$contents"; then
    echo "Store artifact contains a forbidden transcription native artifact." >&2
    exit 1
  fi
}

case "${1:-}" in
  android)
    flutter build appbundle --release
    verify_archive build/app/outputs/bundle/release/app-release.aab
    ;;
  android-unsigned)
    version_name="${2:?Missing version name}"
    version_code="${3:?Missing version code}"
    # Flutter's Gradle plugin reads each Dart define as a base64 string.
    app_version_define="$(printf 'BOOKISH_VERSION=%s+%s' "$version_name" "$version_code" | base64)"
    # Regenerate the release plugin registrant without debug-only plugins such as Patrol.
    flutter build apk --release --config-only
    ./android/gradlew --no-daemon -p android :app:assembleRelease :app:bundleRelease \
      -PbookishVersionName="$version_name" \
      -PbookishVersionCode="$version_code" \
      -Pdart-defines="$app_version_define"
    verify_archive build/app/outputs/apk/release/app-release-unsigned.apk
    verify_archive build/app/outputs/bundle/release/app-release.aab
    ;;
  ios)
    flutter build ipa --release
    ipa_path="$(find build/ios/ipa -maxdepth 1 -name '*.ipa' -print -quit)"
    if [[ -z "$ipa_path" ]]; then
      echo "Flutter did not produce an IPA to verify." >&2
      exit 1
    fi
    verify_archive "$ipa_path"
    ;;
  *)
    echo "Usage: tool/build_store.sh <android|ios|android-unsigned VERSION CODE>" >&2
    exit 64
    ;;
esac
