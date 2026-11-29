# Supplementary Information

**Diabetes is the predominant component of the three-condition cardiometabolic multimorbidity association with cataract-surgery history: a direct test of the equal-per-condition assumption in two US national surveys**

Jianhuang Huang, Jing Wang

## Figure S1. Participant flow

![Participant flow through the NHANES and NHIS analytic samples](../figures/FigS1_flow.png){w=12.2}

NHANES interview (7,081 aged ≥ 40 years) → MEC examination (6,797; 2,934 in 2005–2006 and 3,863 in 2007–2008) → outcome- and covariate-complete chains ending in S2 (6,031), S1 (5,766) and S0 (5,366), plus the cataract-only robustness sample S2c (6,076); and the NHIS 2023 chain to 17,613.

## Figure S2. Directed acyclic graph of the assumed causal structure

![Directed acyclic graph showing confounders and sensitivity adjustment rungs](../figures/FigS2_v4_DAG.png){w=16.2}

## Table S1. Model performance and cross-validation (AMD, age-related macular degeneration)

**Panel A. Cross-validated ΔAUC by age-spline basis specification (fold means, 95% t-intervals; differences between specifications < 0.0001).**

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

**Panel B. Pooled out-of-fold discrimination and calibration.**

| Cohort / outcome | Model | Weighted AUC | Weighted Brier | Calibration slope | Calibration intercept |
|---|---|---|---|---|---|
| NHANES cataract (n = 6,031; 791 events) | Base | 0.884 | 0.0633 | 0.987 | −0.018 |
| NHANES cataract (n = 6,031; 791 events) | Count | 0.884 | 0.0632 | 0.985 | −0.021 |
| NHANES cataract (n = 6,031; 791 events) | Components | 0.886 | 0.0625 | 0.983 | −0.024 |
| NHANES cataract (n = 6,031; 791 events) | Saturated | 0.885 | 0.0628 | 0.977 | −0.034 |
| NHIS cataract (n = 17,613; 4,059 events) | Base | 0.864 | 0.1051 | 0.995 | −0.004 |
| NHIS cataract (n = 17,613; 4,059 events) | Count | 0.868 | 0.1041 | 0.995 | −0.004 |
| NHIS cataract (n = 17,613; 4,059 events) | Components | 0.869 | 0.1039 | 0.995 | −0.005 |
| NHIS cataract (n = 17,613; 4,059 events) | Saturated | 0.869 | 0.1039 | 0.993 | −0.006 |
| NHANES AMD (n = 6,031; 227 events) | Base | 0.796 | 0.0286 | 0.924 | −0.212 |
| NHANES AMD (n = 6,031; 227 events) | Count | 0.794 | 0.0286 | 0.918 | −0.230 |
| NHANES AMD (n = 6,031; 227 events) | Components | 0.793 | 0.0286 | 0.907 | −0.259 |
| NHANES AMD (n = 6,031; 227 events) | Saturated | 0.793 | 0.0287 | 0.895 | −0.293 |
| NHIS AMD (n = 17,613; 735 events) | Base | 0.769 | 0.0307 | 0.977 | −0.066 |
| NHIS AMD (n = 17,613; 735 events) | Count | 0.773 | 0.0307 | 0.975 | −0.071 |
| NHIS AMD (n = 17,613; 735 events) | Components | 0.772 | 0.0307 | 0.970 | −0.087 |
| NHIS AMD (n = 17,613; 735 events) | Saturated | 0.771 | 0.0307 | 0.962 | −0.111 |

**Panel C. Design-aware ΔAUC (percentile intervals from 1,000 PSU-within-strata multiplicity-weight resamples, seed 20261110; survey design propagated without refitting folds).**

| Comparison | NHANES cataract (n = 6,031; 791 events) | NHIS cataract (n = 17,613; 4,059 events) | NHANES AMD (n = 6,031; 227 events) | NHIS AMD (n = 17,613; 735 events) |
|---|---|---|---|---|
| count − base | +0.0005 (−0.0007, +0.0015) | +0.0040 (+0.0026, +0.0054) | −0.0019 (−0.0041, +0.0003) | +0.0036 (−0.0003, +0.0074) |
| components − count | +0.0017 (−0.0001, +0.0033) | +0.0014 (+0.0006, +0.0022) | −0.0018 (−0.0038, +0.0002) | −0.0006 (−0.0016, +0.0004) |
| saturated − count | +0.0008 (−0.0009, +0.0026) | +0.0012 (+0.0004, +0.0021) | −0.0018 (−0.0057, +0.0020) | −0.0021 (−0.0037, −0.0005) |

