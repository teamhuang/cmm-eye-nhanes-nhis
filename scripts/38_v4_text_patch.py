# -*- coding: utf-8 -*-
"""38_v4_text_patch.py -- apply the v4 revision edits to the main manuscript and cover letter.
Every patch is an exact-string replacement; misses are reported and must be zero before use.
"""
import io

ROOT = r"H:\眼科论文\眼科2"
MAIN = ROOT + r"\眼科2_v4_main.md"
COVER = ROOT + r"\Cover_Letter_v4.md"

MAIN_PATCHES = [
# --- title -------------------------------------------------------------------
("# Diabetes carries the association between cardiometabolic multimorbidity and cataract-surgery history: a direct test of the equal-per-condition assumption in two US national surveys",
 "# Diabetes is the predominant component of the cardiometabolic-multimorbidity association with cataract-surgery history: a direct test of the equal-per-condition assumption in two US national surveys"),
# --- abstract results ----------------------------------------------------------
("""Under mutual adjustment the association was carried by diabetes (OR 2.23, 1.72\u20132.90 in NHANES; 1.89, 1.65\u20132.16 in NHIS), not hypertension or obesity. At the same count, diabetes-containing combinations exceeded diabetes-free ones by odds-ratio factors of 2.08\u20132.88 in NHANES and 1.48\u20131.81 under the NHIS composite outcome, with standardised prevalence differences up to +6.8 percentage points (95% CI 3.5\u201310.1).""",
 """In mutually adjusted models diabetes showed the strongest association in both surveys (OR 2.23, 1.72\u20132.90 in NHANES; 1.89, 1.65\u20132.16 in NHIS), directly exceeding hypertension (OR ratios 2.31, 1.59\u20133.36 and 1.51, 1.25\u20131.81) and obesity (2.53 and 1.73), while hypertension showed a smaller association in NHIS and obesity no clear independent association in either survey. At the same count, diabetes-containing combinations exceeded diabetes-free ones by odds-ratio factors of 2.08\u20132.88 in NHANES and 1.48\u20131.81 under the NHIS composite, with a standardised prevalence difference of +6.8 percentage points (95% CI 3.5\u201310.1) for diabetes versus hypertension at count 1 in NHANES."""),
# --- abstract conclusions ------------------------------------------------------
("**Conclusions.** The multimorbidity\u2013cataract-surgery association is diabetes-driven: a condition count conceals composition heterogeneity that is already recorded wherever a count is computed.",
 "**Conclusions.** The multimorbidity\u2013cataract-surgery association is predominantly diabetes-driven: a condition count conceals composition heterogeneity that is already recorded wherever a count is computed."),
# --- 3.3 mutual adjustment -----------------------------------------------------
("""In the mutually adjusted main-effects model, the CMM3 association is carried by diabetes: NHANES OR 2.23 (95% CI 1.72\u20132.90, P = 3.2 \u00d7 10\u207b\u2076) vs hypertension 0.97 (0.73\u20131.28) and obesity 0.88 (0.70\u20131.12); NHIS OR 1.89 (1.65\u20132.16) vs hypertension 1.25 (1.12\u20131.40) and obesity 1.09 (0.98\u20131.22) (Figure 1). The count's OR of 1.19/1.35 averages a diabetes signal roughly twice as large as the other components' contributions with non-significant or weak hypertension/obesity terms. This is a statement about relative coefficients, not a claim of single-disease causation.""",
 """In the mutually adjusted main-effects model, diabetes showed the strongest association in both surveys: NHANES OR 2.23 (95% CI 1.72\u20132.90, P = 3.2 \u00d7 10\u207b\u2076) vs hypertension 0.97 (0.73\u20131.28) and obesity 0.88 (0.70\u20131.12); NHIS OR 1.89 (1.65\u20132.16) vs hypertension 1.25 (1.12\u20131.40) and obesity 1.09 (0.98\u20131.22) (Figure 1). Direct coefficient-difference tests in the same model confirmed the heterogeneity that the count assumes away: diabetes exceeded hypertension by OR ratios of 2.31 (1.59\u20133.36; F(1, 20) = 21.77, P = 1.5 \u00d7 10\u207b\u2074) in NHANES and 1.51 (1.25\u20131.81; F(1, 596) = 19.25, P = 1.4 \u00d7 10\u207b\u2075) in NHIS \u2014 where hypertension itself was significant but smaller \u2014 and exceeded obesity by 2.53 (1.78\u20133.60; F(1, 20) = 30.30, P = 2.2 \u00d7 10\u207b\u2075) and 1.73 (1.44\u20132.08; F(1, 596) = 34.42, P = 7.4 \u00d7 10\u207b\u2079). Obesity showed no clear independent association in either survey. The count's OR of 1.19/1.35 therefore averages a diabetes signal roughly twice as large as the other components' contributions. These are statements about relative coefficients, not a claim of single-disease causation."""),
# --- discussion P1 numbers -----------------------------------------------------
("with standardised prevalence differences of up to 6.8 points.",
 "with standardised prevalence differences of +4.9 to +7.6 points in NHANES and up to +8.6 points under the NHIS composite."),
# --- discussion P2 -------------------------------------------------------------
("""The pattern is clinically coherent. Diabetes carried the mutually adjusted association in both surveys (OR 2.23 and 1.89), consistent with its established role in lens disease [7], and the excess was concentrated in every diabetes-containing composition rather than in a single cell.""",
 """The pattern is clinically coherent. Diabetes showed the strongest mutually adjusted association in both surveys (OR 2.23 and 1.89), consistent with its established role in lens disease [7]; direct coefficient-difference tests confirm that diabetes exceeds hypertension (OR ratios 1.51\u20132.31) and obesity (1.73\u20132.53) in both surveys, and the excess is concentrated in every diabetes-containing composition rather than in a single cell."""),
# --- conclusion ----------------------------------------------------------------
("""In two nationally representative US surveys, the equal-per-condition assumption behind cardiometabolic-disease counts was not supported for a history of cataract surgery, and the association was concentrated in diabetes-containing compositions. The finding is hypothesis-generating: it comes from post hoc composition analyses, the design is cross-sectional, and the endpoint is treated disease. Within those limits, composition-level reporting alongside counts \u2014 with explicit ascertainment definitions \u2014 is a low-cost way to make an implicit homogeneity assumption testable. Whether composition improves prediction is a separate question; in these data it did not, with incremental discrimination of at most \u22480.004 AUC over demographic covariates. Self-reported AMD, graded AMD and the CRP decomposition remained negative and bound, but do not overturn, this reading.""",
 """In two nationally representative US surveys, the equal-per-condition assumption behind cardiometabolic-disease counts was not supported for cataract-surgery history. Diabetes was the predominant component associated with the outcome, and disease composition distinguished several combinations sharing the same count. These exploratory findings \u2014 from post hoc composition analyses, in a cross-sectional design with a treated-disease endpoint \u2014 support reporting disease composition alongside conventional counts, with explicit ascertainment definitions. They do not establish prediction value, which was negligible here, nor extend to AMD or an inflammatory pathway. Prospective and independent validation is needed."""),
# --- 2.2 exposure append -------------------------------------------------------
("diagnosed diabetes duration was derived as current age minus age at diagnosis (DID040) and examined descriptively (Section 3.5).",
 "diagnosed diabetes duration was derived as current age minus age at diagnosis (DID040) and examined descriptively; and the measured-hypertension definition was audited against averaging all available readings including the first (Section 3.5e)."),
# --- 3.5(b) ordinal trend ------------------------------------------------------
("""and within diabetics the \u2265 20-year band carried 2.23 (1.15\u20134.34) times the odds of the < 10-year band (F(2, 21) = 6.47, P = 6.5 \u00d7 10\u207b\u00b3). This gradient is compatible with cumulative hyperglycaemic exposure;""",
 """and within diabetics the \u2265 20-year band carried 2.23 (1.15\u20134.34) times the odds of the < 10-year band (F(2, 21) = 6.47, P = 6.5 \u00d7 10\u207b\u00b3); an age-adjusted ordinal trend gives 1.53 (1.13\u20132.08) per band step (P = 0.0086), so the gradient is not an age artefact (Supplementary Tables S15 and S16). This gradient is compatible with cumulative hyperglycaemic exposure;"""),
# --- 3.5(d) IPW diagnostics ----------------------------------------------------
("""**(d) Selection weighting and SES/access rungs.** Inverse-probability-of-completion weighting (effective sample size 3,760 vs 3,688 for complete cases) changed the primary estimates by less than the interval width: cataract 1.19 \u2192 1.18 (1.03\u20131.36); AMD 1.13 \u2192 1.15 (0.95\u20131.39).""",
 """**(d) Selection weighting and SES/access rungs.** Inverse-probability-of-completion weighting changed the primary estimates by less than the interval width: cataract 1.19 \u2192 1.18 (1.03\u20131.36); AMD 1.13 \u2192 1.15 (0.95\u20131.39). Recomputed completion-model diagnostics are well behaved: non-completer weights have median 1.16 and maximum 1.28 (so no effective trimming), and post-weighting standardised mean differences on the completion covariates are all \u2264 0.054 (Supplementary Table S18); this weighting is a selection sensitivity, not proof that selection bias is removed."""),
# --- 3.5(e) new BP-audit block -------------------------------------------------
("\n\n### 3.6 Secondary outcomes and prespecified anchors",
 "\n\n**(e) Blood-pressure reading-selection audit (post hoc exploratory).** The measured-hypertension definition averages readings 2\u20134 (BPXSY2\u20134), excluding first readings. An audit found no participant in the analytic sample with only a first reading valid; a definition averaging all available readings disagreed with the primary definition for only 151 of 6,031 participants (2.5%), the hypertension prevalence differed by 1.2 points (26.1% vs 27.3% unweighted), and the count OR was identical \u2014 1.19 (1.04\u20131.36) primary vs 1.19 (1.02\u20131.37) all-readings on the same full sample (Supplementary Table S19).\n\n### 3.6 Secondary outcomes and prespecified anchors"),
# --- limitations: exposure -----------------------------------------------------
("The measured-hypertension definition averages the second through fourth blood-pressure readings; an audit of that choice against the official measurement protocol is a listed follow-up item.",
 "The measured-hypertension definition averages the second through fourth blood-pressure readings; an audit against averaging all available readings found identical estimates (1.19 vs 1.19) with 2.5% discordance and no participant having only a first reading (Section 3.5e)."),
# --- limitations: confounding --------------------------------------------------
("The eye-examination rung may act as mediator or collider rather than confounder, which is why it is a sensitivity rung only.",
 "The eye-examination rung may act as mediator or collider rather than confounder, which is why it is a sensitivity rung only. The inverse-probability-of-completion weights rely on a parsimonious completion model using only covariates recorded for all examined participants (age, sex, race, cycle) and cannot address selection mechanisms those covariates do not capture."),
# --- renumbering (ORDER MATTERS) -----------------------------------------------
("Supplementary Table S10", "Supplementary Table S11"),   # SES ladder cite (1x)
("Supplementary Table S9", "Supplementary Table S10"),    # contrasts (3x)
("Weighted population shares per cell are in Supplementary Table S8",
 "Weighted population shares per cell are in Supplementary Table S9"),  # shares cite (1x)
("Supplementary Table S8", "Supplementary Table S6"),     # std prevalences (remaining 2x)
("Supplementary Table S7", "Supplementary Table S5"),     # crosstab (1x)
("Supplementary Tables S4 and S11", "Supplementary Tables S4 and S12"),  # prediction (2x)
("Supplementary Table S12", "Supplementary Table S13"),   # stability+age (2x)
]

