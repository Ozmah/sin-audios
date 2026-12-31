# Developing sin-audios

Use Blood 0.0.26 from the checkout root with `workspace.blood` and the checked-in
lockfile. The workspace has three members:

- `app/` (`sin_audios`): desktop, preview, models, transcription and TXT output.
  `app/core/` owns the pure batch state; `app/application/job.blood` decides which
  action comes next and `job_runner.blood` performs it.
- `bundle/` (`sin_audios.bundle`): the pinned asset inventory, resource reader,
  extraction and shared path, staging and integrity checks. No UI or PE writer.
- `pack/` (`sin_audios.pack`): build-only PE resource writer and readback driver.

Both executables depend directly on `bundle`, never on one another. Keep the
picker C source and UI grants in `app/package.blood` and the update APIs in
`pack/package.blood`: Blood links native sources per package, not per function.
CI inspects PE imports before packaging to catch regressions in either direction.

On Windows, invoke the pinned compiler directly when multiple versions are installed.
For upgrades, update the manifest pin, lockfile, CI archive digest and bundled notice
sizes and hashes together. Verify the compact `--list` format against the VM driver.

Unit tests sit beside their modules. Blood also selects transitive callers, so filter
by the full namespace **including the trailing dot** and inspect the list first:

```sh
blood --frozen test sin_audios.job -k 'sin_audios.job.' --list
blood --frozen test sin_audios.job -k 'sin_audios.job.' --engine vm
```

Keep `app/tests/integration/` out of VM runs. Host tests require separate authorization.
Check all three entry points for dead code:

```sh
blood --frozen lint --dead --entry sin_audios.main --entry sin_audios.pack.main --entry sin_audios.preview.main
```

## Temporary Windows folder adapter (Blood #214)

