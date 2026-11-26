# 📖 Documentación de Heirloom

## 🎯 Guías Principales

### Para Estudiantes / Para Alumnes

#### 🍎 **macOS con Apple Silicon (M1/M2/M3)**

Si estás usando macOS con procesador Apple Silicon y quieres usar Heirloom desde GitHub Packages:

**Català:**
- 📄 [Tutorial Completo en Català](./TUTORIAL_MACOS_ARM_GITHUB_PACKAGES.md)
  - Paso a paso detallado
  - Configuración de autenticación
  - Ejemplos de código
  - Resolución de problemas

**English:**
- 📄 [Complete Tutorial in English](./TUTORIAL_MACOS_ARM_GITHUB_PACKAGES_EN.md)
  - Detailed step-by-step guide
  - Authentication setup
  - Code examples
  - Troubleshooting

#### ⚡ **Inicio Rápido (Todas las Plataformas)**

- 📄 [GitHub Packages Setup](./GITHUB_PACKAGES_SETUP.md)
  - Resumen rápido (5 minutos)
  - Configuración manual avanzada
  - Tabla de problemas comunes
  - Ejemplos de código

---

## 📦 Información de Paquetes

- 📄 [NuGet Packages Info](./NUGET_PACKAGES_INFO.md)
  - Paquetes generados
  - Estructura multi-plataforma
  - Plataformas soportadas
  - Compilación automática

---

## 🏗️ Documentación Técnica

### ARM Support

- 📄 [ARM Architecture Support](./ARM_SUPPORT_FINAL_REPORT.md)
  - Implementación de soporte ARM
  - Arquitecturas soportadas (ARM32, ARM64)
  - Binarios compilados
  - Consideraciones técnicas

- 📄 [ARM Compilation Guide](./ARM_COMPILATION_GUIDE.md)
  - Instrucciones de compilación
  - Requisitos del sistema
  - Pasos de compilación
  - Verificación de binarios

### NuGet Packaging

- 📄 [NuGet Packages Info](./NUGET_PACKAGES_INFO.md)
  - Estructura de paquetes
  - Runtimes incluidos
  - Proceso de publicación

---

## 🔗 Enlaces Rápidos

### Repositorios

- **Original:** https://github.com/Chamberlain91/Heirloom
- **Fork:** https://github.com/utrescu/Heirloom
- **Paquetes GitHub:** https://github.com/utrescu/Heirloom/packages

### GitHub Actions

- **Workflow Multi-Platform:** `.github/workflows/build-multiplatform.yml`
  - Compila para Windows, Linux (x64/ARM), macOS (x64/ARM64)
  - Publica automáticamente en GitHub Packages
  
- **Build Status:** https://github.com/utrescu/Heirloom/actions

### Recursos Externos

- [.NET Documentation](https://docs.microsoft.com/dotnet)
- [GitHub Packages Docs](https://docs.github.com/en/packages)
- [Visual Studio Code](https://code.visualstudio.com/)

---

## 📋 Índice de Archivos

```
Documentation/
├── README.md                                    (Este archivo)
├── GITHUB_PACKAGES_SETUP.md                     (Inicio rápido)
├── TUTORIAL_MACOS_ARM_GITHUB_PACKAGES.md        (Tutorial Català)
├── TUTORIAL_MACOS_ARM_GITHUB_PACKAGES_EN.md     (Tutorial English)
├── NUGET_PACKAGES_INFO.md                       (Info de paquetes)
├── ARM_SUPPORT_FINAL_REPORT.md                  (Reporte ARM)
└── ARM_COMPILATION_GUIDE.md                     (Guía de compilación)
```

---

## 🎓 Recomendaciones por Perfil

### Si Eres Estudiante Usando macOS ARM

1. **Primero:** Lee [GITHUB_PACKAGES_SETUP.md](./GITHUB_PACKAGES_SETUP.md) (5 min)
2. **Luego:** Sigue el [Tutorial en tu idioma](./TUTORIAL_MACOS_ARM_GITHUB_PACKAGES.md)
3. **Instala:** Los paquetes Heirloom
4. **Prueba:** Con los ejemplos incluidos

### Si Eres Desarrollador Contribuyente

1. Consulta [ARM_SUPPORT_FINAL_REPORT.md](./ARM_SUPPORT_FINAL_REPORT.md)
2. Revisa [ARM_COMPILATION_GUIDE.md](./ARM_COMPILATION_GUIDE.md)
3. Verifica [NUGET_PACKAGES_INFO.md](./NUGET_PACKAGES_INFO.md)

### Si Tienes Problemas

1. Consulta la sección **Troubleshooting** en:
   - [GITHUB_PACKAGES_SETUP.md](./GITHUB_PACKAGES_SETUP.md) (tabla rápida)
   - [TUTORIAL_MACOS_ARM_GITHUB_PACKAGES.md](./TUTORIAL_MACOS_ARM_GITHUB_PACKAGES.md) (detallado)

---

## ❓ Preguntas Frecuentes

### ¿Debo usar NuGet.org o GitHub Packages?

Para estudiantes en este curso, usa **GitHub Packages** (este repositorio).

Ventajas:
- ✅ Paquetes actualizados constantemente
- ✅ Incluye soporte ARM completo
- ✅ Acceso a las últimas características
- ✅ No depende de NuGet.org

### ¿Funciona en Windows?

Sí, pero los tutoriales están enfocados en macOS ARM. Los pasos de configuración son los mismos en todas las plataformas.

### ¿Qué versión de .NET necesito?

Mínimo **.NET 8.0 LTS** (recomendado)

Verifica con:
```bash
dotnet --version
```

### ¿Cómo obtengo ayuda?

1. Consulta el tutorial específico
2. Revisa la sección de troubleshooting
3. Verifica los logs con: `dotnet restore -v diagnostic`
4. Abre una issue en el repositorio

---

## 🚀 Comenzar Ahora

**Para Estudiantes macOS ARM:**

```bash
# 1. Crear proyecto
dotnet new console -n MyHeirloomApp
cd MyHeirloomApp

# 2. Instalar Heirloom
dotnet add package Heirloom.Desktop

# 3. Comenzar a programar
# (Ver tutoriales para ejemplos)
```

---

## 📌 Versión y Fecha

- **Versión Documentación:** 1.0
- **Fecha:** 26 de novembre de 2026
- **Framework:** .NET 8.0+
- **Plataformas Soportadas:** Windows x64, Linux x64/ARM, macOS x64/ARM64

---

**¿Listo para comenzar?** → [Ir al Tutorial](./TUTORIAL_MACOS_ARM_GITHUB_PACKAGES.md) 🚀
