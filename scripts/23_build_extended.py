"""Post-rejection re-analysis: build extended analytic files (plan 2026-11-10, section 1/4/5).
No models fitted here. Outputs:
  nhanes_ext.csv        S2 CMM3 association sample + race4/pir5/insured (HIQ011)
  nhis_ext.csv          NHIS 17,613 rebuilt identically to 06 + race4/povrat/pir5/insured/eyeexam
  nhanes_gradable.csv   examined >=40 with valid CMM3 + worse-eye grading availability (selection check)
Writes to analysis/output (archive) and C:/ops2/output (R ASCII staging).
"""
import pyreadstat, pandas as pd, numpy as np, os, shutil

OUT  = r"H:\眼科论文\眼科2\analysis\output"
STAGE = r"C:\ops2\output"
RAW  = r"H:\眼科论文\眼科2\data\raw\nhanes"
RAWI = r"H:\眼科论文\眼科2\data\raw\nhis"
os.makedirs(STAGE, exist_ok=True)

def rd(f):
    d, _ = pyreadstat.read_xport(os.path.join(RAW, f)); d.columns = [c.upper() for c in d.columns]; return d

def save_both(df, name):
    df.to_csv(os.path.join(OUT, name), index=False)
    df.to_csv(os.path.join(STAGE, name), index=False)
    print("wrote", name, df.shape)

# ---------------- NHANES S2 + insurance ----------------
s2 = pd.read_csv(os.path.join(OUT, "nhanes_assoc_cmm3.csv"))
hiq = pd.concat([rd("HIQ_D.xpt"), rd("HIQ_E.xpt")], ignore_index=True)[["SEQN", "HIQ011"]].drop_duplicates("SEQN")
hiq["HIQ011"] = pd.to_numeric(hiq["HIQ011"], errors="coerce")
hiq["insured"] = np.where(hiq["HIQ011"] == 1, 1.0, np.where(hiq["HIQ011"] == 2, 0.0, np.nan))
s2 = s2.merge(hiq[["SEQN", "insured"]], on="SEQN", how="left")
s2["race4"] = s2["RIDRETH1"].map({1: 0, 2: 0, 3: 1, 4: 2, 5: 3})  # Hisp / NH White / NH Black / Other
s2["pir5"] = s2["pir"].clip(upper=5)
s2["educ3"] = np.where(s2["educ"] <= 2, 0, np.where(s2["educ"] == 3, 1, 2))
s2["smoke"] = s2["ever_smoke"]
s2["CMM3"] = s2[["diabetes", "hypertension", "obesity"]].sum(axis=1)
s2["cataract"] = s2["cataract_surg"]; s2["amd"] = s2["amd_self"]
print("NHANES S2 n=", len(s2), "insured missing:", int(s2.insured.isna().sum()),
      "race4 missing:", int(s2.race4.isna().sum()), "pir missing:", int(s2.pir.isna().sum()))
save_both(s2, "nhanes_ext.csv")

# S1 (CMM4 association sample) -> staging for R
s1 = pd.read_csv(os.path.join(OUT, "nhanes_assoc_cmm4.csv"))
s1.to_csv(os.path.join(STAGE, "nhanes_assoc_cmm4.csv"), index=False)
print("staged nhanes_assoc_cmm4.csv", s1.shape)

# ---------------- NHANES gradable-selection file ----------------
full = pd.read_csv(os.path.join(OUT, "nhanes_full_age40_with_missing.csv"))
opx = pd.concat([rd("OPXRET_D.xpt"), rd("OPXRET_E.xpt")], ignore_index=True)
opx = opx[["SEQN", "OPDUARM", "OPDULARM"]].drop_duplicates("SEQN")
for v in ["OPDUARM", "OPDULARM"]:
    opx[v] = pd.to_numeric(opx[v], errors="coerce")
opx["gradable"] = opx["OPDUARM"].notna().astype(int)
opx["amd_obj_any"] = np.where(opx["OPDUARM"].notna(), (opx["OPDUARM"] >= 1).astype(float), np.nan)
opx["amd_obj_late"] = np.where(opx["OPDULARM"].notna(), (opx["OPDULARM"] == 1).astype(float), np.nan)
g = full.drop(columns=["amd_obj_any", "amd_obj_late"]).merge(opx, on="SEQN", how="left")
g = g[(g["RIDSTATR"] == 2) & (g["WTMEC2YR"] > 0)].copy()
g["CMM3"] = g[["diabetes", "hypertension", "obesity"]].sum(axis=1, skipna=False)
g = g[g["CMM3"].notna()]
g["race4"] = g["RIDRETH1"].map({1: 0, 2: 0, 3: 1, 4: 2, 5: 3})
g["male"] = (g["RIAGENDR"] == 1).astype(float)
g["cataract"] = g["cataract_surg"]
g["wt"] = g["WTMEC2YR"] / 2.0
keep_cols = ["SEQN", "age", "male", "race4", "diabetes", "hypertension", "obesity", "CMM3",
             "cataract", "gradable", "amd_obj_any", "amd_obj_late", "educ", "ever_smoke",
             "wt", "SDMVPSU", "SDMVSTRA"]
