# Havoc Client macOS Application Bundle

This directory contains scripts to create a native macOS application bundle for Havoc Client, enabling seamless integration with macOS launchers.

## Prerequisites

- macOS (10.12 or later)
- Havoc Client built and ready (`make` completed successfully)
- Command Line Tools for Xcode (for `iconutil`)

## Installation

1. Ensure Havoc Client is built:
   ```bash
   make
   ```

2. Run the installation script:
   ```bash
   ./install-launcher.sh
   ```

The script will:
- Create a proper macOS app bundle structure
- Generate a launcher script that sets up the environment
- Create an Info.plist with application metadata
- Process the Havoc icon for multiple resolutions
- Install the app to `/Applications/Havoc.app`

## Usage

After installation, you can launch Havoc Client using:

- **Spotlight Search**: Press `⌘ + Space` and type "Havoc"
- **Applications Folder**: Open Finder → Applications → Havoc
- **Launchpad**: Find Havoc in your Launchpad
- **Dock**: Drag Havoc.app to your Dock for quick access

## First Launch

On first launch, macOS may show a security warning. To approve:
1. Open System Settings → Privacy & Security
2. Look for a message about Havoc being blocked
3. Click "Open Anyway"

## Uninstallation

To remove the Havoc app bundle:
```bash
rm -rf /Applications/Havoc.app
```

## Troubleshooting

### "Havoc executable not found"
Ensure Havoc Client is built before running the installer:
```bash
cd /path/to/havoc/client
make
./install-launcher.sh
```

### Icon not displaying
The script looks for the icon at `data/havoc-c2.png`. If missing, it will use a default icon.

### App won't launch
Check that the Havoc executable has proper permissions:
```bash
chmod +x ./Havoc
```

## Technical Details

The app bundle includes:
- **Launcher Script**: Sets up environment and executes Havoc
- **Info.plist**: Defines app metadata and configuration
- **Icon**: Multi-resolution icon generated from havoc-c2.png
- **Environment**: Preserves HAVOC_CLIENT_PATH for proper operation

## Notes

- The app bundle references the Havoc binary in its original location
- Moving or deleting the client directory will break the app
- Rebuilding Havoc Client does not require reinstalling the app bundle