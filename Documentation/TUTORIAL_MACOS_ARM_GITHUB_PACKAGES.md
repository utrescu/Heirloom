# Tutorial: Usar Heirloom des del Repositori GitHub (macOS ARM)

## Objectiu

Aquest tutorial explica com usar els paquets Heirloom directament del repositori GitHub del professor (`utrescu/Heirloom`) en comptes de descarregar-los de NuGet.org.

He fet un fork del repositori oficial per poder afegir-li suport per ARM

**Avantatges:**

- Paquets actuals amb suport ARM64 (Apple Silicon - M1, M2, M3)
- Accés als últims canvis
- No depen de NuGet.org

---

## Per què aquest fork?

Els paquets Heirloom publicats a **nuget.org no funcionen en Apple Silicon** (processadors ARM64 dels Mac M1, M2, M3, etc.).

**Situació actual:**
- **Repositori original (Chamberlain91/Heirloom):** Publica paquets a nuget.org, però només per Windows i Linux x64. No té binaris compilats per ARM64.
- **Fork (utrescu/Heirloom):** Conté els mateixos paquets però compilats amb suport ARM64 per a macOS.

**Per tant:** Els alumnes amb MacBook amb processador Apple **han de usar obligatòriament** aquest fork fins que els paquets ARM64 es publiquin a nuget.org.

Els paquets d'aquest fork són idèntics als del repositori oficial, només que amb suport ARM compilat adicionalment.

---

## Nota Important: Repositori Original vs Fork

Existeixen **dos repositoris Heirloom**:

| Repositori | URL | Suport ARM? | Recomanat per |
|-----------|-----|-----------|--------------|
| Original (Chamberlain91) | nuget.org | No | Windows i x64 |
| Fork amb ARM (utrescu) | https://github.com/utrescu/Heirloom | Si | macOS ARM (M1/M2/M3) |

Si fas servir macOS amb Apple Silicon, fes servir el fork `utrescu/Heirloom`

---

## Requisits Previs

Abans de comenzar, assegura't de tenir:

- macOS amb Apple Silicon (M1, M2, M3, M4, etc.)
- Visual Studio Code o Jetbrains Rider (o qualsevol editor compatible)
- .NET SDK 8.0 o superior instal·lat

### Verificar la Instal·lació de .NET

En una terminal executa:

```bash
dotnet --version
```

Si la versió és:
- 8.0.x o superior: Perfecte, pots continuar
- Inferior a 8.0: Cal instal·lar una versió més nova

Instalar .NET: https://dotnet.microsoft.com/download

---

## Pas 1: Crear o obrir el projecte

### Si el projecte ja existeix:
Obri una terminal en la carpeta del projecte

### Si NO existeix el projecte:
Crea'l amb els comandos següents:

```bash
# Crear una nova solució
dotnet new console -n Projecte
cd Projecte

# Crear un fitxer .gitignore
dotnet new gitignore
```

---

## Pas 2: Configuració (Sense Token o Amb Token)

El repositori `utrescu/Heirloom` **és PUBLIC**, per tant tens dos opcions:

### Opció 1: Sense Token (Més Fàcil - Recomanat per Principiants)

Si és la primera vegada, **pots ometre l'autenticació**. Els paquets públics es poden baixar sense token.

Avantatges:
- Més fàcil (menys passos)
- Sense complicacions
- Perfecte per a desenvolupament local

Desavantatges:
- Rate limit més baix (1,000 requests/hora)
- No recomanat per a CI/CD o producció

Si vols aquesta opció, salta directament al Pas 3

---

### Opció 2: Amb Token (Recomanat per a Desenvolupadors)

Si vols millor rendiment i accés sense limitacions, genera un token (recomanat).

#### Pas 2.1: Generar un Token d'Accés Personal

1. Vai a: https://github.com/settings/tokens/new
2. Escull "Fine-grained personal access tokens" (recomanat)
3. Completa els camps:
   - Token name: `Heirloom-NuGet-Access` (o qualsevol nom que vulguis)
   - Expiration: Escull el termini que vulguis (30-90 dies és normal)
   - Repository access: Selecciona "Only select repositories" i escull `utrescu/Heirloom`
   - Permissions: Sota "Package registries" escull `read:packages`

4. Clica "Generate token"
5. **Copia el token immediatament** (només el veuràs una vegada!)

#### Pas 2.2: Guardar el Token de Forma Segura

Obri una terminal i executa:

```bash
dotnet user-secrets init
dotnet user-secrets set "GitHub:Token" "AQUI_EL_TOKEN"
```

Substitueix `AQUI_EL_TOKEN` per el token que acabes de copiar.

Nota: Els "user-secrets" es guardan de forma segura localment i no s'inclouen en Git.

