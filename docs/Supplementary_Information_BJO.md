# Supplementary Information

**Cardiometabolic Multimorbidity Composition and History of Cataract Surgery: A Cross-Sectional Analysis of Two Nationally Representative US Surveys**

Jianhuang Huang, Jing Wang

This supplement contains the analysis-plan provenance, expanded methods, secondary results and Tables S1–S9. All numbers are derived from the frozen analysis record at https://github.com/teamhuang/cmm-eye-nhanes-nhis (release v1.0.7).

---

## Supplementary Methods

### M1. Analysis-plan provenance

The study is reported under a three-tier provenance scheme.

*Tier 1 (prespecified).* A written analysis plan dated 28 October 2026, fixed before any model was fitted, specified the NHANES four-condition exposure (CMM4, including dyslipidaemia), Holm correction across the two original outcomes (family 1), the CRP decomposition and prespecified sensitivities.

*Tier 2 (extension).* The cross-survey three-condition (CMM3) comparison and its four-test Holm family were defined when NHIS 2023 was added after that plan.

*Tier 3 (post hoc exploratory).* A design audit of the original submission identified denominator and variable-labelling errors. A re-analysis plan was frozen on 10 November 2026, before the reinforcement models were run, and added the sample-stability analysis, the composition-versus-count framework, the incremental-value analysis, the SES/access ladder, the selection and harmonisation analyses, and the re-derivation of all descriptive numbers on S2. The composition tests with design-corrected F statistics, within-count contrasts, PSU-bootstrap intervals, the cataract-only robustness sample, the hypertension-definition ladder, the NHIS composite outcome and the in-fold-basis cross-validation were appended as dated Amendment C after those runs. The 1,000-resample bootstrap (Amendments E) was appended after the Q1 revision runs. The append order is disclosed; no confirmatory weight is placed on any single exploratory P value.

### M2. Sample definitions and flow

Of 7,081 NHANES participants aged ≥ 40 years who were interviewed, 6,797 completed the MEC examination (2,934 in 2005–2006; 3,863 in 2007–2008); 284 were interview-only. After requiring a valid cataract-surgery response (6,790), a valid self-reported AMD response (6,728), recorded education (6,718) and valid ever-smoking (6,714), completion of the three CMM3 components gave the main association sample S2 (n = 6,031; 791 cataract-surgery events; 227 self-reported AMD events). Dropping only the AMD requirement gave S2c (n = 6,076; 805 events). The original-submission complete-case sample S0 (n = 5,366) additionally required CMM4 lipids, CRP and income-to-poverty ratio; S1 (n = 5,766) required CMM4 lipids.

Completeness was not at random. Compared with 766 examined non-completers, S2 completers were younger (mean 59.8 vs 65.5 years) and less often had diabetes (15.9% vs 21.2%), hypertension (26.1% vs 37.1%), obesity (37.5% vs 40.0%), cataract-surgery history (13.1% vs 26.1%) and self-reported AMD (3.8% vs 6.5%) (unweighted).

### M3. Model specification and constraint tests

All inferential models were survey-weighted logistic regressions fitted with `svydesign(id, strata, weights, nest = TRUE)`: NHANES PSUs/strata (SDMVPSU/SDMVSTRA) with MEC examination weights, and NHIS PSUs/strata (PPSU/PSTRAT) with the 2023 full-sample adult weight. Weights were normalised to mean 1 within each analytic sample; constant scaling leaves odds ratios, standardised prevalences and linearised variances unchanged.

Four model families were fitted on identical samples: base (age spline with 4 df, sex, education, ever-smoking), count (CMM3), main-effects (diabetes + hypertension + obesity) and saturated (seven combination indicators). Design degrees of freedom were 31 (NHANES: 62 PSUs − 31 strata) and 607 (NHIS: 659 PSUs − 52 strata). Residual degrees of freedom subtract the 11 parameters of the main-effects model (20 and 596).

For a linear hypothesis Cβ = 0 with q constraints, the design-based statistic is χ² = (Cβ̂)′[C V̂(β̂)C′]⁻¹(Cβ̂); F = χ²/q with denominator df equal to the design residual df, following the `survey::regTermTest` convention. Three hypotheses were tested: (i) equal per-condition association (β_D = β_H = β_O; q = 2); (ii) additivity (three two-way and one three-way interaction terms jointly zero; q = 4); (iii) count structure (saturated coefficients proportional to 1, 2, 3 conditions; q = 6).

