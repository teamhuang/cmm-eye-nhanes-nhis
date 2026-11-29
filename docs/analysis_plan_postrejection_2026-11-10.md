# Post-rejection re-analysis plan — frozen 2026-11-10 BEFORE any new model fit

Status: **exploratory, post-hoc** (after Scientific Reports desk rejection). The original
analysis plan of 2026-10-28 (`code_release/admission_record.md`) is retained unchanged.
Every analysis in this file is NEW relative to that plan and must be labelled
"post-rejection exploratory analysis" in any resulting manuscript. This file is not
edited after models are run; amendments are appended as dated notes.

## 0. Design-audit corrections (established read-only, no models)

- **A1. Denominator.** The build script never filtered examination status: 7,081 = all
  *interviewed* participants aged ≥40; **6,797 were examined** (RIDSTATR==2 & WTMEC2YR>0;
  2,934 in 2005–06 + 3,863 in 2007–08); 284 were interview-only. The manuscript's
  "7,081 examined" is wrong and must be corrected to "7,081 participants, 6,797 examined".
- **A2. Invalid "access-adjusted" sensitivity.** `10_svyglm_all.R` built `access` from
  **VIQ056 = "Difficulty driving daytime in familiar place"** (VIQ017 = blind in both
  eyes). NHANES 2005–2008 VIQ contains **no eye-care-utilisation item**. The published
  "access-adjusted OR 1.18 (1.01–1.38)" actually adjusts for driving difficulty — a
  visual-function variable, plausibly a collider/mediator. **Withdrawn**; replaced by
  insurance adjustment (NHANES HIQ011, both surveys) and eye-exam-in-past-12-months
  (NHIS EYEEX12M_A only), explicitly labelled as ascertainment/access sensitivity.
- **A3. Unnecessary completeness requirements.** Relative to the core association
  requirements (examined, valid outcomes, age/sex/education/smoking), the published
  complete-case set additionally demands CRP (−3 only), PIR income (−397) and lipids
  (−265). CRP is needed only for the mediator analysis; PIR only for the income
  sensitivity; lipids only for CMM4.
- **A4. Retinal imaging weight.** OPXRET_D/E public files contain **no weight variable**
  (222 columns checked). The full-sample examination weight (WTMEC2YR/2) is the only
  available weight; a gradable-vs-non-gradable selection comparison is added (§5).

## 1. Samples

NHANES (all examined, age ≥40, wt>0, valid cataract-surgery AND self-reported AMD,
age/sex/education(1–5)/ever-smoking complete):
- **S0** published complete case: + CMM4 + CRP + PIR (n=5,366; anchor only).
- **S1** CMM4 association sample: + CMM4; no CRP/PIR requirement (n=5,766).
- **S2** CMM3 association sample: + diabetes/hypertension/obesity; no lipids/CRP/PIR
  (n=6,031). Candidate main association sample for the restructured paper, adopted
  only if the Q1 stability criterion holds.
- CRP mediation remains on the CRP-complete sample (unchanged from the original plan).

NHIS: analytic sample unchanged (n=17,613, age ≥45). SES/access models use
available-case subsets; n is reported for every model.

## 2. Q1 — sample-definition stability (NHANES)

Refit with the primary set `ns(age,4)+male+educ3+smoke`: CMM3→cataract surgery and
CMM3→AMD on S0/S1/S2; CMM4→both outcomes on S0/S1.
**Anchor check:** S0 CMM3→cataract must reproduce OR 1.21 (1.04–1.40).
**Stability criterion (pre-committed):** direction unchanged, |Δ log-OR| < 0.10 vs S0,
and overlapping 95% CIs → adopt S2 as the main association sample. Otherwise the
definition-dependence is reported and feeds candidate direction B.

## 3. Q2 — disease composition vs count (both surveys)

Outcomes: cataract surgery (primary), self-reported AMD (secondary). Samples: S2 and
NHIS 17,613. Exposure components: D=diabetes, H=hypertension, O=obesity.
1. All 8 combination cells: unweighted n, weighted %, cataract cases, weighted cataract
   prevalence, OR (95% CI) vs "none" from a saturated model (7 pattern dummies + primary set).
