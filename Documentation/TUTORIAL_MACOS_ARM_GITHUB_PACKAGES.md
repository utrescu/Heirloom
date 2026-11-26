# 📚 Tutorial: Usar Heirloom des del Repositori GitHub (macOS ARM)

## 🎯 Objectiu

Aquest tutorial t'ensenyarà com usar els paquets Heirloom directament del repositori GitHub (`utrescu/Heirloom`) en lugar de descarregar-los de NuGet.org.

**Avantatges:**
- ✅ Paquets actuals amb suport ARM64 (Apple Silicon - M1, M2, M3)
- ✅ Accés als últims canvis
- ✅ No depens de NuGet.org

---

## 🔧 Requisits Previs

Abans de começar, assegura't de tenir:

- **macOS amb Apple Silicon** (M1, M2, M3, etc.)
- **Visual Studio Code** o **Visual Studio for Mac**
- **.NET SDK 8.0 o superior** instal·lat

### Verificar la Instal·lació de .NET

Obri una terminal i executa:

```bash
dotnet --version
```

Si veus una versió com `8.0.x` o superior, estàs llest! Si no, instal·la .NET des de: https://dotnet.microsoft.com/download

---

## 📝 Pas 1: Crear o Obrir el Vostre Projecte

### Opció A: Crear un Projecte Nou

```bash
# Crear una nova solució
dotnet new console -n MyHeirloomProject
cd MyHeirloomProject

# Crear un fitxer .gitignore
dotnet new gitignore
```

### Opció B: Usar un Projecte Existent

Simplement navegua a la carpeta del teu projecte:

```bash
cd /path/to/your/project
```

---

## 🔐 Pas 2: Configurar l'Autenticació amb GitHub

Per accedir als paquets del repositori GitHub, necessites un token d'autenticació.

### Pas 2.1: Generar un Token d'Accés Personal

1. Vai a: https://github.com/settings/tokens/new
2. Escull **"Fine-grained personal access tokens"** (recomanat)
3. Completa els camps:
   - **Token name:** `Heirloom-NuGet-Access` (o qualsevol nom que recorders)
   - **Expiration:** Escull "30 days" o "90 days"
   - **Repository access:** Selecciona "Only select repositories" i escull `Chamberlain91/Heirloom`
   - **Permissions:** Sota "Package registries" escull `read:packages`

4. Clica **"Generate token"**
5. **Copia el token immediatament** (només el veuràs una vegada!)

### Pas 2.2: Guardar el Token de Forma Segura

Obri una terminal i executa:

```bash
dotnet user-secrets init
dotnet user-secrets set "GitHub:Token" "AQUI_EL_TOKEN"
```

Substitueix `AQUI_EL_TOKEN` per el token que acabes de copiar.

**Nota:** Els "user-secrets" es guardan de forma segura localment i no s'inclouen en Git.

---

## 📦 Pas 3: Afegir el Registre de NuGet de GitHub

### Opció A: Afegir Manualment (Recomanat)

Obri una terminal a la carpeta del projecte i executa:

```bash
dotnet nuget add source \
  --username YOUR_GITHUB_USERNAME \
  --password $(dotnet user-secrets list | grep GitHub:Token | cut -d' ' -f2) \
  --store-password-in-clear-text \
  --name "Heirloom-GitHub" \
  "https://nuget.pkg.github.com/utrescu/index.json"
```

Substitueix `YOUR_GITHUB_USERNAME` pel teu nom d'usuari de GitHub.

### Opció B: Configurar manualment (Alternativa)

1. Obri el fitxer `~/.nuget/NuGet/NuGet.Config` (o crea-l si no existeix)
2. Afegeix el següent dins de la secció `<packageSources>`:

```xml
<add key="Heirloom-GitHub" value="https://nuget.pkg.github.com/utrescu/index.json" />
```

3. I dins de `<packageSourceCredentials>`:

```xml
<Heirloom-GitHub>
  <add key="Username" value="YOUR_GITHUB_USERNAME" />
  <add key="ClearTextPassword" value="AQUI_EL_TOKEN" />
</Heirloom-GitHub>
```

---

## 🎁 Pas 4: Afegir el Paquet Heirloom al Vostre Projecte

### Opció A: Usando la Terminal

```bash
dotnet add package Heirloom.Desktop
```

Això instal·larà automàticament totes les dependències:
- ✅ Heirloom.Core
- ✅ Heirloom.Desktop
- ✅ Heirloom.MiniAudio (àudio)
- ✅ Heirloom.OpenGLES (gràfics)

### Opció B: Usando Visual Studio Code

1. Obri la paleta de comandos: `Cmd + Shift + P`
2. Busca: `NuGet: Manage NuGet Packages`
3. Busca: `Heirloom.Desktop`
4. Clica **"Add Package"**

---

## ✅ Pas 5: Verificar que Funciona

Crea un archivo de test per verificar que tot funciona correctament.

### Crear `Program.cs`

```csharp
using Heirloom;
using Heirloom.Desktop;

class Program
{
    static void Main()
    {
        // Crear una finestra de 800x600
        var window = new Window("Heirloom - Test macOS ARM", 800, 600);
        
        // Mostrar informació del sistema
        Console.WriteLine("✅ Heirloom carregat correctament!");
        Console.WriteLine($"Platform: {Device.Platform}");
        Console.WriteLine($"Processor: {Device.ProcessorCount} cores");
        
        window.Close();
    }
}
```

