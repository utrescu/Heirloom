# 📚 Tutorial: Using Heirloom from GitHub Repository (macOS ARM)

## 🎯 Objective

This tutorial will teach you how to use Heirloom packages directly from the GitHub repository (`utrescu/Heirloom`) instead of downloading from NuGet.org.

**Advantages:**
- ✅ Latest packages with ARM64 support (Apple Silicon - M1, M2, M3)
- ✅ Access to latest changes
- ✅ Not dependent on NuGet.org

---

## 🔧 Prerequisites

Before you start, make sure you have:

- **macOS with Apple Silicon** (M1, M2, M3, etc.)
- **Visual Studio Code** or **Visual Studio for Mac**
- **.NET SDK 8.0 or higher** installed

### Verify .NET Installation

Open a terminal and run:

```bash
dotnet --version
```

If you see a version like `8.0.x` or higher, you're ready! If not, install .NET from: https://dotnet.microsoft.com/download

---

## 📝 Step 1: Create or Open Your Project

### Option A: Create a New Project

```bash
# Create a new solution
dotnet new console -n MyHeirloomProject
cd MyHeirloomProject

# Create a .gitignore file
dotnet new gitignore
```

### Option B: Use an Existing Project

Simply navigate to your project folder:

```bash
cd /path/to/your/project
```

---

## 🔐 Step 2: Configure Authentication with GitHub

To access packages from the GitHub repository, you need an authentication token.

### Step 2.1: Generate a Personal Access Token

1. Go to: https://github.com/settings/tokens/new
2. Choose **"Fine-grained personal access tokens"** (recommended)
3. Fill in the fields:
   - **Token name:** `Heirloom-NuGet-Access` (or any name you remember)
   - **Expiration:** Choose "30 days" or "90 days"
   - **Repository access:** Select "Only select repositories" and choose `Chamberlain91/Heirloom`
   - **Permissions:** Under "Package registries" choose `read:packages`

