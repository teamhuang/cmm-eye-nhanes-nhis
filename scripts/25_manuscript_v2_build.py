"""Manuscript v2 build (plan amendment A, 2026-11-10, BEFORE fitting).
No models fitted here. Reads only:
  nhanes_full_age40_with_missing.csv            (flow chain; unpublished intermediates)
  nhanes_ext.csv                                (S2, from 23)
Writes:
  v2m_flow_chain.csv        examined-base chain for the rewritten sample description
  v2m_denominator_check.csv interviewed vs examined denominators (audit A1 numbers)
  nhanes_ext_selfrep.csv    S2 + BPQ020 self-reported HTN + WHD010/020 self BMI
                            (CMM3_selfHTN / CMM3_selfALL, script-19 recipe)
Stages all outputs to C:/ops2/output for R script 26.
"""
import pyreadstat, pandas as pd, numpy as np, os

OUT   = r"H:\眼科论文\眼科2\analysis\output"
STAGE = r"C:\ops2\output"
RAW   = r"H:\眼科论文\眼科2\data\raw\nhanes"
os.makedirs(STAGE, exist_ok=True)

def rd(f):
    d, _ = pyreadstat.read_xport(os.path.join(RAW, f)); d.columns = [c.upper() for c in d.columns]; return d

def save_both(df, name):
    df.to_csv(os.path.join(OUT, name), index=False)
    df.to_csv(os.path.join(STAGE, name), index=False)
    print("wrote", name, df.shape)

full = pd.read_csv(os.path.join(OUT, "nhanes_full_age40_with_missing.csv"))

# ---------------- 1. denominators (audit A1, re-derived) ----------------
interviewed = len(full)
examined    = full["RIDSTATR"] == 2
wtpos       = full["WTMEC2YR"] > 0
exam        = examined & wtpos
denc = pd.DataFrame([
    dict(step="interviewed aged 40+", n=interviewed),
    dict(step="examined (RIDSTATR==2 & WTMEC2YR>0)", n=int(exam.sum())),
    dict(step="examined by cycle 2005-06", n=int(full.loc[exam & (full["SDDSRVYR"] == 4)].shape[0])),
    dict(step="examined by cycle 2007-08", n=int(full.loc[exam & (full["SDDSRVYR"] == 5)].shape[0])),
])
denc.to_csv(os.path.join(OUT, "v2m_denominator_check.csv"), index=False)
denc.to_csv(os.path.join(STAGE, "v2m_denominator_check.csv"), index=False)
print(denc.to_string(index=False))

# ---------------- 2. examined-base flow chain to S2 ----------------
educ_ok   = full["educ"].isin([1, 2, 3, 4, 5])
cat_ok    = full["cataract_surg"].notna()
amd_ok    = full["amd_self"].notna()
cmm3_ok   = full[["diabetes", "hypertension", "obesity"]].notna().all(axis=1)
smoke_ok  = full["ever_smoke"].notna()

steps = [
    ("interviewed aged 40+",              pd.Series(True, index=full.index)),
    ("examined (MEC)",                     exam),
    ("+ valid cataract-surgery history",   exam & cat_ok),
    ("+ valid self-reported AMD",          exam & cat_ok & amd_ok),
    ("+ education recorded (1-5)",         exam & cat_ok & amd_ok & educ_ok),
    ("+ valid ever-smoking",               exam & cat_ok & amd_ok & educ_ok & smoke_ok),
    ("+ complete CMM3 components (S2)",    exam & cat_ok & amd_ok & educ_ok & smoke_ok & cmm3_ok),
]
s2ref = pd.read_csv(os.path.join(OUT, "nhanes_ext.csv"))
chain = pd.DataFrame([dict(step=lab, n=int(m.sum()),
                           cataract_n=int(full.loc[m, "cataract_surg"].sum()),
                           amd_n=int(full.loc[m, "amd_self"].sum())) for lab, m in steps])
chain["check_matches_S2"] = [None,None,None,None,None,None, "MATCH" if chain.n.iloc[-1] == len(s2ref) else f"MISMATCH vs {len(s2ref)}"]
save_both(chain, "v2m_flow_chain.csv")
print(chain.to_string(index=False))

# ---------------- 3. self-report variables merged onto S2 ----------------
whq = pd.concat([rd("WHQ_D.xpt"), rd("WHQ_E.xpt")], ignore_index=True)[["SEQN","WHD010","WHD020"]].drop_duplicates("SEQN")
for v in ["WHD010","WHD020"]:
    whq[v] = pd.to_numeric(whq[v], errors="coerce")
bad = {9999, 7777, 777, 999, 8888, 888}
whq.loc[whq["WHD010"].isin(bad) | (whq["WHD010"] < 48) | (whq["WHD010"] > 84), "WHD010"] = np.nan
whq.loc[whq["WHD020"].isin(bad) | (whq["WHD020"] < 70) | (whq["WHD020"] > 700), "WHD020"] = np.nan
whq["bmi_self"]  = 703.0 * whq["WHD020"] / (whq["WHD010"] ** 2)
whq["obese_self"] = np.where(whq["bmi_self"].notna(), (whq["bmi_self"] >= 30).astype(float), np.nan)

bpq = pd.concat([rd("BPQ_D.xpt"), rd("BPQ_E.xpt")], ignore_index=True)[["SEQN","BPQ020"]].drop_duplicates("SEQN")
bpq["BPQ020"]  = pd.to_numeric(bpq["BPQ020"], errors="coerce")
bpq["htn_self"] = np.where(bpq["BPQ020"] == 1, 1.0, np.where(bpq["BPQ020"] == 2, 0.0, np.nan))

s2 = s2ref.drop(columns=[c for c in ("htn_self","obese_self","bmi_self") if c in s2ref.columns])
s2 = s2.merge(whq[["SEQN","bmi_self","obese_self"]], on="SEQN", how="left").merge(bpq[["SEQN","htn_self"]], on="SEQN", how="left")
s2["CMM3_selfHTN"] = s2[["diabetes","htn_self","obesity"]].sum(axis=1, skipna=False)
s2["CMM3_selfALL"] = s2[["diabetes","htn_self","obese_self"]].sum(axis=1, skipna=False)
print("S2 self-report merge: n=", len(s2),
      " htn_self missing:", int(s2.htn_self.isna().sum()),
      " obese_self missing:", int(s2.obese_self.isna().sum()),
      " CMM3_selfHTN valid:", int(s2.CMM3_selfHTN.notna().sum()),
      " CMM3_selfALL valid:", int(s2.CMM3_selfALL.notna().sum()))
print("prevalence: measured HTN", round(100*s2.hypertension.mean(),1),
      "| self HTN", round(100*s2.htn_self.mean(),1),
      "| measured obesity", round(100*s2.obesity.mean(),1),
      "| self obesity", round(100*s2.obese_self.mean(),1))
save_both(s2, "nhanes_ext_selfrep.csv")
print("BUILD MANUSCRIPT-V2 DONE")
