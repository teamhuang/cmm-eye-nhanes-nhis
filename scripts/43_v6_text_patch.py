# -*- coding: utf-8 -*-
"""43_v6_text_patch.py -- final cross-audit edits for the v6 submission package.
Exact-string replacements; misses must be zero.
"""
import io

ROOT = r"H:\眼科论文\眼科2"
MAIN = ROOT + r"\眼科2_v6_main.md"
COVER = ROOT + r"\Cover_Letter_v6.md"
SI = ROOT + r"\Supplementary_Information_v6.md"

MAIN_PATCHES = [
# --- 2.1 opening: accurate survey-design description + NHIS 2019 redesign note ----
("""NHANES and NHIS are annual, nationally representative US surveys with multistage probability designs. We analysed de-identified public-use files and report this secondary analysis according to STROBE [13]. The survey designs are described elsewhere [14,15]. NHANES includes interviews, physical examinations, retinal photography and laboratory measurements.""",
 """NHANES and NHIS are nationally representative US health surveys with complex sample designs; their sampling procedures, weighting systems and data-collection methods differ, and survey-specific design variables and weights were used throughout. We analysed de-identified public-use files and report this secondary analysis according to STROBE [13]. The survey designs are described elsewhere [14\u201317]: the NHANES sample design [14] and its physician examination procedures, which govern the blood-pressure protocol used here [15]; and the NHIS design [16] together with the 2023 survey description \u2014 NHIS underwent a questionnaire and sampling redesign in 2019, and the 2023 design variables (PPSU, PSTRAT, sample-adult weight) documented for that redesign were used [17]. NHANES includes interviews, physical examinations, retinal photography and laboratory measurements."""),
# --- 2.1 complete-case statement (STROBE item 12) ---------------------------------
("""so the NHIS analytic sample comprises 17,613 adults aged \u2265 45 years with complete exposure and covariate data. No formal sample-size calculation was performed because the study used existing survey data.""",
 """so the NHIS analytic sample comprises 17,613 adults aged \u2265 45 years with complete exposure and covariate data. Analyses used complete cases for the variables required by each analytic sample; no missing values were imputed. No formal sample-size calculation was performed because the study used existing survey data."""),
# --- 2.2 BP definition: official-procedure rationale ------------------------------
("""Hypertension is *measured*: the mean of up to three sequential systolic/diastolic readings (BPXSY2\u20134), hypertensive at mean SBP \u2265 140 mmHg or mean DBP \u2265 90 mmHg; missing only when no readings exist.""",
 """Hypertension is *measured*: the mean of available systolic/diastolic readings 2\u20134 (BPXSY2\u20134), hypertensive at mean SBP \u2265 140 mmHg or mean DBP \u2265 90 mmHg; missing only when no readings exist. Excluding the first reading follows the NHANES measurement procedure, which takes three routine readings and performs a fourth only when an earlier attempt is interrupted or incomplete; participants without usable readings 2\u20134 are classified as missing [15]."""),
# --- abstract conclusions: reviewer's recommended version -------------------------
("""**Conclusions.** Diabetes was the predominant component associated with cataract-surgery history, and a condition count conceals this composition heterogeneity \u2014 heterogeneity that is already recorded wherever a count is computed. Composition-level reporting alongside counts makes the homogeneity assumption explicit and testable. The cross-sectional design and treated-disease endpoint preclude causal interpretation.""",
 """**Conclusions.** Diabetes was the predominant component associated with cataract-surgery history, and disease composition distinguished several combinations sharing the same condition count: conventional multimorbidity counts may conceal meaningful heterogeneity in associations with treated ophthalmic outcomes. Composition is already recorded wherever a count is computed, and reporting it alongside counts makes the equal-per-condition assumption explicit and testable. Given the cross-sectional design and the exploratory nature of the composition analyses, independent prospective validation is warranted."""),
# --- 3.3: explicit direct-contrast framing ----------------------------------------
("""The count's OR of 1.19/1.35 therefore averages a diabetes signal roughly twice as large as the other components' contributions. These are statements about relative coefficients, not a claim of single-disease causation.""",
 """The count's OR of 1.19/1.35 therefore averages a diabetes signal roughly twice as large as the other components' contributions. These direct contrasts provide evidence of unequal component-specific associations rather than relying on comparisons of separate significance tests; they are statements about relative coefficients, not a claim of single-disease causation."""),
# --- 3.5(e): cite S20 as well -----------------------------------------------------
("""and the primary (2\u20134) definition includes that reading for them (Supplementary Table S19).""",
 """and the primary (2\u20134) definition includes that reading for them (Supplementary Tables S19 and S20)."""),
# --- citation renumbering (ORDER: descending) --------------------------------------
("[23]", "[25]"),                                        # E-value (2x)
("[20\u201322]", "[22\u201324]"),                        # CRP refs
("crossing zero [19].", "crossing zero [21]."),           # mediation guide
("[17,18]", "[19,20]"),                                  # pooling recipes
("convention [16]", "convention [18]"),                  # Korn (2x, incl. Table 2 footnote)
# --- reference list block: insert 2 documentation refs, renumber ------------------
("""15. Parsons, V. L., Moriarty, C., Moore, K., Ackerman, S. & Bhana, K. Design and estimation for the National Health Interview Survey, 2006\u20132015. *Vital Health Stat. 2* **(165)**, 1\u201353 (2014).
16. Korn, E. L. & Graubard, B. I. Epidemiologic studies utilizing surveys: accounting for the sampling design. *Am. J. Public Health* **81**, 1166\u20131173 (1991).
17. Knapp, G. & Hartung, J. Improved tests for a random effects meta-regression with a single covariate. *Stat. Med.* **22**, 2693\u20132710 (2003).
18. IntHout, J., Ioannidis, J. P. & Borm, G. F. The Hartung\u2013Knapp\u2013Sidik\u2013Jonkman method for random effects meta-analysis is straightforward and considerably outperforms the standard DerSimonian\u2013Laird method. *BMC Med. Res. Methodol.* **14**, 25 (2014).
19. VanderWeele, T. J. Mediation analysis: a practitioner's guide. *Annu. Rev. Public Health* **37**, 17\u201332 (2016).
20. Schaumberg, D. A. et al. High levels of plasma C-reactive protein and future risk of age-related cataract. *Ann. Epidemiol.* **9**, 166\u2013171 (1999).
21. Seddon, J. M., Gensler, G., Milton, R. C., Klein, M. L. & Rifai, N. Association between C-reactive protein and age-related macular degeneration. *JAMA* **291**, 704\u2013710 (2004).
22. Boey, P. Y. et al. C-reactive protein and age-related macular degeneration and cataract: the Singapore Malay Eye Study. *Invest. Ophthalmol. Vis. Sci.* **51**, 1880\u20131885 (2010).
23. VanderWeele, T. J. & Ding, P. Sensitivity analysis in observational research: introducing the E-value. *Ann. Intern. Med.* **167**, 268\u2013274 (2017).""",
 """15. National Center for Health Statistics. *National Health and Nutrition Examination Survey: Physician Examination Procedures Manual* (2005\u20132006 and 2007\u20132008 cycles). U.S. Department of Health and Human Services, Centers for Disease Control and Prevention; available from the NHANES documentation pages (blood-pressure protocol underlying the primary definition of Section 2.2).
16. Parsons, V. L., Moriarty, C., Moore, K., Ackerman, S. & Bhana, K. Design and estimation for the National Health Interview Survey, 2006\u20132015. *Vital Health Stat. 2* **(165)**, 1\u201353 (2014).
17. National Center for Health Statistics. *Survey Description, National Health Interview Survey, 2023*. U.S. Department of Health and Human Services, Centers for Disease Control and Prevention (2024); documentation accompanying the 2023 public-use files (2019 redesign design variables used here).
18. Korn, E. L. & Graubard, B. I. Epidemiologic studies utilizing surveys: accounting for the sampling design. *Am. J. Public Health* **81**, 1166\u20131173 (1991).
19. Knapp, G. & Hartung, J. Improved tests for a random effects meta-regression with a single covariate. *Stat. Med.* **22**, 2693\u20132710 (2003).
20. IntHout, J., Ioannidis, J. P. & Borm, G. F. The Hartung\u2013Knapp\u2013Sidik\u2013Jonkman method for random effects meta-analysis is straightforward and considerably outperforms the standard DerSimonian\u2013Laird method. *BMC Med. Res. Methodol.* **14**, 25 (2014).
21. VanderWeele, T. J. Mediation analysis: a practitioner's guide. *Annu. Rev. Public Health* **37**, 17\u201332 (2016).
22. Schaumberg, D. A. et al. High levels of plasma C-reactive protein and future risk of age-related cataract. *Ann. Epidemiol.* **9**, 166\u2013171 (1999).
23. Seddon, J. M., Gensler, G., Milton, R. C., Klein, M. L. & Rifai, N. Association between C-reactive protein and age-related macular degeneration. *JAMA* **291**, 704\u2013710 (2004).
24. Boey, P. Y. et al. C-reactive protein and age-related macular degeneration and cataract: the Singapore Malay Eye Study. *Invest. Ophthalmol. Vis. Sci.* **51**, 1880\u20131885 (2010).
25. VanderWeele, T. J. & Ding, P. Sensitivity analysis in observational research: introducing the E-value. *Ann. Intern. Med.* **167**, 268\u2013274 (2017)."""),
# --- code availability: script range ----------------------------------------------
("""**Code availability.** The complete analysis record \u2014 numbered scripts, the original prespecified plan (28 October 2026), the frozen re-analysis plan with dated amendments, run logs, seeds, codebook-verification evidence and the public audit report \u2014 is released as repository https://github.com/teamhuang/cmm-eye-nhanes-nhis (release v1.0.7).""",
 """**Code availability.** The complete analysis record \u2014 numbered scripts 01\u201342, the original prespecified plan (28 October 2026), the frozen re-analysis plan with dated amendments (including Amendment F of 29 November 2026), run logs, seeds, codebook-verification evidence and the public audit report \u2014 is released as repository https://github.com/teamhuang/cmm-eye-nhanes-nhis (release v1.0.7; Amendment F scripts 34\u201342 archived with the submission)."""),
# --- supplementary list: add S20 --------------------------------------------------
("""- **S19.** Blood-pressure reading-selection audit: primary (BPXSY2\u20134 mean) vs all-available-readings definition.""",
 """- **S19.** Blood-pressure reading-selection audit: primary (BPXSY2\u20134 mean) vs all-available-readings definition, with the routine-readings (1\u20133) check.
- **S20.** Joint exposure-definition sensitivity (laboratory diabetes \u00d7 self-told / treat-aware hypertension) with component-contrast tests under each joint definition (post hoc exploratory; Amendment F)."""),
]

