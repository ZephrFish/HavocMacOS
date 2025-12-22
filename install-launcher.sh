#!/bin/bash

# install-launcher.sh
# Creates a macOS application bundle for Havoc Client

set -e

# Configuration
APP_NAME="Havoc"
APP_BUNDLE="$APP_NAME.app"
HAVOC_CLIENT_PATH="$(pwd)"
HAVOC_EXEC="$HAVOC_CLIENT_PATH/Havoc"
APP_INSTALL_PATH="/Applications/$APP_BUNDLE"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Creating macOS app bundle for Havoc Client${NC}"
echo "============================================"

# Check if Havoc executable exists
if [ ! -f "$HAVOC_EXEC" ]; then
    echo -e "${RED}Error: Havoc executable not found at $HAVOC_EXEC${NC}"
    echo -e "${YELLOW}Please build Havoc first using 'make'${NC}"
    exit 1
fi

# Check if running on macOS
if [ "$(uname)" != "Darwin" ]; then
    echo -e "${RED}Error: This script is designed for macOS only${NC}"
    exit 1
fi

# Create temporary app bundle structure
TEMP_DIR=$(mktemp -d)
TEMP_APP="$TEMP_DIR/$APP_BUNDLE"

echo -e "${YELLOW}Creating app bundle structure...${NC}"
mkdir -p "$TEMP_APP/Contents/MacOS"
mkdir -p "$TEMP_APP/Contents/Resources"

# Create launcher script
echo -e "${YELLOW}Creating launcher script...${NC}"
cat > "$TEMP_APP/Contents/MacOS/$APP_NAME" << 'EOF'
#!/bin/bash

# Get the directory of this script
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Set up environment
export HAVOC_CLIENT_PATH="REPLACE_HAVOC_CLIENT_PATH"

# Change to Havoc client directory
cd "$HAVOC_CLIENT_PATH"

# Check if Havoc executable exists
if [ ! -f "$HAVOC_CLIENT_PATH/Havoc" ]; then
    osascript -e 'display dialog "Havoc executable not found. Please ensure Havoc is built." buttons {"OK"} default button 1 with icon stop'
    exit 1
fi

# Launch Havoc
exec "$HAVOC_CLIENT_PATH/Havoc" "$@"
EOF

# Replace placeholder with actual path
sed -i '' "s|REPLACE_HAVOC_CLIENT_PATH|$HAVOC_CLIENT_PATH|g" "$TEMP_APP/Contents/MacOS/$APP_NAME"

# Make launcher executable
chmod +x "$TEMP_APP/Contents/MacOS/$APP_NAME"

# Create Info.plist
echo -e "${YELLOW}Creating Info.plist...${NC}"
cat > "$TEMP_APP/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.havoc.client</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleDisplayName</key>
    <string>$APP_NAME Client</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundleSignature</key>
    <string>????</string>
    <key>LSMinimumSystemVersion</key>
    <string>10.12</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.developer-tools</string>
    <key>NSRequiresAquaSystemAppearance</key>
    <false/>
    <key>LSEnvironment</key>
    <dict>
        <key>HAVOC_CLIENT_PATH</key>
        <string>$HAVOC_CLIENT_PATH</string>
    </dict>
</dict>
</plist>
EOF

# Create icon if it doesn't exist
echo -e "${YELLOW}Creating application icon...${NC}"
ICON_PATH="$HAVOC_CLIENT_PATH/data/havoc-c2.png"
ICONSET_DIR="$TEMP_DIR/AppIcon.iconset"

if [ -f "$ICON_PATH" ]; then
    mkdir -p "$ICONSET_DIR"
    
    # Generate different icon sizes
    for size in 16 32 64 128 256 512 1024; do
        sips -z $size $size "$ICON_PATH" --out "$ICONSET_DIR/icon_${size}x${size}.png" >/dev/null 2>&1
    done
    
    # Create @2x versions for Retina displays
    for size in 16 32 64 128 256 512; do
        size2x=$((size * 2))
        cp "$ICONSET_DIR/icon_${size2x}x${size2x}.png" "$ICONSET_DIR/icon_${size}x${size}@2x.png" 2>/dev/null || true
    done
    
    # Generate .icns file
    iconutil -c icns "$ICONSET_DIR" -o "$TEMP_APP/Contents/Resources/AppIcon.icns" 2>/dev/null
    
    # Clean up iconset
    rm -rf "$ICONSET_DIR"
else
    echo -e "${YELLOW}Warning: Icon not found at $ICON_PATH. Using default icon.${NC}"
    # Create a simple default icon
    cat > "$TEMP_APP/Contents/Resources/AppIcon.icns" << 'ICON'
ICON
fi

# Install the app bundle
echo -e "${YELLOW}Installing app bundle...${NC}"
if [ -d "$APP_INSTALL_PATH" ]; then
    echo -e "${YELLOW}Existing installation found. Removing...${NC}"
    rm -rf "$APP_INSTALL_PATH"
fi

mv "$TEMP_APP" "$APP_INSTALL_PATH"

# Clean up
rm -rf "$TEMP_DIR"

# Refresh icon cache
echo -e "${YELLOW}Refreshing icon cache...${NC}"
touch "$APP_INSTALL_PATH"
killall Finder 2>/dev/null || true

echo -e "${GREEN}✅ Installation complete!${NC}"
echo -e "${GREEN}Havoc has been installed as a macOS application.${NC}"
echo ""
echo "You can now launch Havoc using:"
echo "  • Spotlight Search (⌘ + Space, then type 'Havoc')"
echo "  • Applications folder"
echo "  • Launchpad"
echo "  • Drag to Dock for quick access"
echo ""
echo -e "${YELLOW}Note: First launch may require security approval in System Settings.${NC}"