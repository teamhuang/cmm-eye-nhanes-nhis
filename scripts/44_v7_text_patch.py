# -*- coding: utf-8 -*-
"""44_v7_text_patch.py -- v7 final cross-audit edits. Exact-string replacements; misses must be zero.
"""
import io

ROOT = r"H:\眼科论文\眼科2"
MAIN = ROOT + r"\眼科2_v7_main.md"
COVER = ROOT + r"\Cover_Letter_v7.md"
SI = ROOT + r"\Supplementary_Information_v7.md"

MAIN_PATCHES = [
# --- 1. joint-definition direct contrasts promoted into main Results 3.5(b) -------
("""left the count association essentially unchanged and slightly stronger: OR 1.21 (1.04\u20131.40) and 1.20 (1.04\u20131.40) versus 1.19 (1.03\u20131.37) for the primary definitions on one identical sample (Supplementary Table S20), so neither the count association nor diabetes' predominance is an artefact of a single exposure definition.

**(c) NHIS composite outcome.**""",
 """left the count association essentially unchanged and slightly stronger: OR 1.21 (1.04\u20131.40) and 1.20 (1.04\u20131.40) versus 1.19 (1.03\u20131.37) for the primary definitions on one identical sample (Supplementary Table S20).

Importantly, the relative predominance of diabetes was also supported by direct coefficient-difference tests under simultaneous alternative definitions. In the same analytic sample (n = 5,784), the diabetes coefficient exceeded the hypertension coefficient under the primary definition (OR ratio 2.38, 95% CI 1.64\u20133.45) and remained higher when laboratory-defined diabetes was combined with self-told hypertension (1.52, 1.15\u20132.00) or treat-aware hypertension (1.59, 1.15\u20132.20), and it exceeded obesity under all three definitions (2.51, 2.06 and 2.07; all 95% CIs excluded 1). These exploratory contrasts are unadjusted for multiplicity and are not independent confirmatory evidence, but they support the robustness of the relative component-specific associations to simultaneous changes in exposure ascertainment (Supplementary Table S20, Panel C).

**(c) NHIS composite outcome.**"""),
# --- 2. abstract: CIs for all four OR ratios ---------------------------------------
("directly exceeding hypertension (OR ratios 2.31, 1.59\u20133.36 and 1.51, 1.25\u20131.81) and obesity (2.53 and 1.73), while hypertension",
 "directly exceeding hypertension (OR ratios 2.31, 1.59\u20133.36 and 1.51, 1.25\u20131.81) and obesity (2.53, 1.78\u20133.60 and 1.73, 1.44\u20132.08), while hypertension"),
# --- 3. abstract: "several" + varied statistical support ---------------------------
("""At the same count, diabetes-containing combinations exceeded diabetes-free ones by odds-ratio factors of 2.08\u20132.88 in NHANES and 1.48\u20131.81 under the NHIS composite, with a standardised prevalence difference of +6.8 percentage points (95% CI 3.5\u201310.1) for diabetes versus hypertension at count 1 in NHANES.""",
 """At the same count, several diabetes-containing combinations exceeded diabetes-free ones (odds-ratio factors 2.08\u20132.88 in NHANES; 1.48\u20131.81 under the NHIS composite), although the strength and statistical support varied across surveys and outcomes; the standardised prevalence difference for diabetes versus hypertension at count 1 in NHANES was +6.8 percentage points (95% CI 3.5\u201310.1)."""),
# --- 4. 3.3: replace the "averages" interpretation ---------------------------------
("""The count's OR of 1.19/1.35 therefore averages a diabetes signal roughly twice as large as the other components' contributions.""",
 """The count-based estimate summarises a heterogeneous set of component-specific associations, with diabetes showing a substantially stronger adjusted association than either hypertension or obesity; the same numerical count can therefore represent different underlying patterns of association with cataract-surgery history."""),
# --- 5. abstract conclusions: composition-availability wording ---------------------
("""Composition is already recorded wherever a count is computed, and reporting it alongside counts makes the equal-per-condition assumption explicit and testable.""",
 """When individual condition data are already available, reporting composition alongside the count requires no additional data collection and makes the equal-per-condition assumption explicit and testable."""),
# --- 6. discussion P3: same wording fix --------------------------------------------
("""Composition is already present in any EHR or survey record that yields a count, so composition-level reporting adds descriptive information without new data collection and makes an implicit homogeneity assumption explicit.""",
 """When individual condition data are already available \u2014 as they are in any EHR or survey record that yields a count \u2014 reporting composition alongside it requires no additional data collection and makes an implicit homogeneity assumption explicit."""),
# --- 7. 3.5(e): soften the 24-participant interpretation ---------------------------
("""A third definition averaging the three routine readings (1\u20133) gave 1.20 (1.04\u20131.37); the 24 participants whose readings 2\u20133 were unavailable are the cases for whom the protocol's fourth reading applies, and the primary (2\u20134) definition includes that reading for them (Supplementary Tables S19 and S20).""",
 """A third definition averaging the three routine readings (1\u20133) gave 1.20 (1.04\u20131.37); twenty-four participants had a valid fourth reading despite unavailable readings 2\u20133, and the primary (2\u20134) definition includes their fourth reading, consistent with its use of available readings 2\u20134 (Supplementary Tables S19 and S20)."""),
]

