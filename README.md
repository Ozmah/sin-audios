# fu-waudios

## Development

Use Blood 0.0.24 with the checked-in lockfile. `src/core/` owns transcription and batch
state. `src/application/job.blood` decides which action comes next; `job_runner.blood`
performs it. Filesystem, Hex, model, platform and desktop adapters live in their own
directories under `src/`.

Unit tests sit beside their modules. Blood also selects transitive callers, so filter
by the full namespace **including the trailing dot** and inspect the list first:

```sh
blood --frozen test fu_waudios.job -k 'fu_waudios.job.' --list
blood --frozen test fu_waudios.job -k 'fu_waudios.job.' --engine vm
```

Keep `tests/integration/` out of VM runs. Host tests require separate authorization.

### Blood 0.0.24 VM refusals

The VM refused these tests with `host effects require native execution`. Keep them
in the normal selection and recheck them on upgrade. They are not passing tests.

- `fu_waudios.engine`: `derives root and engine paths from the executable path`; `verified engine accessors return copies of launcher and root`.
- `fu_waudios.model_download`: `destination places pinned models only under models beside the executable`; `unsafe executable path forms never derive a destination`.
- `fu_waudios.models`: `paths stay in models beside the executable and reject unsafe forms`.

All five reference Windows path construction via `std.path.join_in`. Blood
[issue #3015](https://github.com/anomalyco/blood/issues/3015) describes a possible
cause, not a confirmed diagnosis.

## Credits

The color palette for **fu-waudios** comes from [Alex Cristache](https://x.com/AlexCristache)’s book *Mindful Palettes, Volume 5 (201–250)*.

Thank you for your wonderful color palettes again!
