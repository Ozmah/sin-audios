# AGENTS.md

Operational guide for subagents implementing and testing fu-waudios.

## Toolchain
- Implement and test only with installed Blood 0.0.24; do not use dev as reference for that version.
- Consult `share/blood/skill/SKILL.md` and local `std.sig`/`pkg.sig` signatures first.
- UI uses official blood.ui (package `ui`); no substitutes or scripts as implementation.
- Code and docs in English; UI strings EN/ES.
- WSL path: `/mnt/c/Users/strif/AppData/Local/Programs/Blood`; `blood` abbreviates `bin/blood.exe` there.

## Build and verification
- Keep sources in WSL; compile native Windows x64; `-o` is an approved absolute Windows path, never in WSL.
- Execute on Windows only with explicit authorization for the task.
- With `package.lock`, preserve it and use only verified frozen commands, using real entry values:
  - `blood --frozen check`
  - `blood --frozen lint --dead --entry <real-entry>`
  - `blood --frozen test fu_waudios.transcription --engine vm` (core unit example)
  - `blood --frozen build <real-entry> -o <absolute-windows-path>`
- Never invent the package name or entry point.
- For unit tests, explicitly select the pertinent unit namespace on every invocation and run exclusively with `--engine vm`; never use a Windows file path over WSL, automatic engine selection, or a generic all-tests invocation.
- Verify selection without executing with `blood --frozen test fu_waudios.transcription --list` (listing example); never combine `--list` with `--engine`.
- Keep integration/host tests in separate files with namespaces distinct from unit ones and out of unit runs.
- If the VM rejects an effect, report and stop; fallback to native/auto is forbidden, and tests must not be weakened to pass.
- Native integration, guard, binary execution, and real-OS tests are outside the normal flow and require specific prior authorization.
- On security alerts or blocks, permission denials, or launch errors (EIO), stop and report without retries, privilege elevation, or disabling protections.

## Product constraints
- Core audio processing is independent of UI, folders, and TXT files.
- Ship one portable executable containing the Hex 3.9.1 engine and CLI launcher, not the models.
- Invoke Hex by absolute path with separate arguments and no shell.
- At every startup, check Parakeet v3 and Silero VAD in `models/` beside the executable, not cwd.
- Notify before downloading only missing/damaged models; verify pinned size and SHA-256; allow retry; block transcription until ready.
- Transcribe locally. Never log audio, transcribed text, or paths.
- Never modify originals.
- To replace existing TXT: require explicit consent and valid transcription, replace atomically without following links, ask the user to confirm again if the target appears or changes, and preserve the previous file on silence, error, or cancellation.

## Discipline
- Touch only assigned files. Stop and report blockers or decisions.
- Adversarial reviewers are read-only and must ground findings in evidence.
- Without authorization, do not change cwd, dependencies, permissions, network, Windows state, or commits.
- Clean only own temp files. Report checks run and omitted.