NEW_SUPP_LIST = """- **S1.** Participant-flow diagram: NHANES interview \u2192 examined \u2192 outcome- and covariate-complete chains ending in S2 (6,031), S1 (5,766) and S0 (5,366), plus S2c (6,076); NHIS chain to 17,613. *(Figure S1.)*
- **S2.** DAG of assumed causal structure with the adjustment rungs M4\u2013M7 and the ascertainment/access arrows defined in Methods 2.4. *(Figure S2.)*
- **S3.** Fixed-basis cross-validated AUC differences (all comparisons, both cohorts and outcomes) \u2014 sensitivity companion to the prediction analysis.
- **S4.** Per-fold cross-validated metrics and the pooled out-of-fold record (per-individual out-of-fold predictions, pooled AUC/Brier, calibration slopes/intercepts).
- **S5.** Empirical crosstab of the NHIS 2023 surgery and diagnosis items, demonstrating the skip rule that underlies the composite outcome.
- **S6.** Standardised prevalence per composition with PSU-bootstrap intervals (corrected g-computation implementation).
- **S7.** All within-count pairwise absolute differences in standardised prevalence.
- **S8.** Bootstrap interval-stability comparison (300 vs 1,000 resamples).
- **S9.** Weighted population share per combination cell.
- **S10.** Direct within-count OR-ratio contrasts for all cohorts and outcomes, with Holm-adjusted P values for the four-contrast primary family.
- **S11.** SES/access adjustment ladder (M4 race/ethnicity; M5 income; M6 insurance; M7 eye examination, NHIS only) for both outcomes in both surveys.
- **S12.** Pooled out-of-fold AUC and Brier scores with design-aware \u0394AUC intervals.
- **S13.** Sample-definition stability across the nested NHANES samples (S0/S1/S2) and age-stratified estimates with the cross-survey age-contrast test.
- **S14.** Supplementary Methods: analysis-plan provenance (tiers and dated amendments, including Amendment F), model specification, the g-computation correction note with root-cause evidence, sensitivity analyses, and the prespecified CMM4/CRP anchor table.
- **S15.** Diabetes-definition ladder (told; told + medication; + A1C \u2265 6.5%; laboratory) on one identical sample.
- **S16.** Diabetes-duration analyses: weighted prevalence by duration, duration bands vs no diabetes, within-diabetics models and the age-adjusted ordinal trend.
- **S17.** Direct coefficient-difference tests in the mutually adjusted main-effects model (\u03b2_D \u2212 \u03b2_H; \u03b2_D \u2212 \u03b2_O), both surveys.
- **S18.** Inverse-probability-of-completion weighting diagnostics: weight distribution and covariate balance.
- **S19.** Blood-pressure reading-selection audit: primary (BPXSY2\u20134 mean) vs all-available-readings definition."""

