#!/bin/bash
set -e

cd "$(dirname "$0")/.."

# Build Release
echo "Building Release..."
xcodebuild -scheme Nightcap -configuration Release \
  CODE_SIGN_IDENTITY="Developer ID Application: AINTSOFT BILISIM TEKNOLOJILERI DANISMANLIK TICARET LIMITED SIRKETI (F43NXW7KHK)" \
  CODE_SIGN_STYLE=Manual \
  DEVELOPMENT_TEAM=F43NXW7KHK \
  build | tail -3

APP_PATH=~/Library/Developer/Xcode/DerivedData/Nightcap-djatlvtfapscwabaabctecsgfjzy/Build/Products/Release/Nightcap.app

# Re-sign with timestamp and strip debug entitlement
echo "Signing..."
cat > /tmp/Nightcap.entitlements << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict/>
</plist>
EOF
codesign --force --sign "Developer ID Application: AINTSOFT BILISIM TEKNOLOJILERI DANISMANLIK TICARET LIMITED SIRKETI (F43NXW7KHK)" \
  --entitlements /tmp/Nightcap.entitlements --options runtime --timestamp "$APP_PATH"

# Get version for tag
VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$APP_PATH/Contents/Info.plist")
BUILD=$(git rev-list HEAD --count)
TAG="v${VERSION}.${BUILD}"

# Create DMG with Applications alias
DMG_PATH="/tmp/Nightcap-${TAG}.dmg"
RW_DMG="/tmp/Nightcap-rw.dmg"
echo "Creating DMG..."
rm -f "$DMG_PATH" "$RW_DMG"

# Create writable DMG
hdiutil create -volname "Nightcap" -size 20m -fs HFS+ -layout NONE "$RW_DMG"
hdiutil attach "$RW_DMG" -mountpoint /Volumes/Nightcap

# Copy app and create Finder alias to Applications
cp -R "$APP_PATH" /Volumes/Nightcap/
osascript -e 'tell application "Finder" to make alias file to POSIX file "/Applications" at POSIX file "/Volumes/Nightcap"'

# Set custom icon on Applications alias
fileicon set /Volumes/Nightcap/Applications /System/Library/CoreServices/CoreTypes.bundle/Contents/Resources/ApplicationsFolderIcon.icns

# Set background and icon layout
mkdir /Volumes/Nightcap/.background
cp assets/dmg-background.png /Volumes/Nightcap/.background/background.png
osascript << 'APPLESCRIPT'
tell application "Finder"
  tell disk "Nightcap"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set the bounds of container window to {200, 120, 800, 520}
    set theViewOptions to icon view options of container window
    set arrangement of theViewOptions to not arranged
    set icon size of theViewOptions to 128
    set background picture of theViewOptions to file ".background:background.png"
    set position of item "Nightcap.app" of container window to {150, 195}
    set position of item "Applications" of container window to {450, 195}
    close
    open
    update without registering applications
    delay 2
    close
  end tell
end tell
APPLESCRIPT

# Hide extension on app
SetFile -a E /Volumes/Nightcap/Nightcap.app 2>/dev/null || true

sync
hdiutil detach /Volumes/Nightcap
hdiutil convert "$RW_DMG" -format UDZO -o "$DMG_PATH"
rm -f "$RW_DMG"

# Notarize (non-blocking — continues to release even if notarization fails)
echo "Notarizing (this may take a few minutes)..."
NOTARY_OUTPUT=$(xcrun notarytool submit "$DMG_PATH" --keychain-profile "notary-profile" --wait 2>&1) || true
echo "$NOTARY_OUTPUT"
if echo "$NOTARY_OUTPUT" | grep -q "status: Accepted"; then
  echo "Stapling..."
  xcrun stapler staple "$DMG_PATH"
else
  echo "⚠️  Notarization failed — releasing without notarization."
fi

# Tag and release
echo "Creating GitHub release ${TAG}..."
git tag -f "$TAG"
git push Github "$TAG" --force
gh release create "$TAG" "$DMG_PATH" --title "Nightcap ${TAG}" --notes "Build ${BUILD}" --latest 2>/dev/null \
  || gh release upload "$TAG" "$DMG_PATH" --clobber

echo "Done! Released ${TAG}"