2. Main-effects model (D+H+O) and count model (CMM3) on identical samples.
3. Design-based Wald tests (chi-square, unadjusted, exploratory):
   (i) main-effects vs saturated (no interaction, 4 df);
   (ii) count vs main-effects (equal per-condition coefficients, 2 df);
   (iii) count vs saturated (6 df).
4. Incremental predictive value (exploratory): models base / base+CMM3 / base+D+H+O /
   base+saturated; 10-fold cross-validation (seed 20261110, folds fixed across models);
   survey-weighted AUC (weighted Mann–Whitney), weighted Brier score, calibration slope;
   mean±SD across folds; ΔAUC vs base and vs components. Spline basis fixed on the full
   sample before folding (documented approximation).
5. Standardised predicted cataract-surgery prevalence: count model g-computation
   (set CMM3=k for all) vs components model averaged over the observed weighted pattern
   mix within each count level k; absolute differences (k vs 0) reported.
6. Sparsity flag: cell n<50 or cataract events<10 → estimate labelled imprecise.
No confirmatory claim rests on any single p-value; all cells and tests reported.

## 4. Q3 — SES / access adjustment ladder (CMM3; cataract primary, AMD secondary)

Rungs (available-case, n reported per rung):
- M2: primary set (both surveys).
- M4: + race/ethnicity, harmonised 4-level (Hispanic / NH White / NH Black / NH Other;
  NHANES RIDRETH1; NHIS HISP_A + RACEALLP_A).
- M5: + income-to-poverty ratio capped at 5 (NHANES INDFMPIR; NHIS POVRATTC_A);
  uncapped NHIS ratio as a labelled sensitivity.
- M6: + any health insurance (NHANES HIQ011; NHIS NOTCOV_A).
- M7 (NHIS only): + eye exam in past 12 months (EYEEX12M_A).

DAG rationale (to be drawn for the manuscript): age/sex/race/SES/smoking are treated as
confounders; insurance and eye-exam utilisation affect disease *ascertainment*
(diagnosis-based NHIS exposure) and surgery *uptake* (outcome), but may also be colliders
(eye exam prompted by vision symptoms) or mediators of SES — therefore M6/M7 are
**sensitivity analyses only**, never the primary model. Cross-survey direction
consistency is evaluated at every shared rung (M2/M4/M5/M6).

## 5. Objective-AMD selection check (NHANES, secondary)

Among examined ≥40 with valid CMM3: compare gradable (OPDUARM non-missing) vs
non-gradable photographs on age/sex/race/diabetes/cataract surgery (weighted).
Objective AMD keeps worse-eye definitions (any ARM = OPDUARM≥1; late = OPDULARM=1)
and WTMEC2YR/2; reported as secondary with the no-subsample-weight caveat.

## 6. Pre-committed decision rules for the paper's main line

- **Direction A (cataract surgery main line):** Q1 stable AND (combination heterogeneity
  directionally reproducible across surveys OR the count shows interpretable incremental
  value — ΔAUC or absolute-prevalence differences beyond the components model).
- **Direction B (definition/measurement-sensitivity main line):** Q1 unstable, or
  measurement/definition differences explain the cross-survey pattern.
- **Neither:** report honestly; do not treat SCI Q2 as the only acceptable outcome.
- AMD stays secondary; self-report vs objective grading discrepancy is reported as a
  measurement finding, not as "no association" proof.
The main line is chosen on the pattern of evidence against these rules, not on which
single estimate is significant.

## Amendment A (2026-11-10, same day as the audit, appended BEFORE the manuscript-support models were fitted)

Purpose: the manuscript rewrite (direction A, per §6) needs descriptive and re-expression
numbers on the adopted S2 sample. These are mechanical re-expressions of already-frozen
analyses onto the S2 sample — no new model families are introduced. All remain labelled
**post-rejection exploratory**.

To be computed (scripts 25/26):
1. **Sample-flow chain on the examined base** (descriptive counts only): interviewed 7,081
   → examined 6,797 → valid cataract → valid AMD → education/smoking → S2 = 6,031
   (definition exactly as §1, script `22` mask `S2_CMM3_assoc`).
