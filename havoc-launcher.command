#!/bin/bash

# Havoc Launcher Script
# This script is intended to be used by the macOS app bundle created by install-launcher.sh
# It should not be run directly from this repository

echo "This launcher script is designed to be used by the Havoc.app bundle."
echo "To create and install the Havoc macOS application:"
echo ""
echo "  1. Clone and build Havoc:"
echo "     git clone https://github.com/HavocFramework/Havoc.git"
echo "     cd Havoc && make"
echo ""
echo "  2. Run the installation script from this repository:"
echo "     ./install-launcher.sh"
echo ""
echo "The script will automatically find your Havoc installation and create"
echo "a macOS app bundle at /Applications/Havoc.app"

exit 1