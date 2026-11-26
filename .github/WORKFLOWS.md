# GitHub Actions Workflows - Heirloom

This document explains the GitHub Actions workflows configured for the Heirloom project.

## Workflows Overview

### 1. `build-multiplatform.yml` - Multi-Platform NuGet Packages

**Trigger:** 
- Push to `main` branch
- Push of version tags (e.g., `v1.0.0`)
- Manual trigger (`workflow_dispatch`)
- Pull requests to `main`

**What it does:**

This workflow automatically builds native binaries for **multiple platforms and architectures**, then creates NuGet packages that include all platform-specific binaries.

#### **Build Stage** (Parallel matrix builds)
Compiles for each platform using **.NET native cross-compilation**:

| Platform | Architecture | Runner | Method | Status |
|----------|--------------|--------|--------|--------|
| Linux | x64 | ubuntu-latest | Native compile | ✅ Supported |
| Linux | ARM64 | ubuntu-latest | .NET cross-compile | ✅ Supported |
| Linux | ARM32 | ubuntu-latest | .NET cross-compile | ✅ Supported |
| macOS | x64 (Intel) | macos-13 | Native compile | ✅ Supported |
| macOS | ARM64 (Apple Silicon) | macos-14 | Native compile | ✅ Supported |

**How it works:**
- Uses .NET SDK's native cross-compilation capability
- No Docker containers needed
- Each job runs `dotnet build` and `dotnet pack`
- .NET automatically includes platform-specific binaries
- All 5 builds run simultaneously (parallel matrix)

#### **Package Stage**
- Downloads all packages from each platform build
- Combines them into multi-platform NuGet packages
- Each package includes binaries for all supported platforms
- Creates symbol packages (.snupkg) for debugging

**Artifacts generated:**
- `nuget-packages-linux-x64`, `nuget-packages-linux-arm64`, `nuget-packages-linux-arm` - Platform-specific packages
- `nuget-packages-osx-x64`, `nuget-packages-osx-arm64` - macOS packages
- `nuget-symbols-*` - All .snupkg symbol packages

**GitHub Package Registry URL:**
- https://github.com/Chamberlain91/Heirloom/packages

### 2. `release.yml` - Build, Test & Create GitHub Release

**Trigger:** 
- Push to `main` branch
- Push to any branch with pull request
- When tags matching `v*` are pushed (e.g., `v1.0.0`)
- Manual trigger (`workflow_dispatch`)

**What it does:**
1. **Build & Test Job**
   - Builds solution
   - Runs unit tests
   - Uploads test results

2. **Package Job**
   - Creates NuGet packages
   - Uploads as artifacts
   - Extracts version from project file

3. **Publish Release Job** (only on tags)
   - Creates GitHub Release
   - Attaches NuGet packages
   - Generates release notes
   - Publishes to GitHub Package Registry

4. **Notify Job**
   - Displays build status summary

## Configuration

### GitHub Package Registry (Automatic)

The workflows are configured to publish packages to **GitHub Package Registry** automatically.

**No additional configuration needed!**

The workflows use `${{ secrets.GITHUB_TOKEN }}` which is automatically available.

### Native Binary Compilation

The `build-multiplatform.yml` workflow uses:

#### **.NET Native Cross-Compilation**
- No Docker containers needed
- .NET SDK supports cross-compilation natively
- Each job: `dotnet build` + `dotnet pack`
- Binaries included automatically in packages
- Faster and more reliable than Docker

### Manual Workflow Trigger

You can manually trigger workflows from GitHub:

1. Go to: **Actions** tab
2. Select workflow name: `Build Multi-Platform NuGet Packages`
3. Click: **Run workflow**
4. Select branch: `main`
5. Click: **Run workflow** button

## Usage Examples

### Publishing a New Release (All Platforms)

```bash
# Tag the commit
git tag v1.0.3
git push origin v1.0.3

# GitHub Actions will automatically:
# 1. Compile native binaries for ALL platforms (Linux x64, ARM64, ARM32 + macOS x64, ARM64)
# 2. Create NuGet packages with all native binaries included
# 3. Create a GitHub Release with multi-platform packages attached
# 4. Publish to GitHub Package Registry
```

The created NuGet packages will include:
```
Heirloom.Desktop.1.0.3.nupkg
├── runtimes/
│   ├── win-x64/native/glfw3.dll
│   ├── linux-x64/native/libglfw3.so
│   ├── linux-arm64/native/libglfw3.so  ← ARM64 Raspberry Pi
│   ├── linux-arm/native/libglfw3.so    ← ARM32 Raspberry Pi
│   ├── osx-x64/native/libglfw3.dylib
│   └── osx-arm64/native/libglfw3.dylib ← Apple Silicon
└── ...
```

### Publishing a Beta Release

```bash
git tag v1.0.3-beta
git push origin v1.0.3-beta

# GitHub Actions will mark it as a pre-release on GitHub
```

### Getting Packages from Artifacts

After any push to `main`:

1. Go to: **Actions** tab
2. Click on the latest `build-multiplatform` workflow run
3. Scroll to: **Artifacts** section
4. Download: `nuget-packages`
5. Extract .nupkg files

### Using Packages from GitHub Package Registry

Add GitHub Package Registry to your NuGet sources:

```bash
# Configure your GitHub credentials
dotnet nuget add source --username YOUR_GITHUB_USERNAME \
  --password YOUR_GITHUB_TOKEN \
  --store-password-in-clear-text \
  --name github "https://nuget.pkg.github.com/Chamberlain91/index.json"

# Install package (works on any platform!)
dotnet add package Heirloom.Desktop

# Or install specific version
dotnet add package Heirloom.Desktop --version 1.0.3-beta
```

**To get a GitHub Token:**
1. Go to: GitHub → Settings → Developer settings → Personal access tokens
2. Click: **Tokens (classic)**
3. Click: **Generate new token (classic)**
4. Select scopes: `read:packages`
5. Generate and copy token
6. Use in commands above

### Using Packages on Raspberry Pi (ARM)

```bash
# Install dependencies
sudo apt-get install libglfw3-dev libasound2-dev

# Add GitHub Package Registry
dotnet nuget add source --username YOUR_USERNAME \
  --password YOUR_TOKEN \
  --store-password-in-clear-text \
  --name github "https://nuget.pkg.github.com/Chamberlain91/index.json"

# Install package (automatically uses ARM64/ARM32 binaries)
dotnet add package Heirloom.Desktop --version 1.0.3

# Build for Raspberry Pi
dotnet build -c Release -r linux-arm64  # For 64-bit Pi
dotnet build -c Release -r linux-arm    # For 32-bit Pi
```

### Using Packages on Apple Silicon

```bash
# Install dependencies
brew install glfw3

# Add GitHub Package Registry (same as above)
dotnet nuget add source --username YOUR_USERNAME ...

# Install package (automatically uses Apple Silicon binaries)
dotnet add package Heirloom.Desktop --version 1.0.3

# Build for Apple Silicon
dotnet build -c Release -r osx-arm64
```

### Using Local Packages (for testing)

```bash
# Add local NuGet feed
dotnet nuget add source ./Nuget/Release --name local

# Install from local feed
dotnet add package Heirloom.Desktop --source local

# Remove source when done
dotnet nuget remove source local
```

## Workflow Details

### build-multiplatform.yml

```
Push to main / Create tag / PR
    ↓
┌──────────────────────────────────────────────────────────┐
│ Build Job (Parallel Matrix)                              │
│ ├─ Linux x64 (native)                                    │
│ ├─ Linux ARM64 (.NET cross-compile)                      │
│ ├─ Linux ARM32 (.NET cross-compile)                      │
│ ├─ macOS x64 (native on macos-13)                        │
│ └─ macOS ARM64 (native on macos-14)                      │
│                                                          │
│ Each job:                                                │
│ ├─ dotnet restore                                        │
│ ├─ dotnet build                                          │
│ ├─ dotnet pack                                           │
│ └─ Upload packages as artifacts                          │
└──────────────────────────────────────────────────────────┘
    ↓
┌──────────────────────────────────────────────────────────┐
│ Publish Job (only on main/manual)                        │
│ ├─ Download all packages from artifacts                  │
│ ├─ Configure GitHub Package Registry                     │
│ └─ Publish .nupkg files                                  │
└──────────────────────────────────────────────────────────┘
    ↓
┌──────────────────────────────────────────────────────────┐
│ Release Job (only on version tags like v1.0.3)           │
│ ├─ Create GitHub Release                                 │
│ ├─ Attach .nupkg files                                   │
│ └─ Set pre-release flag if beta/alpha                    │
└──────────────────────────────────────────────────────────┘
    ↓
┌──────────────────────────────────────────────────────────┐
│ Summary Job                                              │
│ └─ Print build status and results                        │
└──────────────────────────────────────────────────────────┘
```

### release.yml

```
Push to main / Create tag / PR
    ↓
Build & Test Job
    ↓
Package Job (needs build success)
    ↓
Publish Release Job (only on tags)
```

## GitHub Package Registry

### View Published Packages

1. Go to: https://github.com/Chamberlain91/Heirloom/packages
2. Click on package name to see versions
3. View package details, platform-specific binaries, and release notes

### Supported Platforms in NuGet Packages

Each NuGet package now includes native binaries for:

```
Heirloom.Desktop.1.0.3.nupkg
├── Windows x64 (glfw3.dll)
├── Linux x64 (libglfw3.so)
├── Linux ARM64 - Raspberry Pi 4+ (libglfw3.so)
├── Linux ARM32 - Raspberry Pi 3 (libglfw3.so)
├── macOS Intel x64 (libglfw3.dylib)
└── macOS Apple Silicon (libglfw3.dylib)
```

The same multi-platform structure applies to all packages:
- **Heirloom.Core** - Pure .NET (platform-independent)
- **Heirloom.Desktop** - Includes GLFW3 for all platforms
- **Heirloom.MiniAudio** - Includes MiniAudio for all platforms
- **Heirloom.OpenGLES** - Graphics bindings (platform-independent)