---

## Pas 3: Afegir el Registre de NuGet de GitHub

### Opció A1: Sense Token (Registre Públic)

Obri una terminal a la carpeta del projecte i executa:

```bash
dotnet nuget add source \
  --name "Heirloom-GitHub" \
  "https://nuget.pkg.github.com/utrescu/index.json"
```

Perfecte! No cal autenticació per als paquets públics.

### Opció A2: Amb Token (Registre Privat/Autenticat)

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

### Opció B: Configurar Manualment (Alternativa)

1. Obri el fitxer `~/.nuget/NuGet/NuGet.Config` (o crea-l si no existeix)
2. Afegeix el següent dins de la secció `<packageSources>`:

```xml
<add key="Heirloom-GitHub" value="https://nuget.pkg.github.com/utrescu/index.json" />
```

3. Si vols usar **token**, afegeix dins de `<packageSourceCredentials>`:

```xml
<Heirloom-GitHub>
  <add key="Username" value="YOUR_GITHUB_USERNAME" />
  <add key="ClearTextPassword" value="AQUI_EL_TOKEN" />
</Heirloom-GitHub>
```

(Salta aquest pas 3 si vols usar **sense token**)

---

## Pas 4: Afegir el Paquet Heirloom al Vostre Projecte

### Opció A: Usando la Terminal

```bash
dotnet add package Heirloom.Desktop
```

Això instal·larà automàticament totes les dependències:
- Heirloom.Core
- Heirloom.Desktop
- Heirloom.MiniAudio (àudio)
- Heirloom.OpenGLES (gràfics)

### Opció B: Usando Visual Studio Code

1. Obri la paleta de comandos: `Cmd + Shift + P`
2. Busca: `NuGet: Manage NuGet Packages`
3. Busca: `Heirloom.Desktop`
4. Clica "Add Package"

---

## Pas 5: Verificar que Funciona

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

Si veus el missatge "Heirloom carregat correctament!" sense errors, tot ha funcionat! 🎉

---

## Resolució de Problemes

### Problema 1: "The package Heirloom.Desktop was not found"

Causa: No s'ha afegit correctament el registre de GitHub.

Solució:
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

Causa: El token no és vàlid o ha expirat.

Solució:
1. Vai a https://github.com/settings/tokens
2. Genera un token nou (el vell ha expirat)
3. Actualitza el token:
   ```bash
   dotnet user-secrets set "GitHub:Token" "NEW_TOKEN"
   ```

### Problema 3: "The nuget source is not available"

Causa: Problema de connectivitat o URL incorrecta.

Solució:
1. Verifica que tens connexió a Internet
2. Comprova que la URL és exacta: `https://nuget.pkg.github.com/utrescu/index.json`
3. Intenta netejar la cache de NuGet:
   ```bash
   dotnet nuget locals all --clear
   ```

### Problema 4: Paquets no compatibles amb macOS ARM

Causa: Versió antiga del paquet.

Solució:
- Els paquets actualment compilats suporten macOS ARM (osx-arm64)
- Assegura't d'estar usant la versió més recent:
  ```bash
  dotnet package search Heirloom.Desktop --exact-match
  ```

---

## Exemple Complet: Crear una Aplicació Simple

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

Veuràs una finestra amb un rectangle rouge que es pot moure amb les tecles de direcció. Felicitats! 🎮

---

## Mantenir els Paquets Actualitzats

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

## Informació Útil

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

## Suport

Si tens problemes:

1. Verifica els logs:
   ```bash
   dotnet restore -v diagnostic
   ```

2. Comprova els permisos del token:
   - El token necessita permís `read:packages`
   - El token no hauria d'estar expirat

3. Consulta el repositori:
   - https://github.com/utrescu/Heirloom
   - https://github.com/utrescu/Heirloom/packages

4. Comprova la documentació oficial:
   - https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-nuget-registry

---

## Resum

Has après a:
1. Generar un token d'accés personal de GitHub
2. Configurar el registre NuGet de GitHub
3. Instalar paquets Heirloom des del repositori
4. Verificar que funciona correctament
5. Resoldre problemes comuns

Ara estàs llest per a usar Heirloom en el teu projecte! 🚀

---

## Recursos Adicionals

- Documentació oficial de Heirloom: https://github.com/Chamberlain91/Heirloom
- GitHub Packages - NuGet Registry: https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-nuget-registry
- .NET Download: https://dotnet.microsoft.com/download
- Visual Studio Code: https://code.visualstudio.com/

---

**Versió:** 1.0  
**Data:** 26 de novembre de 2026  
**Plataforma:** macOS ARM (Apple Silicon - M1/M2/M3)  
**Framework:** .NET 8.0+