COVER_PATCHES = [
("""The equal-per-condition constraint was rejected in both surveys (both P < 0.001). The association is carried almost entirely by diabetes (mutually adjusted OR 2.23, 95% CI 1.72\u20132.90, and 1.89, 1.65\u20132.16); at the same count, diabetes-containing combinations exceeded diabetes-free ones by up to 6.8 percentage points of standardised surgery prevalence.""",
 """The equal-per-condition constraint was rejected in both surveys (both P < 0.001). Diabetes is the predominant component (mutually adjusted OR 2.23, 95% CI 1.72\u20132.90, and 1.89, 1.65\u20132.16), directly exceeding hypertension and obesity in design-based coefficient-difference tests (OR ratios 1.51\u20132.53, all P \u2264 0.0002); at the same count, diabetes-containing combinations exceeded diabetes-free ones by +6.8 percentage points of standardised surgery prevalence (95% CI 3.5\u201310.1, diabetes vs hypertension in NHANES)."""),
("""Robustness is documented across a hypertension-definition ladder, a fully self-reported exposure, SES/access adjustment rungs, inverse-probability-of-completion weighting and a composite NHIS outcome; E-values quantify resistance to unmeasured confounding. Secondary outcomes (self-reported and objectively graded AMD) and a prespecified CRP decomposition were null and are reported in full.""",
 """Robustness is documented across hypertension- and diabetes-definition ladders (the latter adding medication and A1C laboratory confirmation), diagnosed-diabetes duration gradients, SES/access adjustment rungs, inverse-probability-of-completion weighting, a blood-pressure reading-selection audit and a composite NHIS outcome; E-values quantify resistance to unmeasured confounding. The secondary outcomes bound the claim \u2014 self-reported AMD showed no composition heterogeneity and was associated only in NHIS, objectively graded AMD was null, and the prespecified CRP decomposition was null \u2014 and are reported in full."""),
]


def apply(path, patches):
    with io.open(path, "r", encoding="utf-8") as f:
        text = f.read()
    misses = 0
    for old, new in patches:
        if old not in text:
            print(f"[MISS] {path.split(chr(92))[-1]}: {old[:70]}...")
            misses += 1
            continue
        text = text.replace(old, new)
    with io.open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"[ok] {path.split(chr(92))[-1]}: {len(patches) - misses}/{len(patches)} patches applied")
    return text


main_text = apply(MAIN, MAIN_PATCHES)
# replace the supplementary list (from the S1 bullet to end of file) wholesale
idx = main_text.find("- **S1.** Participant-flow diagram")
if idx == -1:
    print("[MISS] supplementary list anchor not found")
else:
    main_text = main_text[:idx] + NEW_SUPP_LIST + "\n"
    with io.open(MAIN, "w", encoding="utf-8") as f:
        f.write(main_text)
    print("[ok] supplementary list replaced")

apply(COVER, COVER_PATCHES)
print("done")
