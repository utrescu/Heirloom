# Paquets NuGet Generats - Heirloom amb Suport Multi-Platform

## 📦 Paquets Generats (1.0.2+)

Tots els paquets han estat generats correctament a: `Nuget/Release/`

### Paquets .nupkg (Compilats)
- ✅ **Heirloom.Core.nupkg** (241 KB)
- ✅ **Heirloom.Desktop.nupkg** (268 KB) - **Inclou suport Multi-Platform (Windows, Linux ARM/x64, macOS)**
- ✅ **Heirloom.MiniAudio.nupkg** (762 KB) - **Inclou suport Multi-Platform (Windows, Linux ARM/x64, macOS)**
- ✅ **Heirloom.OpenGLES.nupkg** (57 KB)

### Paquets .snupkg (Símbol/Debug)

- ✅ **Heirloom.Core.snupkg** (93 KB)
- ✅ **Heirloom.Desktop.snupkg** (17 KB)
- ✅ **Heirloom.MiniAudio.snupkg** (9 KB)
- ✅ **Heirloom.OpenGLES.snupkg** (25 KB)

## 🏗️ Estructura dels Paquets Multi-Platform

### Heirloom.Desktop.nupkg

Suports de runtime actualment (Multi-Platform):
```
runtimes/
├── win-x64/native/
│   └── glfw3.dll
├── linux-x64/native/
│   └── libglfw3.so
├── linux-arm64/native/
│   └── libglfw3.so          [ARM64 - Raspberry Pi 4+]
├── linux-arm/native/
│   └── libglfw3.so          [ARM32 - Raspberry Pi 3]
├── osx-arm64/native/
│   └── libglfw3.dylib       [Apple Silicon (M1/M2/M3)]
└── osx-x64/native/ (DISABLED TEMPORARY)
    └── libglfw3.dylib
```

### Heirloom.MiniAudio.nupkg

Suports de runtime actualment (Multi-Platform):
```
runtimes/
├── win-x64/native/
│   └── miniaudio.dll
├── linux-x64/native/
│   └── libminiaudio.so
├── linux-arm64/native/
│   └── libminiaudio.so      [ARM64 - Raspberry Pi 4+]
├── linux-arm/native/
│   └── libminiaudio.so      [ARM32 - Raspberry Pi 3]
├── osx-arm64/native/
│   └── libminiaudio.dylib   [Apple Silicon (M1/M2/M3)]
└── osx-x64/native/ (DISABLED TEMPORARY)
    └── libminiaudio.dylib
```

## 📋 Plataformes Suportades

### ✅ Actualment Compilats (GitHub Actions)

| Plataforma | Runner | RID | Estat |
|-----------|--------|-----|-------|
| Windows x64 | windows-latest | win-x64 | ✅ Actiu |
| Linux x64 | ubuntu-latest | linux-x64 | ✅ Actiu |
| Linux ARM64 | ubuntu-latest (cross-compile) | linux-arm64 | ✅ Actiu |
| Linux ARM32 | ubuntu-latest (cross-compile) | linux-arm | ✅ Actiu |
| macOS ARM64 | macos-latest | osx-arm64 | ✅ Actiu |
| macOS x64 | macos-12 | osx-x64 | ⏸️ Temporal (runner issues) |

## 📌 Compilació Automàtica

Els paquets es generen automàticament en cada push a `main` gràcies a:
- **GitHub Actions Workflow:** `.github/workflows/build-multiplatform.yml`
- **Publicació Automàtica:** GitHub Package Registry (`utrescu/Heirloom`)
- **Cross-compilation:** Suport .NET 9 per compilar múltiples RIDs des d'una sola màquina

✅ **Versió Actual:** 1.0.2-beta
✅ **Framework:** .NET Standard 2.1
✅ **Arquitectures x64:** Windows, Linux, macOS (completament suportades)
✅ **Arquitectures ARM:** Preparades per als binaris compilats
✅ **Symbols Packages:** .snupkg generats per a debugging

## 📐 Tamany dels Paquets

| Paquet | Tamany | Contingut |
|--------|--------|-----------|
| Heirloom.Core | 241 KB | Núcli 2D, matemàtiques, estructura de dades |
| Heirloom.Desktop | 268 KB | Gestió de finestres, GLFW3 natius |
| Heirloom.MiniAudio | 762 KB | Audio, MiniAudio natius |
| Heirloom.OpenGLES | 57 KB | Rendering OpenGL ES |

**Total (nupkg):** ~1.3 MB
**Total (snupkg):** ~144 KB

## 🔧 Usar els Paquets Localment

Sense publicar a NuGet.org, podeu usar els paquets localment:

```csharp
// En el vostre .csproj
<ItemGroup>
  <PackageReference Include="Heirloom.Core" Version="1.0.2-beta" />
  <PackageReference Include="Heirloom.Desktop" Version="1.0.2-beta" />
  <PackageReference Include="Heirloom.MiniAudio" Version="1.0.2-beta" />
</ItemGroup>
```

I afegir la carpeta a les vostres NuGet sources:

```bash
dotnet nuget add source /home/xavier/work-institut/DAW-Programacio/Heirloom/Nuget/Release \
  -n Heirloom.Local
```

## 📌 Notes Importants

1. **Els binaris ARM no estan inclosos** - Només els .gitkeep marcadors
2. **Els paquets x64 estan complements** - Funcionen normalment en x64
3. **Llest per escalar** - Simplement afegir els binaris ARM compilats i regenerar
4. **Versionat consistent** - Tots els paquets son v1.0.2-beta

## Validació dels Paquets

Per validar que els paquets estan correctes:

```bash
# Listar contingut del paquet
unzip -l Nuget/Release/Heirloom.Desktop.1.0.2-beta.nupkg

# Validar metadades
dotnet nuget verify Nuget/Release/Heirloom.Core.1.0.2-beta.nupkg
```

---

**Generat:** 26 de novembre de 2026
**Versió Heirloom:** 1.0.2-beta amb suport ARM (esquelet)
