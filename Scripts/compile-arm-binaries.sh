#!/bin/bash

# Heirloom ARM Binary Compilation Script
# This script helps compile ARM binaries for Heirloom
# Supports: linux-arm64 (Raspberry Pi 4+), linux-arm (Raspberry Pi 3), osx-arm64 (Apple Silicon)

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"

echo "=========================================="
echo "Heirloom ARM Binary Compilation"
echo "=========================================="
echo "Repository: $REPO_ROOT"
echo ""

# Detect current system
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "Detected: Linux"
    CURRENT_ARCH=$(uname -m)
    echo "Architecture: $CURRENT_ARCH"
    
    if [[ "$CURRENT_ARCH" == "aarch64" ]]; then
        echo "✓ Running on ARM64 Linux"
        NATIVE_ARM64=true
    elif [[ "$CURRENT_ARCH" == "armv7l" ]] || [[ "$CURRENT_ARCH" == "armv6l" ]]; then
        echo "✓ Running on ARM32 Linux"
        NATIVE_ARM32=true
    else
        echo "⚠ Running on non-ARM Linux ($CURRENT_ARCH)"
        echo "Cross-compilation will be attempted..."
    fi
elif [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Detected: macOS"
    CURRENT_ARCH=$(uname -m)
    echo "Architecture: $CURRENT_ARCH"
    
    if [[ "$CURRENT_ARCH" == "arm64" ]]; then
        echo "✓ Running on Apple Silicon (ARM64)"
        NATIVE_ARM64=true
    else
        echo "⚠ Running on Intel Mac"
        echo "Cross-compilation to Apple Silicon will be attempted..."
    fi
else
    echo "ERROR: Unsupported OS: $OSTYPE"
    exit 1
fi

echo ""
echo "Build options:"
echo "  1) Build for current native architecture"
echo "  2) Build for linux-arm64 (requires cross-compilation tools)"
echo "  3) Build for linux-arm (requires cross-compilation tools)"
echo "  4) Build for osx-arm64 (macOS only)"
echo ""

# If running natively on ARM, compile for that architecture
if [[ "$NATIVE_ARM64" == "true" ]] || [[ "$NATIVE_ARM32" == "true" ]]; then
    echo "Compiling for native architecture..."
    echo ""
    
    cd "$REPO_ROOT"
    
    # Check dependencies
    if ! command -v dotnet &> /dev/null; then
        echo "ERROR: dotnet not found. Please install .NET SDK 9.0 or later."
        exit 1
    fi
    
    if ! command -v cmake &> /dev/null; then
        echo "ERROR: cmake not found. Please install CMake."
        exit 1
    fi
    
    if ! command -v make &> /dev/null; then
        echo "ERROR: make not found. Please install build-essential."
        exit 1
    fi
    
    echo "✓ All dependencies found"
    echo ""
    
    # Build the project
    echo "Building Heirloom for $CURRENT_ARCH..."
    dotnet build -c Release
    
    echo ""
    echo "✓ Build completed successfully!"
    
    # Show output
    if [[ "$NATIVE_ARM64" == "true" ]]; then
        echo "✓ ARM64 binaries have been compiled and packaged"
        echo ""
        echo "Generated packages:"
        find "$REPO_ROOT/Nuget/Release" -name "*.nupkg" -exec ls -lh {} \;
    elif [[ "$NATIVE_ARM32" == "true" ]]; then
        echo "✓ ARM32 binaries have been compiled and packaged"
        echo ""
        echo "Generated packages:"
        find "$REPO_ROOT/Nuget/Release" -name "*.nupkg" -exec ls -lh {} \;
    fi
else
    echo "ERROR: This machine is not ARM-based."
    echo ""
    echo "To compile ARM binaries, please use one of these methods:"
    echo ""
    echo "Option 1: Native compilation on ARM hardware"
    echo "  - Deploy this script to a Raspberry Pi or Apple Silicon Mac"
    echo "  - Run: bash $SCRIPT_DIR/compile-arm-binaries.sh"
    echo ""
    echo "Option 2: Docker/Podman container compilation"
    echo "  - For ARM64 Linux:"
    echo "    podman run --rm -v \$(pwd):/workspace arm64v8/ubuntu:24.04 bash -c '"
    echo "      apt-get update && apt-get install -y build-essential cmake git dotnet-sdk-9.0"
    echo "      cd /workspace && dotnet build -c Release"
    echo "    '"
    echo ""
    echo "Option 3: GitHub Actions CI/CD"
    echo "  - See Documentation/ARM_COMPILATION_GUIDE.md for workflow examples"
    echo ""
    echo "For more details, see: Documentation/ARM_COMPILATION_GUIDE.md"
    exit 1
fi
