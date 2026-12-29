# sin-audios

[Español](README.es.md) · **English**

> If you don’t have time to type, I don’t have time to listen.

**sin-audios** is an experimental Windows app born out of one too many WhatsApp
voice notes. Save them to a folder, paste the folder path into the app, and
skim the transcripts instead of sitting through every recording.

Download the models once and you can transcribe offline. Your audio stays on
your computer, and the original files stay untouched.

## How it works

The app scans one folder at a time, without searching subfolders. It saves each
transcript as a plain text file in `Transcripciones` inside that folder.
For example, the transcript for `C:\Audios\viernes.opus` goes in
`C:\Audios\Transcripciones\viernes.txt`.
If a transcript would overwrite an existing file, the app stops before starting the batch.

The desktop app uses Blood 0.0.24 and its native UI toolkit. Hex 3.9.1 runs
Silero VAD to detect speech and Parakeet TDT v3 to turn it into text. At startup,
the app checks both models against their expected sizes and SHA-256 hashes.

The scanner recognizes `.opus`, `.ogg`, `.oga`, `.m4a`, `.mp3`, `.wav`, `.flac`,
`.caf`, `.aif`, `.aiff`, `.webm`, and `.mka`.

## Requirements

- Windows 10 or 11, x64.
- A writable local folder for the app and about 741 MB for the two models.
- Internet access for the initial download or to replace missing or damaged models.

## Installation

The current test build requires the two Hex 3.9.1 binaries alongside the app.
The single-file release is still in development. See the [development notes](docs/development.md)
for the toolchain and test instructions.

1. Put `sin-audios.exe` in a writable folder. Place the Windows binaries from
   Hex 3.9.1 in `engine\3.9.1` as shown below.

   ```text
   sin-audios.exe
   engine/
     3.9.1/
       hex.com
       hex.exe
   ```

2. Open `sin-audios.exe`. Approve each model download when prompted. The app
   saves both files in `models` next to the executable.
3. Save your voice notes to a local folder. Paste its path into the app,
   select **Scan**, review the file count, and select **Start**.

More information: [sin-audios.ozmah.dev](https://sin-audios.ozmah.dev) (coming soon).

## Credits

The color palette comes from [Alex Cristache](https://x.com/AlexCristache)’s
*Mindful Palettes, Volume 5 (201–250)*.

## License

[MIT](LICENSE) covers the sin-audios source code. Hex and the models have their own licenses.
