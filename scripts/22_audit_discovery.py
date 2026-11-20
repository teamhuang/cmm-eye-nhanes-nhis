"""Post-rejection design audit - discovery (read-only, no models fitted).
Verifies: (1) NHANES age>=40 denominator (interviewed vs examined);
(2) sample sizes under alternative completeness criteria (CRP/PIR/lipids);
(3) VIQ/OPXRET variable labels and available weight variables;
(4) NHIS 2023 available SES / access / insurance variables.
"""
import pandas as pd, numpy as np, pyreadstat, os, json

OUT = r"H:\眼科论文\眼科2\analysis\output"
RAW_NH = r"H:\眼科论文\眼科2\data\raw\nhanes"
RAW_NI = r"H:\眼科论文\眼科2\data\raw\nhis"

full = pd.read_csv(os.path.join(OUT, "nhanes_full_age40_with_missing.csv"))
print("=== NHANES full file (age>=40) ===")
print("rows:", len(full))
print("RIDSTATR counts:", full["RIDSTATR"].value_counts(dropna=False).to_dict())
print("WTMEC2YR>0:", int((full["WTMEC2YR"] > 0).sum()), " WTMEC2YR==0:", int((full["WTMEC2YR"] == 0).sum()), " NaN:", int(full["WTMEC2YR"].isna().sum()))
print("examined (RIDSTATR==2 & WTMEC2YR>0):", int(((full["RIDSTATR"] == 2) & (full["WTMEC2YR"] > 0)).sum()))
print("by cycle, examined:", full.loc[(full["RIDSTATR"] == 2) & (full["WTMEC2YR"] > 0), "SDDSRVYR"].value_counts().to_dict())

# --- alternative sample definitions (all require examined + valid outcomes + core covariates) ---
educ_ok = full["educ"].isin([1, 2, 3, 4, 5])
examined = (full["RIDSTATR"] == 2) & (full["WTMEC2YR"] > 0)
core = examined & full["cataract_surg"].notna() & full["amd_self"].notna() & full["age"].notna() & full["male"].notna() & educ_ok & full["ever_smoke"].notna()
cmm4_ok = full["CMM"].notna()
cmm3_ok = full[["diabetes", "hypertension", "obesity"]].notna().all(axis=1)
crp_ok = full["log2crp"].notna()
pir_ok = full["pir"].notna()

samples = {
    "S0_current_complete_case (CMM4+CRP+PIR+covars)": core & cmm4_ok & crp_ok & pir_ok,
    "S1_CMM4_assoc (drop CRP+PIR)": core & cmm4_ok,
    "S2_CMM3_assoc (drop lipids+CRP+PIR)": core & cmm3_ok,
    "S2b_CMM3_assoc_single_outcome_cataract": examined & full["cataract_surg"].notna() & full["age"].notna() & full["male"].notna() & educ_ok & full["ever_smoke"].notna() & cmm3_ok,
    "S3_CMM3+CRP (mediator sample, no PIR)": core & cmm3_ok & crp_ok,
}
print("\n=== Alternative NHANES samples ===")
for k, m in samples.items():
    sub = full.loc[m]
    print(f"{k}: n={int(m.sum())}, cataract cases={int(sub['cataract_surg'].sum())}, AMD cases={int(sub['amd_self'].sum())}")

# overlap S0 vs S2
s0 = samples["S0_current_complete_case (CMM4+CRP+PIR+covars)"]; s2 = samples["S2_CMM3_assoc (drop lipids+CRP+PIR)"]
print("S0 subset of S2:", bool((s0 & ~s2).sum() == 0), "| added in S2:", int((s2 & ~s0).sum()))
print("S2 missingness drivers among core-examined: lipids", int((core & ~cmm4_ok & cmm3_ok).sum()), "CRP-only", int((core & cmm4_ok & ~crp_ok).sum()), "PIR-only", int((core & cmm4_ok & crp_ok & ~pir_ok).sum()))

# save S1/S2 analytic files for R (keep all columns)
full.loc[samples["S1_CMM4_assoc (drop CRP+PIR)"]].to_csv(os.path.join(OUT, "nhanes_assoc_cmm4.csv"), index=False)
full.loc[s2].to_csv(os.path.join(OUT, "nhanes_assoc_cmm3.csv"), index=False)
print("saved nhanes_assoc_cmm4.csv / nhanes_assoc_cmm3.csv")

# --- VIQ labels ---
print("\n=== VIQ_D variable labels ===")
_, meta = pyreadstat.read_xport(os.path.join(RAW_NH, "VIQ_D.xpt"), metadataonly=True)
for c, l in zip(meta.column_names, meta.column_labels):
    print(c, "|", l)

# --- OPXRET columns: weights? worse-eye vars? ---
print("\n=== OPXRET_D columns ===")
_, meta = pyreadstat.read_xport(os.path.join(RAW_NH, "OPXRET_D.xpt"), metadataonly=True)
cols = list(meta.column_names)
print("n cols:", len(cols))
print("weight-like:", [c for c in cols if c.upper().startswith("WT")])
print("OPDU/grading:", [c for c in cols if c.upper().startswith(("OPDU", "OPDD"))])
print("all:", cols)

# --- NHIS header scan ---
print("\n=== NHIS adult23 candidate SES/access columns ===")
hdr = pd.read_csv(os.path.join(RAW_NI, "adult23.csv"), nrows=0).columns.tolist()
print("total columns:", len(hdr))
import re
pat = re.compile(r"(HISP|RACE|INC|POV|INS|MEDIC|PRVT|PUB|COV|VIM|EYE|GLUC|DIB|HYP|BMI|EDUC|SMK)", re.I)
cand = [c for c in hdr if pat.search(c)]
print(cand)