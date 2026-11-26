# Explicació: Runtimes en Paquets NuGet

## ✅ RESPOSTA: SÍ, els runtimes ES DEUEN INCLOURE en el paquet NuGet

Els binaris natives (runtimes) **s'han d'incloure absolutament dins dels paquets NuGet**. Així és com funciona la distribució de les dependències natives a .NET.

## 🔍 Com Funciona

### Estructura del Paquet NuGet

Quan instal·leu un paquet NuGet amb dependències natives, la carpeta `runtimes/` contè els binaris compilats per a cada arquitectura:

```
Heirloom.Desktop.nupkg
├── lib/netstandard2.1/
│   └── Heirloom.Desktop.dll (Codi administrat)
├── runtimes/
│   ├── win-x64/native/
│   │   └── glfw3.dll (Windows 64-bit)
│   ├── linux-x64/native/
│   │   └── libglfw3.so (Linux 64-bit)
│   ├── linux-arm64/native/
│   │   └── libglfw3.so (Linux ARM64)
│   ├── linux-arm/native/
│   │   └── libglfw3.so (Linux ARM 32-bit)
│   ├── osx-x64/native/
│   │   └── libglfw3.dylib (macOS 64-bit)
│   └── osx-arm64/native/
│       └── libglfw3.dylib (macOS ARM64)
└── [altre metadades]
```

### Selecció Automàtica pel Runtime

Quan un consumidor instal·la i executa el paquet:

1. .NET detecta l'arquitectura del sistema (p.ex. `linux-arm64`)
2. Busca la carpeta de runtime correcta (`runtimes/linux-arm64/native/`)
3. Carrega automàticament el binari correcte (`libglfw3.so`)
4. P/Invoke .NET el connecta amb el codi administrat

## 📊 Estat Actual

### Binaris que JA estan inclosos (Actualitzats):
✅ **Heirloom.Desktop.1.0.2-beta.nupkg**
- `runtimes/win-x64/native/glfw3.dll` (210 KB)
- `runtimes/linux-x64/native/libglfw3.so` (335 KB)
- `runtimes/osx-x64/native/libglfw3.dylib` (287 KB)

✅ **Heirloom.MiniAudio.1.0.2-beta.nupkg**
- `runtimes/win-x64/native/miniaudio.dll` (708 KB)
- `runtimes/linux-x64/native/libminiaudio.so` (576 KB)
- `runtimes/osx-x64/native/libminiaudio.dylib` (615 KB)

### Binaris ARM (NECESSARI COMPILAR):
🔜 **Heirloom.Desktop.1.0.2-beta.nupkg**
- `runtimes/linux-arm64/native/libglfw3.so` ← **NECESSARI**
- `runtimes/linux-arm/native/libglfw3.so` ← **NECESSARI**
- `runtimes/osx-arm64/native/libglfw3.dylib` ← **NECESSARI**

🔜 **Heirloom.MiniAudio.1.0.2-beta.nupkg**
- `runtimes/linux-arm64/native/libminiaudio.so` ← **NECESSARI**
- `runtimes/linux-arm/native/libminiaudio.so` ← **NECESSARI**
- `runtimes/osx-arm64/native/libminiaudio.dylib` ← **NECESSARI**

## 🔧 Com S'Afegeixen els Runtimes

### Pas 1: Verificar que els Binaris Existeixen

Els binaris ARM ja compilats s'haurien de trobar a:
```
Modules/Heirloom.Desktop/runtimes/linux-arm64/libglfw3.so
Modules/Heirloom.Desktop/runtimes/linux-arm/libglfw3.so
Modules/Heirloom.Desktop/runtimes/osx-arm64/libglfw3.dylib

Modules/Heirloom.MiniAudio/runtimes/linux-arm64/libminiaudio.so
Modules/Heirloom.MiniAudio/runtimes/linux-arm/libminiaudio.so
Modules/Heirloom.MiniAudio/runtimes/osx-arm64/libminiaudio.dylib
```

### Pas 2: Els .csproj Detecten Automàticament

Els fitxers `.csproj` estan configurats amb `Condition="Exists(...)"`:

```xml
<Content CopyToOutputDirectory="PreserveNewest" 
  Link="libglfw3.so" 
  Include="runtimes/linux-arm64/libglfw3.so" 
  Pack="true" 
  PackagePath="runtimes/linux-arm64/native/" 
  Condition="Exists('runtimes/linux-arm64/libglfw3.so')" />
```

Quan el fitxer existeix, es marca com `Pack="true"` i s'inclou automàticament.

### Pas 3: Regenerar el Paquet NuGet

```bash
dotnet build Modules/Heirloom.Desktop/Heirloom.Desktop.csproj -c Release
dotnet build Modules/Heirloom.MiniAudio/Heirloom.MiniAudio.csproj -c Release
```

Els binaris ARM s'inclouen automàticament en el paquet.

## 📋 Pla d'Acció

### FASE 1: ACTUALMENT (x64 Funcional)
✅ Binaris x64 compilats i inclosos al paquet
✅ Els .csproj estan configurats per incloure ARM quan existeixin
✅ Paquets NuGet generats correctament

### FASE 2: PER COMPLETAR ARM
1. Compilar GLFW3 per a arquitectures ARM
   - Seguir `ARM_COMPILATION_GUIDE.md`
   - Col·locar els binaris compilats a `runtimes/*/`

2. Compilar MiniAudio per a arquitectures ARM
   - Seguir `ARM_COMPILATION_GUIDE.md`
   - Col·locar els binaris compilats a `runtimes/*/`

3. Regenerar els paquets NuGet
   - Els binaris ARM s'incluiran automàticament

4. Testejar en hardware ARM
   - Validar que els binaris se carreguen correctament

5. Publicar a NuGet.org
   - Els consumidors obtindran automàticament els binaris correctes

## ✨ Exemple d'Ús

Un desenvolupador en Raspberry Pi:

```bash
# Instal·lar el paquet (un cop completat ARM)
dotnet add package Heirloom.Desktop --version 1.0.2

# El paquet inclou:
# - runtimes/linux-arm64/native/libglfw3.so (seleccionat automàticament)
# - runtimes/linux-arm64/native/libminiaudio.so (seleccionat automàticament)

# El codi P/Invoke .NET carrega automàticament els binaris correctes
# SIN necessitat de canvis al codi!
```

## 🎯 Conclusió

L'estructura actual és **correcta i completa**. Els únics que manquen són els **binaris ARM compilats**, que s'incloiran automàticament als paquets quan existeixin als directoris de runtimes.

**El sistema està llest!** Només falta compilar els binaris ARM.