### M4. Standardised prevalences and the g-computation correction

For composition x, every participant's pattern was set to x and predictions from the saturated model were averaged over the weighted sample distribution: plogis(ηᵢ − τ_own(own cell) + τ_x), with τ_none = 0 (R treatment coding folds the reference level into the intercept). An earlier implementation mishandled the reference-cell term; the error was identified during internal review, and all standardised cells and within-count differences were re-derived with script `30_v2_std_cells_fix.R`. Superseded values are retracted and the root-cause evidence is archived.

Percentile intervals used 1,000 PSU-within-strata bootstrap resamples with multiplicity weights, all records retained and seed 20261110. No replicate failed in any panel. Because the seed and per-iteration draws were unchanged, the first 300 replicates of the 1,000-replicate run reproduce the archived 300-replicate intervals exactly (maximum absolute difference 0 for the 42 standardised quantities and 2.0 × 10⁻¹⁶ for the 16 ΔAUC quantities). Interval widths agreed within sampling noise (ratios 0.947–1.138 and 0.956–1.062), and all 58 quantities agreed on whether the interval excluded zero.

### M5. Incremental prediction

Ten-fold cross-validation used folds drawn once per sample (seed 20261110), identical across models. The age-spline basis was recomputed from training folds only in the primary specification (D2); a fixed-basis variant (D1) was retained as a sensitivity. Out-of-fold predictions were pooled across folds and summarised by design-weighted AUC and Brier score, with calibration slope and intercept from a survey-weighted logistic regression of the outcome on the logit of the pooled prediction. ΔAUC intervals came from 1,000 PSU-within-strata multiplicity-weight resamples applied to the fixed predictions; this propagates the survey design but not the folds' refitting. The models are not proposed as deployment predictors and no external validation was performed.

### M6. Sensitivity analyses

(a) Inverse-probability-of-completion weighting on the full examined base, with a completion model using age, sex, race and cycle, trimmed at the 99th percentile. (b) Unweighted completer-versus-excluded contrasts. (c) The hypertension-definition ladder and a fully self-reported exposure on one identical sample. (d) Objective-AMD models with the no-subsample-weight caveat. (e) The NHIS composite outcome through the identical model families and F tests. (f) SES/access rungs adding race/ethnicity, income, insurance and eye examination.

---

## Supplementary Results

### R1. Sample stability and dose–response

The count association was stable across nested NHANES samples (Table S2): OR 1.21 (1.04–1.40) in S0, 1.18 (1.03–1.36) in S1 and 1.19 (1.04–1.36) in S2, with |Δ log-OR| ≤ 0.071 and overlapping intervals.

Per-level odds ratios versus CMM3 = 0 followed the count closely for cataract: NHANES 1.07 (0.86–1.33), 1.38 (1.00–1.90) and 1.97 (1.08–3.61) at counts 1/2/3 (linear-trend OR 1.19; departure from linearity P = 0.18); NHIS 1.15 (1.01–1.29), 1.62 (1.40–1.86) and 2.66 (2.16–3.27) (trend OR 1.35; departure P = 0.0017). For self-reported AMD, trends were weakly positive in NHIS (1.23, 1.12–1.35; departure P = 0.79) and null in NHANES (1.13, 0.93–1.37; departure P = 0.43).

### R2. Incremental prediction

Pooled out-of-fold AUC was 0.884/0.884/0.886/0.885 (base/count/components/saturated) for NHANES cataract and 0.864/0.868/0.869/0.869 for NHIS cataract; AMD values were 0.796/0.794/0.793/0.793 and 0.769/0.773/0.772/0.771. Calibration slopes were 0.98–1.00 (cataract) and 0.90–0.98 (AMD), with intercepts −0.00 to −0.03 and −0.07 to −0.29. Model choice moved slopes by ≤ 0.03 and intercepts by ≤ 0.09 (Table S4).

The prediction results support one narrow statement: relative to a demographic base, the count added at most 0.004 AUC in NHIS (design-aware CI 0.0026–0.0054) and approximately 0.000 in NHANES; the free composition added 0.001–0.002 beyond the count, with a design-aware interval excluding zero only in NHIS. The fixed-basis sensitivity changed fold-mean ΔAUC by < 10⁻⁴ (Table S3).