## Table S2. Standardised prevalences, within-count differences and composition shares (D, diabetes; H, hypertension; O, obesity)

**Panel A. Standardised prevalence by composition (g-computation; 1,000-resample percentile intervals).**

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

**Panel B. Within-count absolute differences in standardised prevalence (percentage points).**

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

**Panel C. Weighted population share by composition cell.**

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

## Table S3. Constraint tests and direct within-count OR-ratio contrasts (D, diabetes; H, hypertension; O, obesity)

**Panel A. Self-reported AMD design-based constraint tests (unadjusted; F = χ²/q using design residual degrees of freedom).**

| Survey / sample | H₀ (constraint) | q | χ² | F(q, df_resid) | P |
|---|---|---|---|---|---|
| NHANES S2 (n = 6,031; 227 events) | β_D = β_H = β_O | 2 | 0.666 | F(2, 20) = 0.333 | 0.721 |
| NHANES S2 (n = 6,031; 227 events) | All interaction terms = 0 | 4 | 7.106 | F(4, 16) = 1.777 | 0.183 |
| NHANES S2 (n = 6,031; 227 events) | Coefficients proportional to 1, 2, 3 | 6 | 7.884 | F(6, 16) = 1.314 | 0.307 |
| NHIS 2023 (n = 17,613; 735 events) | β_D = β_H = β_O | 2 | 0.669 | F(2, 596) = 0.335 | 0.716 |
| NHIS 2023 (n = 17,613; 735 events) | All interaction terms = 0 | 4 | 1.782 | F(4, 592) = 0.446 | 0.776 |
| NHIS 2023 (n = 17,613; 735 events) | Coefficients proportional to 1, 2, 3 | 6 | 2.360 | F(6, 592) = 0.393 | 0.883 |

**Panel B. Direct within-count OR-ratio contrasts (post hoc exploratory; Holm-adjusted P values for the four diabetes-containing versus diabetes-free contrasts per outcome).**

| Cohort / outcome (n; events) | Contrast | OR ratio | 95% CI | P | Holm-adjusted P |
|---|---|---|---|---|---|
| NHANES S2 / self-reported AMD (6,031; 227) | D vs H | 0.485 | 0.196–1.201 | 0.0908 | 0.316 |
| NHANES S2 / self-reported AMD (6,031; 227) | D vs O | 0.443 | 0.154–1.275 | 0.1026 | 0.316 |
| NHANES S2 / self-reported AMD (6,031; 227) | H vs O | 0.915 | 0.465–1.801 | 0.7801 | — |
| NHANES S2 / self-reported AMD (6,031; 227) | DH vs DO | 0.784 | 0.372–1.652 | 0.4882 | — |
| NHANES S2 / self-reported AMD (6,031; 227) | DH vs HO | 1.404 | 0.654–3.015 | 0.3466 | 0.347 |
| NHANES S2 / self-reported AMD (6,031; 227) | DO vs HO | 1.792 | 0.886–3.621 | 0.0789 | 0.316 |
| NHANES S2 / cataract (6,031; 791) | D vs H | 2.500 | 1.380–4.527 | 0.0011 | 0.0021 |
| NHANES S2 / cataract (6,031; 791) | D vs O | 2.879 | 1.622–5.109 | 9.31 × 10⁻⁵ | 0.0004 |
| NHANES S2 / cataract (6,031; 791) | H vs O | 1.151 | 0.707–1.875 | 0.5398 | — |
| NHANES S2 / cataract (6,031; 791) | DH vs DO | 0.917 | 0.472–1.782 | 0.7830 | — |
| NHANES S2 / cataract (6,031; 791) | DH vs HO | 2.075 | 1.161–3.710 | 0.0077 | 0.0077 |
| NHANES S2 / cataract (6,031; 791) | DO vs HO | 2.262 | 1.390–3.680 | 0.0004 | 0.0011 |
| NHIS / cataract composite (17,613; 6,113) | D vs H | 1.483 | 1.045–2.105 | 0.0270 | 0.0540 |
| NHIS / cataract composite (17,613; 6,113) | D vs O | 1.593 | 1.112–2.281 | 0.0109 | 0.0328 |
| NHIS / cataract composite (17,613; 6,113) | H vs O | 1.074 | 0.897–1.285 | 0.4361 | — |
| NHIS / cataract composite (17,613; 6,113) | DH vs DO | 1.180 | 0.773–1.800 | 0.4429 | — |
| NHIS / cataract composite (17,613; 6,113) | DH vs HO | 1.811 | 1.471–2.230 | 1.98 × 10⁻⁸ | < 10⁻⁴ |
| NHIS / cataract composite (17,613; 6,113) | DO vs HO | 1.535 | 1.036–2.276 | 0.0324 | 0.0540 |
| NHIS / cataract surgery (17,613; 4,059) | D vs H | 1.356 | 0.940–1.956 | 0.1026 | 0.2052 |
| NHIS / cataract surgery (17,613; 4,059) | D vs O | 1.637 | 1.099–2.438 | 0.0152 | 0.0457 |
| NHIS / cataract surgery (17,613; 4,059) | H vs O | 1.207 | 0.974–1.496 | 0.0855 | — |
| NHIS / cataract surgery (17,613; 4,059) | DH vs DO | 1.355 | 0.840–2.184 | 0.2119 | — |
| NHIS / cataract surgery (17,613; 4,059) | DH vs HO | 1.707 | 1.360–2.144 | 3.96 × 10⁻⁶ | < 10⁻⁴ |
| NHIS / cataract surgery (17,613; 4,059) | DO vs HO | 1.260 | 0.796–1.994 | 0.3225 | 0.323 |

