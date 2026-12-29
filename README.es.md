# sin-audios

**Español** · [English](README.md)

> Si tú no tienes tiempo de escribir, yo no tengo tiempo de escuchar.

**sin-audios** es una aplicación experimental para Windows que nació de tanto
recibir audios por WhatsApp. Guárdalos en una carpeta, pega la ruta en la
aplicación y lee las transcripciones en lugar de escuchar cada audio de principio a fin.

Descarga los modelos una vez y podrás transcribir sin conexión. Tus audios
no salen de tu computadora y los archivos originales se quedan intactos.

## Cómo funciona

La aplicación revisa una carpeta a la vez, sin recorrer las subcarpetas.
Guarda cada transcripción en un archivo de texto dentro de la subcarpeta
`Transcripciones`. Por ejemplo, si el audio es `C:\Audios\viernes.opus`,
encontrarás el texto en `C:\Audios\Transcripciones\viernes.txt`.
Si ya existe un archivo con el nombre de alguna de las transcripciones,
la aplicación se detiene antes de iniciar el lote.

La aplicación usa Blood 0.0.24 y su biblioteca de interfaz gráfica nativa.
Hex 3.9.1 usa Silero VAD para detectar la voz y Parakeet TDT v3 para convertirla
en texto. Cada vez que abres la aplicación, esta verifica el tamaño y el hash
SHA-256 de ambos modelos.

La aplicación reconoce archivos `.opus`, `.ogg`, `.oga`, `.m4a`, `.mp3`, `.wav`,
`.flac`, `.caf`, `.aif`, `.aiff`, `.webm` y `.mka`.

## Requisitos

- Windows 10 u 11 de 64 bits (x64).
- Una carpeta local con permisos de escritura para la aplicación y unos 741 MB
  de espacio libre para los dos modelos.
- Conexión a internet para la descarga inicial o para reponer modelos que falten
  o estén dañados.

## Instalación

La versión de prueba actual requiere dos archivos de Hex 3.9.1. La versión
que los incluirá en un solo ejecutable sigue en desarrollo. Si quieres compilar
la aplicación o ejecutar las pruebas, consulta las [notas de desarrollo](docs/development.md)
en inglés.

1. Guarda `sin-audios.exe` en una carpeta donde tengas permisos de escritura.
   Coloca los dos archivos de Hex 3.9.1 para Windows en `engine\3.9.1`:

   ```text
   sin-audios.exe
   engine/
     3.9.1/
       hex.com
       hex.exe
   ```

2. Abre `sin-audios.exe` y autoriza la descarga de cada modelo cuando la
   aplicación te lo pida. Ambos se guardan en la carpeta `models`, junto al
   ejecutable.
3. Guarda los audios en una carpeta local. Pega la ruta en la aplicación,
   selecciona **Escanear**, revisa la cantidad de archivos y selecciona **Iniciar**.

Más información en [sin-audios.ozmah.dev](https://sin-audios.ozmah.dev) (próximamente).

## Créditos

La paleta de colores proviene del libro *Mindful Palettes, Volume 5 (201–250)*
de [Alex Cristache](https://x.com/AlexCristache).

## Licencia

El código fuente de sin-audios se distribuye bajo la [licencia MIT](LICENSE).
Hex y los modelos tienen sus propias licencias.