### R3. SES and access ladder

Estimates were stable or marginally stronger under each SES rung in both surveys and lost approximately 2–4% only after the eye-examination rung in NHIS (1.336, 1.260–1.416). The cross-survey gap persisted at every shared rung (Table S5).

### R4. Prespecified CMM4 and CRP decomposition (original-submission anchor)

On S0 (n = 5,366), CMM4 gave OR 1.12 (0.99–1.26; raw P = 0.073; Holm-adjusted P = 0.12) for cataract-surgery history and OR 1.15 (0.99–1.32; raw P = 0.061; Holm-adjusted P = 0.12) for self-reported AMD. The CRP decomposition was null: the CMM4–cataract total log-OR of 0.108 split into a direct component of 0.097 and an indirect component of 0.011 (95% CI −0.011 to 0.032); the AMD indirect component was −0.020 (−0.053 to 0.009). The a-path was 0.525 (0.468–0.585) log₂-CRP per condition. These anchors do not enter the composition inference.

### R5. Objective AMD

Grading was available for 5,276 examined participants with complete CMM3 data; requiring valid education and smoking data left 5,273 (401 any-ARM events; 48 late-ARM events). CMM3 was unrelated to graded disease (any-ARM OR 1.02, 0.85–1.24; late ARM OR 0.89, 0.59–1.35). Gradability was non-random: non-gradable participants were older (61.1 vs 56.1 years), more often diabetic (20.4% vs 10.5%) and more often had cataract-surgery history (20.9% vs 8.8%).

---

## Supplementary Tables

**Table S1. Survey design and degrees of freedom.**

| Cohort | n | Strata | PSUs | Design df | Residual df (11-parameter model) |
|---|---|---|---|---|---|
| NHANES 2005–2008 (S2) | 6,031 | 31 | 62 | 31 | 20 |
| NHIS 2023 | 17,613 | 52 | 659 | 607 | 596 |

Design df = PSUs − strata. Residual df = design df − number of model parameters.

**Table S2. Sample-definition stability of the CMM3–cataract association (NHANES).**

| Sample | Additional requirements | n (events) | OR (95% CI) | Δ log-OR vs S0 |
|---|---|---|---|---|
| S0 | CMM4 lipids + CRP + income | 5,366 (698) | 1.21 (1.04–1.40) | reference |
| S1 | CMM4 lipids | 5,766 (753) | 1.18 (1.03–1.36) | −0.02 |
| S2 | CMM3 components only | 6,031 (791) | 1.19 (1.04–1.36) | −0.015 |

All samples require examined status, valid outcomes and complete core covariates. The prespecified stability criterion (|Δ log-OR| ≤ 0.071 with overlapping intervals) was met.

**Table S3. Cross-validated ΔAUC: in-fold versus fixed age-spline basis (fold means, 95% t-intervals).**

| Cohort / outcome | Comparison | In-fold basis | Fixed basis |
|---|---|---|---|
| NHANES cataract | count − base | +0.0004 (−0.0017 to +0.0026) | +0.0004 (−0.0017 to +0.0026) |
| NHANES cataract | components − count | +0.0012 (−0.0017 to +0.0042) | +0.0012 (−0.0017 to +0.0042) |
| NHIS cataract | count − base | +0.0037 (+0.0020 to +0.0054) | +0.0037 (+0.0020 to +0.0054) |
| NHIS cataract | components − count | +0.0014 (+0.0006 to +0.0021) | +0.0014 (+0.0006 to +0.0021) |

Differences between basis variants were < 10⁻⁴ in every comparison; the sign pattern was unchanged.

**Table S4. Pooled out-of-fold discrimination and calibration.**

