# Developing sin-audios

Use Blood 0.0.24 with the checked-in lockfile. `src/core/` owns transcription and batch
state. `src/application/job.blood` decides which action comes next; `job_runner.blood`
performs it. Filesystem, Hex, model, platform and desktop adapters live in their own
directories under `src/`.

Unit tests sit beside their modules. Blood also selects transitive callers, so filter
by the full namespace **including the trailing dot** and inspect the list first:

```sh
blood --frozen test sin_audios.job -k 'sin_audios.job.' --list
blood --frozen test sin_audios.job -k 'sin_audios.job.' --engine vm
```

Keep `tests/integration/` out of VM runs. Host tests require separate authorization.

## Manual Windows x64 build

Once `.github/workflows/windows.yml` is on the default branch, open **Actions →
Windows x64 test build → Run workflow** and select a trusted revision. Pushing
commits does not start this workflow.

The disposable Windows runner verifies the SHA-256 of the [Blood 0.0.24 Windows
archive](https://github.com/anomalyco/blood/releases/tag/v0.0.24) before extraction.
Only the runner uses `blood pkg fetch` to populate its empty package cache. Any
change to `package.lock` stops the job. Check, lint, VM tests and build run frozen.

The VM driver compares each namespace's direct selection with the source declarations
before running it. Only the exact refusal below can leave a build successful with
incomplete coverage. Check the run summary for affected tests and the executable hash.

Download `sin-audios-windows-x64` from **Artifacts** within seven days. Extract
`sin-audios.exe` and compare its SHA-256 (not the ZIP's) with the summary. Follow
the [test build setup](../README.md#installation) for Hex. CI does not run the
executable, bundle Hex or the models, sign binaries, or publish a release.

## Blood 0.0.24 VM refusals

The VM refused these tests with `host effects require native execution`. Keep them
in the normal selection and recheck them on upgrade. They are not passing tests.

- `sin_audios.engine`: `derives root and engine paths from the executable path`; `verified engine accessors return copies of launcher and root`.
- `sin_audios.model_download`: `destination places pinned models only under models beside the executable`; `unsafe executable path forms never derive a destination`.
- `sin_audios.models`: `paths stay in models beside the executable and reject unsafe forms`.

All five reference Windows path construction via `std.path.join_in`. Blood
[issue #3015](https://github.com/anomalyco/blood/issues/3015) describes a possible
cause, not a confirmed diagnosis.
