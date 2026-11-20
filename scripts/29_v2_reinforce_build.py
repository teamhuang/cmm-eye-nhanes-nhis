"""v2 reinforcement build (2026-11-10, post-review P0/P1 descriptors).
Label: post-rejection exploratory, added in the 2026-11-10 review round; registered as
Amendment C (appended as a DATED NOTE to the frozen plan; no §6 decision depends on it).

1) nhanes_bpq_med.csv        SEQN + htn_med (BPQ040A==1; 0 when BPQ020==2 never told;
                             NA if BPQ020 unknown, BPQ040A in {7,9} while BPQ020==1).
2) nhanis_ext_vim.csv        NHIS analytic rebuild (script-23 recipe, verified identical
                             columns to nhis_analytic.csv) + VIMCSURG_A, VIMCAEV_A and the
                             composite outcome cat_composite honouring the questionnaire
                             skip rule (surgery=1 -> diagnosis item skipped; composite=1).
3) v2r_skip_crosstab.csv     empirical VIMCSURG_A x VIMCAEV_A crosstab (skip-audit).
4) NHANES cataract items (codebook-VERIFIED): VIQ031 = "General condition of
                              eyesight" (self-rating), NOT cataract; VIQ071 = "Ever had a
                              cataract operation". No NHANES diagnosis item exists, so
                              cat_diag = NA and cat_composite == cat_surg; the draft composite
                              (VIQ071==1 OR VIQ031==1) was INVALID and is dropped.
                              Written into nhanes_catcomposite.csv
                              (SEQN + cat_surg + cat_diag + cat_composite).
All outputs also staged to C:/ops2/output for R script 28.
"""
import pyreadstat, pandas as pd, numpy as np, os

OUT = r"H:\眼科论文\眼科2\analysis\output"
STAGE = r"C:\ops2\output"
HDIR = OUT
os.makedirs(STAGE, exist_ok=True)
RAW = r"H:\眼科论文\眼科2\data\raw\nhanes"
RAWI = r"H:\眼科论文\眼科2\data\raw\nhis"

def save_both(df, name):
    df.to_csv(os.path.join(OUT, name), index=False)
    df.to_csv(os.path.join(STAGE, name), index=False)
    print("wrote", name, df.shape)

def rd(f):
    d, _ = pyreadstat.read_xport(os.path.join(RAW, f)); d.columns = [c.upper() for c in d.columns]; return d

# ---------------- 1. NHANES BPQ040A (taking BP prescription) on S2 base ----------------
bp = pd.concat([rd("BPQ_D.xpt"), rd("BPQ_E.xpt")], ignore_index=True)[["SEQN", "BPQ020", "BPQ040A"]].drop_duplicates("SEQN")
for v in ["BPQ020", "BPQ040A"]:
    bp[v] = pd.to_numeric(bp[v], errors="coerce")
told = bp["BPQ020"].to_numpy(dtype="float64")
med = bp["BPQ040A"].to_numpy(dtype="float64")
htn_med = np.full(len(bp), np.nan)
htn_med = np.where(told == 2, 0.0, htn_med)                      # never told -> not on BP meds
htn_med = np.where((told == 1) & (med == 1), 1.0, htn_med)       # told -> on prescription yes
htn_med = np.where((told == 1) & (med == 2), 0.0, htn_med)       # told -> no prescription
# (stays NA if BPQ020 unknown, or if told==1 but BPQ040A in {7,9})
out1 = pd.DataFrame({"SEQN": bp["SEQN"], "BPQ020_toldhigh": told, "BPQ040A": med, "htn_med": htn_med})
save_both(out1, "nhanes_bpq_med.csv")

# ---------------- 2. NHANES cataract outcome items (codebook-VERIFIED 2026-11-10) ----
# pyreadstat labels of VIQ_D/VIQ_E prove there is NO cataract-diagnosis item:
#   VIQ031 = "General condition of eyesight" (self-rating 1=excellent..5=poor, 9=refused)
#   VIQ071 = "Ever had a cataract operation" (1/2, 9=refused); VIQ081 = which eye.
# The earlier draft definition (VIQ071==1 OR VIQ031==1) treated VIQ031==1
# ("excellent eyesight") as a diagnosis and was therefore INVALID; it is dropped.
# NHANES composite cataract collapses to surgery-only (cat_composite == cat_surg).
full = pd.read_csv(os.path.join(OUT, "nhanes_full_age40_with_missing.csv"))
vs = pd.to_numeric(full["VIQ071"], errors="coerce")
vd = pd.to_numeric(full["VIQ031"], errors="coerce")
surg = np.where(vs == 1, 1.0, np.where(vs == 2, 0.0, np.nan))
diag = np.full(len(full), np.nan)   # no cataract-diagnosis item exists in NHANES 2005-08
comp = surg.copy()                  # composite degenerates to surgery-only
print("VIQ031 value counts (self-rated vision, NOT cataract):",
      vd.value_counts(dropna=False).to_dict())
