# Plantilla de extensión de DotFoundry

Punto de partida para una extensión de [DotFoundry](https://github.com/Noruka/DotFoundry): una librería de clases que
solo referencia el paquete `DotFoundry.Sdk` y se instala en un entorno como `.nupkg`. Es lo mismo que genera
`dotnet new dotfoundry-extension` o el asistente `dotnet dotfoundry new`, ya creado con un nombre de ejemplo.

## Usar la plantilla

1. Pulsa **Use this template** en GitHub y clona tu repositorio nuevo.
2. Dale nombre a la extensión: `./rename.sh Contoso.Sales` (el id del paquete será `contoso.sales`; pasa otro como
   segundo argumento). En Windows, desde Git Bash o WSL.
3. `dotnet test --project Contoso.Sales.Tests` y `dotnet pack -c Release`.

¿Prefieres la línea de comandos? `dotnet tool install -g DotFoundry.Tool` y `dotnet dotfoundry new` pregunta nombre, id,
editor, versión y si quieres el ejemplo y las pruebas. Las extensiones completas de ejemplo están en
[DotFoundry-samples](https://github.com/Noruka/DotFoundry-samples).

El código de esta plantilla es MIT-0 (`LICENSE`): lo que crees a partir de ella es tuyo, con la licencia que quieras.

---

# MyCompany.MyExtension

Mi extensión de DotFoundry.

Declara tablas (`Item.cs`, `ItemCategory.cs`) y páginas (`ItemPages.cs`) con atributos de C#; la
plataforma crea el esquema y pinta la lista y la ficha. `Item.CategoryCode` es una relación (`[TableRelation]`: clave
foránea y desplegable con búsqueda) y `ItemCategory.ItemCount` un campo calculado (`[FlowField]` + `[FlowFilter]`: una
subconsulta, sin columna). Los métodos con `[PageAction]` de una página son sus acciones: salen en la barra de acciones
(promocionadas) o en el menú de su área, corren en su propia transacción y reciben la selección o la fila.

```bash
dotnet pack -c Release          # produce bin/Release/mycompany.myextension.1.0.0.nupkg
```

`dotnet build` también deja el paquete en `bin/Debug`, que es el que comprueban las pruebas.

Sube el `.nupkg` en **Extensions** (`Ctrl+K` → Extensions) de tu entorno DotFoundry: se valida en segundo plano y, si es
válido, se instala sin reiniciar.

## Pruebas

`MyCompany.MyExtension.Tests` (si creaste el proyecto sin `--tests false`) prueba la extensión con el kit `DotFoundry.Testing` y
xUnit v3. `ModelTests` no necesita nada: comprueba que el modelo compila sin errores `DF` y que el `.nupkg` pasa la misma
validación que en **Extensions**.
`ItemTests` instala la extensión en una plataforma de verdad, con una base de datos
nueva por clase de pruebas en el PostgreSQL de `DOTFOUNDRY_TEST_PG` (una conexión que pueda crear bases de datos), y usa
las páginas como una persona: abre la ficha, rellena campos (cada uno se valida al salir, como en la web), ejecuta
acciones de la lista y comprueba lo guardado.

```bash
export DOTFOUNDRY_TEST_PG="Host=localhost;Username=postgres;Password=postgres"
dotnet test --project MyCompany.MyExtension.Tests
```

Sin `DOTFOUNDRY_TEST_PG`, las pruebas con base de datos se saltan (`DF0300`) y las del modelo se ejecutan igual. La guía
completa del kit (sesiones con usuario y permisos, reloj, servicios sustituidos, jobs, eventos y los códigos
`DF0300`–`DF0309`) está en la documentación de DotFoundry, «Pruebas de extensiones».

## Traducciones

Los textos se escriben en inglés y ese texto es la clave de la traducción: los captions de tablas, campos, páginas y
acciones, los grupos y ayudas de las páginas y los mensajes. Cada idioma es un fichero
`Translations/{Ensamblado}.{idioma}.json` (aquí `Translations/MyCompany.MyExtension.es.json`), un objeto plano
`{ "texto en inglés": "traducción" }`; el paquete `DotFoundry.Sdk` lo incrusta en el ensamblado sin tocar el
`.csproj`. Lo que falta sale en inglés.

Los captions y los textos de las páginas se traducen solos desde los metadatos. Los mensajes (excepciones, avisos de
las acciones) pasan por `T("…", args)` con `using static DotFoundry.Globalization.Translations;`, con huecos `{0}` en
lugar de interpolación: `T("Item {0} is blocked.", item.No)`.

La herramienta del SDK `dotfoundry-translations` (dotnet tool, en `tools/DotFoundry.Translations`) genera o actualiza el
fichero a partir del ensamblado compilado y de las llamadas a `T`, conservando lo ya traducido; con `--check` no
escribe nada y falla si queda algún texto sin traducir:

```bash
dotnet build
dotfoundry-translations . --lang es           # añade los textos nuevos con el valor vacío
dotfoundry-translations . --lang es --check   # para la compilación o las pruebas
```
