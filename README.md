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
- A local folder only you can write to. Allow about 1.1 GB for the app, the
  extracted engine and both models.
- Internet access for the initial download or to replace missing or damaged models.

## Installation

1. Extract `sin-audios.exe` from the [test build ZIP](docs/development.md#manual-windows-x64-build)
   and open it in its own folder. No Hex installation is needed. The app
   extracts the engine and licenses to `engine\3.9.1` beside the executable.
2. Review the listed models and approve the download once. The app saves them in
   `models` next to the executable. You can reuse this folder from a previous build.
3. Save your voice notes to a local folder. Paste its path into the app,
   select **Scan**, review the file count, and select **Start**.

At startup the app checks the engine and restores missing or damaged files
offline. It keeps damaged files with a `.damaged` extension.

More information: [sin-audios.ozmah.dev](https://sin-audios.ozmah.dev) (coming soon).

## Credits

The color palette comes from [Alex Cristache](https://x.com/AlexCristache)’s
*Mindful Palettes, Volume 5 (201–250)*.

## License

[MIT](LICENSE) covers the sin-audios source code. Hex and the models have their own licenses.
