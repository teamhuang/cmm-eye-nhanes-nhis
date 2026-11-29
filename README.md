# Diabetes is the predominant component of the three-condition cardiometabolic multimorbidity association with cataract-surgery history

Analysis code, aggregate results and submission documents for the manuscript by Jianhuang Huang and Jing Wang, based on NHANES 2005–2008 and NHIS 2023.

The repository contains the scripts used to build the analytic files, fit the models, generate the aggregate tables and render the figures. Individual-level survey data and participant-level analytic derivatives are not distributed; the source files are available from CDC/NCHS.

## Repository contents

```
scripts/   R and Python scripts 00–46 (analysis run order below)
outputs/   aggregate result CSVs (sr_*.csv, sr2_*.csv, sr3_*–sr8_*.csv, v2*.csv)
figures/   main and supplementary figures as PNG and vector PDF
docs/      v9 submission files, analysis plan with Amendments A–F and STROBE checklist
logs/      dated execution logs, session information and output-verification records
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
- Python 3.10.5 with `pandas` 2.2.2, `numpy` 1.26.4, `pyreadstat` 1.3.6 and `matplotlib` 3.8.4.
- Random seeds: **20261029** (CRP decomposition bootstrap, scripts 11/14); **20261110** (v2/v2r/v2t analyses, including the 1,000-resample PSU bootstrap and cross-validation).
- R scripts define `OUT` near the top; some include a fallback to `analysis/output`. Set `OUT` to the local output directory before running elsewhere. Python scripts locate the project or figure directory relative to the script path.
- The v9 rerun used the versions above and is archived in `logs/v9_rerun_20261130T025042/`. All 14 regenerated data/result files were byte-identical to their pre-run versions. The recorded execution interval was 2026-11-30 02:50:50 to 02:51:25 (UTC+08:00).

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
34_v3_diq_build.py         -> DIQ/A1C/duration analytic additions
35_v3_extra_models.R       -> sr3 diabetes-definition and duration analyses
37_v4_bp_merge.py         -> merge BPX readings for the blood-pressure sensitivity analysis
36_v4_checks.R            -> sr4 contrasts, duration trend, IPW and BP sensitivity analyses
39_v5_joint_bp_build.py   -> merge BPQ items for joint-definition analyses
40_v5_models.R            -> sr5 routine-reading and joint-definition analyses
42_v6_joint_contrasts.R    -> sr6 direct contrasts under joint definitions
46_v8_crude_or.R          -> sr8 crude versus adjusted estimates (Table S9)
```

Scripts 00–33 retain the original-submission and earlier review rounds. Scripts 38, 41, 43 and 44 are historical exact-string manuscript-patch utilities; script 45 is a historical v7 cross-reference checker. They do not fit statistical models and were not rerun against v9. The eight statistical/data-build scripts 34, 35, 36, 37, 39, 40, 42 and 46 were rerun successfully on 2026-11-30.

## Script → manuscript item map

- Table 1: `18_final_consistency.R`, `26_manuscript_v2_numbers.R` (`v2m_table1.csv`)
- Table 2: `26_manuscript_v2_numbers.R` (`v2_q1_sample_stability.csv`, `v2_q2_wald_tests.csv`)
- Table 3: `28_v2_reinforce_models.R`, `29_v2_reinforce_build.py` (`v2r_cells.csv`, `v2r_ors.csv`)
- Table 4: `28_v2_reinforce_models.R` (`v2r_within_count_contrasts.csv`)
- Table 5: `26_manuscript_v2_numbers.R` (hypertension-definition ladder outputs)
- Figure 1: `figures/make_v3_figures.py`
- Figure 2: `32_v2_std_cells_boot1000.R` (`v2t_std_cells_1000.csv`) and `figures/make_standardised_prevalence.py`
- Figure 3: `figures/make_v3_figures.py`
- Supplementary Figure S1: `21_supp_figures.py`
- Supplementary Figure S2: `figures/make_v5_DAG.py`
- Supplementary Table S1: `28_v2_reinforce_models.R`, `31_v2_oof_pooled_metrics.R`, `33_v2_dauc_boot1000.R` (`v2r_cv_paired.csv`, `v2q_pooled_metrics.csv`, `v2t_dauc_1000.csv`)
- Supplementary Table S2: `32_v2_std_cells_boot1000.R` (`v2t_std_cells_1000.csv`, `v2t_std_diffs_1000.csv`)
- Supplementary Table S3: `28_v2_reinforce_models.R`, `29_v2_reinforce_build.py` (`v2r_wald.csv`, `v2r_within_count_contrasts.csv`)
- Supplementary Table S4: `26_manuscript_v2_numbers.R` (`v2_q3_ses_access_ladder.csv`, `v2_q1_sample_stability.csv`, `v2m_age_strata.csv`)
- Supplementary Table S5: `34_v3_diq_build.py`, `35_v3_extra_models.R` (`sr3_diabetes_definition_ladder.csv`, `sr3_duration_analysis.csv`)
- Supplementary Table S6: `36_v4_checks.R`, `42_v6_joint_contrasts.R` (`sr4_component_contrasts.csv`, `sr6_joint_contrasts.csv`)
- Supplementary Table S7: `36_v4_checks.R`, `37_v4_bp_merge.py`, `39_v5_joint_bp_build.py`, `40_v5_models.R` (`sr4_ipw_*.csv`, `sr4_bp_audit.csv`, `sr5_*.csv`)
- Supplementary Table S8: anchor scripts 09–24 (`sr_*`, `sr2_*`, `v2_q5_objective_amd_enlarged.csv`)
- Supplementary Table S9: `46_v8_crude_or.R` (`sr8_crude_adjusted.csv`)

## Notes on key definitions

- All inferential models are survey-weighted (`survey::svyglm`, Taylor linearisation); weights are rescaled to mean 1.
- The primary cross-survey adjustment set is age spline, sex, education and smoking; race, income, insurance and eye examination are sensitivity rungs.
- CMM3 = diabetes + hypertension + obesity; CMM4 adds dyslipidaemia in NHANES.
- Objective AMD uses worse-eye grading: any ARM = `OPDUARM >= 1`; late ARM = `OPDULARM = 1`.
- NHIS eye-outcome questions are asked only from age 45; the NHANES sample is aged ≥ 40.
- The endpoint is a **history of cataract surgery** (treated disease), not cataract incidence.
- The full-sample diabetes-duration model excludes eight diabetics with missing duration (n = 6,023; 790 events).

## Result files

`outputs/` contains the aggregate CSVs used for the manuscript, including `v2_q*.csv`, `v2m_*.csv`, `v2q_*.csv`, `v2r_*.csv`, `v2t_*.csv` and `sr3_*`–`sr8_*.csv`. These allow reported numbers to be checked without rerunning the models. The 1,000-replicate bootstrap outputs include the 300-versus-1,000 interval-stability comparison (`v2t_boot_stability.csv`, `v2t_dauc_stability.csv`).

## Citation

If you use this code, please cite the manuscript and this repository:

> Huang J, Wang J. Diabetes is the predominant component of the three-condition cardiometabolic multimorbidity association with cataract-surgery history: a direct test of the equal-per-condition assumption in two US national surveys. GitHub repository, version v1.0.9. https://github.com/teamhuang/cmm-eye-nhanes-nhis

## Contact

Jianhuang Huang — teamhuang@sina.com
Jing Wang — 13273530801@163.com
