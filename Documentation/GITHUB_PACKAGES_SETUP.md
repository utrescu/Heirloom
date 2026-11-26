# 🎓 Usar Heirloom des de GitHub Packages

## 📌 Resumen

En lugar de descargar los paquetes de NuGet.org, puedes usar directamente los paquetes compilados desde el repositorio GitHub de `utrescu/Heirloom`.

Estos paquetes incluyen soporte nativo para:
- ✅ **Windows x64**
- ✅ **Linux x64, ARM64, ARM32** (Raspberry Pi)
- ✅ **macOS x64, ARM64** (Apple Silicon - M1/M2/M3)

---

## 🚀 Inicio Rápido (5 minutos)

### 1. Generar Token de GitHub

Ve a: https://github.com/settings/tokens/new
- Nombre: `Heirloom-NuGet-Access`
- Expiration: `30 days`
- Repository access: Selecciona `Chamberlain91/Heirloom`
- Permissions: `read:packages`

Copia el token generado.

### 2. Configurar NuGet

```bash
dotnet nuget add source \
  --username YOUR_GITHUB_USERNAME \
  --password YOUR_TOKEN \
  --store-password-in-clear-text \
  --name "Heirloom-GitHub" \
  "https://nuget.pkg.github.com/utrescu/index.json"
```

### 3. Instalar Heirloom

```bash
dotnet add package Heirloom.Desktop
```

¡Listo! 🎉

---

## 📚 Tutoriales Completos

Según tu plataforma, consulta el tutorial correspondiente:

### 🍎 **macOS con Apple Silicon (M1/M2/M3)**

**Recomendado leer:** [Tutorial Català](./TUTORIAL_MACOS_ARM_GITHUB_PACKAGES.md)

Incluye:
- ✅ Paso a paso completo
- ✅ Ejemplos de código
- ✅ Resolución de problemas
- ✅ Aplicación de ejemplo

**En Inglés:** [English Tutorial](./TUTORIAL_MACOS_ARM_GITHUB_PACKAGES_EN.md)

---

## ⚙️ Configuración Manual Avanzada

### Editar `NuGet.Config` Directamente

Si prefieres configurar manualmente el archivo de configuración:

```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <packageSources>
    <add key="nuget.org" value="https://api.nuget.org/v3/index.json" protocolVersion="3" />
    <add key="Heirloom-GitHub" value="https://nuget.pkg.github.com/utrescu/index.json" />
  </packageSources>
  <packageSourceCredentials>
    <Heirloom-GitHub>
      <add key="Username" value="YOUR_GITHUB_USERNAME" />
      <add key="ClearTextPassword" value="YOUR_TOKEN" />
    </Heirloom-GitHub>
  </packageSourceCredentials>
</configuration>
```

**Ubicación del archivo:**
- **macOS/Linux:** `~/.nuget/NuGet/NuGet.Config`
- **Windows:** `%APPDATA%\NuGet\NuGet.Config`

---

## 🔍 Verificación

Para verificar que todo está configurado correctamente:

```bash
# Ver fuentes de NuGet registradas
dotnet nuget list source

# Buscar el paquete Heirloom
dotnet package search Heirloom.Desktop

# Limpiar caché de NuGet
dotnet nuget locals all --clear
```

---

## 🆘 Problemas Comunes

| Problema | Causa | Solución |
|----------|-------|----------|
| "Package not found" | Registro no configurado | Ver tutorial específico |
| "401 Unauthorized" | Token inválido/expirado | Generar nuevo token |
| "Network error" | URL incorrecta | Verificar URL exacta |
| "Authentication failed" | Credenciales incorrectas | Revisar username y token |

---

## 📦 Paquetes Disponibles

Todos estos paquetes están disponibles automáticamente:

- `Heirloom.Core` - Núcleo (matemáticas, estructuras de datos)
- `Heirloom.Desktop` - Gestión de ventanas y gráficos
- `Heirloom.MiniAudio` - Audio y sonido
- `Heirloom.OpenGLES` - Renderizado OpenGL ES

**Instalar todo:**
```bash
dotnet add package Heirloom.Desktop
# Las dependencias se instalan automáticamente
```

---

## 🔄 Actualizaciones

Los paquetes se actualizan automáticamente en cada push a `main`.

Para obtener la última versión:

```bash
# Limpiar caché
dotnet nuget locals all --clear

# Restaurar
dotnet restore

# O si ya tienes el paquet, actualizar
dotnet package update Heirloom.Desktop
```

---

## 🎓 Ejemplos de Uso

Después de instalar el paquete:

```csharp
using Heirloom;
using Heirloom.Desktop;

class Program
{
    static void Main()
    {
        var window = new Window("Mi App", 1024, 768);
        
        while (!window.IsClosed)
        {
            Graphics.Clear(Color.Black);
            Graphics.DrawText("¡Hola desde Heirloom!", new Vector2(100, 100));
            window.Update();
        }
    }
}
```

---

## 📚 Recursos Adicionales

- [Repositorio GitHub](https://github.com/utrescu/Heirloom)
- [Paquetes GitHub](https://github.com/utrescu/Heirloom/packages)
- [GitHub Packages Docs](https://docs.github.com/en/packages)
- [.NET Documentation](https://docs.microsoft.com/dotnet)

---

**¿Necesitas ayuda?**

1. Consulta el tutorial específico para tu plataforma
2. Revisa la sección de troubleshooting
3. Verifica que el token es válido
4. Comprueba la conexión a Internet

**¡Que disfrutes creando con Heirloom!** 🚀
