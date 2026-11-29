# -*- coding: utf-8 -*-
"""41_v5_text_patch.py -- apply v5 edits to the main manuscript, cover letter and SI.
Exact-string replacements; misses are reported and must be zero.
"""
import io

ROOT = r"H:\眼科论文\眼科2"

MAIN = ROOT + r"\眼科2_v5_main.md"
COVER = ROOT + r"\Cover_Letter_v5.md"
SI = ROOT + r"\Supplementary_Information_v5.md"

MAIN_PATCHES = [
# abstract conclusions: replace "predominantly diabetes-driven"
("""**Conclusions.** The multimorbidity\u2013cataract-surgery association is predominantly diabetes-driven: a condition count conceals composition heterogeneity that is already recorded wherever a count is computed.""",
 """**Conclusions.** Diabetes was the predominant component associated with cataract-surgery history, and a condition count conceals this composition heterogeneity \u2014 heterogeneity that is already recorded wherever a count is computed."""),
# 3.5(b): soften the age-artefact claim
("""an age-adjusted ordinal trend gives 1.53 (1.13\u20132.08) per band step (P = 0.0086), so the gradient is not an age artefact (Supplementary Tables S15 and S16). This gradient is compatible with cumulative hyperglycaemic exposure; it cannot separate disease severity from detection, but it matches the direction expected if the diabetes association is not purely an access phenomenon at fixed disease status.""",
 """an age-adjusted ordinal trend gives 1.53 (1.13\u20132.08) per band step (P = 0.0086); the gradient persists after adjustment for age, although residual confounding by age at diabetes onset, disease severity and diagnostic ascertainment cannot be excluded (Supplementary Tables S15 and S16). The direction is compatible with cumulative hyperglycaemic exposure but cannot separate disease severity, age at onset and detection; it is what would be expected if the diabetes association were not purely an access phenomenon at fixed disease status."""),
# 3.5(b): append the joint-definition result at the end of the block
("""it is what would be expected if the diabetes association were not purely an access phenomenon at fixed disease status.

**(c) NHIS composite outcome.**""",
 """it is what would be expected if the diabetes association were not purely an access phenomenon at fixed disease status. Simultaneously relaxing both exposure components \u2014 laboratory-defined diabetes (A1C \u2265 6.5% or medication) with self-told or treat-aware hypertension \u2014 left the count association essentially unchanged and slightly stronger: OR 1.21 (1.04\u20131.40) and 1.20 (1.04\u20131.40) versus 1.19 (1.03\u20131.37) for the primary definitions on one identical sample (Supplementary Table S20), so neither the count association nor diabetes' predominance is an artefact of a single exposure definition.

**(c) NHIS composite outcome.**"""),
# 3.5(e): add the routine-readings (1-3) check
("""the count OR was identical \u2014 1.19 (1.04\u20131.36) primary vs 1.19 (1.02\u20131.37) all-readings on the same full sample (Supplementary Table S19).""",
 """the count OR was identical \u2014 1.19 (1.04\u20131.36) primary vs 1.19 (1.02\u20131.37) all-readings on the same full sample. A third definition averaging the three routine readings (1\u20133) gave 1.20 (1.04\u20131.37); the 24 participants whose readings 2\u20133 were unavailable are the cases for whom the protocol's fourth reading applies, and the primary (2\u20134) definition includes that reading for them (Supplementary Table S19)."""),
# discussion P2: hedge cumulative-hyperglycaemia interpretation
("""\u2014 from 15.0% at under 10 years to 36.9% at 20 or more years \u2014 matching the direction expected for cumulative hyperglycaemic exposure, and laboratory confirmation""",
 """\u2014 from 15.0% at under 10 years to 36.9% at 20 or more years \u2014 a direction compatible with, but not proof of, cumulative hyperglycaemic exposure, and laboratory confirmation"""),
# discussion P4: correct the maximum prevalence difference
("in these data those same-count compositions differed by up to 6.8 percentage points of standardised surgery prevalence.",
 "in these data same-count compositions differed by up to 7.6 percentage points of standardised surgery prevalence in NHANES and 8.6 points under the NHIS composite outcome."),
# 2.5: statistical reporting block (SR statistical guidelines)
("""**Integrity.** R 4.3.3 with `survey` (single-threaded locked BLAS); Python 3 with pandas/numpy/pyreadstat; seed 20261110 throughout; warnings captured to a log; null results reported in full; no planned analysis was removed after seeing its result.""",
 """**Statistical reporting.** All hypothesis tests are two-sided with significance level \u03b1 = 0.05; exact P values are reported throughout. Holm correction applies only within the prespecified families (family 1, 2 tests; family 2, 4 tests) and the four-contrast within-count primary family per outcome. Analytic sample sizes and event counts accompany every estimate (Tables 1\u20135), and no observations were excluded beyond the completeness rules of Section 2.1.

**Integrity.** R 4.3.3 with `survey` (single-threaded locked BLAS); Python 3 with pandas/numpy/pyreadstat; seed 20261110 throughout; warnings captured to a log; null results reported in full; no planned analysis was removed after seeing its result."""),
]

