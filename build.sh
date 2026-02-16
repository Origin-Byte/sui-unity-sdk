#!/bin/bash

# Sui Unity SDK Build Script
# Wrapper script to simplify building for different platforms

set -e

PROJECT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UNITY_VERSION="2022.3.16f1"
BUILD_DIR="$PROJECT_PATH/Build"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print usage information
print_usage() {
    cat << EOF
${BLUE}========== Sui Unity SDK Build Script ==========${NC}

Usage: ./build.sh [target] [options]

${BLUE}Targets:${NC}
  webgl       - Build for WebGL (recommended for testing)
  windows     - Build for Windows 64-bit standalone
  macos       - Build for macOS standalone
  linux       - Build for Linux 64-bit standalone
  android     - Build for Android
  ios         - Build for iOS
  all         - Build for all platforms
  help        - Show this help message

${BLUE}Options:${NC}
  -d, --dev     - Build in development mode (includes debug symbols)
  -h, --help    - Show this help message

${BLUE}Examples:${NC}
  ./build.sh webgl
  ./build.sh windows -d
  ./build.sh android
  ./build.sh help

${BLUE}Requirements:${NC}
  - Unity ${UNITY_VERSION}+ installed and in PATH
  - Project path: ${PROJECT_PATH}
  - Output: ${BUILD_DIR}/

${BLUE}================================================${NC}
EOF
}

# Check if Unity is installed
check_unity() {
    if ! command -v unity &> /dev/null; then
        echo -e "${RED}Error: Unity not found in PATH${NC}"
        echo "Please install Unity ${UNITY_VERSION} or add it to your PATH"
        exit 1
    fi
    
    echo -e "${GREEN}✓ Unity found:${NC} $(unity -version 2>/dev/null | head -1 || echo 'Unity Editor')"
}

# Create build directory
create_build_dir() {
    mkdir -p "$BUILD_DIR"
    echo -e "${GREEN}✓ Build directory ready:${NC} $BUILD_DIR"
}

# Run build
run_build() {
    local target=$1
    local method=$2
    local build_target=$3
    local dev_flag=$4

    echo -e "\n${BLUE}========== Building for $target ==========${NC}\n"
    
    local cmd="unity -projectPath \"$PROJECT_PATH\" -buildTarget $build_target -executeMethod BuildScript::$method -quit -batchmode -nographics"
    
    if [ "$dev_flag" = "true" ]; then
        export DEVELOPMENT_BUILD=1
        echo -e "${YELLOW}Development build enabled${NC}"
        cmd="$cmd -logFile"
    fi
    
    echo -e "${BLUE}Command:${NC} unity ... -executeMethod BuildScript::$method"
    
    # Note: This will fail if Unity is not installed, which is expected
    eval "$cmd"
    
    if [ $? -eq 0 ]; then
        echo -e "\n${GREEN}✓ Build succeeded!${NC}"
        return 0
    else
        echo -e "\n${RED}✗ Build failed!${NC}"
        if [ -f "$BUILD_DIR/build_log.txt" ]; then
            echo -e "\n${BLUE}Build log:${NC}"
            tail -50 "$BUILD_DIR/build_log.txt"
        fi
        return 1
    fi
}

# Parse arguments
TARGET=${1:-help}
DEV_BUILD=false

# Check for development flag
if [[ "$2" == "-d" ]] || [[ "$2" == "--dev" ]]; then
    DEV_BUILD=true
fi

# Main script
case $TARGET in
    webgl)
        check_unity
        create_build_dir
        run_build "WebGL" "BuildWebGL" "WebGL" "$DEV_BUILD"
        ;;
    windows)
        check_unity
        create_build_dir
        run_build "Windows" "BuildWindows" "StandaloneWindows64" "$DEV_BUILD"
        ;;
    macos)
        check_unity
        create_build_dir
        run_build "macOS" "BuildMac" "StandaloneOSX" "$DEV_BUILD"
        ;;
    linux)
        check_unity
        create_build_dir
        run_build "Linux" "BuildLinux" "StandaloneLinux64" "$DEV_BUILD"
        ;;
    android)
        check_unity
        create_build_dir
        run_build "Android" "BuildAndroid" "Android" "$DEV_BUILD"
        ;;
    ios)
        check_unity
        create_build_dir
        run_build "iOS" "BuildiOS" "iOS" "$DEV_BUILD"
        ;;
    all)
        check_unity
        create_build_dir
        for platform in webgl windows macos linux; do
            echo -e "\n${BLUE}Building $platform...${NC}"
            run_build "$platform" "Build${platform^}" "$platform" "$DEV_BUILD" || true
        done
        echo -e "\n${GREEN}All builds completed!${NC}"
        ;;
    help|--help|-h|"")
        print_usage
        ;;
    *)
        echo -e "${RED}Unknown target: $TARGET${NC}"
        print_usage
        exit 1
        ;;
esac
