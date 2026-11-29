# Supplementary Information

**Diabetes is the predominant component of the cardiometabolic-multimorbidity association with cataract-surgery history: a direct test of the equal-per-condition assumption in two US national surveys**

Jianhuang Huang, Jing Wang

This supplement contains the analysis-plan provenance and expanded methods (Supplementary Methods), secondary results in Tables S1–S9, and Figures S1–S2. The v9 numbers are derived from the analysis record with the complete script sequence 00–46 dated through 30 November 2026; scripts 38, 41 and 43–45 are document-versioning or cross-reference utilities. Public release v1.0.8 (30 November 2026; https://github.com/teamhuang/cmm-eye-nhanes-nhis/releases/tag/v1.0.8) contains scripts 00–46, the plan with Amendments A–F, aggregate outputs `sr3*`–`sr8*`, the v9 documents and execution logs. The eight analysis/data-build scripts were rerun on 30 November 2026; all returned exit status 0 and all 14 regenerated data/result files were byte-identical to their pre-run versions. No DOI has been assigned to this release.

**Contents.** Figure S1 (participant flow); Figure S2 (DAG); Table S1 (model performance and cross-validation); Table S2 (standardised prevalences, within-count differences and composition shares); Table S3 (self-reported AMD constraint tests and within-count OR-ratio contrasts with Holm adjustment); Table S4 (SES/access ladder and sample-definition stability); Table S5 (diabetes-definition ladder and diabetes-duration analyses); Table S6 (direct component-specific coefficient-contrast tests); Table S7 (selection, blood-pressure-definition and joint exposure-definition sensitivity analyses); Table S8 (prespecified CMM4/CRP anchors and objective AMD); Table S9 (crude versus adjusted estimates).

---

## Figure S1. Participant flow

Participant-flow diagram: NHANES interview (7,081 aged ≥ 40) → MEC examination (6,797; 2,934 in 2005–2006, 3,863 in 2007–2008) → outcome- and covariate-complete chains ending in S2 (6,031), S1 (5,766) and S0 (5,366), plus the cataract-only robustness sample S2c (6,076); and the NHIS 2023 chain to 17,613. *(File: FigS1_flow.)*

## Figure S2. Directed acyclic graph of the assumed causal structure

Adjustment rungs M2–M7 with the ascertainment/access arrows defined in Methods 4.4 of the main text: age, sex, education and smoking as confounders; race/ethnicity and income as additional SES confounders; insurance and eye-examination utilisation as ascertainment/uptake variables (possible mediators of SES or colliders), modelled as sensitivity rungs only.

---

## Table S1. Model performance and cross-validation

*Panel A — cross-validated ΔAUC: training-fold age-spline basis versus fixed basis (fold means, 95% t-intervals).*

| Cohort / outcome | Comparison | Training-fold basis | Fixed basis |
|---|---|---|---|
| NHANES cataract (n = 6,031; 791 events) | count − base | +0.0004 (−0.0017 to +0.0026) | +0.0004 (−0.0017 to +0.0026) |
| NHANES cataract (n = 6,031; 791 events) | components − count | +0.0012 (−0.0017 to +0.0042) | +0.0012 (−0.0017 to +0.0042) |
| NHANES AMD (n = 6,031; 227 events) | count − base | −0.0016 (−0.0061 to +0.0029) | −0.0017 (−0.0063 to +0.0029) |
| NHANES AMD (n = 6,031; 227 events) | components − count | −0.0019 (−0.0056 to +0.0018) | −0.0018 (−0.0055 to +0.0018) |
| NHIS cataract (n = 17,613; 4,059 events) | count − base | +0.0037 (+0.0020 to +0.0054) | +0.0037 (+0.0020 to +0.0054) |
| NHIS cataract (n = 17,613; 4,059 events) | components − count | +0.0014 (+0.0006 to +0.0021) | +0.0014 (+0.0006 to +0.0021) |
| NHIS AMD (n = 17,613; 735 events) | count − base | +0.0039 (−0.00002 to +0.0079) | +0.0039 (−0.00002 to +0.0079) |
| NHIS AMD (n = 17,613; 735 events) | components − count | −0.0008 (−0.0021 to +0.0004) | −0.0008 (−0.0021 to +0.0004) |

Differences between basis variants were < 10⁻⁴ in every displayed comparison; the sign pattern was unchanged. Source: `v2r_cv_paired.csv`.

*Panel B — pooled out-of-fold discrimination and calibration.*

| Cohort / outcome | Model | Weighted AUC | Weighted Brier | Calibration slope | Calibration intercept |
|---|---|---|---|---|---|
| NHANES cataract (n = 6,031; 791 events) | Base | 0.884 | 0.0633 | 0.99 | −0.01 |
| NHANES cataract (n = 6,031; 791 events) | Count | 0.884 | 0.0632 | 0.99 | −0.02 |
| NHANES cataract (n = 6,031; 791 events) | Components | 0.886 | 0.0625 | 1.00 | −0.02 |
| NHANES cataract (n = 6,031; 791 events) | Saturated | 0.885 | 0.0628 | 1.00 | −0.03 |
| NHIS cataract (n = 17,613; 4,059 events) | Base | 0.864 | 0.1051 | 0.98 | −0.00 |
| NHIS cataract (n = 17,613; 4,059 events) | Count | 0.868 | 0.1041 | 0.99 | −0.01 |
| NHIS cataract (n = 17,613; 4,059 events) | Components | 0.869 | 0.1039 | 0.99 | −0.02 |
| NHIS cataract (n = 17,613; 4,059 events) | Saturated | 0.869 | 0.1039 | 1.00 | −0.02 |
| NHANES AMD (n = 6,031; 227 events) | Base | 0.796 | 0.0286 | 0.92 | −0.21 |
| NHANES AMD (n = 6,031; 227 events) | Count | 0.794 | 0.0286 | 0.92 | −0.23 |
| NHANES AMD (n = 6,031; 227 events) | Components | 0.793 | 0.0286 | 0.91 | −0.26 |
| NHANES AMD (n = 6,031; 227 events) | Saturated | 0.793 | 0.0287 | 0.90 | −0.29 |
| NHIS AMD (n = 17,613; 735 events) | Base | 0.769 | 0.0307 | 0.98 | −0.07 |
| NHIS AMD (n = 17,613; 735 events) | Count | 0.773 | 0.0307 | 0.97 | −0.09 |
| NHIS AMD (n = 17,613; 735 events) | Components | 0.772 | 0.0307 | 0.96 | −0.10 |
| NHIS AMD (n = 17,613; 735 events) | Saturated | 0.771 | 0.0307 | 0.95 | −0.11 |

The per-individual out-of-fold prediction record, per-fold metrics and the fold-mean Δ statistics are archived with the code release (scripts 31 and 33). AMD, age-related macular degeneration.

*Panel C — design-aware ΔAUC (percentile intervals from 1,000 PSU-within-strata multiplicity-weight resamples, seed 20261110, applied to the fixed out-of-fold predictions; the resampling propagates the survey design but not the folds' refitting).*

| Comparison | NHANES cataract (n = 6,031; 791 events) | NHIS cataract (n = 17,613; 4,059 events) | NHANES AMD (n = 6,031; 227 events) | NHIS AMD (n = 17,613; 735 events) |
|---|---|---|---|---|
| count − base | +0.0005 (−0.0007, +0.0015) | +0.0040 (+0.0026, +0.0054) | −0.0019 (−0.0041, +0.0003) | +0.0036 (−0.0003, +0.0074) |
| components − count | +0.0017 (−0.0001, +0.0033) | +0.0014 (+0.0006, +0.0022) | −0.0018 (−0.0038, +0.0002) | −0.0006 (−0.0016, +0.0004) |
| saturated − count | +0.0008 (−0.0009, +0.0026) | +0.0012 (+0.0004, +0.0021) | −0.0018 (−0.0057, +0.0020) | −0.0021 (−0.0037, −0.0005) |

The fold-mean Δ with 95% t-intervals (which do not propagate the design) gives the same sign pattern (Panel A). The models are not proposed as deployment predictors and no external validation was performed.

## Table S2. Standardised prevalences, within-count differences and composition shares (g-computation; corrected implementation)

*Panel A — standardised prevalence by composition (1,000-resample percentile intervals).*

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

*Panel B — within-count absolute differences in standardised prevalence (percentage points).*

| Cohort / outcome | Contrast | Count | Difference, pp | Bootstrap SD, pp | 95% CI |
|---|---|---|---|---|---|
| NHANES S2, cataract surgery | D vs H | 1 | +6.76 | 1.71 | +3.52 to +10.10 |
| NHANES S2, cataract surgery | D vs O | 1 | +7.59 | 1.67 | +4.34 to +10.68 |
| NHANES S2, cataract surgery | H vs O | 1 | +0.83 | 0.99 | −1.11 to +2.75 |
| NHANES S2, cataract surgery | DH vs DO | 2 | −0.68 | 1.79 | −3.73 to +3.00 |
| NHANES S2, cataract surgery | DH vs HO | 2 | +4.91 | 1.51 | +2.15 to +7.99 |
| NHANES S2, cataract surgery | DO vs HO | 2 | +5.59 | 1.18 | +3.23 to +7.78 |
| NHIS 2023, cataract surgery | D vs H | 1 | +3.24 | 2.02 | −0.70 to +7.46 |
| NHIS 2023, cataract surgery | D vs O | 1 | +5.09 | 2.18 | +0.95 to +9.42 |
| NHIS 2023, cataract surgery | H vs O | 1 | +1.85 | 1.02 | −0.12 to +3.94 |
| NHIS 2023, cataract surgery | DH vs DO | 2 | +3.58 | 2.62 | −1.33 to +8.94 |
| NHIS 2023, cataract surgery | DH vs HO | 2 | +6.11 | 1.33 | +3.69 to +8.89 |
| NHIS 2023, cataract surgery | DO vs HO | 2 | +2.53 | 2.47 | −2.33 to +7.45 |
| NHIS 2023, cataract composite | D vs H | 1 | +5.47 | 2.39 | +0.92 to +9.89 |
| NHIS 2023, cataract composite | D vs O | 1 | +6.41 | 2.44 | +1.80 to +11.07 |
| NHIS 2023, cataract composite | H vs O | 1 | +0.95 | 1.12 | −1.25 to +3.09 |
| NHIS 2023, cataract composite | DH vs DO | 2 | +2.45 | 3.04 | −3.70 to +8.47 |
| NHIS 2023, cataract composite | DH vs HO | 2 | +8.57 | 1.51 | +5.67 to +11.70 |
| NHIS 2023, cataract composite | DO vs HO | 2 | +6.12 | 2.84 | +0.53 to +11.48 |

*Panel C — weighted population share per combination cell (Table 3 of the main text).*

| Combination | NHANES S2 weighted share, % | NHIS 2023 weighted share, % |
|---|---|---|
| none | 47.5 | 35.3 |
| D | 2.9 | 2.0 |
| H | 11.4 | 22.1 |
| O | 22.8 | 11.8 |
| DH | 1.8 | 5.7 |
| DO | 4.8 | 1.5 |
| HO | 6.9 | 15.0 |
| DHO | 1.9 | 6.7 |

The diabetes-containing cells together hold 11.4% (NHANES) and 15.9% (NHIS) of the weighted population, matching the diabetes prevalences in Table 1 of the main text as the component definitions require.

*Bootstrap interval stability (footnote).* The first 300 replicates of the 1,000-resample run are identical to the archived 300-resample run (same seed and random-number stream), so the comparison is exact: width ratio median 1.032 (range 0.947–1.138); bootstrap SD ratio median 1.013 (range 0.955–1.077); largest change in a 95% CI endpoint 0.64 pp; 42/42 quantities agree on whether the interval excludes zero. No replicate failed. The full per-quantity comparison is archived in the code release.

## Table S3. Constraint tests and direct within-count OR-ratio contrasts

*Panel A — self-reported AMD design-based constraint tests (unadjusted).*

| Survey / sample | H₀ (constraint) | q | χ² | F(q, df_resid) | P |
|---|---|---|---|---|---|
| NHANES S2 (n = 6,031; 227 events) | β_D = β_H = β_O | 2 | 0.666 | F(2, 20) = 0.333 | 0.721 |
| NHANES S2 (n = 6,031; 227 events) | All interaction terms = 0 | 4 | 7.106 | F(4, 16) = 1.777 | 0.183 |
| NHANES S2 (n = 6,031; 227 events) | Coefficients proportional to 1, 2, 3 | 6 | 7.884 | F(6, 16) = 1.314 | 0.307 |
| NHIS 2023 (n = 17,613; 735 events) | β_D = β_H = β_O | 2 | 0.669 | F(2, 596) = 0.335 | 0.716 |
| NHIS 2023 (n = 17,613; 735 events) | All interaction terms = 0 | 4 | 1.782 | F(4, 592) = 0.446 | 0.776 |
| NHIS 2023 (n = 17,613; 735 events) | Coefficients proportional to 1, 2, 3 | 6 | 2.360 | F(6, 592) = 0.393 | 0.883 |

No constraint showed clear evidence of departure in either survey. F = χ²/q with the design residual denominator degrees of freedom; these tests are unadjusted. Source: `v2r_wald.csv`.

*Panel B — direct within-count OR-ratio contrasts (post hoc exploratory).* Sample sizes and events are NHANES S2: n = 6,031 (791 cataract-surgery; 227 self-reported AMD) and NHIS 2023: n = 17,613 (4,059 cataract-surgery; 6,113 composite; 735 self-reported AMD). Primary family: the four diabetes-containing versus diabetes-free contrasts per outcome (D vs H, D vs O at count 1; DH vs HO, DO vs HO at count 2). Holm-adjusted P values are shown for this family; H vs O and DH vs DO are descriptive and uncorrected. Within-count self-reported AMD contrasts were estimated for NHANES only.

| Cohort / outcome | Contrast | OR ratio | 95% CI | P | Holm-adjusted P (primary family) |
|---|---|---|---|---|---|
| NHANES S2 / self-reported AMD | D vs H | 0.485 | 0.196–1.201 | 0.0908 | 0.316 |
| NHANES S2 / self-reported AMD | D vs O | 0.443 | 0.154–1.275 | 0.1026 | 0.316 |
| NHANES S2 / self-reported AMD | H vs O | 0.915 | 0.465–1.801 | 0.7801 |  |
| NHANES S2 / self-reported AMD | DH vs DO | 0.784 | 0.372–1.652 | 0.4882 |  |
| NHANES S2 / self-reported AMD | DH vs HO | 1.404 | 0.654–3.015 | 0.3466 | 0.347 |
| NHANES S2 / self-reported AMD | DO vs HO | 1.792 | 0.886–3.621 | 0.0789 | 0.316 |
| NHANES S2 / cataract | D vs H | 2.500 | 1.380–4.527 | 0.0011 | 0.0021 |
| NHANES S2 / cataract | D vs O | 2.879 | 1.622–5.109 | 9.31 × 10⁻⁵ | 0.0004 |
| NHANES S2 / cataract | H vs O | 1.151 | 0.707–1.875 | 0.5398 |  |
| NHANES S2 / cataract | DH vs DO | 0.917 | 0.472–1.782 | 0.7830 |  |
| NHANES S2 / cataract | DH vs HO | 2.075 | 1.161–3.710 | 0.0077 | 0.0077 |
| NHANES S2 / cataract | DO vs HO | 2.262 | 1.390–3.680 | 0.0004 | 0.0011 |
| NHIS / cataract composite | D vs H | 1.483 | 1.045–2.105 | 0.0270 | 0.0540 |
| NHIS / cataract composite | D vs O | 1.593 | 1.112–2.281 | 0.0109 | 0.0328 |
| NHIS / cataract composite | H vs O | 1.074 | 0.897–1.285 | 0.4361 |  |
| NHIS / cataract composite | DH vs DO | 1.180 | 0.773–1.800 | 0.4429 |  |
| NHIS / cataract composite | DH vs HO | 1.811 | 1.471–2.230 | 1.98 × 10⁻⁸ | < 10⁻⁴ |
| NHIS / cataract composite | DO vs HO | 1.535 | 1.036–2.276 | 0.0324 | 0.0540 |
| NHIS / cataract surgery | D vs H | 1.356 | 0.940–1.956 | 0.1026 | 0.2052 |
| NHIS / cataract surgery | D vs O | 1.637 | 1.099–2.438 | 0.0152 | 0.0457 |
| NHIS / cataract surgery | H vs O | 1.207 | 0.974–1.496 | 0.0855 |  |
| NHIS / cataract surgery | DH vs DO | 1.355 | 0.840–2.184 | 0.2119 |  |
| NHIS / cataract surgery | DH vs HO | 1.707 | 1.360–2.144 | 3.96 × 10⁻⁶ | < 10⁻⁴ |
| NHIS / cataract surgery | DO vs HO | 1.260 | 0.796–1.994 | 0.3225 | 0.323 |

Source: `v2r_within_count_contrasts.csv`.

## Table S4. SES/access ladder and sample-definition stability

*Panel A — SES/access ladder (CMM3; available-case; post hoc exploratory).*

| Cohort / outcome | Rung | n | Events | OR (95% CI) | P |
|---|---|---|---|---|---|
| NHANES cataract | M2 primary | 6,031 | 791 | 1.19 (1.04–1.36) | 0.0157 |
| NHANES AMD | M2 primary | 6,031 | 227 | 1.13 (0.93–1.37) | 0.209 |
| NHANES cataract | M4 + race/ethnicity | 6,031 | 791 | 1.21 (1.06–1.39) | 0.00781 |
| NHANES AMD | M4 + race/ethnicity | 6,031 | 227 | 1.14 (0.94–1.39) | 0.163 |
| NHANES cataract | M5 + poverty ratio (≤ 5) | 5,599 | 729 | 1.22 (1.05–1.42) | 0.0107 |
| NHANES AMD | M5 + poverty ratio (≤ 5) | 5,599 | 206 | 1.05 (0.84–1.32) | 0.624 |
| NHANES cataract | M6 + any insurance | 5,596 | 729 | 1.22 (1.05–1.42) | 0.0114 |
| NHANES AMD | M6 + any insurance | 5,596 | 206 | 1.05 (0.84–1.32) | 0.630 |
| NHIS cataract | M2 primary | 17,613 | 4,059 | 1.35 (1.27–1.43) | 9.68 × 10⁻²² |
| NHIS AMD | M2 primary | 17,613 | 735 | 1.23 (1.12–1.35) | 1.73 × 10⁻⁵ |
| NHIS cataract | M4 + race/ethnicity | 17,613 | 4,059 | 1.37 (1.29–1.45) | 4.54 × 10⁻²⁴ |
| NHIS AMD | M4 + race/ethnicity | 17,613 | 735 | 1.26 (1.14–1.38) | 1.93 × 10⁻⁶ |
| NHIS cataract | M5 + poverty ratio (≤ 5) | 17,613 | 4,059 | 1.37 (1.29–1.45) | 4.04 × 10⁻²⁴ |
| NHIS AMD | M5 + poverty ratio (≤ 5) | 17,613 | 735 | 1.25 (1.13–1.37) | 5.34 × 10⁻⁶ |
| NHIS cataract | M6 + any insurance | 17,591 | 4,058 | 1.37 (1.29–1.45) | 1.64 × 10⁻²³ |
| NHIS AMD | M6 + any insurance | 17,591 | 734 | 1.24 (1.13–1.37) | 1.03 × 10⁻⁵ |
| NHIS cataract | M7 + eye examination | 17,576 | 4,054 | 1.34 (1.26–1.42) | 6.62 × 10⁻²¹ |
| NHIS AMD | M7 + eye examination | 17,576 | 733 | 1.21 (1.10–1.33) | 1.19 × 10⁻⁴ |

At M5/M6 the NHANES AMD models retain 206 of 227 AMD events. The uncapped NHIS poverty-ratio sensitivity (n = 17,613; 4,059 cataract events; 735 AMD events) gave OR 1.37 (1.30–1.46; P = 2.55 × 10⁻²⁴) for cataract and 1.24 (1.13–1.37; P = 6.32 × 10⁻⁶) for AMD. NHANES has no eye-examination item, so M7 is unavailable. Source: `v2_q3_ses_access_ladder.csv`.

*Panel B — sample-definition stability of the CMM3–cataract association (NHANES).*

| Sample | Additional requirements | n (events) | OR (95% CI) | P | Δ log-OR vs S0 |
|---|---|---|---|---|---|
| S0 | CMM4 lipids + CRP + income | 5,366 (698) | 1.21 (1.04–1.40) | 0.0147 | reference |
| S1 | CMM4 lipids | 5,766 (753) | 1.18 (1.03–1.36) | 0.0209 | −0.02 |
| S2 | CMM3 components only | 6,031 (791) | 1.19 (1.04–1.36) | 0.0157 | −0.015 |

All samples require examined status, valid outcomes and complete core covariates. The prespecified stability criterion (|Δ log-OR| ≤ 0.071 with overlapping intervals) was met. Source: `v2_q1_sample_stability.csv`.

*Panel C — age-stratified estimates (CMM3 → cataract-surgery history; post hoc exploratory).*

| Age stratum | NHANES n (events) | NHANES OR (95% CI) | P | NHIS n (events) | NHIS OR (95% CI) | P |
|---|---|---|---|---|---|---|
| 40/45–59 | 3,001 (40) | 1.04 (0.58–1.86) | 0.896 | 6,004 (142) | 1.67 (1.34–2.08) | 5.96 × 10⁻⁶ |
| 60–69 | 1,465 (151) | 1.39 (1.03–1.87) | 0.0324 | 5,250 (709) | 1.39 (1.26–1.54) | 2.60 × 10⁻¹⁰ |
| ≥ 70 | 1,565 (600) | 1.13 (0.97–1.31) | 0.109 | 6,359 (3,208) | 1.26 (1.18–1.35) | 9.37 × 10⁻¹¹ |

Age-interaction tests were χ²(2) = 1.45, P = 0.48 in NHANES and χ²(2) = 8.25, P = 0.016 in NHIS. The formal cross-survey youngest-vs-oldest contrast was not distinguishable from zero (z = −1.43, P = 0.15). The NHIS eye items were asked of adults aged ≥ 45 years, so its youngest stratum covers 45–59. Source: `v2m_age_strata.csv`.

## Table S5. Diabetes-definition ladder and diabetes-duration analyses (post hoc exploratory; Amendment F)

*Panel A — diabetes-definition ladder (one identical NHANES sample; CMM3 → cataract-surgery history).*

| Diabetes definition | n (events) | Diabetes prevalence, % | OR (95% CI) | P |
|---|---|---|---|---|
| Told diagnosis (primary) | 5,790 (758) | 15.8 | 1.19 (1.03–1.37) | 0.018 |
| Told + medication (insulin or oral agents) | 5,790 (758) | 16.5 | 1.18 (1.02–1.35) | 0.026 |
| Told + medication + A1C ≥ 6.5% | 5,790 (758) | 20.4 | 1.15 (1.01–1.32) | 0.041 |
| Laboratory (A1C ≥ 6.5% or medication) | 5,790 (758) | 19.2 | 1.15 (1.01–1.31) | 0.043 |

All rungs are fitted on the same 5,790 participants (241 of 6,031 lacked A1C). Laboratory confirmation raises measured diabetes prevalence by 3–5 percentage points (undiagnosed fraction) while the count association attenuates only from 1.19 to 1.15.

*Panel B — diagnosed diabetes duration (950 diabetics with duration data, 210 events).*

| Analysis | n (events) | Estimate | 95% CI / SE | P |
|---|---|---|---|---|
| Weighted surgery prevalence, < 10 years since diagnosis | 510 (84) | 15.0% | SE 1.6 | — |
| Weighted surgery prevalence, 10–19 years | 273 (68) | 24.7% | SE 3.4 | — |
| Weighted surgery prevalence, ≥ 20 years | 167 (58) | 36.9% | SE 5.0 | — |
| Duration band < 10 years vs no diabetes (full sample) | 6,031 (791) | OR 1.60 | 1.16–2.20 | 0.006 |
| Duration band 10–19 years vs no diabetes (full sample) | 6,031 (791) | OR 2.89 | 1.89–4.42 | 5.1 × 10⁻⁵ |
| Duration band ≥ 20 years vs no diabetes (full sample) | 6,031 (791) | OR 3.55 | 2.08–6.06 | 1.0 × 10⁻⁴ |
| Wald test, duration bands (full sample) | 6,031 (791) | F(3, 18) = 16.10 | — | 2.5 × 10⁻⁵ |
| Within diabetics: 10–19 vs < 10 years | 950 (210) | OR 1.79 | 1.24–2.59 | 0.003 |
| Within diabetics: ≥ 20 vs < 10 years | 950 (210) | OR 2.23 | 1.15–4.34 | 0.020 |
| Wald test, duration bands (within diabetics) | 950 (210) | F(2, 21) = 6.47 | — | 6.5 × 10⁻³ |
| Age-adjusted ordinal trend, per band step (within diabetics) | 950 (210) | OR 1.53 | 1.13–2.08 | 0.0086 |

Duration is derived from age at diagnosis (DID040) and is available only for diagnosed diabetes. Full-sample models use the primary covariate set (age spline, sex, education, smoking) plus hypertension and obesity; within-diabetics models use the primary covariate set only. Band-specific n and events were verified from the S2 analytic file; full-sample models use all 6,031 participants, with non-diabetics in the reference category. Sources: `sr3_diabetes_definition_ladder.csv`, `sr3_duration_analysis.csv`, `sr4_duration_trend.csv` and `nhanes_ext_diq.csv`.

## Table S6. Direct component-specific coefficient-contrast tests (post hoc exploratory; Amendment F)

H₀: β_D = β_i, tested as a single Wald constraint c = e_D − e_i on the model's coefficients and design variance; OR ratio = exp(β_D − β_i).

*Panel A — mutually adjusted main-effects model (primary exposure definitions).*

| Survey | Contrast | OR ratio | 95% CI | F(1, df_resid) | P |
|---|---|---|---|---|---|
| NHANES S2 (n = 6,031; 791 events) | Diabetes vs hypertension | 2.31 | 1.59–3.36 | F(1, 20) = 21.77 | 1.5 × 10⁻⁴ |
| NHANES S2 (n = 6,031; 791 events) | Diabetes vs obesity | 2.53 | 1.78–3.60 | F(1, 20) = 30.30 | 2.2 × 10⁻⁵ |
| NHIS 2023 (n = 17,613; 4,059 events) | Diabetes vs hypertension | 1.51 | 1.25–1.81 | F(1, 596) = 19.25 | 1.4 × 10⁻⁵ |
| NHIS 2023 (n = 17,613; 4,059 events) | Diabetes vs obesity | 1.73 | 1.44–2.08 | F(1, 596) = 34.42 | 7.4 × 10⁻⁹ |

In NHIS, hypertension is itself significantly associated (OR 1.25, 1.12–1.40) but is directly exceeded by diabetes.

*Panel B — joint exposure definitions (one identical sample, n = 5,784; 756 events).*

| Definition | Contrast | OR ratio | 95% CI | F(1, df_resid) | P |
|---|---|---|---|---|---|
| Primary (told D + measured HTN) | β_D − β_H | 2.38 | 1.64–3.45 | F(1, 20) = 23.49 | 9.8 × 10⁻⁵ |
| Primary | β_D − β_O | 2.51 | 1.78–3.53 | F(1, 20) = 31.49 | 1.7 × 10⁻⁵ |
| Laboratory D + self-told HTN | β_D − β_H | 1.52 | 1.15–2.00 | F(1, 20) = 10.01 | 4.9 × 10⁻³ |
| Laboratory D + self-told HTN | β_D − β_O | 2.06 | 1.51–2.82 | F(1, 20) = 23.30 | 1.0 × 10⁻⁴ |
| Laboratory D + treat-aware HTN | β_D − β_H | 1.59 | 1.15–2.20 | F(1, 20) = 8.99 | 7.1 × 10⁻³ |
| Laboratory D + treat-aware HTN | β_D − β_O | 2.07 | 1.51–2.84 | F(1, 20) = 23.06 | 1.1 × 10⁻⁴ |

The diabetes coefficient directly exceeds the hypertension and obesity coefficients under every joint definition, so the stability of the relative component-specific associations under simultaneous definition change is supported by direct contrast evidence, not only by stable count odds ratios. The six Panel B contrasts are exploratory robustness checks (Amendment F); their P values are unadjusted for multiplicity and are not independent confirmatory evidence — the primary families remain those of Table 4 and the main-text constraint tests. The contrast vectors were verified against the fitted model matrices, and intervals use the design-residual t distribution. Sources: `sr4_component_contrasts.csv` and `sr6_joint_contrasts.csv`.

## Table S7. Selection, blood-pressure-definition and joint exposure-definition sensitivity analyses (post hoc exploratory; Amendment F)

*Panel A — inverse-probability-of-completion weighting diagnostics (completion model: age, sex, race/ethnicity, cycle — the only covariates recorded for all examined participants; examined base n = 6,797; 6,031 completers).*

| Diagnostic | Value |
|---|---|
| Weight median among non-completers | 1.16 |
| Weight 95th percentile among non-completers | 1.28 |
| Weight maximum among non-completers | 1.28 (99th-percentile trim not reached) |
| Effective sample size, completers (design weights) | 3,688 |
| Effective sample size, full weighted base | 6,777 |

| Covariate | Mean, completers | Mean, weighted combined | SMD |
|---|---|---|---|
| Age, years | 56.58 | 57.23 | 0.054 |
| Male, % | 0.475 | 0.470 | −0.011 |
| Non-Hispanic White, % | 0.764 | 0.754 | −0.022 |
| Non-Hispanic Black, % | 0.101 | 0.106 | 0.016 |
| Other race/ethnicity, % | 0.048 | 0.052 | 0.020 |
| Later cycle (2007–2008), % | 0.508 | 0.507 | −0.002 |

All post-weighting SMDs are ≤ 0.054.

*Association estimates with and without inverse-probability-of-completion weighting (S2: n = 6,031; 791 cataract-surgery events; 227 self-reported AMD events).*

| Outcome | Unweighted-by-completion OR (95% CI) | IPW-completion OR (95% CI) |
|---|---|---|
| Cataract-surgery history | 1.19 (1.04–1.36) | 1.18 (1.03–1.36) |
| Self-reported AMD | 1.13 (0.93–1.37) | 1.15 (0.95–1.39) |

The weighting is a selection sensitivity, not proof that selection bias is removed.

*Panel B — blood-pressure reading-selection audit. Primary definition: mean of readings 2–4 (BPXSY2–4/BPXDI2–4, valid values > 0); alternative: mean of all valid readings (BPXSY1–4/BPXDI1–4).*

| Diagnostic | Value |
|---|---|
| Participants with only a first reading valid | 0 of 6,031 |
| Discordance between definitions | 151 of 6,031 (2.5%): 112 hypertensive only under all-readings, 39 only under primary |
| Hypertension prevalence, unweighted | 26.1% (primary) vs 27.3% (all-readings) |

| Definition (full S2) | n (events) | OR (95% CI) | P |
|---|---|---|---|
| Primary (readings 2–4) | 6,031 (791) | 1.19 (1.04–1.36) | 0.016 |
| All available readings | 6,031 (791) | 1.19 (1.02–1.37) | 0.024 |

*Extension: routine readings 1–3.* A third definition averages the three routine readings — the sequence the measurement protocol administers before a fourth reading is taken when needed. On the identical sample with both definitions computable (n = 6,014; 787 events), 24 participants had a valid fourth reading despite unavailable readings 2–3, and the primary (2–4) definition includes their fourth reading, consistent with its use of available readings 2–4.

| Definition (identical sample, n = 6,014) | Hypertension prevalence, % | OR (95% CI) | P |
|---|---|---|---|
| Primary (readings 2–4) | 26.0 | 1.19 (1.04–1.37) | 0.012 |
| Routine readings 1–3 | 27.4 | 1.20 (1.04–1.37) | 0.015 |

A python rebuild check confirmed the stored primary definition is reproduced exactly from the raw BPX files (6,031/6,031).

*Panel C — joint exposure-definition count models (one identical sample, n = 5,784; 756 cataract-surgery events).*

| Exposure definition | Diabetes % | Hypertension % | OR (95% CI) | P |
|---|---|---|---|---|
| Primary (told diabetes + measured hypertension) | 15.7 | 25.7 | 1.19 (1.03–1.37) | 0.018 |
| Laboratory diabetes + self-told hypertension | 20.3 | 45.4 | 1.21 (1.04–1.40) | 0.014 |
| Laboratory diabetes + treat-aware hypertension | 20.3 | 54.8 | 1.20 (1.04–1.40) | 0.018 |

Laboratory diabetes = told diabetes ∪ insulin use (DIQ050) ∪ oral antidiabetic medication use (DID070) ∪ A1C ≥ 6.5% (LBXGH); self-told hypertension = BPQ020; treat-aware hypertension = measured hypertension ∪ self-told hypertension (BPQ020) ∪ antihypertensive medication use (BPQ040A). Sources: `sr4_ipw_diagnostics.csv`, `sr4_ipw_balance.csv`, `sr4_bp_audit.csv`, `sr5_bp_routine_readings.csv` and `sr5_joint_definitions.csv`.

## Table S8. Prespecified CMM4/CRP anchors and objective AMD (secondary; negative results reported in full)

*Panel A — prespecified anchor analyses on the original-submission sample (S0, n = 5,366; 698 cataract-surgery events; 196 self-reported AMD events).*

| Analysis | Estimate | 95% CI | P / note |
|---|---|---|---|
| CMM4 → cataract-surgery history | OR 1.12 | 0.99–1.26 | raw P = 0.073; Holm-adjusted P = 0.12 |
| CMM4 → self-reported AMD | OR 1.15 | 0.99–1.32 | raw P = 0.061; Holm-adjusted P = 0.12 |
| CMM4 → log₂-CRP (a-path) | +0.525 log₂-units per condition | 0.468–0.585 | P ≈ 3 × 10⁻¹³ |
| Cataract indirect component (total − direct) | +0.011 | −0.011 to 0.032 | percentile bootstrap; crosses zero |
| AMD indirect component | −0.020 | −0.053 to 0.009 | percentile bootstrap; crosses zero |

The decomposition is a descriptive product-of-coefficients analysis; no causal-mediation interpretation is made, and no proportion-mediated is reported. These anchors do not enter the composition inference.

*Panel B — objective retinal AMD (NHANES grading).*

Grading was available for 5,276 examined participants with complete CMM3 data; requiring valid education and smoking data left 5,273 (401 any-ARM events; 48 late-ARM events). CMM3 was unrelated to graded disease (any-ARM OR 1.02, 0.85–1.24; late ARM OR 0.89, 0.59–1.35). Gradability was non-random: non-gradable participants were older (61.1 vs 56.1 years), more often diabetic (20.4% vs 10.5%) and more often had cataract-surgery history (20.9% vs 8.8%).

## Table S9. Crude (unadjusted) versus adjusted survey-weighted estimates (STROBE item 16; descriptive; Amendment F)

All estimates use the primary cataract-surgery samples: NHANES S2 (n = 6,031; 791 events) and NHIS 2023 (n = 17,613; 4,059 events). Crude-versus-adjusted AMD estimates were not generated.

*Panel A — count model.*

| Survey | Crude, no covariates OR (95% CI) | Adjusted (primary) OR (95% CI) |
|---|---|---|
| NHANES S2 | 1.39 (1.26–1.53) | 1.19 (1.04–1.36) |
| NHIS 2023 | 1.38 (1.33–1.44) | 1.35 (1.27–1.43) |

*Panel B — Component-only mutually adjusted OR (without demographic covariates).*

| Survey | Exposure | No covariates OR (95% CI) | Adjusted (primary) OR (95% CI) |
|---|---|---|---|
| NHANES S2 | Diabetes | 3.01 (2.39–3.80) | 2.23 (1.72–2.90) |
| NHANES S2 | Hypertension | 1.96 (1.59–2.41) | 0.97 (0.73–1.28) |
| NHANES S2 | Obesity | 0.58 (0.48–0.70) | 0.88 (0.70–1.12) |
| NHIS 2023 | Diabetes | 1.91 (1.70–2.13) | 1.89 (1.65–2.16) |
| NHIS 2023 | Hypertension | 2.26 (2.06–2.47) | 1.25 (1.12–1.40) |
| NHIS 2023 | Obesity | 0.63 (0.57–0.68) | 1.09 (0.98–1.22) |

Crude estimates are descriptive (STROBE item 16) and are not a basis for inference: the large crude-to-adjusted shifts — most visibly for hypertension in NHANES (1.96 → 0.97) and obesity (0.58 → 0.88) — reflect confounding, principally by the age gradient. Source: `sr8_crude_adjusted.csv`.

---

## Supplementary Methods

### M1. Analysis-plan provenance

The study is reported under a documented provenance scheme.

*Tier 1 (prespecified).* A written analysis plan dated 28 October 2026, fixed before any model was fitted, specified the NHANES four-condition exposure (CMM4, including dyslipidaemia), Holm correction across the two original outcomes (family 1), the CRP decomposition and prespecified sensitivities.

*Tier 2 (extension).* The cross-survey three-condition (CMM3) comparison and its four-test Holm family were defined when NHIS 2023 was added after that plan.

*Tier 3 (post hoc exploratory).* A design audit of the original submission identified denominator and variable-labelling errors. A re-analysis plan was frozen on 10 November 2026, before the reinforcement models were run, and added the sample-stability analysis, the composition-versus-count framework, the incremental-value analysis, the SES/access ladder, the selection and harmonisation analyses, and the re-derivation of all descriptive numbers on S2. The composition tests with design-corrected F statistics, within-count contrasts, PSU-bootstrap intervals, the cataract-only robustness sample, the hypertension-definition ladder, the NHIS composite outcome and the training-fold-basis cross-validation were appended as dated Amendment C after those runs. The 1,000-resample bootstrap (Amendment E) was appended after the revision runs. Amendment F is dated 29–30 November 2026: the diabetes-definition ladder and diabetes-duration analyses (Section 2.5b of the main text; Table S5) are documented in scripts 34–35 dated 29 November; direct coefficient-difference tests, the age-adjusted duration trend, recomputed inverse-probability-weighting diagnostics and the blood-pressure reading-selection audit are documented in scripts 36–37 and 39–42 dated 29–30 November (Tables S6 and S7); and the crude-versus-adjusted reporting table is documented in script 46 dated 30 November (Table S9). Scripts 38, 41 and 43–45 are document-versioning or cross-reference utilities and generated no statistical results. The public re-analysis plan currently contains Amendments A–E; this Amendment F record must be appended to that plan when the v9 code release is deposited. All append orders are disclosed; no confirmatory weight is placed on any single exploratory P value.

### M2. Sample definitions and flow

Of 7,081 NHANES participants aged ≥ 40 years who were interviewed, 6,797 completed the MEC examination (2,934 in 2005–2006; 3,863 in 2007–2008); 284 were interview-only. After requiring a valid cataract-surgery response (6,790), a valid self-reported AMD response (6,728), recorded education (6,718) and valid ever-smoking (6,714), completion of the three CMM3 components gave the main association sample S2 (n = 6,031; 791 cataract-surgery events; 227 self-reported AMD events). Dropping only the AMD requirement gave S2c (n = 6,076; 805 events). The original-submission complete-case sample S0 (n = 5,366) additionally required CMM4 lipids, CRP and income-to-poverty ratio; S1 (n = 5,766) required CMM4 lipids.

Completeness was not at random. Compared with 766 examined non-completers, S2 completers were younger (mean 59.8 vs 65.5 years) and less often had diabetes (15.9% vs 21.2%), hypertension (26.1% vs 37.1%), obesity (37.5% vs 40.0%), cataract-surgery history (13.1% vs 26.1%) and self-reported AMD (3.8% vs 6.5%) (unweighted).

### M3. Model specification and constraint tests

All inferential models were survey-weighted logistic regressions fitted with `svydesign(id, strata, weights, nest = TRUE)`: NHANES PSUs/strata (SDMVPSU/SDMVSTRA) with MEC examination weights, and NHIS PSUs/strata (PPSU/PSTRAT) with the 2023 full-sample adult weight. Weights were normalised to mean 1 within each analytic sample; constant scaling leaves odds ratios, standardised prevalences and linearised variances unchanged.

Four model families were fitted on identical samples: base (age spline with 4 df, sex, education, ever-smoking), count (CMM3), main-effects (diabetes + hypertension + obesity) and saturated (seven combination indicators). Design degrees of freedom were 31 (NHANES: 62 PSUs − 31 strata) and 607 (NHIS: 659 PSUs − 52 strata). Residual degrees of freedom subtract the model parameters (20 and 596 for the 11-parameter main-effects model).

For a linear hypothesis Cβ = 0 with q constraints, the design-based statistic is χ² = (Cβ̂)′[C V̂(β̂)C′]⁻¹(Cβ̂); F = χ²/q with denominator df equal to the design residual df, following the `survey::regTermTest` convention. Three hypotheses were tested: (i) equal per-condition association (β_D = β_H = β_O; q = 2); (ii) additivity (three two-way and one three-way interaction terms jointly zero; q = 4); (iii) count structure (saturated coefficients proportional to 1, 2, 3 conditions; q = 6).

Direct coefficient-contrast tests (Table S6) apply the same machinery to single contrasts in the mutually adjusted main-effects model: with c = e_D − e_i, the statistic is χ² = (c′β̂)²/(c′V̂ĉ), reported as F(1, df_resid) with the OR ratio exp(c′β̂) and t-interval.

### M4. Standardised prevalences and the g-computation correction

For composition x, every participant's pattern was set to x and predictions from the saturated model were averaged over the weighted sample distribution: plogis(ηᵢ − τ_own(own cell) + τ_x), with τ_none = 0 (R treatment coding folds the reference level into the intercept). An earlier implementation mishandled the reference-cell term; the error was identified during internal review, and all standardised cells and within-count differences were re-derived with script `30_v2_std_cells_fix.R`. The archived log demonstrates that the corrected implementation coincides with the canonical re-fit path to machine precision and that coefficients, Wald tests, odds ratios and within-count odds-ratio contrasts were unaffected. Superseded values are retracted; the root-cause evidence is archived in the code release.

Percentile intervals used 1,000 PSU-within-strata bootstrap resamples with multiplicity weights, all records retained and seed 20261110. No replicate failed in any panel. Because the seed and per-iteration draws were unchanged, the first 300 replicates of the 1,000-replicate run reproduce the archived 300-replicate intervals exactly (Table S2, footnote).

### M5. Incremental prediction

Ten-fold cross-validation used folds drawn once per sample (seed 20261110), identical across models. The age-spline basis was recomputed from training folds only in the primary specification (D2); a fixed-basis variant (D1) was retained as a sensitivity. Out-of-fold predictions were pooled across folds and summarised by design-weighted AUC and Brier score, with calibration slope and intercept from a survey-weighted logistic regression of the outcome on the logit of the pooled prediction. ΔAUC intervals came from 1,000 PSU-within-strata multiplicity-weight resamples applied to the fixed predictions; this propagates the survey design but not the folds' refitting. The models are not proposed as deployment predictors and no external validation was performed.

### M6. Sensitivity analyses

(a) Inverse-probability-of-completion weighting on the full examined base, with a completion model using age, sex, race and cycle (the only covariates recorded for all examined participants); diagnostics are recomputed in Table S7, Panel A. (b) Unweighted completer-versus-excluded contrasts (M2). (c) The hypertension-definition ladder and a fully self-reported exposure on one identical sample (n = 6,023; 789 cataract-surgery events; Table 5 of the main text; the eight participants excluded relative to S2 gave refused/unknown responses to the self-told hypertension or medication items). (d) Objective-AMD models with the no-subsample-weight caveat (Table S8, Panel B). (e) The NHIS composite outcome through the identical model families and F tests (Section 2.5c of the main text). (f) SES/access rungs adding race/ethnicity, income, insurance and eye examination (Table S4, Panel A). (g) Blood-pressure reading-selection audit: an alternative hypertension definition averaging all valid readings versus the primary definition averaging readings 2–4, with a routine-readings (1–3) check (Table S7, Panel B; scripts 36–37 and 39–40). (h) Joint exposure-definition sensitivity (Table S7, Panel C; n = 5,784; 756 cataract-surgery events) with component-contrast tests (Table S6, Panel B; scripts 39–42).

### M7. Diabetes-definition ladder and diabetes-duration analyses (Amendment F, scripts 34–35)

**Variables.** From the DIQ questionnaires (identical structure in 2005–2006 DIQ_D and 2007–2008 DIQ_E, verified against the codebooks): DIQ010 (doctor told you have diabetes), DIQ050 (taking insulin now), DID070 (take diabetic pills to lower blood sugar), DID040 (age when first told you had diabetes). Glycated haemoglobin A1C (%) is LBXGH from GHB_D/GHB_E. Note that DIQ080 is a retinopathy item, not a medication item. The oral-medication item DID070 is asked only of told diabetics; for told-negative respondents the missing item was recoded as "no medication" (skip-pattern fix, applied to 4,667 respondents). Diabetes duration = current age (RIDAGEYR) − DID040; refused/unknown codes (≥ 777) or negative values were set to missing.

**Definitions.** Told diabetes (primary) = DIQ010 = 1; told + medication = told ∪ insulin ∪ pills; told + medication + A1C = told ∪ insulin ∪ pills ∪ A1C ≥ 6.5%; laboratory = (A1C ≥ 6.5%) ∪ insulin ∪ pills. All four rungs were fitted on one identical sample (n = 5,790; 758 events) with complete told-diagnosis, medication and A1C data — 241 of 6,031 participants lacked A1C.

**Models.** The count model (CMM3 with the diabetes component replaced by each definition) was refit with the primary covariate set on the identical sample. Duration bands (< 10, 10–19, ≥ 20 years among the 950 diabetics with duration data; "none" for non-diabetics) replaced the diabetes indicator in a full-sample model adjusted for the primary covariates plus hypertension and obesity; a within-diabetics model used the bands with the < 10-year band as reference and the primary covariates only; and an age-adjusted ordinal trend model scored the bands 1–3 (Table S5, Panel B). A model containing both the diabetes indicator and the duration bands is rank-deficient in these data (every diabetic with a duration belongs to exactly one band, so the indicator is collinear with the band dummies) and is therefore not reported. Wald tests use `regTermTest` with denominator df from the model residual (F(3, 18) full sample; F(2, 21) within diabetics).

### M8. NHIS composite outcome skip-rule verification

The questionnaire's skip rule — the diagnosis item is asked only when surgery is not reported — was verified empirically in the analysis record: in the analytic sample, all 4,330 respondents reporting surgery in the 2023 Sample-Adult file were never asked the diagnosis item, so the composite's 6,113 events equal exactly the 4,059 surgery events plus the 2,054 diagnosis-only events, with no double counting (crosstab archived in the code release). The composite is a self-reported history measure — not objective cataract prevalence and not an incidence measure.