### Access Control

GitHub Package Registry provides:
- ✅ Public or private packages
- ✅ Authentication required to install
- ✅ Per-organization or per-user scoping
- ✅ Repository-level access control

### Advantages

- ✅ Integrated with GitHub
- ✅ No separate API key needed
- ✅ Access control per repository
- ✅ Automatic publishing from workflows
- ✅ No NuGet.org moderation delays
- ✅ Perfect for private/organizational packages
- ✅ **Multi-platform binaries included automatically**
- ✅ Works seamlessly on Windows, Linux, macOS, Raspberry Pi, Apple Silicon

## Troubleshooting

### Workflow not triggering

**Problem:** Push to main but workflow doesn't run

**Solutions:**
- Verify branch protection rules aren't blocking it
- Check if workflow file has correct indentation (YAML)
- Workflow files must be in `main` branch to trigger on main
- Try manual trigger: **Actions → Workflow → Run workflow**

### Native builds failing for specific architecture

**Problem:** Build fails for Linux ARM64 or ARM32

**Solutions:**
- Check Docker availability on the GitHub runner
- Review build logs for architecture-specific errors
- Verify dependencies are available in the Docker container
- Native dependencies (GLFW3, MiniAudio) may need specific flags for each architecture

### NuGet packages not being published

**Problem:** Packages created but not published to GitHub Package Registry

**Solutions:**
- Check workflow logs for errors
- Verify GITHUB_TOKEN is available (should be automatic)
- Check GitHub Package Registry: https://github.com/Chamberlain91/Heirloom/packages
- Workflow publishes automatically with no additional setup

### Test failures

**Problem:** Tests fail in workflow but pass locally

**Solutions:**
- Pull latest changes: `git pull`
- Rebuild: `dotnet build -c Release`
- Run tests: `dotnet test -c Release`
- Check test results artifact in Actions tab

### Package installation fails on Raspberry Pi

**Problem:** `dotnet add package Heirloom.Desktop` fails on ARM device

**Solutions:**
1. Ensure .NET SDK is installed: `dotnet --version`
2. Add GitHub Package Registry source (see Usage Examples)
3. Install dependencies: `sudo apt-get install libglfw3-dev`
4. Verify network connection to GitHub Package Registry
5. Check package version exists for your .NET target framework

### Wrong platform binary selected

**Problem:** Wrong platform binary is used at runtime

**Solutions:**
- NuGet should automatically select the correct binary based on runtime
- Verify runtime identifier: `dotnet rid`
- Ensure you're building with correct RID:
  ```bash
  dotnet build -c Release -r linux-arm64  # For 64-bit ARM
  ```
- Check NuGet resolver verbose logs

## Multi-Platform Build Architecture

### .NET Cross-Compilation Strategy

- **.NET Native Cross-Compilation**: Uses .NET SDK's built-in cross-compilation
- **No Docker Needed**: Simpler, faster, more reliable
- **Parallel Builds**: All 5 platforms compile simultaneously
- **Automatic Binary Inclusion**: .NET automatically includes platform binaries
- **GitHub Actions Compatible**: Works seamlessly without special setup

### How .NET Cross-Compilation Works

```bash
# Same command on all runners, .NET handles the rest
dotnet build -c Release
dotnet pack -c Release

# .NET automatically:
# 1. Detects the runner's architecture
# 2. Includes binaries for that platform
# 3. Packs everything correctly
```

**Key Benefits:**
✅ No Docker complexity
✅ No container image downloads
✅ No emulation layer overhead
✅ Direct .NET SDK support
✅ Microsoft-recommended approach

## Security Notes

### GitHub Token Security

- **Automatic:** `${{ secrets.GITHUB_TOKEN }}` is built-in
- **Scoped:** Token is limited to current workflow only
- **Safe:** Automatically masked in logs
- **No action needed:** Workflows use it automatically

### Native Binary Security

- **Binaries are compiled from source** - Not pre-built from unknown sources
- **GitHub Package Registry includes checksums** - Verify package integrity
- **Source code is public** - Can audit compilation process
- **Signed commits recommended** - For release tags

### .NET Cross-Compilation Security

- **Direct .NET SDK**: Uses official Microsoft .NET tooling
- **No external binaries**: Everything compiled from source
- **Transparent process**: All build steps are visible in logs
- **Microsoft-supported**: Standard .NET compilation approach

## Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [.NET on GitHub Actions](https://github.com/actions/setup-dotnet)
- [GitHub Package Registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-nuget-registry)
- [.NET Runtime Identifiers](https://learn.microsoft.com/en-us/dotnet/core/rid-catalog)
- [Docker for ARM](https://hub.docker.com/r/arm64v8/ubuntu)
- [Raspberry Pi with .NET](https://learn.microsoft.com/en-us/dotnet/iot/intro)
- [Apple Silicon Compatibility](https://learn.microsoft.com/en-us/dotnet/core/compatibility/hardware-intrinsics)
- [Heirloom Repository](https://github.com/Chamberlain91/Heirloom)