## Table S4. SES/access ladder and sample-definition stability

**Panel A. SES/access ladder (CMM3; available-case; post hoc exploratory).**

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
| NHIS cataract | M5 + uncapped poverty ratio | 17,613 | 4,059 | 1.37 (1.30–1.46) | 2.55 × 10⁻²⁴ |
| NHIS AMD | M5 + uncapped poverty ratio | 17,613 | 735 | 1.24 (1.13–1.37) | 6.32 × 10⁻⁶ |
| NHIS cataract | M6 + any insurance | 17,591 | 4,058 | 1.37 (1.29–1.45) | 1.64 × 10⁻²³ |
| NHIS AMD | M6 + any insurance | 17,591 | 734 | 1.24 (1.13–1.37) | 1.03 × 10⁻⁵ |
| NHIS cataract | M7 + eye examination | 17,576 | 4,054 | 1.34 (1.26–1.42) | 6.62 × 10⁻²¹ |
| NHIS AMD | M7 + eye examination | 17,576 | 733 | 1.21 (1.10–1.33) | 1.19 × 10⁻⁴ |

**Panel B. Sample-definition stability of the CMM3–cataract association (NHANES; criterion precommitted in the re-analysis plan: unchanged direction, |Δ log-OR| < 0.10 vs S0 and overlapping 95% CIs; largest observed |Δ log-OR| = 0.071).**

| Sample | Additional requirements | n (events) | OR (95% CI) | P | Δ log-OR vs S0 |
|---|---|---|---|---|---|
| S0 | CMM4 lipids + CRP + income | 5,366 (698) | 1.21 (1.04–1.40) | 0.0147 | reference |
| S1 | CMM4 lipids | 5,766 (753) | 1.18 (1.03–1.36) | 0.0209 | −0.02 |
| S2 | CMM3 components only | 6,031 (791) | 1.19 (1.04–1.36) | 0.0157 | −0.015 |

**Panel C1. Age-stratified estimates (CMM3 → cataract-surgery history; post hoc exploratory; NHIS eye items were asked at age ≥ 45 years).**

| Age stratum | NHANES n (events) | NHANES OR (95% CI) | P | NHIS n (events) | NHIS OR (95% CI) | P |
|---|---|---|---|---|---|---|
| 40/45–59 | 3,001 (40) | 1.04 (0.58–1.86) | 0.896 | 6,004 (142) | 1.67 (1.34–2.08) | 5.96 × 10⁻⁶ |
| 60–69 | 1,465 (151) | 1.39 (1.03–1.87) | 0.0324 | 5,250 (709) | 1.39 (1.26–1.54) | 2.60 × 10⁻¹⁰ |
| ≥ 70 | 1,565 (600) | 1.13 (0.97–1.31) | 0.109 | 6,359 (3,208) | 1.26 (1.18–1.35) | 9.37 × 10⁻¹¹ |

