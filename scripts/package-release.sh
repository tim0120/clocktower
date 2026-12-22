#!/bin/zsh
# Package a standalone universal app without running the local installer.
set -euo pipefail
cd "${0:A:h:h}"
root="$PWD"
version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Info.plist)"
name="Clocktower-$version-universal"
mkdir -p .build dist
stage="$(mktemp -d "$root/.build/package.XXXXXXXX")"
trap 'rm -r -- "$stage"' EXIT
contents="$stage/$name/Clocktower.app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources"

# Keep standalone builds separate from the source installer's app group build.
for arch in arm64 x86_64; do
    args=(-c release --product Clocktower --scratch-path "$root/.build/standalone-$arch"
          --triple "$arch-apple-macosx13.0" -Xswiftc -DCLOCKTOWER_STANDALONE)
    xcrun swift build "${args[@]}"
    bin_dir="$(xcrun swift build "${args[@]}" --show-bin-path)"
    cp "$bin_dir/Clocktower" "$stage/Clocktower-$arch"
done
xcrun lipo -create "$stage/Clocktower-arm64" "$stage/Clocktower-x86_64" \
    -output "$contents/MacOS/Clocktower"
xcrun swiftc -parse-as-library Sources/ClocktowerIcon.swift scripts/generate_icon.swift \
    -o "$stage/GenerateIcon"
"$stage/GenerateIcon" "$stage/AppIcon.iconset"
iconutil -c icns "$stage/AppIcon.iconset" -o "$contents/Resources/AppIcon.icns"
cp Info.plist "$contents/Info.plist"
cp LICENSE "$contents/Resources/LICENSE.txt"
cp Docs/INSTALL.txt "$stage/$name/INSTALL.txt"
plutil -lint "$contents/Info.plist" scripts/Standalone.entitlements
codesign --force --sign - --entitlements scripts/Standalone.entitlements "$contents:h"

verify_app() {
    local app="$1"
    local executable="$app/Contents/MacOS/Clocktower"
    codesign --verify --strict --all-architectures "$app"
    xcrun lipo "$executable" -verify_arch arm64
    xcrun lipo "$executable" -verify_arch x86_64
    [[ "$("$executable" --version)" == "Clocktower $version" ]]
}

verify_app "$contents:h"
ditto -c -k --norsrc --noextattr --keepParent "$stage/$name" "$stage/$name.zip"
ditto -x -k "$stage/$name.zip" "$stage/verify"
verify_app "$stage/verify/$name/Clocktower.app"

# Only the disk image needs an Applications shortcut.
ln -s /Applications "$stage/$name/Applications"
hdiutil create -volname "Clocktower $version" -srcfolder "$stage/$name" \
    -format UDZO "$stage/$name.dmg"
hdiutil verify "$stage/$name.dmg"
(
    cd "$stage"
    shasum -a 256 "$name.dmg" "$name.zip" > SHA256SUMS.txt
    mv "$name.dmg" "$name.zip" SHA256SUMS.txt "$root/dist/"
)
echo "Release packages are available in $root/dist"