g[keep_cols].to_csv(os.path.join(STAGE, "nhanes_gradable.csv"), index=False)
g[keep_cols].to_csv(os.path.join(OUT, "nhanes_gradable.csv"), index=False)
print("wrote nhanes_gradable.csv", len(g), "gradable:", int(g.gradable.sum()), "non-gradable:", int((1 - g.gradable).sum()))

# ---------------- NHIS extended (identical rebuild to 06 + new vars) ----------------
usecols = ['AGEP_A','SEX_A','EDUCP_A','SMKEV_A','DIBEV_A','HYPEV_A','BMICAT_A',
           'VIMCSURG_A','VIMMDEV_A','WTFA_A','PPSU','PSTRAT',
           'HISP_A','RACEALLP_A','POVRATTC_A','NOTCOV_A','EYEEX12M_A']
df = pd.read_csv(os.path.join(RAWI, "adult23.csv"), usecols=usecols)
def yesno(s):
    s = pd.to_numeric(s, errors="coerce")
    return pd.Series(np.where(s == 1, 1.0, np.where(s == 2, 0.0, np.nan)), index=s.index)
d = pd.DataFrame()
d["age"] = pd.to_numeric(df["AGEP_A"], errors="coerce")
d["male"] = (pd.to_numeric(df["SEX_A"], errors="coerce") == 1).astype(float)
d["smoke"] = yesno(df["SMKEV_A"])
d["diabetes"] = yesno(df["DIBEV_A"])
d["hypertension"] = yesno(df["HYPEV_A"])
bmi = pd.to_numeric(df["BMICAT_A"], errors="coerce")
d["obesity"] = np.where(bmi == 4, 1.0, np.where(bmi.isin([1, 2, 3]), 0.0, np.nan))
d["cataract"] = yesno(df["VIMCSURG_A"])
d["amd"] = yesno(df["VIMMDEV_A"])
e = pd.to_numeric(df["EDUCP_A"], errors="coerce")
d["educ"] = np.where(e.isin([1, 2, 3]), 0.0, np.where(e.isin([4, 5]), 1.0, np.where(e.isin([6, 7, 8, 9, 10]), 2.0, np.nan)))
d["wt"] = pd.to_numeric(df["WTFA_A"], errors="coerce"); d["psu"] = df["PPSU"]; d["strata"] = df["PSTRAT"]
d["CMM3"] = d[["diabetes", "hypertension", "obesity"]].sum(axis=1, skipna=False)
# new SES / access variables
hisp = pd.to_numeric(df["HISP_A"], errors="coerce")
race = pd.to_numeric(df["RACEALLP_A"], errors="coerce")
d["race4"] = np.where(hisp == 1, 0.0,
             np.where((hisp == 2) & (race == 1), 1.0,
             np.where((hisp == 2) & (race == 2), 2.0,
             np.where((hisp == 2) & race.isin([3, 4, 5, 6, 7, 8]), 3.0, np.nan))))
d["povrat"] = pd.to_numeric(df["POVRATTC_A"], errors="coerce")
d["pir5"] = d["povrat"].clip(upper=5)
nc = pd.to_numeric(df["NOTCOV_A"], errors="coerce")
d["insured"] = np.where(nc == 2, 1.0, np.where(nc == 1, 0.0, np.nan))
d["eyeexam"] = yesno(df["EYEEX12M_A"])
need = ["age", "male", "smoke", "CMM3", "cataract", "amd", "educ", "wt"]
mask = (d["age"] >= 40) & d[need].notna().all(axis=1)
da = d[mask].copy()
print("NHIS rebuilt n=", len(da))
# verify identical to existing analytic file
old = pd.read_csv(os.path.join(OUT, "nhis_analytic.csv"))
assert len(da) == len(old), f"n mismatch {len(da)} vs {len(old)}"
for c in ["age", "male", "smoke", "diabetes", "hypertension", "obesity", "cataract", "amd", "educ", "wt"]:
    a = da[c].reset_index(drop=True); b = old[c].reset_index(drop=True)
    assert np.allclose(a, b, equal_nan=True), f"column mismatch: {c}"
print("NHIS rebuild verified identical to nhis_analytic.csv on all shared columns")
print("race4 missing:", int(da.race4.isna().sum()), "insured missing:", int(da.insured.isna().sum()),
      "eyeexam missing:", int(da.eyeexam.isna().sum()), "povrat missing:", int(da.povrat.isna().sum()))
print("race4 dist:", da.race4.value_counts().sort_index().to_dict())
save_both(da, "nhis_ext.csv")
print("BUILD EXTENDED DONE")