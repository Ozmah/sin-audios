# sin-audios

**Español** · [English](README.md)

> Si tú no tienes tiempo de escribir, yo no tengo tiempo de escuchar.

**sin-audios** es una aplicación experimental para Windows que nació de tanto
recibir audios por WhatsApp. Guárdalos en una carpeta, elígela en la aplicación
y lee las transcripciones en lugar de escuchar cada audio de principio a fin.

Descarga los modelos una vez y podrás transcribir sin conexión. Tus audios
no salen de tu computadora y los archivos originales se quedan intactos.

## Cómo funciona

La aplicación revisa una carpeta a la vez, sin recorrer las subcarpetas.
Guarda cada transcripción en un archivo de texto dentro de la subcarpeta
`Transcripciones`. Por ejemplo, si el audio es `C:\Audios\viernes.opus`,
encontrarás el texto en `C:\Audios\Transcripciones\viernes.txt`.
Si ya existe el TXT de un audio, la aplicación lo marca como **Ya tiene TXT**
y lo omite sin modificarlo. Si todos tienen TXT, no se inicia la transcripción.
Si aparece un TXT después de la revisión, la aplicación se detiene en vez de
sobrescribirlo. Vuelve a revisar la carpeta para actualizar la lista.

La aplicación usa Blood 0.0.26 y su biblioteca de interfaz gráfica nativa.
Hex 3.9.1 usa Silero VAD para detectar la voz y Parakeet TDT v3 para convertirla
en texto. Cada vez que abres la aplicación, esta verifica el tamaño y el hash
SHA-256 de ambos modelos.

La aplicación reconoce archivos `.opus`, `.ogg`, `.oga`, `.m4a`, `.mp3`, `.wav`,
`.flac`, `.caf`, `.aif`, `.aiff`, `.webm` y `.mka`.

## Requisitos

- Windows 10 u 11 de 64 bits (x64).
- Una carpeta local donde solo tú tengas permisos de escritura. Reserva unos
  1.1 GB para la aplicación, el motor extraído y los dos modelos.
- Conexión a internet para la descarga inicial o para reponer modelos que falten
  o estén dañados.

## Instalación

1. Extrae `sin-audios.exe` del ZIP de la [compilación de prueba](docs/development.md#manual-windows-x64-build)
   y ábrelo en una carpeta propia. No necesitas instalar Hex. La aplicación
   extrae el motor y las licencias en `engine\3.9.1` junto al ejecutable.
   También extrae las tipografías y sus licencias en `fonts` sin instalarlas
   en Windows.
2. Revisa los modelos de la lista y autoriza la descarga con un solo clic.
   Ambos se guardan en `models` junto al ejecutable. Si ya tienes esa carpeta
   de una versión anterior, puedes reutilizarla.
3. Guarda los audios en una carpeta local. Pulsa **Elegir carpeta** y selecciónala
   en el diálogo de Windows. La aplicación revisará la carpeta automáticamente.
   Revisa la lista de audios y sus nombres de salida. Pulsa **Iniciar** para
   transcribir solo los pendientes.
4. Puedes **Detener** y **Reanudar** el lote mientras la aplicación siga
   abierta. La lista indica qué TXT se guardaron, qué audios no tenían voz y
   cuáles no se pudieron leer. Los dos últimos casos no generan un TXT.

Al arrancar, la aplicación verifica el motor y recupera archivos faltantes o
dañados sin conexión. Conserva los archivos dañados con la extensión `.damaged`.

Más información en [sin-audios.ozmah.dev](https://sin-audios.ozmah.dev) (próximamente).

## Créditos

La paleta de colores proviene del libro *Mindful Palettes, Volume 5 (201–250)*
de [Alex Cristache](https://x.com/AlexCristache).

## Licencia

El código fuente de sin-audios se distribuye bajo la [licencia MIT](LICENSE).
Hex y los modelos tienen sus propias licencias.
