#!/bin/bash

# install-launcher.sh
# Creates a macOS application bundle for Havoc Client

set -e

# Configuration
APP_NAME="Havoc"
APP_BUNDLE="$APP_NAME.app"
APP_INSTALL_PATH="/Applications/$APP_BUNDLE"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Creating macOS app bundle for Havoc Client${NC}"
echo "============================================"

# Function to find Havoc directory
find_havoc_directory() {
    # Check common locations relative to working directory
    local havoc_dirs=(
        "./Havoc"
        "./havoc"
        "../Havoc"
        "../havoc"
        "../../Havoc"
        "../../havoc"
        "${HAVOC_PATH:-}"
    )
    
    for dir in "${havoc_dirs[@]}"; do
        if [ -n "$dir" ] && [ -d "$dir" ] && [ -d "$dir/client" ]; then
            echo "$(cd "$dir" && pwd)"
            return 0
        fi
    done
    
    # If not found, check if we're already in Havoc directory
    if [ -d "./client" ] && [ -f "./makefile" ] || [ -f "./Makefile" ]; then
        echo "$(pwd)"
        return 0
    fi
    
    return 1
}

# Find Havoc directory
echo -e "${YELLOW}Searching for Havoc directory...${NC}"
HAVOC_DIR=$(find_havoc_directory) || {
    echo -e "${RED}Error: Could not find Havoc directory${NC}"
    echo -e "${YELLOW}Please ensure Havoc repository is cloned in the working directory or set HAVOC_PATH environment variable${NC}"
    echo ""
    echo "Expected structure:"
    echo "  ./Havoc/          (or ../Havoc, ../../Havoc)"
    echo "    ├── client/"
    echo "    ├── teamserver/"
    echo "    └── makefile"
    echo ""
    echo "Or run from within the Havoc directory itself."
    exit 1
}

echo -e "${GREEN}Found Havoc directory: $HAVOC_DIR${NC}"

# Determine client path and executable
HAVOC_CLIENT_PATH="$HAVOC_DIR/client"
HAVOC_EXEC="$HAVOC_CLIENT_PATH/Havoc"

# Check if client directory exists
if [ ! -d "$HAVOC_CLIENT_PATH" ]; then
    echo -e "${RED}Error: Client directory not found at $HAVOC_CLIENT_PATH${NC}"
    exit 1
fi

# Check if Havoc executable exists
if [ ! -f "$HAVOC_EXEC" ]; then
    echo -e "${RED}Error: Havoc executable not found at $HAVOC_EXEC${NC}"
    echo -e "${YELLOW}Please build Havoc first by running 'make client' in the Havoc directory${NC}"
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

# Debug logging
echo "HAVOC_CLIENT_PATH: $HAVOC_CLIENT_PATH" >> /tmp/havoc-launch.log
echo "Arguments: $@" >> /tmp/havoc-launch.log

# Change to Havoc client directory
cd "$HAVOC_CLIENT_PATH" || {
    echo "Failed to change to directory: $HAVOC_CLIENT_PATH" >> /tmp/havoc-launch.log
    osascript -e 'display dialog "Failed to change to Havoc client directory." buttons {"OK"} default button 1 with icon stop'
    exit 1
}

# Check if Havoc executable exists
if [ ! -f "$HAVOC_CLIENT_PATH/Havoc" ]; then
    echo "Havoc executable not found at: $HAVOC_CLIENT_PATH/Havoc" >> /tmp/havoc-launch.log
    osascript -e 'display dialog "Havoc executable not found. Please ensure Havoc is built." buttons {"OK"} default button 1 with icon stop'
    exit 1
fi

# Make sure executable has proper permissions
chmod +x "$HAVOC_CLIENT_PATH/Havoc" 2>/dev/null

# Launch Havoc
echo "Launching Havoc..." >> /tmp/havoc-launch.log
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

# Function to find icon
find_havoc_icon() {
    local icon_paths=(
        "$HAVOC_CLIENT_PATH/data/resources/Havoc.png"
        "$HAVOC_CLIENT_PATH/data/img/HavocImages/Full/1024.png"
        "$HAVOC_CLIENT_PATH/data/img/HavocImages/Boarder/Havoc.png"
        "$HAVOC_DIR/assets/Havoc.png"
        "$HAVOC_CLIENT_PATH/data/Havoc.png"
        "$HAVOC_CLIENT_PATH/data/havoc.png"
        "$HAVOC_CLIENT_PATH/resources/Havoc.png"
        "$HAVOC_CLIENT_PATH/resources/havoc.png"
        "$HAVOC_CLIENT_PATH/assets/Havoc.png"
        "$HAVOC_CLIENT_PATH/assets/havoc.png"
        "$HAVOC_DIR/data/Havoc.png"
        "$HAVOC_DIR/resources/Havoc.png"
    )
    
    for icon in "${icon_paths[@]}"; do
        if [ -f "$icon" ]; then
            echo "$icon"
            return 0
        fi
    done
    
    return 1
}

# Create icon if it doesn't exist
echo -e "${YELLOW}Creating application icon...${NC}"
ICON_PATH=$(find_havoc_icon) || ICON_PATH=""
ICONSET_DIR="$TEMP_DIR/AppIcon.iconset"

if [ -n "$ICON_PATH" ] && [ -f "$ICON_PATH" ]; then
    echo -e "${GREEN}Found icon at: $ICON_PATH${NC}"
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
    echo -e "${YELLOW}Warning: Icon not found. Using default icon.${NC}"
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

echo -e "${GREEN} Installation complete!${NC}"
echo -e "${GREEN}Havoc has been installed as a macOS application.${NC}"
echo ""
echo "You can now launch Havoc using:"
echo "  • Spotlight Search (⌘ + Space, then type 'Havoc')"
echo "  • Applications folder"
echo "  • Launchpad"
echo "  • Drag to Dock for quick access"
echo ""
echo -e "${YELLOW}Note: First launch may require security approval in System Settings.${NC}"