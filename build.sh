#!/bin/bash

# UG Free Net - Quick Build Script
# This script automates the build process

set -e  # Exit on error

echo "🇺🇬 UG Free Net - Build Script"
echo "================================"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check Flutter
echo "📱 Checking Flutter installation..."
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter not found! Please install Flutter first.${NC}"
    echo "   Download from: https://flutter.dev"
    exit 1
fi
echo -e "${GREEN}✅ Flutter found${NC}"
echo ""

# Flutter Doctor
echo "🔍 Running Flutter Doctor..."
flutter doctor
echo ""

# Get dependencies
echo "📦 Installing dependencies..."
flutter pub get
echo -e "${GREEN}✅ Dependencies installed${NC}"
echo ""

# Clean previous builds
echo "🧹 Cleaning previous builds..."
flutter clean
echo -e "${GREEN}✅ Clean complete${NC}"
echo ""

# Ask user what to build
echo "🎯 What do you want to build?"
echo "   1) Debug APK (fast, for testing)"
echo "   2) Release APK (optimized, for distribution)"
echo "   3) Split APKs by architecture (smaller files)"
echo ""
read -p "Enter your choice (1-3): " choice

case $choice in
    1)
        echo ""
        echo "🔨 Building Debug APK..."
        flutter build apk --debug
        APK_PATH="build/app/outputs/flutter-apk/app-debug.apk"
        ;;
    2)
        # Check if signing is configured
        if [ ! -f "android/key.properties" ]; then
            echo -e "${YELLOW}⚠️  Warning: No signing key configured!${NC}"
            echo "   The APK will be signed with debug key."
            echo "   For production, set up signing (see DEPLOYMENT.md)"
            echo ""
            read -p "Continue with debug signing? (y/n): " continue
            if [ "$continue" != "y" ]; then
                echo "Build cancelled."
                exit 0
            fi
        fi
        echo ""
        echo "🔨 Building Release APK..."
        flutter build apk --release
        APK_PATH="build/app/outputs/flutter-apk/app-release.apk"
        ;;
    3)
        if [ ! -f "android/key.properties" ]; then
            echo -e "${YELLOW}⚠️  Warning: No signing key configured!${NC}"
            echo "   The APKs will be signed with debug key."
            echo ""
            read -p "Continue with debug signing? (y/n): " continue
            if [ "$continue" != "y" ]; then
                echo "Build cancelled."
                exit 0
            fi
        fi
        echo ""
        echo "🔨 Building Split APKs..."
        flutter build apk --release --split-per-abi
        APK_PATH="build/app/outputs/flutter-apk/"
        ;;
    *)
        echo -e "${RED}❌ Invalid choice!${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}✅ Build successful!${NC}"
echo ""
echo "📦 APK Location:"
if [ $choice -eq 3 ]; then
    echo "   $APK_PATH"
    echo "   Files:"
    ls -lh build/app/outputs/flutter-apk/*.apk
else
    echo "   $APK_PATH"
    ls -lh "$APK_PATH"
fi
echo ""

# Ask to install on connected device
echo "📱 Would you like to install on a connected device?"
read -p "Install now? (y/n): " install

if [ "$install" = "y" ]; then
    echo ""
    echo "🔍 Checking for connected devices..."
    flutter devices
    echo ""
    
    if [ $choice -eq 3 ]; then
        echo "Multiple APKs built. Installing universal APK..."
        adb install -r build/app/outputs/flutter-apk/app-release.apk 2>/dev/null || \
        adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
    else
        adb install -r "$APK_PATH"
    fi
    
    echo -e "${GREEN}✅ Installation complete!${NC}"
fi

echo ""
echo "🎉 All done!"
echo ""
echo "Next steps:"
echo "  1. Test the APK on your device"
echo "  2. Share with friends: $APK_PATH"
echo "  3. Upload to Telegram/Google Drive"
echo ""
echo "🇺🇬 Tusimye! Keep hustling! 💪"
