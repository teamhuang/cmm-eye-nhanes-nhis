# -*- coding: utf-8 -*-
"""37_v4_bp_merge.py -- merge raw NHANES blood-pressure readings (BPXSY1-4, BPXDI1-4)
onto the S2 analysis dataset for the v4 reading-selection audit (companion to
36_v4_checks.R part D).

Reads:  data/raw/nhanes/BPX_D.xpt, BPX_E.xpt; analysis/output/nhanes_ext_diq.csv
Writes: analysis/output/nhanes_ext_diq_bp.csv
"""
import os

import pandas as pd
import pyreadstat

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
RAW = os.path.join(ROOT, "data", "raw", "nhanes")
OUT_DIR = os.path.join(ROOT, "analysis", "output")

KEEP = ["SEQN", "BPXSY1", "BPXDI1", "BPXSY2", "BPXDI2", "BPXSY3", "BPXDI3", "BPXSY4", "BPXDI4"]

frames = []
for fn in ("BPX_D.xpt", "BPX_E.xpt"):
    df, meta = pyreadstat.read_xport(os.path.join(RAW, fn))
    missing = [c for c in KEEP if c not in df.columns]
    if missing:
        raise SystemExit(f"[error] {fn} lacks {missing}")
    frames.append(df[KEEP])
bp = pd.concat(frames, ignore_index=True)
print(f"[info] BPX pooled: {len(bp)} rows")

base = pd.read_csv(os.path.join(OUT_DIR, "nhanes_ext_diq.csv"))
for col in KEEP[1:]:
    if col in base.columns:
        base = base.drop(columns=[col])
out = base.merge(bp, on="SEQN", how="left")

# sanity: replicate the existing measured-hypertension inputs (SBP_mean/DBP_mean were built
# as means of BPXSY2-4/BPXDI2-4 with zero/missing treated as absent)
def rowmean(df_, cols):
    v = df_[cols].where(df_[cols] > 0)
    return v.mean(axis=1, skipna=True)

sbp_check = rowmean(out, ["BPXSY2", "BPXSY3", "BPXSY4"])
dbp_check = rowmean(out, ["BPXDI2", "BPXDI3", "BPXDI4"])
htn_check = ((sbp_check >= 140) | (dbp_check >= 90)).astype(float)
htn_check[sbp_check.isna() & dbp_check.isna()] = pd.NA
agree = (htn_check == out["hypertension"])
n_both = int((htn_check.notna() & out["hypertension"].notna()).sum())
print(f"[check] rebuilt primary definition agrees with stored 'hypertension' on "
      f"{int(agree.sum())}/{n_both} rows")
if not bool(agree[htn_check.notna() & out["hypertension"].notna()].all()):
    print("[warn] rebuild mismatch -- inspect SBP_mean construction before proceeding")

out_path = os.path.join(OUT_DIR, "nhanes_ext_diq_bp.csv")
out.to_csv(out_path, index=False)
print(f"[write] {out_path}: {len(out)} rows")
