# Developing sin-audios

Use Blood 0.0.26 with the checked-in lockfile. `src/core/` owns transcription and batch
state. `src/application/job.blood` decides which action comes next; `job_runner.blood`
performs it. Filesystem, Hex, model, platform and desktop adapters live in their own
directories under `src/`.

On Windows, invoke the pinned compiler directly when multiple versions are installed.
For upgrades, update the manifest pin, lockfile, CI archive digest and bundled notice
sizes and hashes together. Verify the compact `--list` format against the VM driver.

Unit tests sit beside their modules. Blood also selects transitive callers, so filter
by the full namespace **including the trailing dot** and inspect the list first:

```sh
blood --frozen test sin_audios.job -k 'sin_audios.job.' --list
blood --frozen test sin_audios.job -k 'sin_audios.job.' --engine vm
```

Keep `tests/integration/` out of VM runs. Host tests require separate authorization.
Check both entry points for dead code:

```sh
blood --frozen lint --dead --entry sin_audios.main --entry sin_audios.pack.main
```

## Manual Windows x64 build

Once `.github/workflows/windows.yml` is on the default branch, open **Actions →
Windows x64 test build → Run workflow** and select a trusted revision. Pushing
commits does not start this workflow.

The disposable Windows runner verifies the SHA-256 of the [Blood 0.0.26 Windows
archive](https://github.com/anomalyco/blood/releases/tag/v0.0.26) before extraction.
Only the runner uses `blood pkg fetch` to populate its empty package cache. Any
change to `package.lock` stops the job. Check, lint, VM tests and build run frozen.

The VM driver compares each namespace's direct selection with the source declarations
before running it. Only the exact refusal below can leave a build successful with
incomplete coverage. Check the run summary for affected tests and the executable hash.

Download `sin-audios-windows-x64` from **Artifacts** within seven days. Extract
`sin-audios.exe` and compare its SHA-256 (not the ZIP's) with the summary.
CI runs only the packaging tool, not the desktop app or Hex. It does not
download models, sign binaries or publish a release.

### Portable build

`blood --frozen build sin_audios.main` alone produces an unpackaged image.
The workflow stages [Hex 3.9.1 for Windows x64](https://github.com/anomalyco/hex/releases/tag/v3.9.1)
and license files in `inputs/` under `SIN_AUDIOS_BUNDLE`, beside that image.
`sin_audios.pack.main` is a separate Blood executable. It checks each input
against `src/hex/bundle.blood` before adding it as `RT_RCDATA`. Keep license
bytes unchanged (including LF endings) or deliberately update the pins.

The packer maps the result as data and uses the desktop extractor in a clean
directory. CI compares the extracted files with the inputs, checks the GUI
subsystem and hashes the final image. Only `sin-audios.exe` is uploaded.
Packer exit codes: 1–3 invalid layout, 4 opening the image, 5 input validation
or resource update, 6 committing resources, 7–8 mapping or unmapping, 9 extraction.

Startup and explicit setup retries can repair files. Downloads and batches
only inspect Hex. Extraction uses exclusive sibling files, verifies size and
SHA-256 before and after publication, and never replaces an occupied name.
Damaged files move aside before publication; interruption can leave a backup
and an empty slot. Unsafe paths, links and `current-version` block setup.
Directory checks are snapshots, not locks: use a private, writable directory.

## First-launch regression on Windows

Test a fresh extraction, not just a new audio folder. On first execution Windows
can advance `ChangeTime` on both `hex.com` and `hex.exe` without changing their
file IDs, lengths, write times or bytes. A successful Hex response used to be
discarded by the post-run snapshot check. Deleting TXT files does not reset this.

For a local diagnosis without linking the app, use a private temporary copy of
the pinned engine and models, including the receipt and original model write
time. Verify all four hashes and run the Windows launcher twice with synthetic
speech and the exact arguments and environment in `src/hex/hex_process.blood`.
Compare exit status, response validity, file IDs, timestamps and hashes. Never
print the response or use personal audio. This isolates Hex, not the GUI.

With a packaged build, put two synthetic speech files in a separate empty input
folder. Start once after model preparation. Both TXT files must be saved without
retrying. Only a post-run `ChangeTime` advance permits a fresh pinned SHA-256
check. The pre-launch check stays strict, and both verified stamps are refreshed
together before the next row.

## Blood 0.0.26 VM refusals

The same five tests as in 0.0.24 returned `host effects require native execution`. Keep them
in the normal selection and recheck them on upgrade. They are not passing tests.

- `sin_audios.engine`: `derives root and engine paths from the executable path`; `verified engine accessors return copies of launcher and root`.
- `sin_audios.model_download`: `destination places pinned models only under models beside the executable`; `unsafe executable path forms never derive a destination`.
- `sin_audios.models`: `paths stay in models beside the executable and reject unsafe forms`.

All five reference Windows path construction via `std.path.join_in`. Blood
[issue #3015](https://github.com/anomalyco/blood/issues/3015) describes a possible
cause, not a confirmed diagnosis.