Blood 0.0.26 rejects the external `ui.desktop` C shim before linking on
Windows x64 (Visual Studio Clang 19.1.5, SDK 10.0.26100.0). `desktop_win.c`
includes `wchar.h`, which includes Clang's `intrin.h`. Blood's external C
check sees `__asm__` in the preprocessed headers and refuses the build.
See [upstream #214](https://github.com/anomalyco/blood/issues/214).
This is separate from Windows code integrity blocking an unsigned linker.
Do not edit the package cache or disable either protection.

The folder dialog is permanent; only the bridge is temporary. Never ask the
user to type or paste a path, even after an error. The Windows entry provides
`FolderPicker` to the window thread only. After `runner.next`, `pick_folder`
opens the modal Windows `IFileOpenDialog` through `app/platform/folder_picker_win.c`.
The bridge is compiled into the executable. It allows one filesystem folder,
keeps the working directory unchanged, and releases COM resources before
returning. No pointer is retained and no selected path is logged.

`app/desktop/folder_picker.blood` checks the reported length, terminator and
UTF-16. `runner.send` delivers the result to the normal reducer. Cancellation
or failure preserves the reviewed batch; failure allows another selection.
Only a valid drive path requests a scan. The worker checks the directory chain
and output targets, and only Start authorizes transcription.

Leaving `ui.desktop` in `deps` still triggered the external C check.
Keep it in `test_deps` only, with the adapter and memory-host contract test
in `app/desktop/native_picker_tests.blood`. The lockfile retains its pin
with `test_only: true`. Moving only the source or only the manifest entry
is not sufficient. Keep the lockfile in sync when changing dependency scope.

Both workspace entries linked locally with Blood 0.0.26, Visual Studio 2022
Build Tools x64 and SDK 10.0.26100.0. Static import inspection verifies linkage,
not packaging or runtime behavior. For local builds use
the Microsoft-signed `clang.exe` and `lld-link.exe` from the optional **C++
Clang tools for Windows** component. Check both signatures, set `BLOOD_CC`
to the absolute `VC\Tools\Llvm\x64\bin\clang.exe` path under that installation
and prepend its directory to the build process's `PATH` only. Keep the
checkout as the working directory and use a fresh Windows output directory.

After a fixed release passes an external Windows consumer build, move
`ui.desktop` back to `deps`, move `choose_folder` into a non-test file and restore
`ui.desktop.DesktopSys` and `ui.desktop.Host.Live` in `main`, and require
`ui.desktop.Host` in `desktop.run`. Swap `pick_folder` for `choose_folder`
without changing the reducer or the owner-thread dispatch. Retire the local
bridge, `FolderPicker` service, C source, symbol and bridge-only libraries
from the manifest. Keep the upstream contract test and exercise the same
selection, cancellation and retry cases against the replacement.

Windows smoke check: choose a local folder with spaces and non-ASCII characters,
check the list, then cancel **Change folder** and confirm the previous review
remains. Reopen the dialog in the other language and select an empty folder.
Neither cancelling nor selecting a folder should start transcription.

## Batch and output safety

The scanner assigns collision-safe output names before skipping existing TXT
files. `review_pending` keeps every basename in the display queue but passes
only missing destinations to `Job.new`. An unsafe target or inconsistent
review rejects the scan. A fully skipped scan clears the old job and cannot
start Hex. The writer still publishes without replacement: a later collision
stops the row. Rescanning builds a new review and requires a new Start.

The worker keeps the paths, target snapshots and transcripts. The UI receives
the display queue once, then one FIFO progress snapshot per step. Only an
advanced index retires a pending row. Existing outputs never contribute to the
progress denominator. Cancellation, retry and setup repair keep the current row;
a committed write with cleanup pending advances exactly once.

The Hex layer receives the same stop flag as the worker. `spawn_io` creates
a grouped, non-detached child with separate pipes. `wait_within` checks for
exit in 20 ms slices while Blood drains both streams under the command's
overall timeout. After exit, both streams must reach EOF; a read timeout
never counts as EOF. The layer parses only raw stdout, enforces the per-stream
128 MiB limit and aborts the job on every exit path. Cancellation before
publication leaves the row pending; cancellation is not a rollback of an
already committed output.

Windows smoke check: include an existing TXT, speech, silence and an unreadable
audio in a disposable folder. Verify the review and skipped count, stop during
a long recording, verify the Hex child tree exits, resume and compare the
result rows with the files. Create a TXT after review in a separate run and
verify it survives unchanged; **Scan folder again** must not start a job.

## Linux UI preview

`sin_audios.preview.main` is a separate development entry. It shares the production
window layout, drawing code and command reducer, but has no worker or access to
the real folder picker, audio, models, network or Hex. It is not a Windows integration test.
F1 resets to Home, F2 shows an empty folder, F3 shows five pending files and
one existing TXT, and F4 opens a simulated two-model download. Choosing a
folder simulates the same review without opening a real dialog or reading
the folder. Start, stop and resume drive
simulated progress; switching languages works throughout. Run the preview from
the trusted repository root: the UI host reads `./assets/fonts/` directly.

The native preview needs WSLg or a Linux desktop and the
[Blood 0.0.26 Linux UI dependencies](https://github.com/anomalyco/blood/blob/v0.0.26/pkg/ui/README.md).
External packages can reject development headers in user-specific prefixes
([upstream issue #5959](https://github.com/anomalyco/blood/issues/5959)).
On Ubuntu 26.04 with the system Clang 21 and wgpu-native 29 installed under
`/usr/local`, the preview runs on WSLg using Mesa's CPU Vulkan driver:

```sh
mkdir -p .blood
BLOOD_CC=/usr/bin/clang blood --frozen build sin_audios.preview.main -o "$PWD/.blood/sin-audios-preview"
VK_DRIVER_FILES=/usr/share/vulkan/icd.d/lvp_icd.json ./.blood/sin-audios-preview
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
and the checked-in fonts and licenses in `inputs/` under `SIN_AUDIOS_BUNDLE`,
beside that image.
`sin_audios.pack.main` is a separate Blood executable. It checks each input
against `bundle/bundle.blood` or `bundle/font_bundle.blood` before adding it
as `RT_RCDATA`. Keep license bytes unchanged, including original line endings.

Before opening the first window, the desktop entry verifies or restores the
four static TTFs and three SIL OFL 1.1 notices in `fonts/` beside the executable.
It only registers the private font set if all seven files pass verification.
Otherwise the UI uses system fallback without blocking engine or model checks.
The app never downloads fonts or installs them system-wide.

The checked-in [Google Fonts](https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:wght@500&family=Onest:wght@400;600&family=Sora:wght@600&display=swap)
files are unmodified. Keep a separate user face slot for each static weight.

| Use | Font | License |
| --- | --- | --- |
| Headings and wordmark | [Sora 600](https://fonts.gstatic.com/s/sora/v17/xMQOuFFYT72X5wkB_18qmnndmSeMmX-K.ttf) | [Sora OFL](../assets/fonts/Sora-OFL.txt) |
| Body and controls | [Onest 400](https://fonts.gstatic.com/s/onest/v11/gNMZW3F-SZuj7zOT0IfSjTS16cPh9R-Zsg.ttf), [600](https://fonts.gstatic.com/s/onest/v11/gNMZW3F-SZuj7zOT0IfSjTS16cPhKxiZsg.ttf) | [Onest OFL](../assets/fonts/Onest-OFL.txt) |
| Counters | [IBM Plex Mono 500](https://fonts.gstatic.com/s/ibmplexmono/v23/-F6qfjptAgt5VM-kVkqdyU8n3twJ8lc.ttf) | [IBM Plex Mono OFL](../assets/fonts/IBMPlexMono-OFL.txt) |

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
speech and the exact arguments and environment in `app/hex/hex_process.blood`.
Compare exit status, response validity, file IDs, timestamps and hashes. Never
print the response or use personal audio. This isolates Hex, not the GUI.

With a packaged build, put two synthetic speech files in a separate empty input
folder. Start once after model preparation. Both TXT files must be saved without
retrying. Only a post-run `ChangeTime` advance permits a fresh pinned SHA-256
check. The pre-launch check stays strict, and both verified stamps are refreshed
together before the next row.

## Blood 0.0.26 VM refusals

Four tests returned `host effects require native execution`. Keep them in the
normal selection and recheck them on upgrade. They are not passing tests.

- `sin_audios.desktop`: `the dialog requests one directory and distinguishes cancellation from failure` (uses `ui.desktop.Host.Memory`, not a real Windows dialog).
- `sin_audios.model_download`: `destination places pinned models only under models beside the executable`; `unsafe executable path forms never derive a destination`.
- `sin_audios.models`: `paths stay in models beside the executable and reject unsafe forms`.

The three model tests reference Windows path construction via `std.path.join_in`.
Blood [issue #3015](https://github.com/anomalyco/blood/issues/3015) describes a
possible cause, not a confirmed diagnosis. All eleven `sin_audios.engine` tests
ran successfully in the workspace VM, including the two previously refused tests.