4. Click **"Generate token"**
5. **Copy the token immediately** (you'll only see it once!)

### Step 2.2: Store the Token Securely

Open a terminal and run:

```bash
dotnet user-secrets init
dotnet user-secrets set "GitHub:Token" "YOUR_TOKEN_HERE"
```

Replace `YOUR_TOKEN_HERE` with the token you just copied.

**Note:** User-secrets are stored securely locally and are not included in Git.

---

## 📦 Step 3: Add GitHub NuGet Registry

### Option A: Add Manually (Recommended)

Open a terminal in your project folder and run:

```bash
dotnet nuget add source \
  --username YOUR_GITHUB_USERNAME \
  --password $(dotnet user-secrets list | grep GitHub:Token | cut -d' ' -f2) \
  --store-password-in-clear-text \
  --name "Heirloom-GitHub" \
  "https://nuget.pkg.github.com/utrescu/index.json"
```

Replace `YOUR_GITHUB_USERNAME` with your GitHub username.

### Option B: Configure Manually (Alternative)

1. Open the file `~/.nuget/NuGet/NuGet.Config` (or create it if it doesn't exist)
2. Add the following inside the `<packageSources>` section:

```xml
<add key="Heirloom-GitHub" value="https://nuget.pkg.github.com/utrescu/index.json" />
```

3. And inside `<packageSourceCredentials>`:

```xml
<Heirloom-GitHub>
  <add key="Username" value="YOUR_GITHUB_USERNAME" />
  <add key="ClearTextPassword" value="YOUR_TOKEN_HERE" />
</Heirloom-GitHub>
```

---

## 🎁 Step 4: Add Heirloom Package to Your Project

### Option A: Using Terminal

```bash
dotnet add package Heirloom.Desktop
```

This will automatically install all dependencies:
- ✅ Heirloom.Core
- ✅ Heirloom.Desktop
- ✅ Heirloom.MiniAudio (audio)
- ✅ Heirloom.OpenGLES (graphics)

### Option B: Using Visual Studio Code

1. Open the command palette: `Cmd + Shift + P`
2. Search: `NuGet: Manage NuGet Packages`
3. Search: `Heirloom.Desktop`
4. Click **"Add Package"**

---

## ✅ Step 5: Verify It Works

Create a test file to verify everything is working correctly.

### Create `Program.cs`

```csharp
using Heirloom;
using Heirloom.Desktop;

class Program
{
    static void Main()
    {
        // Create a 800x600 window
        var window = new Window("Heirloom - Test macOS ARM", 800, 600);
        
        // Display system information
        Console.WriteLine("✅ Heirloom loaded successfully!");
        Console.WriteLine($"Platform: {Device.Platform}");
        Console.WriteLine($"Processor: {Device.ProcessorCount} cores");
        
        window.Close();
    }
}
```

### Compile and Run

```bash
# Compile
dotnet build

# Run
dotnet run
```

If you see the message "✅ Heirloom loaded successfully!" without errors, **everything works!** 🎉

---

## 🐛 Troubleshooting

### Problem 1: "The package Heirloom.Desktop was not found"

**Cause:** The GitHub registry was not added correctly.

**Solution:**
```bash
# Verify configured registries
dotnet nuget list source

# You should see: "Heirloom-GitHub [Enabled]"

# If it doesn't appear, add it again:
dotnet nuget add source \
  --username YOUR_GITHUB_USERNAME \
  --password YOUR_TOKEN \
  --store-password-in-clear-text \
  --name "Heirloom-GitHub" \
  "https://nuget.pkg.github.com/utrescu/index.json"
```

### Problem 2: "401 Unauthorized"

**Cause:** The token is invalid or has expired.

**Solution:**
1. Go to https://github.com/settings/tokens
2. Generate a new token (the old one has expired)
3. Update the token:
   ```bash
   dotnet user-secrets set "GitHub:Token" "NEW_TOKEN"
   ```

### Problem 3: "The nuget source is not available"

**Cause:** Connectivity issue or incorrect URL.

**Solution:**
1. Verify that you have an internet connection
2. Check that the URL is correct: `https://nuget.pkg.github.com/utrescu/index.json`
3. Try clearing the NuGet cache:
   ```bash
   dotnet nuget locals all --clear
   ```

### Problem 4: Packages not compatible with macOS ARM

**Cause:** Old package version.

**Solution:**
- Packages currently compiled support macOS ARM (osx-arm64)
- Make sure you're using the latest version:
  ```bash
  dotnet package search Heirloom.Desktop --exact-match
  ```

---

## 📚 Complete Example: Create a Simple Application

Here's a complete example of a small application that uses Heirloom:

### `Program.cs`

```csharp
using Heirloom;
using Heirloom.Desktop;

class Program
{
    static void Main()
    {
        // Create a window
        var window = new Window("My First Heirloom App", 1024, 768)
        {
            IsVSync = true
        };

        // Variables for the game
        var position = new Vector2(100, 100);
        var speed = 5f;

        // Main loop
        while (!window.IsClosed)
        {
            // Input (Movement with arrow keys)
            if (Input.IsKeyDown(Key.Right)) position.X += speed;
            if (Input.IsKeyDown(Key.Left)) position.X -= speed;
            if (Input.IsKeyDown(Key.Up)) position.Y -= speed;
            if (Input.IsKeyDown(Key.Down)) position.Y += speed;

            // Render
            Graphics.FillRect(position, new Size(50, 50), Color.Red);
            
            // Update
            window.Update();
        }

        window.Close();
    }
}
```

### Compile and Run

```bash
dotnet build
dotnet run
```

You'll see a window with a red rectangle that you can move with the arrow keys. Congratulations! 🎮

---

## 🔄 Keeping Packages Updated

To check if new versions are available:

```bash
# Check for updates
dotnet outdated

# Update a specific package
dotnet package update Heirloom.Desktop

# Or update everything
dotnet package update
```

---

## 📌 Useful Information

### NuGet.Config File Location

| Operating System | Location |
|-----------------|----------|
| macOS / Linux | `~/.nuget/NuGet/NuGet.Config` |
| Windows | `%APPDATA%\NuGet\NuGet.Config` |

### Useful Debugging Commands

```bash
# See all configured NuGet sources
dotnet nuget list source

# Remove a source
dotnet nuget remove source Heirloom-GitHub

# Verify that a package can be found
dotnet package search Heirloom.Desktop

# Clear NuGet cache
dotnet nuget locals all --clear
```

---

## 🆘 Support

If you have problems:

1. **Check the logs:**
   ```bash
   dotnet restore -v diagnostic
   ```

2. **Verify token permissions:**
   - The token needs `read:packages` permission
   - The token should not be expired

3. **Consult the repository:**
   - https://github.com/utrescu/Heirloom
   - https://github.com/utrescu/Heirloom/packages

4. **Check official documentation:**
   - https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-nuget-registry

---

## ✨ Summary

You have learned to:
1. ✅ Generate a GitHub personal access token
2. ✅ Configure the GitHub NuGet registry
3. ✅ Install Heirloom packages from the repository
4. ✅ Verify that it works correctly
5. ✅ Troubleshoot common problems

**You're now ready to use Heirloom in your project!** 🚀

---

## 📖 Additional Resources

- [Official Heirloom Documentation](https://github.com/Chamberlain91/Heirloom)
- [GitHub Packages - NuGet Registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-nuget-registry)
- [.NET Download](https://dotnet.microsoft.com/download)
- [Visual Studio Code](https://code.visualstudio.com/)

---

**Version:** 1.0  
**Date:** November 26, 2026  
**Platform:** macOS ARM (Apple Silicon - M1/M2/M3)  
**Framework:** .NET 8.0+