COVER_PATCHES = [
("at the same count, diabetes-containing combinations exceeded diabetes-free ones by +6.8 percentage points",
 "at the same count, several diabetes-containing combinations exceeded diabetes-free ones by +6.8 percentage points"),
]

SI_PATCHES = [
# --- 4. Table S20 note: radical -> union symbol ------------------------------------
("""Laboratory diabetes = told \u221a insulin (DIQ050) \u221a oral agents (DID070) \u221a A1C \u2265 6.5% (LBXGH); self-told hypertension = BPQ020; treat-aware hypertension = measured \u221a BPQ020 \u221a BPQ040A.""",
 """Laboratory diabetes = told diabetes \u222a insulin use (DIQ050) \u222a oral antidiabetic medication use (DID070) \u222a A1C \u2265 6.5% (LBXGH); self-told hypertension = BPQ020; treat-aware hypertension = measured hypertension \u222a self-told hypertension (BPQ020) \u222a antihypertensive medication use (BPQ040A)."""),
# --- 5. S19 extension: soften the 24-participant wording ---------------------------
("""On the identical sample with both definitions computable (n = 6,014; 787 events), 24 participants had a valid first reading with readings 2\u20133 unavailable \u2014 the protocol's fourth-reading cases \u2014 and the primary (2\u20134) definition includes their fourth reading.""",
 """On the identical sample with both definitions computable (n = 6,014; 787 events), 24 participants had a valid fourth reading despite unavailable readings 2\u20133, and the primary (2\u20134) definition includes their fourth reading, consistent with its use of available readings 2\u20134."""),
# --- 7. script numbering: 38 and 41 are document-versioning utilities --------------
("(release v1.0.7 with scripts 34\u201342 of 29 November 2026)",
 "(release v1.0.7 with analysis scripts 34\u201342 of 29 November 2026; script numbers 38 and 41 are document-versioning utilities in the same repository)"),
# --- multiplicity note for Panel C --------------------------------------------------
("""The diabetes coefficient directly exceeds the hypertension and obesity coefficients under every joint definition (Panel C), so the stability of the relative component-specific associations under simultaneous definition change is supported by direct contrast evidence, not only by stable count odds ratios. Sources:""",
 """The diabetes coefficient directly exceeds the hypertension and obesity coefficients under every joint definition (Panel C), so the stability of the relative component-specific associations under simultaneous definition change is supported by direct contrast evidence, not only by stable count odds ratios. These six contrasts are exploratory robustness checks (Amendment F); their P values are unadjusted for multiplicity and are not independent confirmatory evidence \u2014 the primary families remain those of Table 4 and the main-text constraint tests. Sources:"""),
# --- Table S17 note: contrast-vector verification ----------------------------------
("""These tests establish that the components' associations are unequal \u2014 the constraint the count assumes away \u2014 rather than relying on comparisons of separate significance tests. Source: `sr4_component_contrasts.csv`.""",
 """These tests establish that the components' associations are unequal \u2014 the constraint the count assumes away \u2014 rather than relying on comparisons of separate significance tests. The contrast vectors were verified against the fitted model matrices, and intervals use the design-residual t distribution. Source: `sr4_component_contrasts.csv`."""),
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
