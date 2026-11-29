# -*- coding: utf-8 -*-
"""39_v5_joint_bp_build.py -- merge BPQ items (BPQ020 told hypertension, BPQ040A
antihypertensive medication) onto the S2 BP-merged dataset for the v5 analyses:
(a) joint exposure-definition sensitivity (laboratory diabetes x treat-aware hypertension);
(b) routine-readings (1-3) blood-pressure audit (model fitting in 40_v5_models.R).

Reads:  data/raw/nhanes/BPQ_D.xpt, BPQ_E.xpt; analysis/output/nhanes_ext_diq_bp.csv
Writes: analysis/output/nhanes_ext_diq_joint.csv
"""
import os

import pandas as pd
import pyreadstat

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
RAW = os.path.join(ROOT, "data", "raw", "nhanes")
OUT_DIR = os.path.join(ROOT, "analysis", "output")

frames = []
for fn in ("BPQ_D.xpt", "BPQ_E.xpt"):
    df, meta = pyreadstat.read_xport(os.path.join(RAW, fn))
    for v in ("BPQ020", "BPQ040A"):
        if v not in df.columns:
            raise SystemExit(f"[error] {fn} lacks {v}: {meta.column_names_to_labels.get(v)}")
    print(f"[read] {fn}: BPQ020 = {meta.column_names_to_labels.get('BPQ020')}; "
          f"BPQ040A = {meta.column_names_to_labels.get('BPQ040A')}")
    frames.append(df[["SEQN", "BPQ020", "BPQ040A"]])
bpq = pd.concat(frames, ignore_index=True)

base = pd.read_csv(os.path.join(OUT_DIR, "nhanes_ext_diq_bp.csv"))
for col in ("BPQ020", "BPQ040A"):
    if col in base.columns:
        base = base.drop(columns=[col])
out = base.merge(bpq, on="SEQN", how="left")
# Skip-pattern fix: BPQ040A (BP medication) is asked only of BPQ020==1 respondents;
# for told-negative respondents the missing item means "no medication".
skip = (out["BPQ020"] == 2) & (out["BPQ040A"].isna())
out.loc[skip, "BPQ040A"] = 2
print(f"[info] BPQ040A skip-pattern fix applied to {int(skip.sum())} told-negative respondents")
out.to_csv(os.path.join(OUT_DIR, "nhanes_ext_diq_joint.csv"), index=False)

s2 = out.dropna(subset=["CMM3", "cataract"])
print(f"[write] nhanes_ext_diq_joint.csv: {len(out)} rows")
print(f"[info] BPQ020 non-missing {out['BPQ020'].notna().sum()}, BPQ040A non-missing {out['BPQ040A'].notna().sum()}")
print(f"[info] BPQ020==1 (told HTN): {int((out['BPQ020'] == 1).sum())} of S2-candidate {len(s2)}")
print(f"[info] BPQ040A==1 (BP medication): {int((out['BPQ040A'] == 1).sum())}")