| Cohort / outcome | Model | Weighted AUC | Weighted Brier | Calibration slope | Calibration intercept |
|---|---|---|---|---|---|
| NHANES cataract | Base | 0.884 | 0.0633 | 0.99 | −0.01 |
| NHANES cataract | Count | 0.884 | 0.0632 | 0.99 | −0.02 |
| NHANES cataract | Components | 0.886 | 0.0625 | 1.00 | −0.02 |
| NHANES cataract | Saturated | 0.885 | 0.0628 | 1.00 | −0.03 |
| NHIS cataract | Base | 0.864 | 0.1051 | 0.98 | −0.00 |
| NHIS cataract | Count | 0.868 | 0.1041 | 0.99 | −0.01 |
| NHIS cataract | Components | 0.869 | 0.1039 | 0.99 | −0.02 |
| NHIS cataract | Saturated | 0.869 | 0.1039 | 1.00 | −0.02 |
| NHANES AMD | Base | 0.796 | 0.0286 | 0.92 | −0.21 |
| NHANES AMD | Count | 0.794 | 0.0286 | 0.92 | −0.23 |
| NHANES AMD | Components | 0.793 | 0.0286 | 0.91 | −0.26 |
| NHANES AMD | Saturated | 0.793 | 0.0287 | 0.90 | −0.29 |
| NHIS AMD | Base | 0.769 | 0.0307 | 0.98 | −0.07 |
| NHIS AMD | Count | 0.773 | 0.0307 | 0.97 | −0.09 |
| NHIS AMD | Components | 0.772 | 0.0307 | 0.96 | −0.10 |
| NHIS AMD | Saturated | 0.771 | 0.0307 | 0.95 | −0.11 |

AUC, area under the receiver-operating-characteristic curve; AMD, age-related macular degeneration.

**Table S5. SES and access ladder (CMM3; available-case).**

| Rung | NHANES cataract | NHANES AMD | NHIS cataract | NHIS AMD |
|---|---|---|---|---|
| M2 primary | 1.19 (1.04–1.36) (n = 6,031) | 1.13 (0.93–1.37) | 1.35 (1.27–1.43) (n = 17,613) | 1.23 (1.12–1.35) |
| M4 + race/ethnicity | 1.21 (1.06–1.39) | 1.14 (0.94–1.39) | 1.37 (1.29–1.45) | 1.26 (1.14–1.38) |
| M5 + poverty ratio (≤ 5) | 1.22 (1.05–1.42) (n = 5,599) | 1.05 (0.84–1.32) | 1.37 (1.29–1.45) | 1.25 (1.13–1.37) |
| M6 + any insurance | 1.22 (1.05–1.42) (n = 5,596) | 1.05 (0.84–1.32) | 1.37 (1.29–1.45) (n = 17,591) | 1.24 (1.13–1.37) |
| M7 + eye examination | — | — | 1.34 (1.26–1.42) (n = 17,576) | 1.21 (1.10–1.33) |

At M5/M6 the NHANES AMD models retain 206 of 227 AMD events. The uncapped NHIS poverty-ratio sensitivity gave 1.37 (1.30–1.46) for cataract and 1.24 (1.13–1.37) for AMD.

**Table S6. Hypertension-definition ladder on one identical NHANES sample.**

| Hypertension definition | n (events) | Hypertension %, unweighted / weighted | OR (95% CI) | P |
|---|---|---|---|---|
| Measured blood pressure (primary) | 6,023 (789) | 26.1 / 22.1 | 1.19 (1.04–1.36) | 0.015 |
| Self-told (BPQ020) | 6,023 (789) | 45.6 / 41.1 | 1.24 (1.07–1.43) | 0.007 |
| Treat-aware (measured ∪ told ∪ medication) | 6,023 (789) | 55.1 / 49.3 | 1.23 (1.06–1.43) | 0.009 |
| Fully self-reported CMM3 | 5,844 (770) | — | 1.27 (1.10–1.48) | 0.003 |

The age ≥ 45 restriction for NHIS comparability gave 1.18 (1.03–1.36; n = 5,235).

**Table S7. NHIS 2023 surgery and diagnosis items in the analytic sample.**

| | Diagnosis yes | Diagnosis no | Diagnosis not asked | Total |
|---|---|---|---|---|
| Surgery yes | 0 | 0 | 4,059 | 4,059 |
| Surgery no | 2,054 | 11,481 | 19 | 13,554 |
| Total | 2,054 | 11,481 | 4,078 | 17,613 |

The diagnosis item is skipped when surgery is reported, so surgery and diagnosis-only events are disjoint. The composite comprises 6,113 events (4,059 + 2,054).

---

## Supplementary Tables S8 and S9

## Supplementary Table S8a. Standardised (g-computed) prevalence by composition, 1,000-resample intervals