2. **Table 1 re-derivation on S2** (weighted svymean, identical machinery to the published
   Table 1) and NHIS re-derivation as a reproduction check of the published NHIS column.
3. **Family-2 Holm re-computation** (4 raw p-values from the primary models on S2/NHIS).
4. **Pooled two-survey estimates** with the published fixed-effect / Hartung–Knapp REML
   recipe (scripts `07`/`13` §3) using Taylor SEs from the S2/NHIS primary fits.
5. **Dose–response and age-modification re-derivation on S2** with the round-2 estimator
   (per-level ORs vs 0, quadratic departure test, 3-level age-group interaction Wald,
   cross-survey youngest-vs-oldest z). NHIS refits must reproduce the published values.
6. **IPC sensitivity on the S2 base** with the round-2 recipe (§8 of script 13): completion
   model age/sex/race/cycle among examined ≥40; weighted refit of the primary model.
7. **Measurement-harmonisation re-derivation on S2** (BPQ020 self-reported hypertension;
   fully self-reported CMM3 via WHD010/020 per script 19; ≥45 restriction), available-case,
   n reported per variant.

No result of these computations may alter the §6 decision (already taken on the frozen
Q1/Q2 outputs); they support reporting only.

## Amendment B (2026-11-10, appended AFTER the manuscript-support models were fitted — registrar note only)

One purely descriptive comparison needed by Section 3.1 of the manuscript-v2 rewrite was
computed OUTSIDE Amendment A's item list and is here registered post hoc for completeness:
the unweighted completer-vs-excluded comparison on the examined base (S2 completers,
n=6,031, vs 766 examined non-completers: age 59.8 vs 65.5 y; diabetes 15.9% vs 21.2%;
hypertension 26.1% vs 37.1%; obesity 37.5% vs 40.0%; cataract-surgery history 13.1% vs
26.1%; self-reported AMD 3.8% vs 6.5%). No models are fitted; no §6 decision depends on it
(which was taken on the frozen Q1/Q2 outputs). Script `27_completer_comparison.py`,
output `v2m_completer_comparison.csv`. In the manuscript these numbers are labelled
descriptive/unweighted. The item list of Amendment A is otherwise unchanged.

## 7. Integrity / reproducibility

All planned analyses reported including nulls; no silent re-tuning; CV seed 20261110;
R 4.3.3 (survey 4.4.8, splines), Python 3.10 (pandas, pyreadstat); scripts
`22_audit_discovery.py`, `23_build_extended.py`, `24_audit_models.R` archived with outputs;
R staging in C:/ops2/output (non-ASCII project path), results copied back to
`analysis/output/`. New HIQ_D/E.xpt downloaded from CDC public server on 2026-11-10.

## Amendment C (2026-11-10, appended AFTER the review-response reinforcement models were run — a dated post hoc registrar note; append order disclosed)

