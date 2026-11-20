# Cardiometabolic multimorbidity composition and history of cataract surgery (NHANES 2005–2008; NHIS 2023)

Analysis code and result files for the manuscript:

> **Cardiometabolic Multimorbidity Composition and History of Cataract Surgery: A Cross-Sectional Analysis of Two Nationally Representative US Surveys**
> Jianhuang Huang, Jing Wang

This repository contains every script needed to build the analytic files, fit the models and regenerate the tables, figures and audit values reported in the paper. It does **not** contain individual-level survey data; those are freely available from CDC/NCHS (see below).

## Repository contents

```
scripts/   R and Python scripts (run order below)
outputs/   result CSVs (sr_*.csv, sr2_*.csv, v2*.csv) used for the manuscript
figures/   main and supplementary figures as 600 dpi PNG and vector PDF
docs/      analysis plans and amendments, STROBE checklist, supplementary audit
```

## Data (not included)

Download the public-use files from CDC/NCHS and place them under `data/raw/`:

- **NHANES 2005–2006 and 2007–2008** component files (DEMO, VIQ, OPXRET, CRP, DIQ, BPX, BMX, TCHOL, HDL, TRIGLY, SMQ, BPQ, WHQ):
  `https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/<year>/DataFiles/<FILE>.xpt`
  (e.g. `.../2005/DataFiles/BPQ_D.xpt`; the older `/nchs/nhanes/<cycle>/` path may return an HTML block page).
- **NHIS 2023 adult file**:
  `https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Datasets/NHIS/2023/adult23csv.zip`

## Environment

- R 4.3.3 with `survey` 4.4.8 and `splines`.
- Python 3.10 with `pandas`, `numpy`, `pyreadstat`, `matplotlib`.
- Random seeds: **20261029** (original mediation bootstrap, scripts 11/14); **20261110** (all v2/v2r/v2t analyses, including the 1,000-resample PSU bootstrap).
- The analysis was run on Windows. Because the project path contains non-ASCII characters, R wrote to an ASCII staging directory; each script defines `OUT` (output directory) and `RAW` (data directory) at the top. Set these two constants to your local paths before running.

## Run order (current manuscript)

```
01_build_dataset.py        -> NHANES analytic file
06_build_nhis.py           -> NHIS 2023 harmonised file (n = 17,613)
23_build_extended.py       -> extended NHANES/NHIS files with all components
24_audit_models.R          -> design diagnostics and audit models
26_manuscript_v2_numbers.R -> v2 numbers (sample stability, cells, Wald tests, ladder)
28_v2_reinforce_models.R   -> composition tests, within-count contrasts, bootstrap cells, CV
29_v2_reinforce_build.py   -> assembly of v2r result files
30_v2_std_cells_fix.R      -> g-computation correction for standardised cells (300 reps)
31_v2_oof_pooled_metrics.R -> pooled out-of-fold metrics and design-aware ΔAUC
32_v2_std_cells_boot1000.R -> 1,000-rep standardised cells/differences + stability
33_v2_dauc_boot1000.R      -> 1,000-rep ΔAUC + stability
```

Earlier scripts 01–21 document the original-submission and first re-analysis rounds and are retained for the audit trail.

## Script → manuscript item map

- Table 1: `18_final_consistency.R`, `26_manuscript_v2_numbers.R` (`v2m_table1.csv`)
- Table 2: `26_manuscript_v2_numbers.R` (`v2_q1_sample_stability.csv`, `v2_q2_wald_tests.csv`)
- Table 3: `28_v2_reinforce_models.R`, `29_v2_reinforce_build.py` (`v2r_cells.csv`, `v2r_ors.csv`)
- Table 4: `28_v2_reinforce_models.R` (`v2r_within_count_contrasts.csv`)
- Figure 1 (BJO version): `32_v2_std_cells_boot1000.R` (`v2t_std_cells_1000.csv`)
- Supplementary Table S6: `15_build_bpq_selfhtn.py`, `16_selfhtn_sensitivity.R`, `28_v2_reinforce_models.R`
- Supplementary Tables S8/S9: `32_v2_std_cells_boot1000.R`, `33_v2_dauc_boot1000.R`, `28_v2_reinforce_models.R`

## Notes on key definitions

- All models are survey-weighted (`survey::svyglm`, Taylor linearisation); weights are rescaled to mean 1.
- The primary cross-survey adjustment set is age spline, sex, education and smoking; race, income, insurance and eye examination are sensitivity rungs.
- CMM3 = diabetes + hypertension + obesity (harmonised across surveys); CMM4 adds dyslipidaemia in NHANES.
- Objective AMD uses worse-eye grading: any ARM = `OPDUARM >= 1`; late ARM = `OPDULARM = 1`.
- NHIS eye-outcome questions are asked only from age 45; the NHANES sample is aged >= 40.
- The endpoint is a **history of cataract surgery** (treated disease), not cataract incidence.

## Result files

`outputs/` contains the exact CSVs used for the manuscript (including `v2_q*.csv`, `v2m_*.csv`, `v2q_*.csv`, `v2r_*.csv`, `v2t_*.csv`). These allow every reported number to be checked without re-running the models. The 1,000-replicate bootstrap outputs include the exact 300-versus-1,000 interval-stability comparison (`v2t_boot_stability.csv`, `v2t_dauc_stability.csv`).

## Citation

If you use this code, please cite the manuscript and this repository:

> Huang J, Wang J. Cardiometabolic multimorbidity composition and history of cataract surgery: a cross-sectional analysis of two nationally representative US surveys. GitHub repository, version v1.0.7. https://github.com/teamhuang/cmm-eye-nhanes-nhis

A versioned archive DOI (Zenodo) will be added if required by the journal.

## Contact

Jianhuang Huang — teamhuang@sina.com
Jing Wang — 13273530801@163.com