COVER_PATCHES = [
("# Cover Letter (v3)", "# Cover Letter (v5)"),
("[Journal name]", "Scientific Reports"),
("""Because composition is already recorded wherever a count is computed, reporting it adds no data-collection burden \u2014 and the counterpoint matters equally: composition improved out-of-fold discrimination by at most 0.004 AUC, so the claim is descriptive and aetiological, not a prediction tool.""",
 """Because composition is already recorded wherever a count is computed, reporting it adds no data-collection burden \u2014 and the counterpoint matters equally: although the count modestly improved discrimination over demographic covariates in NHIS, adding the individual components or the free composition beyond the count produced only small incremental gains in out-of-fold AUC (approximately 0.001\u20130.0014). The value of composition-level reporting here is descriptive and associational rather than predictive or causal."""),
("""All analyses follow a dated written analysis plan; post hoc additions are labelled as such; the analysis record (scripts, plans, seeds, logs and a public audit report) is released with the paper.""",
 """The study is supported by a dated analysis plan and a transparent sequence of documented amendments; prespecified analyses, subsequent cross-survey extensions and post hoc exploratory analyses are explicitly distinguished, and the complete analysis record (scripts, plans, seeds, logs and a public audit report) is publicly available."""),
]

SI_PATCHES = [
# contents line
("""Table S19 (blood-pressure reading-selection audit).""",
 """Table S19 (blood-pressure reading-selection audit); Table S20 (routine-readings blood-pressure check and joint exposure-definition sensitivity)."""),
# M1 amendment F sentence
("""recomputed inverse-probability-weighting diagnostics and a blood-pressure reading-selection audit (scripts 36\u201337; Tables S17\u2013S19).""",
 """recomputed inverse-probability-weighting diagnostics and a blood-pressure reading-selection audit (scripts 36\u201337; Tables S17\u2013S19), and a routine-readings (1\u20133) blood-pressure check with a joint exposure-definition sensitivity (laboratory diabetes \u00d7 self-told or treat-aware hypertension; scripts 39\u201340; Table S20)."""),
# Table S19: add routine-readings rows and explanation
("""A python rebuild check confirmed the stored primary definition is reproduced exactly from the raw BPX files (6,031/6,031). Source: `sr4_bp_audit.csv`.""",
 """A python rebuild check confirmed the stored primary definition is reproduced exactly from the raw BPX files (6,031/6,031). Source: `sr4_bp_audit.csv`.

*Extension (Amendment F, scripts 39\u201340): routine readings 1\u20133.* A third definition averages the three routine readings \u2014 the sequence the measurement protocol administers before a fourth reading is taken when needed. On the identical sample with both definitions computable (n = 6,014; 787 events), 24 participants had a valid first reading with readings 2\u20133 unavailable \u2014 the protocol's fourth-reading cases \u2014 and the primary (2\u20134) definition includes their fourth reading.

| Definition (identical sample, n = 6,014) | Hypertension prevalence, % | OR (95% CI) | P |
|---|---|---|---|
| Primary (readings 2\u20134) | 26.0 | 1.19 (1.04\u20131.37) | 0.012 |
| Routine readings 1\u20133 | 27.4 | 1.20 (1.04\u20131.37) | 0.015 |

## Table S20. Routine-readings blood-pressure check and joint exposure-definition sensitivity (post hoc exploratory; Amendment F)

*Panel A — routine-readings (1\u20133) blood-pressure check* (see extension under Table S19).

*Panel B — joint exposure-definition sensitivity (one identical sample, n = 5,784).*

| Exposure definition | Diabetes % | Hypertension % | OR (95% CI) | P |
|---|---|---|---|---|
| Primary (told diabetes + measured hypertension) | 15.7 | 25.7 | 1.19 (1.03\u20131.37) | 0.018 |
| Laboratory diabetes + self-told hypertension | 20.3 | 45.4 | 1.21 (1.04\u20131.40) | 0.014 |
| Laboratory diabetes + treat-aware hypertension | 20.3 | 54.8 | 1.20 (1.04\u20131.40) | 0.018 |

Laboratory diabetes = told \u221a insulin (DIQ050) \u221a oral agents (DID070) \u221a A1C \u2265 6.5% (LBXGH); self-told hypertension = BPQ020; treat-aware hypertension = measured \u221a BPQ020 \u221a BPQ040A. Simultaneously relaxing both definition components leaves the count association essentially unchanged and slightly stronger (1.19 \u2192 1.20\u20131.21), so neither the association nor diabetes' predominance is an artefact of a single exposure definition. Sources: `sr5_bp_routine_readings.csv` and `sr5_joint_definitions.csv`."""),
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


apply(MAIN, MAIN_PATCHES)
apply(COVER, COVER_PATCHES)
apply(SI, SI_PATCHES)
print("done")