**Panel C2. Age-interaction and cross-survey interaction-contrast tests.**

| Test | Statistic | P |
|---|---|---|
| Age × CMM3 interaction, NHANES | χ²(2) = 1.45 | 0.48 |
| Age × CMM3 interaction, NHIS | χ²(2) = 8.25 | 0.016 |
| Cross-survey contrast in age interaction, youngest vs oldest | z = −1.43 | 0.15 |

## Table S5. Diabetes-definition ladder and diagnosed-diabetes duration analyses

**Panel A. Diabetes-definition ladder (one identical NHANES sample; CMM3 → cataract-surgery history; 241 of 6,031 participants lacked A1C).**

| Diabetes definition | n (events) | Diabetes prevalence, % | OR (95% CI) | P |
|---|---|---|---|---|
| Told diagnosis (primary) | 5,790 (758) | 15.8 | 1.19 (1.03–1.37) | 0.018 |
| Told + medication (insulin or oral agents) | 5,790 (758) | 16.5 | 1.18 (1.02–1.35) | 0.026 |
| Told + medication + A1C ≥ 6.5% | 5,790 (758) | 20.4 | 1.15 (1.01–1.32) | 0.041 |
| Laboratory (A1C ≥ 6.5% or medication) | 5,790 (758) | 19.2 | 1.15 (1.01–1.31) | 0.043 |

**Panel B. Diagnosed-diabetes duration (950 diabetics with duration data, 210 events; full-sample models include non-diabetics as the reference category and exclude eight diabetics with missing duration, including one cataract event).**

| Analysis | n (events) | Estimate | 95% CI / SE | P |
|---|---|---|---|---|
| Weighted surgery prevalence, < 10 years since diagnosis | 510 (84) | 15.0% | SE 1.6 | — |
| Weighted surgery prevalence, 10–19 years | 273 (68) | 24.7% | SE 3.4 | — |
| Weighted surgery prevalence, ≥ 20 years | 167 (58) | 36.9% | SE 5.0 | — |
| Duration band < 10 years vs no diabetes (full sample) | 6,023 (790) | OR 1.60 | 1.16–2.20 | 0.006 |
| Duration band 10–19 years vs no diabetes (full sample) | 6,023 (790) | OR 2.89 | 1.89–4.42 | 5.1 × 10⁻⁵ |
| Duration band ≥ 20 years vs no diabetes (full sample) | 6,023 (790) | OR 3.55 | 2.08–6.06 | 1.0 × 10⁻⁴ |
| Wald test, duration bands (full sample) | 6,023 (790) | F(3, 18) = 16.10 | — | 2.5 × 10⁻⁵ |
| Within diabetics: 10–19 vs < 10 years | 950 (210) | OR 1.79 | 1.24–2.59 | 0.003 |
| Within diabetics: ≥ 20 vs < 10 years | 950 (210) | OR 2.23 | 1.15–4.34 | 0.020 |
| Wald test, duration bands (within diabetics) | 950 (210) | F(2, 21) = 6.47 | — | 6.5 × 10⁻³ |
| Age-adjusted ordinal trend, per band step (within diabetics) | 950 (210) | OR 1.53 | 1.13–2.08 | 0.0086 |

## Table S6. Direct component-specific coefficient-contrast tests

**Panel A. Mutually adjusted main-effects model with primary exposure definitions.**

| Survey | Contrast | OR ratio | 95% CI | F(1, df_resid) | P |
|---|---|---|---|---|---|
| NHANES S2 (n = 6,031; 791 events) | Diabetes vs hypertension | 2.31 | 1.59–3.36 | F(1, 20) = 21.77 | 1.5 × 10⁻⁴ |
| NHANES S2 (n = 6,031; 791 events) | Diabetes vs obesity | 2.53 | 1.78–3.60 | F(1, 20) = 30.30 | 2.2 × 10⁻⁵ |
| NHIS 2023 (n = 17,613; 4,059 events) | Diabetes vs hypertension | 1.51 | 1.25–1.81 | F(1, 596) = 19.25 | 1.4 × 10⁻⁵ |
| NHIS 2023 (n = 17,613; 4,059 events) | Diabetes vs obesity | 1.73 | 1.44–2.08 | F(1, 596) = 34.42 | 7.4 × 10⁻⁹ |

