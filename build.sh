#!/bin/bash

# Build script for Codex Quota Menu
# Creates a standalone macOS .app bundle

set -e

PRODUCT_NAME=\"codex-quota-menu\"
BUNDLE_ID=\"com.ashex351.codex-quota-menu\"
VERSION=\"1.0.0\"
MACOS_VERSION=\"15.5\"

echo \"🔨 Building $PRODUCT_NAME v$VERSION...\"

# Build release binary
swift build -c release

# Create app bundle directory structure
APP_BUNDLE=\"$PRODUCT_NAME.app\"
CONTENTS=\"$APP_BUNDLE/Contents\"
MACOS_DIR=\"$CONTENTS/MacOS\"
RESOURCES_DIR=\"$CONTENTS/Resources\"

echo \"📦 Creating app bundle structure...\"
mkdir -p \"$MACOS_DIR\"
mkdir -p \"$RESOURCES_DIR\"

# Copy executable
cp \"./.build/release/$PRODUCT_NAME\" \"$MACOS_DIR/$PRODUCT_NAME\"
chmod +x \"$MACOS_DIR/$PRODUCT_NAME\"

# Create Info.plist
cat > \"$CONTENTS/Info.plist\" << EOF
<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">
<plist version=\"1.0\">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    
    <key>CFBundleExecutable</key>
    <string>$PRODUCT_NAME</string>
    
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    
    <key>CFBundleName</key>
    <string>Codex Quota Menu</string>
    
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    
    <key>CFBundleVersion</key>
    <string>1</string>
    
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.utilities</string>
    
    <key>LSMinimumSystemVersion</key>
    <string>$MACOS_VERSION</string>
    
    <key>LSUIElement</key>
    <true/>
    
    <key>NSAppTransportSecurity</key>
    <dict>
        <key>NSAllowsLocalNetworking</key>
        <true/>
    </dict>
    
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2026. All rights reserved.</string>
    
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    
    <key>NSRequiresIPhoneOS</key>
    <false/>
    
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
    
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo \"✅ App bundle created: $APP_BUNDLE\"
echo \"\"
echo \"📝 Next steps:\"
echo \"  1. Move to Applications:\"
echo \"     cp -r $APP_BUNDLE /Applications/\"
echo \"\"
echo \"  2. Launch:\"
echo \"     open /Applications/$APP_BUNDLE\"
echo \"\"
echo \"  3. (Optional) Create LaunchAgent for auto-start:\"
echo \"     bash create-launchagent.sh\"
