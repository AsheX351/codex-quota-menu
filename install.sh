#!/bin/bash

# One-command installation script for Codex Quota Menu
# Usage: bash install.sh

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🔧 Codex Quota Menu - Installer${NC}"
echo "========================================"

# Check if Codex is installed
if [ ! -d "/Applications/Codex.app" ]; then
    echo -e "${RED}❌ Error: Codex.app not found at /Applications/Codex.app${NC}"
    echo "Please install Codex first from https://codex.ai"
    exit 1
fi

echo -e "${GREEN}✓ Codex.app found${NC}"

# Check if Swift is installed
if ! command -v swift &> /dev/null; then
    echo -e "${RED}❌ Error: Swift not installed${NC}"
    echo "Install Xcode Command Line Tools: xcode-select --install"
    exit 1
fi

echo -e "${GREEN}✓ Swift found: $(swift --version | head -1)${NC}"

# Create temporary directory
TEMP_DIR=$(mktemp -d)
echo -e "${BLUE}📁 Working in: $TEMP_DIR${NC}"
trap "rm -rf $TEMP_DIR" EXIT

cd "$TEMP_DIR"

# Clone repository
echo -e "${BLUE}📥 Cloning repository...${NC}"
git clone --depth 1 https://github.com/AsheX351/codex-quota-menu.git
cd codex-quota-menu

# Build
echo -e "${BLUE}🔨 Building application...${NC}"
swift build -c release

# Create app bundle
echo -e "${BLUE}📦 Creating app bundle...${NC}"

PRODUCT_NAME="codex-quota-menu"
BUNDLE_ID="com.ashex351.codex-quota-menu"
VERSION="1.0.0"
MACOS_VERSION="15.5"

APP_BUNDLE="$PRODUCT_NAME.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS/MacOS"
RESOURCES_DIR="$CONTENTS/Resources"

mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# Copy executable
cp "./.build/release/$PRODUCT_NAME" "$MACOS_DIR/$PRODUCT_NAME"
chmod +x "$MACOS_DIR/$PRODUCT_NAME"

# Create Info.plist
cat > "$CONTENTS/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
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
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo -e "${GREEN}✓ App bundle created${NC}"

# Install to /Applications
echo -e "${BLUE}📋 Installing to /Applications...${NC}"
rm -rf /Applications/$APP_BUNDLE 2>/dev/null || true
cp -r "$APP_BUNDLE" /Applications/
chmod -R +x /Applications/$APP_BUNDLE/Contents/MacOS/

echo -e "${GREEN}✓ Installed to /Applications/$APP_BUNDLE${NC}"

# Ask about auto-start
echo ""
echo -e "${YELLOW}🔄 Enable auto-start on login? (y/n)${NC}"
read -r response

if [[ "$response" =~ ^[Yy]$ ]]; then
    echo -e "${BLUE}⚙️ Setting up LaunchAgent...${NC}"
    
    LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
    LAUNCH_AGENT_NAME="com.ashex351.codex-quota-menu"
    
    mkdir -p "$LAUNCH_AGENTS_DIR"
    
    cat > "$LAUNCH_AGENTS_DIR/$LAUNCH_AGENT_NAME.plist" << EOF2
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LAUNCH_AGENT_NAME</string>
    <key>ProgramArguments</key>
    <array>
        <string>/Applications/$APP_BUNDLE/Contents/MacOS/codex-quota-menu</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/tmp/$LAUNCH_AGENT_NAME.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/$LAUNCH_AGENT_NAME.error.log</string>
    <key>KeepAlive</key>
    <dict>
        <key>SuccessfulExit</key>
        <false/>
    </dict>
</dict>
</plist>
EOF2

    launchctl load "$LAUNCH_AGENTS_DIR/$LAUNCH_AGENT_NAME.plist"
    echo -e "${GREEN}✓ Auto-start enabled${NC}"
fi

# Launch app
echo ""
echo -e "${BLUE}🚀 Launching application...${NC}"
open /Applications/$APP_BUNDLE

echo ""
echo -e "${GREEN}✅ Installation complete!${NC}"
echo ""
echo "📊 Codex Quota Menu is now running:"
echo "   • Menu bar: Look for 'Codex' icon in top-right"
echo "   • Touch Bar: See two progress bars on Touch Bar"
echo "   • Refresh: Every 60 seconds automatically"
echo ""
echo "📝 To view logs:"
echo "   tail -f /tmp/com.ashex351.codex-quota-menu.log"
echo ""
echo "🛑 To stop auto-start:"
echo "   launchctl unload ~/Library/LaunchAgents/com.ashex351.codex-quota-menu.plist"
echo ""
echo "🗑️  To uninstall:"
echo "   rm -rf /Applications/codex-quota-menu.app"
echo "   launchctl unload ~/Library/LaunchAgents/com.ashex351.codex-quota-menu.plist 2>/dev/null || true"