### Compilar i Executar

```bash
# Compilar
dotnet build

# Executar
dotnet run
```

Si veus el missatge "✅ Heirloom carregat correctament!" sense errors, **¡tot ha funcionat!** 🎉

---

## 🐛 Resolució de Problemes

### Problema 1: "The package Heirloom.Desktop was not found"

**Causa:** No s'ha afegit correctament el registre de GitHub.

**Solució:**
```bash
# Verifica els registres configurats
dotnet nuget list source

# Hauries de veure: "Heirloom-GitHub [Enabled]"

# Si no apareix, afegeix-lo de nou:
dotnet nuget add source \
  --username YOUR_GITHUB_USERNAME \
  --password YOUR_TOKEN \
  --store-password-in-clear-text \
  --name "Heirloom-GitHub" \
  "https://nuget.pkg.github.com/utrescu/index.json"
```

### Problema 2: "401 Unauthorized"

**Causa:** El token no és vàlid o ha expirat.

**Solució:**
1. Vai a https://github.com/settings/tokens
2. Genera un token nou (el vell ha expirat)
3. Actualitza el token:
   ```bash
   dotnet user-secrets set "GitHub:Token" "NEW_TOKEN"
   ```

### Problema 3: "The nuget source is not available"

**Causa:** Problema de connectivitat o URL incorrecta.

**Solució:**
1. Verifica que tens connexió a Internet
2. Comprova que la URL és exacta: `https://nuget.pkg.github.com/utrescu/index.json`
3. Intenta netejar la cache de NuGet:
   ```bash
   dotnet nuget locals all --clear
   ```

### Problema 4: Paquets no compatibles amb macOS ARM

**Causa:** Versió antiga del paquet.

**Solució:**
- Els paquets actualment compilats suporten macOS ARM (osx-arm64)
- Assegura't d'estar usant la versió més recent:
  ```bash
  dotnet package search Heirloom.Desktop --exact-match
  ```

---

## 📚 Exemple Complet: Crear una Aplicació Simple

Aquí hi ha un exemple complet d'una petita aplicació que usa Heirloom:

### `Program.cs`

```csharp
using Heirloom;
using Heirloom.Desktop;

class Program
{
    static void Main()
    {
        // Crear una finestra
        var window = new Window("Mi Primera App Heirloom", 1024, 768)
        {
            IsVSync = true
        };

        // Variables per al joc
        var position = new Vector2(100, 100);
        var speed = 5f;

        // Loop principal
        while (!window.IsClosed)
        {
            // Input (Moviment amb tecles)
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

### Compilar i Executar

```bash
dotnet build
dotnet run
```

Veuràs una finestra amb un rectangle rouge que es pot moure amb les tecles de direcció. ¡Felicitats! 🎮

---

## 🔄 Mantenir els Paquets Actualitzats

Per verificar si hi ha noves versions disponibles:

```bash
# Verificar actualizacions
dotnet outdated

# Actualitzar un paquet específic
dotnet package update Heirloom.Desktop

# O actualitzar tot
dotnet package update
```

---

## 📌 Informació Útil

### Ubicació del Fitxer NuGet.Config

| Sistema Operatiu | Ubicació |
|------------------|----------|
| macOS / Linux | `~/.nuget/NuGet/NuGet.Config` |
| Windows | `%APPDATA%\NuGet\NuGet.Config` |

### Comandos Útils de Debugging

```bash
# Veure totes les fonts de NuGet configurades
dotnet nuget list source

# Eliminar una font
dotnet nuget remove source Heirloom-GitHub

# Verificar que un paquet es pot trobar
dotnet package search Heirloom.Desktop

# Netejar la cache de NuGet
dotnet nuget locals all --clear
```

---

## 🆘 Suport

Si tens problemes:

1. **Verifica els logs:**
   ```bash
   dotnet restore -v diagnostic
   ```

2. **Comprova els permisos del token:**
   - El token necessita permís `read:packages`
   - El token no hauria d'estar expirat

3. **Consulta el repositori:**
   - https://github.com/utrescu/Heirloom
   - https://github.com/utrescu/Heirloom/packages

4. **Comprova la documentació oficial:**
   - https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-nuget-registry

---

## ✨ Resum

Has après a:
1. ✅ Generar un token d'accés personal de GitHub
2. ✅ Configurar el registre NuGet de GitHub
3. ✅ Instalar paquets Heirloom des del repositori
4. ✅ Verificar que funciona correctament
5. ✅ Resoldre problemes comuns

**¡Ara estàs llest per a usar Heirloom en el teu projecte!** 🚀

---

## 📖 Recursos Adicionals

- [Documentació oficial de Heirloom](https://github.com/Chamberlain91/Heirloom)
- [GitHub Packages - NuGet Registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-nuget-registry)
- [.NET Download](https://dotnet.microsoft.com/download)
- [Visual Studio Code](https://code.visualstudio.com/)

---

**Versió:** 1.0  
**Data:** 26 de novembre de 2026  
**Plataforma:** macOS ARM (Apple Silicon - M1/M2/M3)  
**Framework:** .NET 8.0+
