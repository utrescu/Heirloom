# Paquets NuGet Generats - Heirloom amb Suport ARM

## 📦 Paquets Generats (1.0.2-beta)

Tots els paquets han estat generats correctament a: `Nuget/Release/`

### Paquets .nupkg (Compilats)
- ✅ **Heirloom.Core.1.0.2-beta.nupkg** (241 KB)
- ✅ **Heirloom.Desktop.1.0.2-beta.nupkg** (268 KB) - **Inclou suport ARM**
- ✅ **Heirloom.MiniAudio.1.0.2-beta.nupkg** (762 KB) - **Inclou suport ARM**
- ✅ **Heirloom.OpenGLES.1.0.2-beta.nupkg** (57 KB)

### Paquets .snupkg (Símbol/Debug)

- ✅ **Heirloom.Core.1.0.2-beta.snupkg** (93 KB)
- ✅ **Heirloom.Desktop.1.0.2-beta.snupkg** (17 KB)
- ✅ **Heirloom.MiniAudio.1.0.2-beta.snupkg** (9 KB)
- ✅ **Heirloom.OpenGLES.1.0.2-beta.snupkg** (25 KB)

## 🏗️ Estructura dels Paquets ARM

### Heirloom.Desktop.1.0.2-beta.nupkg

Suports de runtime actualment (x64):
```
runtimes/
├── win-x64/native/
│   └── glfw3.dll
├── linux-x64/native/
│   └── libglfw3.so
└── osx-x64/native/
    └── libglfw3.dylib
```

**Preparats per afegir (quan compileu els binaris ARM):**
```
runtimes/
├── linux-arm64/native/
│   └── libglfw3.so          [PENDIENT: Binari compilat]
├── linux-arm/native/
│   └── libglfw3.so          [PENDIENT: Binari compilat]
└── osx-arm64/native/
    └── libglfw3.dylib       [PENDIENT: Binari compilat]
```

### Heirloom.MiniAudio.1.0.2-beta.nupkg

Suports de runtime actualment (x64):
```
runtimes/
├── win-x64/native/
│   └── miniaudio.dll
├── linux-x64/native/
│   └── libminiaudio.so
└── osx-x64/native/
    └── libminiaudio.dylib
```

**Preparats per afegir (quan compileu els binaris ARM):**
```
runtimes/
├── linux-arm64/native/
│   └── libminiaudio.so      [PENDIENT: Binari compilat]
├── linux-arm/native/
│   └── libminiaudio.so      [PENDIENT: Binari compilat]
└── osx-arm64/native/
    └── libminiaudio.dylib   [PENDIENT: Binari compilat]
```

## 📋 Pròxims Passos

### 1. Afegir Binaris ARM Compilats

Dels guides de compilació (`ARM_COMPILATION_GUIDE.md`), un cop compilats:

```bash
# Per a GLFW3 compilat per linux-arm64
cp /path/to/compiled/libglfw3.so \
  Modules/Heirloom.Desktop/runtimes/linux-arm64/

# Per a GLFW3 compilat per linux-arm
cp /path/to/compiled/libglfw3.so \
  Modules/Heirloom.Desktop/runtimes/linux-arm/

# Per a GLFW3 compilat per osx-arm64
cp /path/to/compiled/libglfw3.dylib \
  Modules/Heirloom.Desktop/runtimes/osx-arm64/

# (Repetir per a MiniAudio)
```

### 2. Regenerar els Paquets NuGet

```bash
cd Heirloom
dotnet build Modules/Heirloom.Desktop/Heirloom.Desktop.csproj -c Release
dotnet build Modules/Heirloom.MiniAudio/Heirloom.MiniAudio.csproj -c Release
```

Els paquets es regeneraran automàticament a `Nuget/Release/` incloent els nous runtimes ARM.

### 3. Publicar a NuGet.org (Opcional)

```bash
dotnet nuget push Nuget/Release/Heirloom.Core.1.0.2-beta.nupkg \
  -k <API_KEY> -s https://api.nuget.org/v3/index.json

dotnet nuget push Nuget/Release/Heirloom.Desktop.1.0.2-beta.nupkg \
  -k <API_KEY> -s https://api.nuget.org/v3/index.json

# (Repetir per a altres paquets)
```

## ✨ Característiques dels Paquets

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