| Cohort / outcome | Combination | n | Events | Standardised prevalence, % | Bootstrap SD, pp | 95% CI |
|---|---|---|---|---|---|---|
| NHANES S2, cataract surgery | none | 2,562 | 281 | 9.29 | 0.39 | 8.54–10.05 |
| NHANES S2, cataract surgery | D | 256 | 68 | 16.05 | 1.69 | 12.95–19.46 |
| NHANES S2, cataract surgery | H | 784 | 150 | 9.29 | 0.73 | 7.89–10.66 |
| NHANES S2, cataract surgery | O | 1,262 | 92 | 8.46 | 0.63 | 7.25–9.69 |
| NHANES S2, cataract surgery | DH | 167 | 46 | 13.43 | 1.62 | 10.49–16.72 |
| NHANES S2, cataract surgery | DO | 376 | 63 | 14.12 | 1.06 | 11.86–16.12 |
| NHANES S2, cataract surgery | HO | 465 | 57 | 8.52 | 0.70 | 7.19–9.92 |
| NHANES S2, cataract surgery | DHO | 159 | 34 | 14.11 | 1.68 | 11.10–17.44 |
| NHIS 2023, cataract surgery | none | 6,028 | 987 | 16.08 | 0.50 | 15.12–17.06 |
| NHIS 2023, cataract surgery | D | 331 | 104 | 20.86 | 1.96 | 17.08–24.86 |
| NHIS 2023, cataract surgery | H | 4,272 | 1,307 | 17.61 | 0.48 | 16.68–18.55 |
| NHIS 2023, cataract surgery | O | 1,869 | 203 | 15.76 | 0.88 | 13.92–17.50 |
| NHIS 2023, cataract surgery | DH | 1,017 | 422 | 25.09 | 1.15 | 22.91–27.48 |
| NHIS 2023, cataract surgery | DO | 257 | 58 | 21.51 | 2.42 | 16.76–26.26 |
| NHIS 2023, cataract surgery | HO | 2,643 | 588 | 18.98 | 0.66 | 17.65–20.21 |
| NHIS 2023, cataract surgery | DHO | 1,196 | 390 | 27.04 | 1.16 | 24.69–29.26 |
| NHIS 2023, cataract composite | none | 6,028 | 1,555 | 24.70 | 0.56 | 23.58–25.82 |
| NHIS 2023, cataract composite | D | 331 | 149 | 32.80 | 2.32 | 28.30–37.30 |
| NHIS 2023, cataract composite | H | 4,272 | 1,858 | 27.33 | 0.61 | 26.14–28.55 |
| NHIS 2023, cataract composite | O | 1,869 | 374 | 26.39 | 0.95 | 24.63–28.27 |
| NHIS 2023, cataract composite | DH | 1,017 | 589 | 38.19 | 1.33 | 35.73–40.98 |
| NHIS 2023, cataract composite | DO | 257 | 97 | 35.74 | 2.80 | 30.35–40.79 |
| NHIS 2023, cataract composite | HO | 2,643 | 904 | 29.61 | 0.79 | 28.05–31.07 |
| NHIS 2023, cataract composite | DHO | 1,196 | 587 | 40.28 | 1.22 | 37.96–42.80 |

## Supplementary Table S8b. Within-count absolute differences in standardised prevalence (percentage points)