Scope: the eight reinforcement analyses of the revision-response round, implemented in
scripts `28_v2_reinforce_models.R` and `29_v2_reinforce_build.py`, outputs prefixed
`v2r_*`, seed 20261110 throughout. Final clean run log:
`C:/ops2/output/v2r_run_log.txt` (293 lines, start 05:51:52, "V2-REINFORCE MODELS
DONE in 2.58 min"; all χ² anchors reproduced within 1e-6). All items below are labelled
**post-rejection exploratory** in the manuscript; no §6 decision depends on them (the §6
direction rule was taken on the frozen Q1/Q2 outputs only).

1. **Codebook verification of the NHANES vision items (VIQ_D/VIQ_E).** VIQ031 is the
   self-rated general-eyesight item (1–5; 9 = refused); VIQ071 is "ever had a cataract
   operation". The NHANES 2005–2008 vision questionnaire contains NO cataract-diagnosis
   item. An intermediate draft NHANES "surgery-or-diagnosis" composite built on this
   misreading was invalidated before any such number entered the manuscript; **no NHANES
   composite outcome exists** (manuscript §2.3). Codebook evidence (labels and value
   distributions of VIQ_D/VIQ_E) is archived with the analysis record. Script 29 is the
   fixed build (script `v2r` outputs contain no NHANES composite).
2. **Design-corrected Wald F statistics with explicit constraint matrices.** Three
   hypothesis families: (i) equal per-condition coefficients β_D = β_H = β_O (q = 2);
   (ii) additivity of the saturated pattern (four pairwise interactions = 0; q = 4);
   (iii) count structure — saturated coefficients proportional to 1/2/3 (q = 6).
   χ² = (Cβ̂)′[C V̂ C′]⁻¹(Cβ̂) using the survey variance; F = χ²/q with the
   design-residual denominator df (survey::regTermTest convention). The Wald engine
   reproduces every χ² anchor of the frozen `v2_q2_wald_tests.csv` (12/12 PASS,
   tolerance 1e-6). Recorded interpretation limits: the rejection targets the coefficient
   constraint embodied in the count, not any classification property of the count, and it
   is not a statement about prediction (handled by item 8).
3. **Within-count composition contrasts** (OR ratios of the saturated model within
   count strata 1 and 2) with design-based p values; output
   `v2r_within_count_contrasts.csv`.
4. **Standardised (g-computed) prevalences per composition with PSU-within-strata
   percentile bootstrap CIs** (300 reps, seed 20261110, full multiplicity weights, every
   record retained), plus all pairwise within-count absolute differences;
   outputs `v2r_std_cells.csv`, `v2r_std_diffs.csv`. Mediation-uncertainty machinery of
   the round-2 recipe (stratified PSU resampling, 1,000 draws, all converged; bootstrap SE
   of the total-effect log-OR validated against the Taylor design SE 0.0708) is retained
   unchanged for §2.4 wording.
5. **Cataract-only robustness sample S2c** (AMD-completeness requirement dropped;
   n = 6,076; 805 cataract-surgery events): full refits and F tests.
6. **Hypertension-definition ladder on one identical sample** (measured / self-told /
   treat-aware; n = 6,023, 789 events) with definition-dependent prevalences reported
   side by side; outputs `v2r_htn_ladder.csv`, `v2r_htn_prev.csv`.
7. **NHIS composite cataract outcome (surgery ∪ told-diagnosis).** The questionnaire's
   skip rule was verified empirically: in the 2023 Sample-Adult file all 4,330 respondents
   reporting surgery were never asked the diagnosis item, so constituent events are
   disjoint; analytic composite 6,113 events = 4,059 surgery + 2,054 diagnosis-only
   (weighted prevalence 28.75%). Internal consistency check PASS. Full refits, F tests,
   within-count contrasts and standardised cells under the composite.
8. **Cross-validation re-run with the age-spline basis recomputed within each training
   fold** (in-fold basis; primary D2 specification), with the earlier fixed-basis variant
   (D1) retained as a labelled sensitivity; fold assignment reproduces the script-24
   fold sequence (self-test PASS); paired fold-level deltas reported.

Ordering evidence (as recorded in the public audit report of the same date): before this
note was appended, the plan file stood at 160 lines without Amendment C (last-write
mtime 04:57:54), and the reinforcement runs provably postdate it (first script-28 run
05:26; final run start 05:51:52, end 05:54:27). The append order of Amendment A relative
to the manuscript-support computations (scripts 22–27, ≈ 03:51–04:41, which precede the
plan file's recorded mtime) is NOT provable from file times; no ordering claim is made
for Amendment A in the manuscript, and none may be read into this note. This
registration itself is post-model — its date is given by the file-write time of this
append.

=============================================================

## Amendment D — 2026-11-10, appended AFTER the internal-review correction runs (post hoc)

During the internal methodological review of the revised manuscript, the standardised
(g-computed) per-combination prevalences of Amendment C item 4 were found to contain an
IMPLEMENTATION ERROR, and the reviewer's independent cross-check (oracle OR 2.50 vs
reported 3.9% vs 52.4%) had already flagged the inconsistency. This amendment corrects
the record:

1. **Root cause.** In script 28's helper `boot_std_cells` -> `fit_std`/`cell_or_of`, the
   own-cell term of the REFERENCE combination ("none") was coded as "(Intercept)". In R
   treatment coding the reference level has NO own coefficient (its effect is folded
   into the intercept), so the code (i) subtracted the intercept from every "none"-
   cell person's linear predictor and (ii) re-added it as if it were the "none" cell
   effect for every target evaluation — stripping the baseline for "none" persons and
   inflating all other cells.

2. **Correction.** New script `30_v2_std_cells_fix.R` (run 2026-11-10 07:08:53, log
   `v2s_run_log_fixed.txt`) re-derives all standardised cell values with
   tau["none"] = 0 and cross-validates every cell against the canonical
   `predict(m, newdata=combo=a)` path (agreement ≈ 3e-17); it also demonstrates that
   the OLD formula reproduces the archived v2r_std_cells.csv values exactly
   (max abs diff ≈ 5e-14; evidence file `v2r_std_bug_evidence.csv`) and that saturated-
   model OR anchors match `v2r_ors.csv` (|log-OR diff| ≈ 2e-15).

3. **Superseded outputs.** `v2r_std_cells.csv` and `v2r_std_diffs.csv` are RETRACTED for
   the per-combination cells and within-count ABSOLUTE differences; corrected files
   `v2r_std_cells_fixed.csv` and `v2r_std_diffs_fixed.csv` replace them in the manuscript
   (Fig 2, Table (combination cells), Table S8, and all in-text standardised values).
   NOT affected (verified): script-24 count/components-level standardised prevalences,
   saturated ORs, Wald/F tests, within-count OR-ratio contrasts, CV tables.

4. **Corrected headline values** (NHANES S2 / NHIS surgery / NHIS composite,
   standardised %, percentile bootstrap CI, 300 PSU resamples, seed 20261110):
   none 9.29 (8.51–10.10) / 16.08 (15.13–17.00) / 24.70 (23.54–25.81);
   D 16.05 (12.95–19.60) / 20.86 (17.06–24.70) / 32.80 (28.24–37.04);
   DHO 14.11 (11.17–17.21) / 27.04 (24.68–29.21) / 40.28 (37.95–42.72).
   Within-count absolute differences (pp): NHANES D−H +6.76 (3.64–10.09), D−O +7.59
   (4.55–11.02), DH−HO +4.91 (2.46–7.59), DO−HO +5.59 (3.29–7.79), H−O and DH−DO ns;
   NHIS composite D−H +5.47 (0.68–10.00), DH−HO +8.57 (5.87–11.44).

5. **Added prediction analysis (Amendment D item b).** New script
   `31_v2_oof_pooled_metrics.R` (run 2026-11-10 07:19:50, log `v2q_run_log.txt`)
   reproduces the frozen ten-fold assignment and in-fold-basis refits of script 28 (D2)
   EXACTLY (per-fold AUC vs archived v2r_cv2_folds.csv: max abs diff 4.4e-16 over 160
   fold-model cells), then computes from the per-individual OOF record
   (`v2q_oof_pred.csv`): pooled weighted AUC/Brier per model (`v2q_pooled_metrics.csv`),
   pooled calibration slope/intercept with design-based SEs, and PSU-within-strata
   multiplicity-weight bootstrap ΔAUC intervals on the FIXED OOF predictions
   (`v2q_design_dauc.csv`; 300 reps, seed 20261110). The bootstrap propagates the
   survey design but not the folds' refitting process — stated in the manuscript — and
   no external validation is claimed.

6. **Post hoc status.** The correction and the OOF-pooling analysis were REACTIVE to the
   internal review's P0 verification request; they are registered here AFTER the runs
   (file-write time of this append), and the manuscript labels all composition and
   prediction analyses post-rejection exploratory. The manuscript no longer states any
   superseded value; the audit report §九 records the full trail.

7. **Registered follow-up items (not run here).** (a) official-protocol audit of the
   NHANES blood-pressure readings BPXSY1–4 (first-reading omission; participants with
   only BPXSY1); (b) SES/access ladder refit on one identical sample; (c) diagnostics
   and missingness-mechanism discussion for the IPC completion model; (d) multimorbidity-
   index citation reinforcement. None affects values already reported.

=============================================================

## Amendment E — 2026-11-20, appended AFTER the Q1 pre-submission revision runs (post hoc)

**Trigger.** An external Q1-level pre-submission review (target journal: British Journal
of Ophthalmology) raised five priority items: (i) reposition the paper around
count-versus-composition heterogeneity and label post hoc analyses as hypothesis-
generating; (ii) raise the primary bootstrap from 300 to >=1,000 resamples, count
failures and demonstrate interval stability; (iii) state explicitly that the two surveys
are triangulation, not strict replication, given measured versus self-reported exposure;
(iv) clarify multiplicity, per-cell event counts and design degrees of freedom; and
(v) demote CRP, AMD and prediction from the core narrative. This amendment registers the
resulting changes after the runs (file-write time of this append).

1. **Bootstrap escalation (scripts 32–33).** `32_v2_std_cells_boot1000.R` (run
   2026-11-20, log `v2t_run_log_std1000.txt`) recomputes the corrected standardised
   cells and within-count differences with 1,000 PSU-within-strata resamples; zero
   replicates failed in all three cohort-outcome panels. `33_v2_dauc_boot1000.R` (log
   `v2t_run_log_dauc1000.txt`) does the same for the design-aware ΔAUC on the frozen
   out-of-fold predictions; zero failures. Because the seed and per-iteration draws are
   unchanged, the first 300 replicates reproduce the archived 300-rep intervals EXACTLY
   (max abs difference 0 for the 42 standardised quantities; 2.0e-16 for the 16 ΔAUC
   quantities). Stability: 42/42 and 16/16 quantities agree on whether the interval
   excludes zero; width ratios 0.947–1.138 (standardised) and 0.956–1.062 (ΔAUC);
   largest CI-endpoint shift 0.64 percentage points. The 1,000-rep intervals SUPERSEDE
   the 300-rep intervals in Table 7 Panel B, Supplementary Table S8, Sections 3.4 and
   3.5(b), the abstract, and the Figure 2 legend. Point estimates are unchanged.

2. **Repositioning.** Title changed to "Cardiometabolic Multimorbidity Composition and
   History of Cataract Surgery: A Cross-Sectional Analysis of Two Nationally
   Representative US Surveys". The abstract is restructured (Background/aims, Methods,
   Results, Conclusions), reduced to four core messages, and states that composition and
   prediction analyses are post hoc and hypothesis-generating. The Introduction now
   frames the count as a testable constraint and states the gap explicitly; the
   Discussion leads with composition heterogeneity, treats association and prediction as
   separate questions, and states the triangulation-not-replication position. Section
   headings use "post hoc exploratory" rather than "post-rejection exploratory"; the
   three-tier provenance paragraph in Section 2.1 still records the rejection history
   verbatim.