**Panel B. Joint exposure definitions on one identical sample (n = 5,784; 756 events; exploratory robustness checks; P values unadjusted for multiplicity).**

| Definition | Contrast | OR ratio | 95% CI | F(1, df_resid) | P |
|---|---|---|---|---|---|
| Primary (told D + measured HTN) | Diabetes vs hypertension | 2.38 | 1.64–3.45 | F(1, 20) = 23.49 | 9.8 × 10⁻⁵ |
| Primary (told D + measured HTN) | Diabetes vs obesity | 2.51 | 1.78–3.53 | F(1, 20) = 31.49 | 1.7 × 10⁻⁵ |
| Laboratory D + self-told HTN | Diabetes vs hypertension | 1.52 | 1.15–2.00 | F(1, 20) = 10.01 | 4.9 × 10⁻³ |
| Laboratory D + self-told HTN | Diabetes vs obesity | 2.06 | 1.51–2.82 | F(1, 20) = 23.30 | 1.0 × 10⁻⁴ |
| Laboratory D + treat-aware HTN | Diabetes vs hypertension | 1.59 | 1.15–2.20 | F(1, 20) = 8.99 | 7.1 × 10⁻³ |
| Laboratory D + treat-aware HTN | Diabetes vs obesity | 2.07 | 1.51–2.84 | F(1, 20) = 23.06 | 1.1 × 10⁻⁴ |

## Table S7. Selection and exposure-definition sensitivity analyses

**Panel A1. Inverse-probability-of-completion weighting diagnostics (completion model: age, sex, race/ethnicity and cycle; examined base n = 6,797; 6,031 completers).**

| Diagnostic | Value |
|---|---|
| Weight median among non-completers | 1.16 |
| Weight 95th percentile among non-completers | 1.28 |
| Weight maximum among non-completers | 1.28 (99th-percentile trim not reached) |
| Effective sample size, completers (design weights) | 3,688 |
| Effective sample size, full weighted base | 6,777 |

**Panel A2. Covariate balance before and after inverse-probability-of-completion weighting.**

| Covariate | Mean, completers | Mean, weighted combined | SMD |
|---|---|---|---|
| Age, years | 56.58 | 57.23 | 0.054 |
| Male, % | 0.475 | 0.470 | −0.011 |
| Non-Hispanic White, % | 0.764 | 0.754 | −0.022 |
| Non-Hispanic Black, % | 0.101 | 0.106 | 0.016 |
| Other race/ethnicity, % | 0.048 | 0.052 | 0.020 |
| Later cycle (2007–2008), % | 0.508 | 0.507 | −0.002 |

**Panel A3. Association estimates with and without inverse-probability-of-completion weighting (S2: n = 6,031; 791 cataract-surgery events; 227 self-reported AMD events).**

| Outcome | Survey-weighted, no completion weighting, OR (95% CI) | IPW-completion OR (95% CI) |
|---|---|---|
| Cataract-surgery history | 1.19 (1.04–1.36) | 1.18 (1.03–1.36) |
| Self-reported AMD | 1.13 (0.93–1.37) | 1.15 (0.95–1.39) |

**Panel B1. Blood-pressure reading-selection diagnostics (primary: mean of readings 2–4; alternative: mean of all valid readings 1–4; valid values > 0).**

| Diagnostic | Value |
|---|---|
| Participants with only a first reading valid | 0 of 6,031 |
| Discordance between primary and all-readings definitions | 151 of 6,031 (2.5%): 112 hypertensive only under all-readings, 39 only under primary |
| Hypertension prevalence, unweighted | 26.1% (primary) vs 27.3% (all-readings) |
| Participants with a valid fourth reading but unavailable readings 2–3 | 24 of 6,014 |

**Panel B2. Association estimates under alternative blood-pressure definitions (full S2).**

| Definition (full S2) | n (events) | OR (95% CI) | P |
|---|---|---|---|
| Primary (readings 2–4) | 6,031 (791) | 1.19 (1.04–1.36) | 0.016 |
| All available readings | 6,031 (791) | 1.19 (1.02–1.37) | 0.024 |

**Panel B3. Routine-reading sensitivity analysis (identical sample with both definitions computable, n = 6,014; 787 events).**

