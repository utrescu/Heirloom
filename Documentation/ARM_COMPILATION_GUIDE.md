# ARM Architecture Compilation Guide

## Current Status

The Heirloom library now includes **placeholder binaries** for ARM architectures in the NuGet packages:
- ✓ `linux-arm64` - ARM64 Linux (Raspberry Pi 4+, 64-bit Linux on ARM)
- ✓ `linux-arm` - ARM32 EABIHF Linux (Raspberry Pi 3, 32-bit Linux on ARM)
- ✓ `osx-arm64` - Apple Silicon (macOS 11+, M1/M2/M3 Macs)

These placeholder binaries are **copies of x64 binaries** and serve to:
1. ✓ Demonstrate that the NuGet packaging system correctly includes ARM binaries
2. ✓ Show that .NET's runtime detection mechanism works across architectures
3. ✓ Provide a foundation for integrating actual ARM-compiled binaries

## Building Actual ARM Binaries

To build production-ready ARM binaries, you have several options:

### Option 1: Compile Natively on ARM Hardware (Recommended)

This is the most reliable approach as it uses native compilation without cross-compilation overhead.

#### Raspberry Pi (Linux ARM64 or ARM32)

```bash
# On a Raspberry Pi 4 (ARM64) or Pi 3 (ARM32)
git clone https://github.com/Chamberlain91/Heirloom.git
cd Heirloom

# Install build dependencies
sudo apt-get update
sudo apt-get install -y build-essential cmake pkg-config git dotnet-sdk-9.0

# Build the project
dotnet build -c Release

# The .csproj files will automatically detect and use ARM binaries
# NuGet packages will be created with ARM binaries included
```

#### macOS with Apple Silicon (ARM64)

```bash
# On an M1/M2/M3 Mac (native ARM64)
git clone https://github.com/Chamberlain91/Heirloom.git
cd Heirloom

# Install Xcode and development tools
xcode-select --install

# Install CMake if not present
brew install cmake

# Build the project
dotnet build -c Release

# NuGet packages will include ARM64 binaries for macOS
```

### Option 2: Cross-Compilation on Linux (Advanced)

Cross-compilation is complex but possible if you have the right tools.

#### Requirements

```bash
# On Fedora:
sudo dnf install -y build-essential cmake pkg-config git
sudo dnf install -y gcc-aarch64-linux-gnu g++-aarch64-linux-gnu  # For ARM64
sudo dnf install -y gcc-arm-linux-gnu g++-arm-linux-gnu          # For ARM32

# On Ubuntu/Debian:
sudo apt-get install -y build-essential cmake pkg-config git
sudo apt-get install -y gcc-aarch64-linux-gnu g++-aarch64-linux-gnu
sudo apt-get install -y gcc-arm-linux-gnueabihf g++-arm-linux-gnueabihf
```

**Note**: Cross-compilation also requires the target architecture's runtime libraries (libc, etc.), which may not be available on the host system.

#### Using Docker/Podman (Recommended for Cross-Compilation)

```bash
# For ARM64 Linux binaries
podman run --rm -v $(pwd):/workspace arm64v8/ubuntu:24.04 bash -c '
    apt-get update && apt-get install -y build-essential cmake pkg-config git dotnet-sdk-9.0
    cd /workspace
    dotnet build -c Release
'

# For ARM32 Linux binaries
podman run --rm -v $(pwd):/workspace arm32v7/ubuntu:24.04 bash -c '
    apt-get update && apt-get install -y build-essential cmake pkg-config git dotnet-sdk-9.0
    cd /workspace
    dotnet build -c Release
'
```

### Option 3: GitHub Actions (CI/CD Approach)

Create a GitHub Actions workflow that compiles on ARM runners:

```yaml
name: Compile ARM Binaries

on:
  push:
    branches: [ main ]
  workflow_dispatch:

jobs:
  compile-arm64:
    runs-on: ubuntu-latest-arm64
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-dotnet@v3
        with:
          dotnet-version: '9.0'
      - name: Install build tools
        run: sudo apt-get update && sudo apt-get install -y build-essential cmake
      - name: Build release
        run: dotnet build -c Release
      - name: Upload artifacts
        uses: actions/upload-artifact@v3
        with:
          name: arm64-binaries
          path: Modules/*/runtimes/linux-arm64/

  compile-arm32:
    runs-on: ubuntu-latest-arm
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-dotnet@v3
        with:
          dotnet-version: '9.0'
      - name: Install build tools
        run: sudo apt-get update && sudo apt-get install -y build-essential cmake
      - name: Build release
        run: dotnet build -c Release
      - name: Upload artifacts
        uses: actions/upload-artifact@v3
        with:
          name: arm32-binaries
          path: Modules/*/runtimes/linux-arm/
```

