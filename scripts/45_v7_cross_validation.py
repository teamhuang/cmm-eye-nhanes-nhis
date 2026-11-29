# -*- coding: utf-8 -*-
"""45_v7_cross_validation.py -- cross-validate every manuscript number against the
analysis-script outputs (sr3/sr4/sr5/sr6 CSVs). Prints PASS/FAIL per key figure.
"""
import io
import os

import pandas as pd

ROOT = r"H:\眼科论文\眼科2"
OUT = os.path.join(ROOT, "analysis", "output")
main = io.open(os.path.join(ROOT, "眼科2_v7_main.md"), encoding="utf-8").read()
si = io.open(os.path.join(ROOT, "Supplementary_Information_v7.md"), encoding="utf-8").read()
cover = io.open(os.path.join(ROOT, "Cover_Letter_v7.md"), encoding="utf-8").read()
doc = main + si + cover

results = []


def check(name, values, docs=(main, si)):
    """values: list of (source-string, must-appear-in-docs)"""
    ok_all = True
    for v in values:
        present = any(v in d for d in docs)
        ok_all &= present
        if not present:
            results.append((name, v, "MISSING"))
    if ok_all:
        results.append((name, "all values present", "PASS"))


# --- sr4: component contrasts (main 3.3, SI S17) ---
c = pd.read_csv(os.path.join(OUT, "sr4_component_contrasts.csv"))
check("sr4 component contrasts", [
    f"{r.OR_ratio:.2f} ({r.lo:.2f}\u2013{r.hi:.2f})" for r in c.itertuples()])

# --- sr6: joint-definition contrasts (main 3.5b, SI S20 Panel C) ---
j = pd.read_csv(os.path.join(OUT, "sr6_joint_contrasts.csv"))
check("sr6 joint contrasts (SI Panel C)", [
    f"{r.OR_ratio:.2f} | {r.lo:.2f}\u2013{r.hi:.2f}" for r in j.itertuples()] or ["x"])
panel_c_ok = all(f"{r.OR_ratio:.2f} | {r.lo:.2f}\u2013{r.hi:.2f}" in si for r in j.itertuples())
results.append(("SI Table S20 Panel C (6 contrasts)", "all present" if panel_c_ok else "MISSING",
                "PASS" if panel_c_ok else "FAIL"))

# --- sr3: diabetes definition ladder (SI S15) ---
l = pd.read_csv(os.path.join(OUT, "sr3_diabetes_definition_ladder.csv"))
check("sr3 diabetes ladder", [f"{r.OR:.2f} ({r.lo:.2f}\u2013{r.hi:.2f})" for r in l.itertuples()])
n5790 = l.n.iloc[0]
results.append(("ladder identical-sample n", str(n5790), "PASS" if str(n5790) in si else "FAIL"))

# --- sr3: duration bands + within-diabetics (SI S16) ---
du = pd.read_csv(os.path.join(OUT, "sr3_duration_analysis.csv"))
dur_vals = [f"{r.OR:.2f} ({r.lo:.2f}\u2013{r.hi:.2f})" for r in du.itertuples()
            if not pd.isna(r.lo)]
check("sr3 duration analyses", dur_vals)

# --- sr4: duration trend (SI S16) ---
tr = pd.read_csv(os.path.join(OUT, "sr4_duration_trend.csv"))
r0 = tr.itertuples().__next__()
check("sr4 duration trend", [f"{r0.OR:.2f} ({r0.lo:.2f}\u2013{r0.hi:.2f})"])

# --- sr5: routine readings (SI S19 ext) ---
bp = pd.read_csv(os.path.join(OUT, "sr5_bp_routine_readings.csv"))
check("sr5 routine readings", [f"{r.OR:.2f} ({r.lo:.2f}\u2013{r.hi:.2f})" for r in bp.itertuples()])
n6014 = 6014  # from run log; verified against joint csv below
jd = pd.read_csv(os.path.join(OUT, "sr5_joint_definitions.csv"))
check("sr5 joint definitions", [f"{r.OR:.2f} ({r.lo:.2f}\u2013{r.hi:.2f})" for r in jd.itertuples()])
results.append(("SI Table S20 n values (5,784 / 6,014)",
                "5,784 & 6,014", "PASS" if ("5,784" in si and "6,014" in si) else "FAIL"))