| Cohort / outcome | Contrast | Count | Difference, pp | Bootstrap SD, pp | 95% CI |
|---|---|---|---|---|---|
| NHANES S2, cataract surgery | D vs H | 1 | +6.76 | 1.71 | +3.52 to +10.10 |
| NHANES S2, cataract surgery | D vs O | 1 | +7.59 | 1.67 | +4.34 to +10.68 |
| NHANES S2, cataract surgery | H vs O | 1 | +0.83 | 0.99 | -1.11 to +2.75 |
| NHANES S2, cataract surgery | DH vs DO | 2 | -0.68 | 1.79 | -3.73 to +3.00 |
| NHANES S2, cataract surgery | DH vs HO | 2 | +4.91 | 1.51 | +2.15 to +7.99 |
| NHANES S2, cataract surgery | DO vs HO | 2 | +5.59 | 1.18 | +3.23 to +7.78 |
| NHIS 2023, cataract surgery | D vs H | 1 | +3.24 | 2.02 | -0.70 to +7.46 |
| NHIS 2023, cataract surgery | D vs O | 1 | +5.09 | 2.18 | +0.95 to +9.42 |
| NHIS 2023, cataract surgery | H vs O | 1 | +1.85 | 1.02 | -0.12 to +3.94 |
| NHIS 2023, cataract surgery | DH vs DO | 2 | +3.58 | 2.62 | -1.33 to +8.94 |
| NHIS 2023, cataract surgery | DH vs HO | 2 | +6.11 | 1.33 | +3.69 to +8.89 |
| NHIS 2023, cataract surgery | DO vs HO | 2 | +2.53 | 2.47 | -2.33 to +7.45 |
| NHIS 2023, cataract composite | D vs H | 1 | +5.47 | 2.39 | +0.92 to +9.89 |
| NHIS 2023, cataract composite | D vs O | 1 | +6.41 | 2.44 | +1.80 to +11.07 |
| NHIS 2023, cataract composite | H vs O | 1 | +0.95 | 1.12 | -1.25 to +3.09 |
| NHIS 2023, cataract composite | DH vs DO | 2 | +2.45 | 3.04 | -3.70 to +8.47 |
| NHIS 2023, cataract composite | DH vs HO | 2 | +8.57 | 1.51 | +5.67 to +11.70 |
| NHIS 2023, cataract composite | DO vs HO | 2 | +6.12 | 2.84 | +0.53 to +11.48 |

## Supplementary Table S8c. Bootstrap interval stability: 300 versus 1,000 resamples

The first 300 replicates of the 1,000-resample run are identical to the archived 300-resample run (same seed and random-number stream), so this is an exact comparison, not a re-run.

- Quantities compared: 42 (24 standardised cells + 18 within-count differences).
- Width ratio (1,000-rep width / 300-rep width): median 1.032, range 0.947–1.138.
- Bootstrap SD ratio: median 1.013, range 0.955–1.077.
- Largest absolute change in a 95% CI endpoint: 0.64 percentage points.
- Agreement on whether the interval excludes zero: 42/42 quantities.

