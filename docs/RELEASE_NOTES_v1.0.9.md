# Release v1.0.9 — final v9 submission package

Release date: 2026-11-30 (UTC+08:00)

This release preserves the completed analysis archive in v1.0.8 and adds the final, submission-ready v9 manuscript package. The v1.0.8 tag is unchanged.

## Submission files

- Main manuscript in Markdown, DOCX and PDF.
- Supplementary Information in Markdown, DOCX and PDF, containing Supplementary Figures S1–S2 and Tables S1–S9.
- Cover Letter and STROBE checklist.
- Main-text Figures 1–3 and Tables 1–5 at the end of the main manuscript.

## Figure reproducibility

- Added the rendering scripts for Figures 1–3 and Supplementary Figure S2.
- Added the Figure 2 rendering script and the corresponding 1,000-resample standardised-prevalence output.
- Updated Supplementary Figure S2 so its legend refers to Methods 4.4.
- Retained Supplementary Figure S1 from script `21_supp_figures.py`.

## Reporting corrections

- Restricted causal interpretation of the cross-sectional CRP decomposition and reported the actual calibration metrics.
- Corrected the diabetes-duration model denominators to n = 6,023 and 790 cataract-surgery events.
- Corrected the precommitted sample-stability criterion and identified the largest observed absolute change in log-OR as 0.071.
- Distinguished the count-level null finding for objective AMD from the exploratory self-reported AMD composition analysis.
- Renumbered references by first citation appearance and synchronised cross-references, the Cover Letter and STROBE checklist.
- Left suggested-reviewer placeholders for the authors to complete; no reviewer identities were inferred or fabricated.

## Execution dates

The underlying analysis rerun dates and environment records from v1.0.8 are unchanged. This release does not claim a new analysis run. The eight statistical/data-build scripts 34, 35, 36, 37, 39, 40, 42 and 46 were executed from 2026-11-30 02:50:50 to 02:51:25 (UTC+08:00), and all 14 regenerated data/result files were byte-identical to their pre-run versions. The manuscript-editing, figure-rendering and document-build work was performed later on 2026-11-30.

`SHA256SUMS_v1.0.9.txt` records checksums for the archived files. No DOI has been assigned to this GitHub Release.
