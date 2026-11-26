# GitHub Actions Workflows - Heirloom

This document explains the GitHub Actions workflows configured for the Heirloom project.

## Workflows Overview

### 1. `build-nuget.yml` - Build and Publish NuGet Packages

**Trigger:** Push to `main` branch or manual trigger (`workflow_dispatch`)

**What it does:**
- ✅ Checks out the code
- ✅ Sets up .NET SDK
- ✅ Restores NuGet dependencies
- ✅ Builds the solution in Release mode
- ✅ Creates NuGet packages (.nupkg and .snupkg)
- ✅ Uploads packages as GitHub artifacts
- ✅ (Optional) Publishes to NuGet.org if API key is configured
- ✅ Creates a build summary

**Package locations after build:**
- **GitHub Artifacts** (Actions tab) - Available for 30 days
- **NuGet.org** (if API key provided)

**Artifacts generated:**
- `nuget-packages` - All .nupkg files
- `nuget-symbols` - All .snupkg symbol packages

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
   - (Optional) Publishes to NuGet.org

4. **Notify Job**
   - Displays build status summary

## Configuration

### Publishing to NuGet.org

To automatically publish packages to NuGet.org:

1. Get an API key from [nuget.org](https://www.nuget.org/account/apikeys)
2. Add it as a GitHub Secret:
   - Go to: **Settings → Secrets and variables → Actions**
   - Click: **New repository secret**
   - Name: `NUGET_API_KEY`
   - Value: (paste your API key)

3. Commit and push - the workflow will automatically publish packages

### Manual Workflow Trigger

You can manually trigger workflows from GitHub:

1. Go to: **Actions** tab
2. Select workflow name: `Build and Publish NuGet Packages`
3. Click: **Run workflow**
4. Select branch: `main`
5. Click: **Run workflow** button

## Usage Examples

### Publishing a New Release

```bash
# Tag the commit
git tag v1.0.3
git push origin v1.0.3

# GitHub Actions will automatically:
# 1. Build the solution
# 2. Run tests
# 3. Create NuGet packages
# 4. Create a GitHub Release with packages attached
# 5. Publish to NuGet.org (if API key configured)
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
2. Click on the latest workflow run
3. Scroll to: **Artifacts** section
4. Download: `nuget-packages-{run_number}`
5. Extract .nupkg files

### Using Local Packages

For testing before publishing to NuGet.org:

```bash
# Add local NuGet feed
dotnet nuget add source ./Nuget/Release --name local

# Install from local feed
dotnet add package Heirloom.Desktop --source local

# Remove source when done
dotnet nuget remove source local
```

## Workflow Details

### build-nuget.yml

```
Push to main
    ↓
Checkout code
    ↓
Setup .NET SDK 9.0
    ↓
Restore dependencies
    ↓
Build (Release)
    ↓
Create packages
    ↓
Upload to Artifacts
    ↓
(Optional) Publish to NuGet.org
```

### release.yml

```
Push to main / Create tag / PR
    ↓
┌─────────────────────────────────────┐
│ Build & Test Job                    │
│ - Build solution                    │
│ - Run tests                         │
│ - Upload test results               │
└─────────────────────────────────────┘
    ↓
┌─────────────────────────────────────┐
│ Package Job (needs build success)   │
│ - Create NuGet packages             │
│ - Extract version                   │
│ - Upload artifacts                  │
└─────────────────────────────────────┘
    ↓
┌─────────────────────────────────────┐
│ Publish Release Job (only on tags)  │
│ - Create GitHub Release             │
│ - Attach packages to release        │
│ - Publish to NuGet.org              │
└─────────────────────────────────────┘
```

## Troubleshooting

### Workflow not triggering

**Problem:** Push to main but workflow doesn't run

**Solutions:**
- Verify branch protection rules aren't blocking it
- Check if workflow file has correct indentation (YAML)
- Workflow files must be in `main` branch to trigger on main
- Try manual trigger: **Actions → Workflow → Run workflow**

### NuGet packages not being published

**Problem:** Packages created but not published to NuGet.org

**Solutions:**
- Verify `NUGET_API_KEY` secret is set correctly
- Check workflow logs for errors
- Ensure API key has publish permissions
- Workflow will continue even if publishing fails (error logged)

### Test failures

**Problem:** Tests fail in workflow but pass locally

**Solutions:**
- Pull latest changes: `git pull`
- Rebuild: `dotnet build -c Release`
- Run tests: `dotnet test -c Release`
- Check test results artifact in Actions tab

### Large package sizes

If packages are larger than expected:

```bash
# Check what's included
unzip -l Nuget/Release/Heirloom.Desktop.1.0.2-beta.nupkg | head -20

# Remove unnecessary files from bin/ before build
rm -rf ./Modules/*/bin
rm -rf ./Modules/*/obj
dotnet clean
dotnet build -c Release
```

## Security Notes

### API Key Security

- **Never commit** secrets to repository
- Use GitHub Secrets for sensitive data
- API keys in secrets are:
  - Masked in logs
  - Only available to workflows
  - Can be rotated anytime

### Package Security

- Packages include source code reference
- Symbol packages (.snupkg) are debug symbols
- Consider signing packages in production:
  
```bash
# Generate certificate
dotnet nuget sign Nuget/Release/*.nupkg \
  --certificate-path ./Heirloom.pfx \
  --certificate-password ${{ secrets.CERTIFICATE_PASSWORD }} \
  --timestamper http://timestamp.digicert.com
```

## Advanced Configuration

### Custom version numbering

Edit `.csproj` files:

```xml
<PropertyGroup>
  <Version>1.0.3</Version>
  <AssemblyVersion>1.0.3.0</AssemblyVersion>
  <FileVersion>1.0.3.0</FileVersion>
</PropertyGroup>
```

### Running tests with different frameworks

Modify `release.yml`:

```yaml
- name: Run tests
  run: |
    dotnet test -c Release --framework net9.0
    dotnet test -c Release --framework netstandard2.1
```

### Publishing to multiple NuGet feeds

```yaml
- name: Publish to multiple feeds
  run: |
    # Publish to NuGet.org
    dotnet nuget push "Nuget/Release/*.nupkg" \
      --api-key ${{ secrets.NUGET_API_KEY }} \
      --source https://api.nuget.org/v3/index.json
    
    # Publish to GitHub Packages
    dotnet nuget push "Nuget/Release/*.nupkg" \
      --api-key ${{ secrets.GITHUB_TOKEN }} \
      --source https://nuget.pkg.github.com/Chamberlain91/index.json
```

## Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [.NET on GitHub Actions](https://github.com/actions/setup-dotnet)
- [NuGet Publishing Best Practices](https://docs.microsoft.com/en-us/nuget/nuget-org/publish-a-package)
- [Heirloom Repository](https://github.com/Chamberlain91/Heirloom)