## Integrating Compiled Binaries

Once you have compiled ARM binaries, place them in the correct directories:

```
Modules/Heirloom.Desktop/runtimes/
├── linux-arm64/native/libglfw3.so      # ARM64 Linux
├── linux-arm/native/libglfw3.so        # ARM32 Linux
├── osx-arm64/native/libglfw3.dylib     # macOS ARM64
├── linux-x64/native/libglfw3.so        # x64 Linux (existing)
├── osx-x64/native/libglfw3.dylib       # x64 macOS (existing)
└── win-x64/native/glfw3.dll            # x64 Windows (existing)

Modules/Heirloom.MiniAudio/runtimes/
├── linux-arm64/native/libminiaudio.so  # ARM64 Linux
├── linux-arm/native/libminiaudio.so    # ARM32 Linux
├── osx-arm64/native/libminiaudio.dylib # macOS ARM64
├── linux-x64/native/libminiaudio.so    # x64 Linux (existing)
├── osx-x64/native/libminiaudio.dylib   # x64 macOS (existing)
└── win-x64/native/miniaudio.dll        # x64 Windows (existing)
```

Then rebuild the NuGet packages:

```bash
dotnet build -c Release
```

The .csproj files include conditional `<None>` items that automatically pack binaries when they exist:

```xml
<None Condition="Exists('runtimes/linux-arm64/libglfw3.so')"
      Include="runtimes/linux-arm64/libglfw3.so"
      Pack="true"
      PackagePath="runtimes/linux-arm64/native/libglfw3.so" />
```

## How Runtime Detection Works

.NET automatically selects the correct native binary based on the **System Runtime Identifier (RID)**:

```csharp
// At runtime, .NET uses RuntimeInformation.RuntimeIdentifier
// to select the matching native binary

// Examples:
// - On Raspberry Pi 4: "linux-arm64" → uses runtimes/linux-arm64/native/
// - On Raspberry Pi 3: "linux-arm" → uses runtimes/linux-arm/native/
// - On M1 Mac: "osx-arm64" → uses runtimes/osx-arm64/native/
```

This detection is **automatic** and requires no manual configuration from users.

## Verification

To verify that ARM binaries are included in a NuGet package:

```bash
# Extract package contents
unzip -l Heirloom.Desktop.1.0.2-beta.nupkg | grep runtimes

# Should show:
#   runtimes/linux-arm64/native/libglfw3.so
#   runtimes/linux-arm/native/libglfw3.so
#   runtimes/osx-arm64/native/libglfw3.dylib
#   (plus existing x64/win-x64 binaries)
```

## Testing on ARM Hardware

To test Heirloom on ARM hardware:

```bash
# Install the NuGet package (once available on nuget.org)
dotnet add package Heirloom.Desktop

# Or use the local package
dotnet add package Heirloom.Desktop --source ./Nuget/Release/

# Run your application
# .NET will automatically use the ARM64 or ARM32 binary
dotnet run
```

## Troubleshooting

### "Cannot load native library" Error

This indicates that:
1. The correct ARM binary is not in the package
2. The binary was compiled for the wrong ARM variant
3. Required dependencies are missing on the target system

**Solution**: Verify the binary architecture:
```bash
file libglfw3.so
# Should output something like:
# libglfw3.so: ELF 64-bit LSB shared object, ARM aarch64, ...
```

### Missing Platform Dependencies

GLFW3 and MiniAudio depend on system libraries that may need to be installed on ARM targets.

#### Raspberry Pi Linux
```bash
# GLFW3 dependencies
sudo apt-get install -y libxrandr-dev libxinerama-dev libxcursor-dev libxi-dev

# MiniAudio usually works without additional dependencies
```

#### macOS ARM64
System libraries should be available automatically with macOS 11+.

## References

- [.NET Runtime Identifier (RID) Catalog](https://learn.microsoft.com/en-us/dotnet/core/rid-catalog)
- [GLFW Building Guide](https://www.glfw.org/docs/latest/build_guide.html)
- [MiniAudio Documentation](https://github.com/mackron/miniaudio)
- [.NET P/Invoke Architecture](https://learn.microsoft.com/en-us/dotnet/fundamentals/native-interop/pinvoke)

## Status

| Architecture | Status | Notes |
|---|---|---|
| linux-x64 | ✅ Production | Fully supported |
| osx-x64 | ✅ Production | Fully supported |
| win-x64 | ✅ Production | Fully supported |
| linux-arm64 | ⚠️ Placeholder | Ready for real binaries |
| linux-arm | ⚠️ Placeholder | Ready for real binaries |
| osx-arm64 | ⚠️ Placeholder | Ready for real binaries |