COVER_PATCHES = [
("""Diabetes is the predominant component (mutually adjusted OR 2.23, 95% CI 1.72\u20132.90, and 1.89, 1.65\u20132.16), directly exceeding""",
 """Diabetes was the predominant component associated with cataract-surgery history (mutually adjusted OR 2.23, 95% CI 1.72\u20132.90, and 1.89, 1.65\u20132.16), directly exceeding"""),
("(approximately 0.001\u20130.0014)", "(approximately 0.001\u20130.002)"),
("""We suggest the following reviewers, who have expertise in survey epidemiology and ophthalmic outcomes: [optional \u2014 names and contact details].""",
 """We have not had any prior discussions with a Scientific Reports Editor regarding this manuscript; reviewer suggestions will be entered in the submission system."""),
]

SI_PATCHES = [
("secondary results and Tables S3\u2013S19", "secondary results and Tables S3\u2013S20"),
("(release v1.0.7 with scripts 34\u201337 of 29 November 2026)", "(release v1.0.7 with scripts 34\u201342 of 29 November 2026)"),
("""(laboratory diabetes \u00d7 self-told or treat-aware hypertension; scripts 39\u201340; Table S20).""",
 """(laboratory diabetes \u00d7 self-told or treat-aware hypertension; scripts 39\u201342; Table S20, including Panel C)."""),
("""Simultaneously relaxing both definition components leaves the count association essentially unchanged and slightly stronger (1.19 \u2192 1.20\u20131.21), so neither the association nor diabetes' predominance is an artefact of a single exposure definition. Sources: `sr5_bp_routine_readings.csv` and `sr5_joint_definitions.csv`.""",
 """Simultaneously relaxing both definition components leaves the count association essentially unchanged and slightly stronger (1.19 \u2192 1.20\u20131.21).

*Panel C \u2014 component-contrast tests under each joint definition (direct Wald tests on c = e_D \u2212 e_i; identical sample, n = 5,784; 756 events).*

| Definition | Contrast | OR ratio | 95% CI | F(1, df) | P |
|---|---|---|---|---|---|
| Primary (told D + measured HTN) | \u03b2_D \u2212 \u03b2_H | 2.38 | 1.64\u20133.45 | F(1, 20) = 23.49 | 9.8 \u00d7 10\u207b\u2075 |
| Primary | \u03b2_D \u2212 \u03b2_O | 2.51 | 1.78\u20133.53 | F(1, 20) = 31.49 | 1.7 \u00d7 10\u207b\u2075 |
| Laboratory D + self-told HTN | \u03b2_D \u2212 \u03b2_H | 1.52 | 1.15\u20132.00 | F(1, 20) = 10.01 | 4.9 \u00d7 10\u207b\u00b3 |
| Laboratory D + self-told HTN | \u03b2_D \u2212 \u03b2_O | 2.06 | 1.51\u20132.82 | F(1, 20) = 23.30 | 1.0 \u00d7 10\u207b\u2074 |
| Laboratory D + treat-aware HTN | \u03b2_D \u2212 \u03b2_H | 1.59 | 1.15\u20132.20 | F(1, 20) = 8.99 | 7.1 \u00d7 10\u207b\u00b3 |
| Laboratory D + treat-aware HTN | \u03b2_D \u2212 \u03b2_O | 2.07 | 1.51\u20132.84 | F(1, 20) = 23.06 | 1.1 \u00d7 10\u207b\u2074 |

The diabetes coefficient directly exceeds the hypertension and obesity coefficients under every joint definition (Panel C), so the stability of the relative component-specific associations under simultaneous definition change is supported by direct contrast evidence, not only by stable count odds ratios. Sources: `sr5_bp_routine_readings.csv`, `sr5_joint_definitions.csv` and `sr6_joint_contrasts.csv`."""),
]