| Definition (identical sample, n = 6,014) | Hypertension prevalence, % | OR (95% CI) | P |
|---|---|---|---|
| Primary (readings 2–4) | 26.0 | 1.19 (1.04–1.37) | 0.012 |
| Routine readings 1–3 | 27.4 | 1.20 (1.04–1.37) | 0.015 |

**Panel C. Joint exposure-definition count models (one identical sample, n = 5,784; 756 cataract-surgery events; exploratory).**

| Exposure definition | Diabetes, % | Hypertension, % | OR (95% CI) | P |
|---|---|---|---|---|
| Primary (told diabetes + measured hypertension) | 15.7 | 25.7 | 1.19 (1.03–1.37) | 0.018 |
| Laboratory diabetes + self-told hypertension | 20.3 | 45.4 | 1.21 (1.04–1.40) | 0.014 |
| Laboratory diabetes + treat-aware hypertension | 20.3 | 54.8 | 1.20 (1.04–1.40) | 0.018 |

## Table S8. Prespecified CMM4/CRP anchors and objective retinal AMD

**Panel A. Prespecified anchor analyses on anchor sample S0 (n = 5,366; 698 cataract-surgery events; 196 self-reported AMD events; CRP indirect component = total minus direct log-odds coefficient, with 1,000 stratified PSU-bootstrap replicates).**

| Analysis | Estimate | 95% CI | P / qualification |
|---|---|---|---|
| CMM4 → cataract-surgery history | OR 1.12 | 0.99–1.26 | raw P = 0.073; Holm-adjusted P = 0.12 |
| CMM4 → self-reported AMD | OR 1.15 | 0.99–1.32 | raw P = 0.061; Holm-adjusted P = 0.12 |
| CMM4 → log₂-CRP (a-path) | +0.525 log₂-units per condition | 0.468–0.585 | P ≈ 3 × 10⁻¹³ |
| Cataract indirect component (total − direct) | +0.011 | −0.011 to 0.032 | percentile bootstrap; crosses zero |
| AMD indirect component | −0.020 | −0.053 to 0.009 | percentile bootstrap; crosses zero |

**Panel B1. Objective retinal AMD (NHANES grading; grading available for 5,276 examined participants with complete CMM3 data; complete-covariate sample n = 5,273; MEC weight retained because no dedicated photographic-subsample weight is available).**

| Analysis | n | Events | OR (95% CI) | P |
|---|---|---|---|---|
| Any ARM (graded level ≥ 1) | 5,273 | 401 | 1.02 (0.85–1.24) | 0.79 |
| Late ARM | 5,273 | 48 | 0.89 (0.59–1.35) | 0.57 |

**Panel B2. Gradable-versus-non-gradable comparison.**

| Characteristic | Gradable | Non-gradable |
|---|---|---|
| Age, mean years | 56.1 | 61.1 |
| Diabetes, % | 10.5 | 20.4 |
| Cataract-surgery history, % | 8.8 | 20.9 |

## Table S9. Crude versus adjusted survey-weighted estimates

**Panel A. Count model (primary cataract-surgery samples).**

| Survey | Crude, no covariates, OR (95% CI) | Adjusted (primary), OR (95% CI) |
|---|---|---|
| NHANES S2 | 1.39 (1.26–1.53) | 1.19 (1.04–1.36) |
| NHIS 2023 | 1.38 (1.33–1.44) | 1.35 (1.27–1.43) |

**Panel B. Component-only mutually adjusted OR (without demographic covariates).**

| Survey | Exposure | No covariates, OR (95% CI) | Adjusted (primary), OR (95% CI) |
|---|---|---|---|
| NHANES S2 | Diabetes | 3.01 (2.39–3.80) | 2.23 (1.72–2.90) |
| NHANES S2 | Hypertension | 1.96 (1.59–2.41) | 0.97 (0.73–1.28) |
| NHANES S2 | Obesity | 0.58 (0.48–0.70) | 0.88 (0.70–1.12) |
| NHIS 2023 | Diabetes | 1.91 (1.70–2.13) | 1.89 (1.65–2.16) |
| NHIS 2023 | Hypertension | 2.26 (2.06–2.47) | 1.25 (1.12–1.40) |
| NHIS 2023 | Obesity | 0.63 (0.57–0.68) | 1.09 (0.98–1.22) |