3. **Measurement harmonisation.** Section 2.1 now states that cross-survey agreement is
   triangulation across measurement systems, not external validation or replication;
   Section 2.2 adds the self-reported-BMI misclassification caveat; the Discussion
   expands the measured-versus-self-told contrast and its prevalence-versus-effect-size
   decomposition.

4. **Multiplicity and design transparency.** The four diabetes-containing versus
   diabetes-free within-count contrasts per outcome are designated the interpretable
   primary family, with Holm-adjusted P values in Supplementary Table S9 (all four
   NHANES cataract contrasts significant after adjustment; DH vs HO significant under
   both NHIS outcomes; D vs H and DO vs HO borderline at 0.054 under the composite).
   Table 4 now reports event counts per cell; Section 2.6 gives the design-df
   computation (PSUs minus strata) and residual df.

5. **Trimming and availability.** CRP, AMD and prediction are retained as bounded
   secondary analyses; the CRP methods and results paragraphs and the prediction
   paragraph are shortened, with per-fold and calibration detail moved to Supplementary
   Table S4. Data and code availability now give the public repository URL
   (https://github.com/teamhuang/cmm-eye-nhanes-nhis) and release v1.0.7, which includes
   scripts 01–33, the plan with Amendments A–E, and all v2/v2r/v2t outputs.

6. **New files.** Scripts `32_v2_std_cells_boot1000.R`, `33_v2_dauc_boot1000.R`;
   outputs `v2t_std_cells_1000.csv`, `v2t_std_diffs_1000.csv`, `v2t_boot_stability.csv`,
   `v2t_dauc_1000.csv`, `v2t_dauc_stability.csv`; supplement
   `Supplementary_Tables_S8_S9_2026-11-20.md`; logs `v2t_run_log_std1000.txt`,
   `v2t_run_log_dauc1000.txt`.

7. **Status.** No point estimate or substantive conclusion changed. The escalation is a
   precision/stability response, not a new hypothesis, and it does not alter the
   exploratory labelling. The audit report §十 records the Q1 revision and the remaining
   pre-submission items (STROBE line-by-line check, Figure 1–3 redraw with 1,000-rep
   intervals, repository v1.0.7 push, journal formatting).

=============================================================

## Amendment F — 2026-11-30, appended AFTER the v9 sensitivity and reporting runs (post hoc)

**Trigger.** A final submission-readiness audit identified three reporting/reproducibility
needs: (i) make the diabetes-definition, diabetes-duration, completion-weighting,
blood-pressure-definition and joint-exposure-definition analyses traceable to dated
scripts and outputs; (ii) provide crude versus adjusted estimates for STROBE item 16;
and (iii) archive scripts 34–46, the aggregate result files and execution logs in a new
public release. This amendment is a registrar note appended after those runs; it does
not create a new confirmatory hypothesis and no earlier point estimate is changed.

1. **Analysis/data-build scripts.** `34_v3_diq_build.py` and `35_v3_extra_models.R`
   generate the diabetes-definition ladder and diabetes-duration analyses;
   `37_v4_bp_merge.py` and `36_v4_checks.R` generate the BP audit, direct component
   contrasts, duration trend and IPW diagnostics; `39_v5_joint_bp_build.py` and
   `40_v5_models.R` generate the routine-reading and joint-definition sensitivity
   analyses; `42_v6_joint_contrasts.R` generates direct coefficient contrasts under
   the three joint exposure definitions; and `46_v8_crude_or.R` generates the crude
   versus adjusted estimates. Aggregate outputs are prefixed `sr3_` through `sr8_`.
   No `sr7_` output is claimed.

2. **Document utilities.** Scripts `38_v4_text_patch.py`, `41_v5_text_patch.py`,
   `43_v6_text_patch.py` and `44_v7_text_patch.py` perform exact-string manuscript edits
   for historical versions. `45_v7_cross_validation.py` is a historical v7
   cross-reference checker. They are document utilities, not statistical analyses, and
   were not rerun against v9. In particular, script 41 is not a model-fitting script.

3. **Dated reproducibility rerun.** The eight analysis/data-build scripts above were
   rerun on 2026-11-30 from 02:50:50 to 02:51:25 (UTC+08:00) using R 4.3.3, survey
   4.4.8, Python 3.10.5, pandas 2.2.2, numpy, pyreadstat 1.3.6 and matplotlib. Every
   command returned exit status 0. Logs and session information are archived under
   `logs/v9_rerun_20261130T025042/`. Before the rerun, output files were backed up;
   all 14 regenerated data/result files (including three intermediate NHANES analytic
   files) were byte-for-byte identical to the pre-run versions. The public archive
   includes aggregate `sr3_*`–`sr8_*` result files but does not redistribute the
   participant-level intermediate files.

4. **Reporting corrections.** Table S9 Panel B is explicitly labelled as component-only
   mutual adjustment without demographic covariates, because its comparison column
   adds those covariates. The v9 manuscript, supplement, cover letter and STROBE
   checklist are updated to identify the actual release only after the new tag and
   GitHub Release have been verified. The two surveys are described as triangulation,
   not independent external validation.

5. **Status.** The analyses are post hoc exploratory sensitivity/reporting analyses;
   crude estimates are descriptive. Amendment F does not alter the primary
   count-versus-composition inference or the decision rule frozen in Section 6.