STROBE_PATCHES = [
("| 12 | Statistical methods: (a) description; (b) subgroups/interactions; (c) missing data; (d) loss to follow-up; (e) weighting | Methods 2.5 (design-based estimation, constraint tests, contrasts, g-computation, cross-validation); 2.1 provenance; 3.5(d) IPW; Table S18; **Statistical reporting** paragraph (two-sided, \u03b1 = 0.05, Holm families) |",
 "| 12 | Statistical methods: (a) description; (b) subgroups/interactions; (c) missing data; (d) loss to follow-up; (e) weighting | Methods 2.5 (design-based estimation, constraint tests, contrasts, g-computation, cross-validation); **complete cases per analytic sample, no imputation (Methods 2.1)**; 2.1 provenance; 3.5(d) IPW; Table S18; **Statistical reporting** paragraph (two-sided, \u03b1 = 0.05, Holm families) |"),
("| 16 | (a) Unadjusted and adjusted estimates; (b) confounding; (c) cohort/follow-up items n/a | Table 2 (count + constraints); Table 4 (contrasts); SES/access ladder Table S11; E-values (Discussion) |",
 "| 16 | (a) Unadjusted and adjusted estimates; (b) confounding; (c) cohort/follow-up items n/a | Table 2 (count + constraints); Table 4 (contrasts); SES/access ladder Table S11; E-values (Discussion). *Crude (unadjusted) estimates are not reported because the steep age gradient renders them uninterpretable; this omission is declared here per item 16* |"),
("| 25 | Accessibility: protocol, raw data, code | Declarations (Data availability; Code availability: repository v1.0.7 with scripts 01\u201340, plans, amendments A\u2013F, logs, seeds, public audit report) |",
 "| 25 | Accessibility: protocol, raw data, code | Declarations (Data availability; Code availability: repository v1.0.7 with scripts 01\u201342, plans, amendments A\u2013F, logs, seeds, public audit report) |"),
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
apply(ROOT + r"\STROBE_checklist_v6.md", STROBE_PATCHES)
print("done")