print("NHANES cataract-operation item VIQ071: events(all 40+) %.1f%% (n defined %d)"
      % (100 * np.nanmean(surg), int((~np.isnan(surg)).sum())))
exam = (full["RIDSTATR"] == 2) & (full["WTMEC2YR"] > 0)
cc = pd.DataFrame({"SEQN": full["SEQN"], "examined": exam.astype(int),
                   "cat_surg": surg, "cat_diag": diag, "cat_composite": comp})
save_both(cc, "nhanes_catcomposite.csv")

# ---------------- 3. NHIS analytic rebuild + composite cataract outcome ----------------
usecols = ['AGEP_A', 'SEX_A', 'EDUCP_A', 'SMKEV_A', 'DIBEV_A', 'HYPEV_A', 'BMICAT_A',
           'VIMCSURG_A', 'VIMCAEV_A', 'VIMMDEV_A', 'WTFA_A', 'PPSU', 'PSTRAT']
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
surg = yesno(df["VIMCSURG_A"]); diag = yesno(df["VIMCAEV_A"])
d["cataract"] = surg
d["amd"] = yesno(df["VIMMDEV_A"])
e = pd.to_numeric(df["EDUCP_A"], errors="coerce")
d["educ"] = np.where(e.isin([1, 2, 3]), 0.0, np.where(e.isin([4, 5]), 1.0,
             np.where(e.isin([6, 7, 8, 9, 10]), 2.0, np.nan)))
d["wt"] = pd.to_numeric(df["WTFA_A"], errors="coerce"); d["psu"] = df["PPSU"]; d["strata"] = df["PSTRAT"]
d["CMM3"] = d[["diabetes", "hypertension", "obesity"]].sum(axis=1, skipna=False)

# skip audit (documented in v2r_skip_crosstab.csv; race of skip: surgery=1 -> diag skipped)
ct = pd.crosstab(surg, diag, dropna=False).reset_index()
ct.columns = ["VIMCSURG_A"] + ["VIMCAEV_A=%s" % c for c in ct.columns[1:]]
ct.to_csv(os.path.join(STAGE, "v2r_skip_crosstab.csv"), index=False)
ct.to_csv(os.path.join(OUT, "v2r_skip_crosstab.csv"), index=False)
print("crosstab surgery x diagnosis:")
print(ct.to_string(index=False))

comp_n = np.full(len(d), np.nan)
s_ = surg.to_numpy(); g_ = diag.to_numpy()
none_armed = np.isnan(s_) & np.isnan(g_)
comp_n[~none_armed] = np.fmax(np.nan_to_num(s_[~none_armed], nan=-1), np.nan_to_num(g_[~none_armed], nan=-1))
comp_n = np.where(~none_armed, np.where(comp_n >= 1, 1.0, 0.0), np.nan)
d["cat_surg"] = s_; d["cat_diag"] = g_; d["cat_composite"] = comp_n

need = ["age", "male", "smoke", "CMM3", "cataract", "amd", "educ", "wt"]
mask = (d["age"] >= 40) & d[need].notna().all(axis=1)
da = d[mask].copy()
print("NHIS rebuilt n=", len(da))
old = pd.read_csv(os.path.join(OUT, "nhis_analytic.csv"))
assert len(da) == len(old), f"n mismatch {len(da)} vs {len(old)}"
for c in ["age", "male", "smoke", "diabetes", "hypertension", "obesity", "cataract", "amd", "educ", "wt"]:
    a = da[c].reset_index(drop=True); b = old[c].reset_index(drop=True)
    assert np.allclose(a, b, equal_nan=True), f"column mismatch: {c}"
print("NHIS rebuild verified identical to nhis_analytic.csv on all shared columns")

keep = ["age", "male", "educ", "smoke", "diabetes", "hypertension", "obesity", "CMM3",
        "cat_surg", "cat_diag", "cat_composite", "wt", "psu", "strata"]
save_both(da[keep], "nhanis_ext_vim.csv")
print("NHIS events: surg %d | diag(asked,int) %s | composite(defined) %s (among analytic n=%d)" % (
    int(sum(da.cat_surg == 1)), str((sum(da.cat_diag == 1))) + "/defined=" + str(int(sum(da.cat_diag.notna()))),
    str(int(sum(da.cat_composite == 1))) + "/defined=" + str(int(sum(da.cat_composite.notna()))),
    len(da)))

# ---------------- 4. quick weighted prevalence of the three NHIS outcomes ----------------
w = (da["wt"].to_numpy() / da["wt"].mean())
for c in ["cat_surg", "cat_diag", "cat_composite"]:
    v = da[c].to_numpy()
    m = ~np.isnan(v)
    print("NHIS weighted %-14s %.2f%% (n defined %d, events %d)" % (c, 100 * np.nansum(w[m] * v[m]) / np.nansum(w[m]), int(m.sum()), int(np.nansum(v))))
print("V2-REINFORCE BUILD DONE")
