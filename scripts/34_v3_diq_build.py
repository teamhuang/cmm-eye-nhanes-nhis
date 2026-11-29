#!/usr/bin/env Rscript
# 34_v3_diq_build.py -- build the v3 diabetes-definition / diabetes-duration sensitivity dataset.
#
# Codebook-verified NHANES 2005-2008 DIQ variables (identical structure in DIQ_D and DIQ_E):
#   DIQ010  Doctor told you have diabetes          (1/2; primary definition, already in base)
#   DIQ050  Taking insulin now                     (1/2)
#   DID070  Take diabetic pills to lower blood sugar (1/2)
#   DID040  Age when first told you had diabetes   (years; 777 refused / 999 don't know)
#           -> diabetes duration = current age (RIDAGEYR) - DID040
#   LBXGH   Glycohemoglobin A1C (%)                (GHB_D / GHB_E files; downloaded if absent)
#
# NOTE: DIQ080 is "Diabetes affected eyes/had retinopathy" (NOT pills) -- verified 2026-11-29.
#
# Reads:  data/raw/nhanes/DIQ_D.xpt, DIQ_E.xpt, GHB_D.xpt, GHB_E.xpt (if available)
#         analysis/output/nhanes_ext.csv
# Writes: analysis/output/nhanes_ext_diq.csv
#
# No model is fitted here; design-based models are in 35_v3_extra_models.R.

import os
import sys
import urllib.request

import pandas as pd
import pyreadstat

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
RAW = os.path.join(ROOT, "data", "raw", "nhanes")
OUT_DIR = os.path.join(ROOT, "analysis", "output")
os.makedirs(OUT_DIR, exist_ok=True)

GHB_URLS = {
    "GHB_D.xpt": "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2005/DataFiles/GHB_D.xpt",
    "GHB_E.xpt": "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2007/DataFiles/GHB_E.xpt",
}

# DIQ010 stays in the base file; the DIQ side keeps only the new items (avoids suffix collision)
DIQ_KEEP = ["SEQN", "DIQ050", "DID070", "DID040"]


def read_xpt(path):
    df, meta = pyreadstat.read_xport(path)
    print(f"[read] {os.path.basename(path)}: {len(df)} rows")
    return df


def main():
    # ---- DIQ files (mandatory) -------------------------------------------------
    diq_frames = []
    for fn in ("DIQ_D.xpt", "DIQ_E.xpt"):
        p = os.path.join(RAW, fn)
        if not os.path.exists(p):
            sys.exit(f"[error] missing {p}; DIQ_D/DIQ_E are required.")
        df = read_xpt(p)
        missing = [c for c in DIQ_KEEP if c not in df.columns]
        if missing:
            sys.exit(f"[error] {fn} lacks {missing} -- check cycle codebook before proceeding.")
        diq_frames.append(df[DIQ_KEEP])
    diq = pd.concat(diq_frames, ignore_index=True)
    print(f"[info] DIQ pooled: {len(diq)} rows")

    # ---- GHB files (A1C; download if missing) ----------------------------------
    ghb_frames = []
    for fn, url in GHB_URLS.items():
        p = os.path.join(RAW, fn)
        if not os.path.exists(p):
            print(f"[download] {url} -> {p}")
            req = urllib.request.Request(url, headers={
                "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) research data fetch"})
            with urllib.request.urlopen(req, timeout=60) as r, open(p, "wb") as f:
                f.write(r.read())
        # XPT files start with the SAS transport magic "HEADER RECORD"
        with open(p, "rb") as f:
            head = f.read(14)
        if not head.startswith(b"HEADER RECORD"):
            sys.exit(f"[error] {fn} is not a valid XPT file (starts with {head[:12]!r}); "
                     f"CDC may have returned an HTML page -- check {url}")
        df = read_xpt(p)
        if "LBXGH" not in df.columns:
            sys.exit(f"[error] {fn} lacks LBXGH -- verify the A1C file variable name.")
        ghb_frames.append(df[["SEQN", "LBXGH"]])
    ghb = pd.concat(ghb_frames, ignore_index=True)

    # ---- merge onto the extended analysis file ---------------------------------
    base_path = os.path.join(OUT_DIR, "nhanes_ext.csv")
    base = pd.read_csv(base_path)
    print(f"[info] nhanes_ext.csv: {len(base)} rows")

    for col in ("DIQ050", "DID070", "DID040", "LBXGH", "dur_yrs", "insulin", "pills", "a1c65"):
        if col in base.columns:
            base = base.drop(columns=[col])
    base = base.merge(diq, on="SEQN", how="left").merge(ghb, on="SEQN", how="left")

    # ---- minimal cleaning (no modelling decisions here) -------------------------
    base["insulin"] = (base["DIQ050"] == 1).astype("Int64")
    base.loc[base["DIQ050"].isna(), "insulin"] = pd.NA
    base["pills"] = (base["DID070"] == 1).astype("Int64")
    base.loc[base["DID070"].isna(), "pills"] = pd.NA
    # Skip-pattern fix: DID070 (pills) is asked only of told diabetics; for told-negative
    # respondents the missing item means "not applicable" -> no medication.
    skip_pills = (base["DIQ010"] == 2) & (base["DID070"].isna())
    base.loc[skip_pills, "pills"] = 0
    print(f"[info] pills skip-pattern fix applied to {skip_pills.sum()} told-negative respondents")
    skip_ins = (base["DIQ010"] == 2) & (base["DIQ050"].isna())
    if skip_ins.any():
        base.loc[skip_ins, "insulin"] = 0
        print(f"[info] insulin skip-pattern fix applied to {skip_ins.sum()} told-negative respondents")
    # duration = current age - age at diagnosis; refused/unknown (>=777) or negative -> missing
    base["dur_yrs"] = base["age"] - pd.to_numeric(base["DID040"], errors="coerce")
    base.loc[base["DID040"] >= 777, "dur_yrs"] = pd.NA
    base.loc[base["dur_yrs"] < 0, "dur_yrs"] = pd.NA
    # A1C in % (LBXGH); diabetic-range >= 6.5
    base["a1c65"] = (base["LBXGH"] >= 6.5).astype("Int64")
    base.loc[base["LBXGH"].isna(), "a1c65"] = pd.NA

    out_path = os.path.join(OUT_DIR, "nhanes_ext_diq.csv")
    base.to_csv(out_path, index=False)
    print(f"[write] {out_path}: {len(base)} rows; new cols: DIQ050, DID070, DID040, LBXGH, dur_yrs, insulin, pills, a1c65")

    # quick coverage report within the S2 candidate sample (complete CMM3 + cataract + core covars)
    s2 = base.dropna(subset=["CMM3", "cataract", "age", "male", "educ3", "smoke",
                             "diabetes", "hypertension", "obesity"])
    print(f"[info] S2-candidate rows: {len(s2)}")
    for c in ("dur_yrs", "insulin", "pills", "LBXGH"):
        print(f"        {c}: non-missing {s2[c].notna().sum()} / {len(s2)}")


if __name__ == "__main__":
    main()
