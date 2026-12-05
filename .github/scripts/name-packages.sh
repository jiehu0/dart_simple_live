#!/usr/bin/env bash
set -euo pipefail

platform=$1
cd simple_live_app
full_version=$(awk '$1 == "version:" {print $2; exit}' pubspec.yaml)
: "${full_version:?Missing app version in pubspec.yaml}"
prefix="SimpleLive-${full_version%%+*}-$platform"
out="build/packages/$platform"
mkdir -p "$out"

case "$platform" in
  Android)
    for abi in armeabi-v7a arm64-v8a x86_64; do
      cp "build/app/outputs/flutter-apk/app-$abi-release.apk" "$out/$prefix-$abi.apk"
    done
    ;;
  iOS)
    cp build/ios/iphoneos/ios_no_sign.ipa "$out/$prefix-unsigned.ipa"
    ;;
  macOS|Windows)
    case "$platform" in
      macOS) slug=macos; extension=dmg ;;
      Windows) slug=windows; extension=msix ;;
    esac
    for ext in "$extension" zip; do
      cp "build/dist/$full_version/simple_live_app-$full_version-$slug.$ext" "$out/$prefix.$ext"
    done
    ;;
  *)
    echo "Unknown platform: $platform" >&2
    exit 1
    ;;
esac

echo "name=$prefix" >> "$GITHUB_OUTPUT"