| Cohort / outcome | Quantity | Point | 300-rep CI | 1,000-rep CI | Width ratio | SD ratio | Same exclusion of zero |
|---|---|---|---|---|---|---|---|
| NHANES S2, cataract surgery | cell:none | +9.29 | +8.51 to +10.10 | +8.54 to +10.05 | 0.947 | 0.955 | yes |
| NHANES S2, cataract surgery | cell:D | +16.05 | +12.95 to +19.60 | +12.95 to +19.46 | 0.980 | 0.990 | yes |
| NHANES S2, cataract surgery | cell:H | +9.29 | +7.90 to +10.58 | +7.89 to +10.66 | 1.031 | 1.041 | yes |
| NHANES S2, cataract surgery | cell:O | +8.46 | +7.14 to +9.57 | +7.25 to +9.69 | 1.006 | 0.968 | yes |
| NHANES S2, cataract surgery | cell:DH | +13.43 | +10.54 to +16.57 | +10.49 to +16.72 | 1.034 | 1.059 | yes |
| NHANES S2, cataract surgery | cell:DO | +14.12 | +11.79 to +16.14 | +11.86 to +16.12 | 0.977 | 1.005 | yes |
| NHANES S2, cataract surgery | cell:HO | +8.52 | +7.29 to +9.83 | +7.19 to +9.92 | 1.077 | 0.987 | yes |
| NHANES S2, cataract surgery | cell:DHO | +14.11 | +11.17 to +17.21 | +11.10 to +17.44 | 1.049 | 1.000 | yes |
| NHANES S2, cataract surgery | diff:D vs H | +6.76 | +3.64 to +10.09 | +3.52 to +10.10 | 1.021 | 0.989 | yes |
| NHANES S2, cataract surgery | diff:D vs O | +7.59 | +4.55 to +11.02 | +4.34 to +10.68 | 0.981 | 0.988 | yes |
| NHANES S2, cataract surgery | diff:H vs O | +0.83 | -1.22 to +2.51 | -1.11 to +2.75 | 1.032 | 1.016 | yes |
| NHANES S2, cataract surgery | diff:DH vs DO | -0.68 | -3.54 to +2.92 | -3.73 to +3.00 | 1.043 | 1.043 | yes |
| NHANES S2, cataract surgery | diff:DH vs HO | +4.91 | +2.46 to +7.59 | +2.15 to +7.99 | 1.138 | 1.077 | yes |
| NHANES S2, cataract surgery | diff:DO vs HO | +5.59 | +3.29 to +7.79 | +3.23 to +7.78 | 1.010 | 0.979 | yes |
| NHIS 2023, cataract surgery | cell:none | +16.08 | +15.13 to +17.00 | +15.12 to +17.06 | 1.036 | 0.993 | yes |
| NHIS 2023, cataract surgery | cell:D | +20.86 | +17.06 to +24.70 | +17.08 to +24.86 | 1.019 | 1.039 | yes |
| NHIS 2023, cataract surgery | cell:H | +17.61 | +16.72 to +18.49 | +16.68 to +18.55 | 1.061 | 1.020 | yes |
| NHIS 2023, cataract surgery | cell:O | +15.76 | +14.08 to +17.52 | +13.92 to +17.50 | 1.042 | 1.025 | yes |
| NHIS 2023, cataract surgery | cell:DH | +25.09 | +22.77 to +27.15 | +22.91 to +27.48 | 1.045 | 1.004 | yes |
| NHIS 2023, cataract surgery | cell:DO | +21.51 | +16.69 to +25.98 | +16.76 to +26.26 | 1.022 | 1.027 | yes |
| NHIS 2023, cataract surgery | cell:HO | +18.98 | +17.72 to +20.11 | +17.65 to +20.21 | 1.071 | 1.027 | yes |
| NHIS 2023, cataract surgery | cell:DHO | +27.04 | +24.68 to +29.21 | +24.69 to +29.26 | 1.007 | 0.981 | yes |
| NHIS 2023, cataract surgery | diff:D vs H | +3.24 | -0.82 to +7.22 | -0.70 to +7.46 | 1.015 | 1.027 | yes |
| NHIS 2023, cataract surgery | diff:D vs O | +5.09 | +1.03 to +9.19 | +0.95 to +9.42 | 1.038 | 1.057 | yes |
| NHIS 2023, cataract surgery | diff:H vs O | +1.85 | -0.04 to +3.65 | -0.12 to +3.94 | 1.103 | 1.025 | yes |
| NHIS 2023, cataract surgery | diff:DH vs DO | +3.58 | -1.15 to +8.49 | -1.33 to +8.94 | 1.064 | 1.017 | yes |
| NHIS 2023, cataract surgery | diff:DH vs HO | +6.11 | +3.71 to +8.86 | +3.69 to +8.89 | 1.008 | 1.031 | yes |
| NHIS 2023, cataract surgery | diff:DO vs HO | +2.53 | -2.23 to +7.00 | -2.33 to +7.45 | 1.060 | 1.024 | yes |
| NHIS 2023, cataract composite | cell:none | +24.70 | +23.54 to +25.81 | +23.58 to +25.82 | 0.987 | 0.965 | yes |
| NHIS 2023, cataract composite | cell:D | +32.80 | +28.24 to +37.04 | +28.30 to +37.30 | 1.022 | 1.008 | yes |
| NHIS 2023, cataract composite | cell:H | +27.33 | +26.16 to +28.48 | +26.14 to +28.55 | 1.040 | 0.975 | yes |
| NHIS 2023, cataract composite | cell:O | +26.39 | +24.74 to +28.35 | +24.63 to +28.27 | 1.009 | 1.001 | yes |
| NHIS 2023, cataract composite | cell:DH | +38.19 | +35.95 to +40.79 | +35.73 to +40.98 | 1.082 | 1.046 | yes |
| NHIS 2023, cataract composite | cell:DO | +35.74 | +30.47 to +40.55 | +30.35 to +40.79 | 1.035 | 1.034 | yes |
| NHIS 2023, cataract composite | cell:HO | +29.61 | +28.03 to +31.03 | +28.05 to +31.07 | 1.006 | 1.011 | yes |
| NHIS 2023, cataract composite | cell:DHO | +40.28 | +37.95 to +42.72 | +37.96 to +42.80 | 1.016 | 1.001 | yes |
| NHIS 2023, cataract composite | diff:D vs H | +5.47 | +0.68 to +10.00 | +0.92 to +9.89 | 0.963 | 1.002 | yes |
| NHIS 2023, cataract composite | diff:D vs O | +6.41 | +1.77 to +10.84 | +1.80 to +11.07 | 1.023 | 1.007 | yes |
| NHIS 2023, cataract composite | diff:H vs O | +0.95 | -1.58 to +2.98 | -1.25 to +3.09 | 0.951 | 0.971 | yes |
| NHIS 2023, cataract composite | diff:DH vs DO | +2.45 | -3.64 to +8.05 | -3.70 to +8.47 | 1.041 | 1.034 | yes |
| NHIS 2023, cataract composite | diff:DH vs HO | +8.57 | +5.87 to +11.44 | +5.67 to +11.70 | 1.081 | 1.065 | yes |
| NHIS 2023, cataract composite | diff:DO vs HO | +6.12 | +1.17 to +11.08 | +0.53 to +11.48 | 1.106 | 1.051 | yes |