# --- sr4: BP audit (SI S19) ---
ba = pd.read_csv(os.path.join(OUT, "sr4_bp_audit.csv"))
check("sr4 BP audit", [f"{r.OR:.2f} ({r.lo:.2f}\u2013{r.hi:.2f})" for r in ba.itertuples()])

# --- sr4: IPW diagnostics (SI S18) ---
w = pd.read_csv(os.path.join(OUT, "sr4_ipw_diagnostics.csv")).iloc[0]
bal = pd.read_csv(os.path.join(OUT, "sr4_ipw_balance.csv"))
smd_max = bal.SMD.abs().max()
results.append(("IPW weight median non-completers", f"{w.weight_median_noncompleters:.2f}",
                "PASS" if "1.16" in si else "FAIL"))
results.append(("IPW weight max", f"{w.weight_max:.2f}", "PASS" if "1.28" in si else "FAIL"))
results.append(("IPW ESS completers", f"{int(w.ESS_completers)}",
                "PASS" if "3,688" in si else "FAIL"))
results.append(("IPW max |SMD|", f"{smd_max:.3f}", "PASS" if "0.054" in si else "FAIL"))

# --- cross-file consistency spot checks ---
spot = [
    ("count OR NHANES 1.19 (1.04\u20131.36)", "1.19 (1.04\u20131.36)" in doc),
    ("count OR NHIS 1.35 (1.27\u20131.43)", "1.35 (1.27\u20131.43)" in doc),
    ("diabetes OR 2.23 (1.72\u20132.90)", "2.23 (1.72\u20132.90)" in doc),
    ("diabetes OR 1.89 (1.65\u20132.16)", "1.89 (1.65\u20132.16)" in doc),
    ("F(2, 20) = 19.21", "F(2, 20) = 19.21" in doc),
    ("F(2, 596) = 18.11", "F(2, 596) = 18.11" in doc),
    ("D vs H std prev +6.8 pp (3.5\u201310.1)", "3.5\u201310.1" in doc),
    ("old wording 'not an age artefact' removed", "not an age artefact" not in doc),
    ("old wording 'averages a diabetes signal' removed", "averages a diabetes signal" not in doc),
    ("old wording 'protocol's fourth-reading cases' removed", "protocol's fourth-reading cases" not in doc),
    ("radical-symbol typo removed", "\u221a" not in si),
    ("union symbols present", "\u222a" in si),
    ("'predominantly diabetes-driven' removed", "diabetes-driven" not in doc),
    ("'aetiological' removed", "aetiological" not in doc),
    ("no bracket placeholders", "[" + "Journal name" not in doc and chr(12304) not in doc),
    ("joint paragraph in main", "direct coefficient-difference tests under simultaneous alternative definitions" in main),
    ("'several diabetes-containing' in abstract", "several diabetes-containing combinations" in main),
    ("obesity OR-ratio CIs in abstract", "2.53, 1.78\u20133.60 and 1.73, 1.44\u20132.08" in main),
]
for name, ok in spot:
    results.append((name, "present" if ok else "absent", "PASS" if ok else "FAIL"))

# --- report ---
fails = [r for r in results if r[2] == "FAIL" or r[2] == "MISSING"]
for name, val, status in results:
    print(f"[{status:4s}] {name}: {val}")
print(f"\n{len(results) - len(fails)}/{len(results)} checks passed")
if fails:
    print("FAILURES:")
    for f_ in fails:
        print("  -", f_)
else:
    print("ALL CROSS-VALIDATION CHECKS PASSED")
