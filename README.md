# sin-audios

[Español](README.es.md) · **English**

> If you don’t have time to type, I don’t have time to listen.

**sin-audios** is an experimental Windows app born out of one too many WhatsApp
voice notes. Save them to a folder, choose it in the app, and
skim the transcripts instead of sitting through every recording.

Download the models once and you can transcribe offline. Your audio stays on
your computer, and the original files stay untouched.

## How it works

The app scans one folder at a time, without searching subfolders. It saves each
transcript as a plain text file in `Transcripciones` inside that folder.
For example, the transcript for `C:\Audios\viernes.opus` goes in
`C:\Audios\Transcripciones\viernes.txt`.
If an audio file already has a TXT, the app marks it **TXT exists** and skips
it without changing the file. If all outputs exist, transcription stays off.
If a TXT appears after review, the app stops rather than overwriting it.
Scan the folder again to refresh the list.

The desktop app uses Blood 0.0.26 and its native UI toolkit. Hex 3.9.1 runs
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
   It also unpacks its fonts and their licenses to `fonts` without installing
   them in Windows.
2. Review the listed models and approve the download once. The app saves them in
   `models` next to the executable. You can reuse this folder from a previous build.
3. Save your voice notes to a local folder. Select **Choose folder** and pick it
   in the Windows dialog. The app scans the folder automatically. Review the
   audio files and output names, then select **Start** to transcribe only the
   pending files.
4. You can **Stop** and **Resume** a batch while the app stays open. The list
   shows saved transcripts, files with no speech and unreadable audio. The
   last two do not produce a TXT.

At startup the app checks the engine and restores missing or damaged files
offline. It keeps damaged files with a `.damaged` extension.

More information: [sin-audios.ozmah.dev](https://sin-audios.ozmah.dev) (coming soon).

## Credits

The color palette comes from [Alex Cristache](https://x.com/AlexCristache)’s
*Mindful Palettes, Volume 5 (201–250)*.

## License

[MIT](LICENSE) covers the sin-audios source code. Hex and the models have their own licenses.
