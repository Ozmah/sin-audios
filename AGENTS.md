# AGENTS.md

Operational guide for subagents implementing and testing sin-audios.

## Toolchain
- Implement and test only with installed Blood 0.0.26; do not use dev as reference for that version.
- Consult `share/blood/skill/SKILL.md` and local `std.sig`/`pkg.sig` signatures first.
- UI uses official blood.ui (package `ui`); no substitutes or scripts as implementation.
- Code and docs in English; UI strings EN/ES.
- WSL path: `/mnt/c/Users/strif/AppData/Local/Programs/Blood-0.0.26`; `blood` abbreviates `bin/blood.exe` there.

## Build and verification
- Keep sources in WSL; compile native Windows x64; `-o` is an approved absolute Windows path, never in WSL.
- Execute on Windows only with explicit authorization for the task.
- With `package.lock`, preserve it and use only verified frozen commands, using real entry values:
  - `blood --frozen check`
  - `blood --frozen lint --dead --entry <real-entry>`
  - `blood --frozen test sin_audios.job -k 'sin_audios.job.' --list`
  - `blood --frozen test sin_audios.job -k 'sin_audios.job.' --engine vm`
  - `blood --frozen build <real-entry> -o <absolute-windows-path>`
- Never invent the package name or entry point.
- On security alerts or blocks, permission denials, or launch errors (EIO), stop and report without retries, privilege elevation, or disabling protections.

## Test policy
- Run each unit namespace once with its matching `-k '<namespace>.'` filter. First use `--list` alone and verify all intended direct tests are selected and no integration tests are included. Then run with `--engine vm`. Never use file paths over WSL, generic all-tests invocations, or automatic engine selection.
- Only the exact VM refusal `host effects require native execution` is non-blocking for other namespaces. Record each affected test and the diagnostic, then continue. A refusal is **not a pass**. Never weaken, omit or relabel a test to make the suite green.
- Stop on failed assertions, other refusals, missing tests, unexpected exits or security events. A nonzero exit alone never identifies a VM refusal. Reconcile selected, passed, failed, skipped and refused counts per namespace.
- A development checkpoint requires passing `check` and `lint --dead`, zero failed or skipped unit tests and a complete accounting of any VM refusals. Report incomplete coverage explicitly. Revisit refusals on each toolchain upgrade.
- Keep host tests in `tests/integration/` under distinct namespaces. No automatic native fallback. Native tests (including Linux/WSL), guard, builds, binary execution and real-OS checks require specific prior authorization. The Zed LSP installation is not an approved test runner. Linux results cannot validate Windows integration.

## Product constraints
- Core audio processing is independent of UI, folders, and TXT files.
- Ship one portable `sin-audios.exe` containing the Hex 3.9.1 engine and CLI launcher, not the models.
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