## Supplementary Table S9. Direct within-count OR-ratio contrasts and Holm adjustment

Primary family: the four diabetes-containing versus diabetes-free contrasts per outcome (D vs H, D vs O at count 1; DH vs HO, DO vs HO at count 2). Holm-adjusted P values are shown for this family; H vs O and DH vs DO are descriptive and uncorrected.

| Cohort / outcome | Contrast | OR ratio | 95% CI | P | Holm-adjusted P (primary family) |
|---|---|---|---|---|---|
| NHANES_S2 / amd | D vs H | 0.485 | 0.196–1.201 | 0.09077 | 0.3158 |
| NHANES_S2 / amd | D vs O | 0.443 | 0.154–1.275 | 0.1026 | 0.3158 |
| NHANES_S2 / amd | H vs O | 0.915 | 0.465–1.801 | 0.7801 |  |
| NHANES_S2 / amd | DH vs DO | 0.784 | 0.372–1.652 | 0.4882 |  |
| NHANES_S2 / amd | DH vs HO | 1.404 | 0.654–3.015 | 0.3466 | 0.3466 |
| NHANES_S2 / amd | DO vs HO | 1.792 | 0.886–3.621 | 0.07894 | 0.3158 |
| NHANES_S2 / cataract | D vs H | 2.500 | 1.380–4.527 | 0.001072 | 0.0021 |
| NHANES_S2 / cataract | D vs O | 2.879 | 1.622–5.109 | 9.314e-05 | 0.0004 |
| NHANES_S2 / cataract | H vs O | 1.151 | 0.707–1.875 | 0.5398 |  |
| NHANES_S2 / cataract | DH vs DO | 0.917 | 0.472–1.782 | 0.783 |  |
| NHANES_S2 / cataract | DH vs HO | 2.075 | 1.161–3.710 | 0.007731 | 0.0077 |
| NHANES_S2 / cataract | DO vs HO | 2.262 | 1.390–3.680 | 0.000378 | 0.0011 |
| NHIS / cat_composite | D vs H | 1.483 | 1.045–2.105 | 0.02701 | 0.0540 |
| NHIS / cat_composite | D vs O | 1.593 | 1.112–2.281 | 0.01092 | 0.0328 |
| NHIS / cat_composite | H vs O | 1.074 | 0.897–1.285 | 0.4361 |  |
| NHIS / cat_composite | DH vs DO | 1.180 | 0.773–1.800 | 0.4429 |  |
| NHIS / cat_composite | DH vs HO | 1.811 | 1.471–2.230 | 1.975e-08 | 0.0000 |
| NHIS / cat_composite | DO vs HO | 1.535 | 1.036–2.276 | 0.03238 | 0.0540 |
| NHIS / cataract | D vs H | 1.356 | 0.940–1.956 | 0.1026 | 0.2052 |
| NHIS / cataract | D vs O | 1.637 | 1.099–2.438 | 0.01522 | 0.0457 |
| NHIS / cataract | H vs O | 1.207 | 0.974–1.496 | 0.08547 |  |
| NHIS / cataract | DH vs DO | 1.355 | 0.840–2.184 | 0.2119 |  |
| NHIS / cataract | DH vs HO | 1.707 | 1.360–2.144 | 3.959e-06 | 0.0000 |
| NHIS / cataract | DO vs HO | 1.260 | 0.796–1.994 | 0.3225 | 0.3225 |

