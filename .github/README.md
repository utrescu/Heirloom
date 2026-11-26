# GitHub Configuration for Heirloom

This directory contains GitHub-specific configuration files for the Heirloom project.

## Directory Structure

```
.github/
├── workflows/
│   ├── build-nuget.yml          # Automatic build & package on push to main
│   └── release.yml              # Build, test, and release on tags
├── WORKFLOWS.md                 # Detailed workflow documentation
└── issue_template/              # (Optional) Issue templates
```

## Quick Start

### 1. Automatic Package Building

Every time you push to `main`:
```bash
git add .
git commit -m "Updated code"
git push origin main
```

**What happens automatically:**
- ✅ Code is built in Release mode
- ✅ NuGet packages are created
- ✅ Packages are uploaded to GitHub Artifacts
- ✅ Available for download for 30 days

**Get packages:**
1. Go to: **Actions** tab on GitHub
2. Click the latest workflow run
3. Download from **Artifacts** section

### 2. Releasing to NuGet.org

Tag your commit and push:
```bash
git tag v1.0.3
git push origin v1.0.3
```

**What happens automatically:**
- ✅ Full build and test suite runs
- ✅ NuGet packages are created
- ✅ GitHub Release is created with packages attached
- ✅ (If configured) Publishes to NuGet.org

### 3. Setting Up NuGet.org Publishing

To publish packages to NuGet.org automatically:

1. **Get API Key from NuGet.org:**
   - Go to: https://www.nuget.org/account/apikeys
   - Create new API key with publish scope

2. **Add to GitHub Secrets:**
   - Go to: **Settings → Secrets and variables → Actions**
   - Click: **New repository secret**
   - Name: `NUGET_API_KEY`
   - Paste: Your API key

3. **Done!** Next release will automatically publish to NuGet.org

## Workflows Included

### `build-nuget.yml` 
- **Triggers:** Push to main, manual dispatch
- **Creates:** NuGet packages
- **Publishes:** GitHub Artifacts (+ NuGet.org if configured)
- **Duration:** ~2-3 minutes

### `release.yml`
- **Triggers:** Tags (v*), PR, manual dispatch
- **Tests:** Runs unit tests
- **Creates:** NuGet packages + GitHub Release
- **Publishes:** GitHub Release + NuGet.org (if configured)
- **Duration:** ~3-5 minutes

## Monitoring Builds

### View Status Badge

Add to README.md:
```markdown
![Build Status](https://github.com/Chamberlain91/Heirloom/actions/workflows/build-nuget.yml/badge.svg)
```

### View Workflow History

1. Go to: **Actions** tab
2. Click workflow name
3. See all runs with status (✅ ✗ ⏱️)

### Download Artifacts

1. Click a workflow run
2. Scroll to **Artifacts**
3. Download .zip file
4. Extract: `unzip nuget-packages-*.zip`

## Common Tasks

### Build a Release Version

```bash
# Update version in .csproj files
# Example: <Version>1.0.3</Version>

# Commit and tag
git add .
git commit -m "Bump version to 1.0.3"
git tag v1.0.3
git push origin main
git push origin v1.0.3
```

### Manual Workflow Run

1. Go to: **Actions** tab
2. Select: **Build and Publish NuGet Packages**
3. Click: **Run workflow**
4. Select branch: `main`
5. Click: **Run workflow**

### View Build Logs

1. Go to: **Actions** tab
2. Click on a workflow run
3. Expand steps to see output
4. Search for errors/warnings

## Customization

### Change trigger branch

Edit workflows to trigger on different branches:

```yaml
on:
  push:
    branches:
      - main
      - develop  # Add this line
```

### Add additional platforms

Modify build matrix in release.yml:

```yaml
strategy:
  matrix:
    os: [ubuntu-latest, windows-latest, macos-latest]
```

### Customize release notes

Edit the `Create release notes` step in release.yml to include:
- Changelog entries
- Breaking changes
- New features
- Bug fixes

## Security Best Practices

✅ **API Keys in Secrets**
- Never commit to repository
- Use GitHub Secrets
- Rotate regularly

✅ **Branch Protection**
- Require workflow status checks
- Require pull request reviews
- Enforce up-to-date branches

✅ **Artifact Retention**
- Packages kept for 90 days
- Automatically cleaned up
- Adjust in workflow if needed

## Troubleshooting

### Workflow didn't run after push

1. Check branch name: must be exactly `main`
2. Check workflow syntax: YAML indentation matters
3. Try manual trigger: **Actions → Workflow → Run workflow**

### NuGet packages not found

1. Check workflow run status: should be ✅
2. Scroll to **Artifacts** section
3. Download should contain .nupkg files

### Package publishing failed

1. Check `NUGET_API_KEY` secret is set
2. Check API key has publish permissions
3. Check workflow logs for error details
4. Workflow continues even if publishing fails

## Resources

- **Workflows Guide:** [WORKFLOWS.md](./WORKFLOWS.md)
- **GitHub Actions Docs:** https://docs.github.com/en/actions
- **NuGet Publishing:** https://docs.microsoft.com/en-us/nuget/nuget-org/publish-a-package
- **Heirloom Repo:** https://github.com/Chamberlain91/Heirloom

## Support

For issues with workflows:
1. Check WORKFLOWS.md documentation
2. View workflow logs in Actions tab
3. Create an issue on GitHub with logs
4. Check GitHub Actions status page

---

**Last Updated:** November 26, 2026
**Status:** ✅ Configured and Ready
