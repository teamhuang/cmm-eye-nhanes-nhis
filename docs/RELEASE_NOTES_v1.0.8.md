# Release v1.0.8 — v9 submission archive

Release date: 2026-11-30 (UTC+08:00)

This release completes the reproducibility archive for the v9 manuscript, *Cardiometabolic Multimorbidity Composition and History of Cataract Surgery: A Cross-Sectional Analysis of Two Nationally Representative US Surveys*.

## Added

- Analysis and data-build scripts 34–46, completing the public script sequence 00–46.
- Aggregate result files `sr3_*` through `sr8_*`; no `sr7_*` output is claimed.
- Analysis plan Amendment F, dated 2026-11-30 and explicitly registered post hoc.
- v9 main manuscript, Supplementary Information (Tables S1–S9; Figures S1–S2), Cover Letter and STROBE checklist.
- Dated rerun logs and environment records in `logs/v9_rerun_20261130T025042/`.

## Reproducibility verification

The eight analysis/data-build scripts 34, 35, 36, 37, 39, 40, 42 and 46 were run in dependency order from 2026-11-30 02:50:50 to 02:51:25 (UTC+08:00). All returned exit status 0. Environment: R 4.3.3, survey 4.4.8, Python 3.10.5, pandas 2.2.2, pyreadstat 1.3.6.

Before rerunning, all affected files were backed up locally. All 14 regenerated data/result files, including three participant-level intermediate analytic files, were byte-for-byte identical to the pre-run versions. Participant-level files are not included in this public archive. See `logs/v9_rerun_20261130T025042/output_verification.log`.

## Documentation corrections

- Script 41 is identified as a historical manuscript-patch utility, not a statistical analysis.
- Supplementary Table S9 Panel B is explicitly labelled “Component-only mutually adjusted OR (without demographic covariates).”
- The manuscript describes the two surveys as triangulation rather than independent external validation.
- No DOI has been assigned to this GitHub Release.
