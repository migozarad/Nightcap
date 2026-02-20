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
BUILD=$(/usr/libexec/PlistBuddy -c "Print CFBundleVersion" "$APP_PATH/Contents/Info.plist")
TAG="v${VERSION}.${BUILD}"

# Create DMG
DMG_PATH="/tmp/Nightcap-${TAG}.dmg"
echo "Creating DMG..."
rm -f "$DMG_PATH"
hdiutil create -volname "Nightcap" -srcfolder "$APP_PATH" -ov -format UDZO "$DMG_PATH"

# Notarize
echo "Notarizing (this may take a few minutes)..."
xcrun notarytool submit "$DMG_PATH" --keychain-profile "Nightcap-Notarize" --wait

# Staple
echo "Stapling..."
xcrun stapler staple "$DMG_PATH"

# Tag and release
echo "Creating GitHub release ${TAG}..."
git tag -f "$TAG"
git push Github "$TAG" --force
gh release create "$TAG" "$DMG_PATH" --title "Nightcap ${TAG}" --notes "Build ${BUILD}" --latest 2>/dev/null \
  || gh release upload "$TAG" "$DMG_PATH" --clobber

echo "Done! Released ${TAG}"
