"""Manuscript v2 descriptive add-on (2026-11-10, post-fit, no models).
Completer-vs-excluded comparison supporting Section 3.1 of 眼科2_v2.md:
examined base (RIDSTATR==2 & WTMEC2YR>0) split into S2 completers (in nhanes_ext.csv)
vs examined non-completers; UNWEIGHTED descriptive means/proportions only.
Writes v2m_completer_comparison.csv. Amplitude: descriptive re-expression only.
"""
import pandas as pd, os

OUT = r"H:\眼科论文\眼科2\analysis\output"
STAGE = r"C:\ops2\output"
os.makedirs(STAGE, exist_ok=True)

full = pd.read_csv(os.path.join(OUT, "nhanes_full_age40_with_missing.csv"))
s2 = pd.read_csv(os.path.join(OUT, "nhanes_ext.csv"))

exam = (full["RIDSTATR"] == 2) & (full["WTMEC2YR"] > 0)
in_s2 = full["SEQN"].isin(set(s2["SEQN"]))

comp = exam & in_s2
nonc = exam & ~in_s2
rows = [dict(group="completers (S2)", n=int(comp.sum())),
        dict(group="examined non-completers", n=int(nonc.sum()))]

def col(f):
    v = ["age", "diabetes", "hypertension", "obesity", "cataract_surg", "amd_self", "educ", "ever_smoke"]
    c = full.loc[f, v]
    return c

for name, mask in [("completers (S2)", comp), ("examined non-completers", nonc)]:
    c = col(mask)
    rows.append(dict(group=name, n=int(mask.sum()), age_mean=round(c["age"].mean(), 2),
                     diabetes=round(100 * c["diabetes"].mean(), 1),
                     hypertension=round(100 * c["hypertension"].mean(), 1),
                     obesity=round(100 * c["obesity"].mean(), 1),
                     cataract_surgery=round(100 * c["cataract_surg"].mean(), 1),
                     amd_self=round(100 * c["amd_self"].mean(), 1)))

out = pd.DataFrame(rows)
pd.DataFrame(rows[:2]).to_csv(os.path.join(OUT, "v2m_completer_comparison.csv"), index=False)
# keep the full descriptive table in the same file (second block)
full_tab = pd.DataFrame([
    dict(var="age (mean)", completers=round(full.loc[comp, "age"].mean(), 2), noncompleters=round(full.loc[nonc, "age"].mean(), 2)),
    dict(var="diabetes %", completers=round(100 * full.loc[comp, "diabetes"].mean(), 1), noncompleters=round(100 * full.loc[nonc, "diabetes"].mean(), 1)),
    dict(var="hypertension %", completers=round(100 * full.loc[comp, "hypertension"].mean(), 1), noncompleters=round(100 * full.loc[nonc, "hypertension"].mean(), 1)),
    dict(var="obesity %", completers=round(100 * full.loc[comp, "obesity"].mean(), 1), noncompleters=round(100 * full.loc[nonc, "obesity"].mean(), 1)),
    dict(var="cataract surgery history %", completers=round(100 * full.loc[comp, "cataract_surg"].mean(), 1), noncompleters=round(100 * full.loc[nonc, "cataract_surg"].mean(), 1)),
    dict(var="self-reported AMD %", completers=round(100 * full.loc[comp, "amd_self"].mean(), 1), noncompleters=round(100 * full.loc[nonc, "amd_self"].mean(), 1)),
])
full_tab.to_csv(os.path.join(OUT, "v2m_completer_comparison.csv"), index=False)
full_tab.to_csv(os.path.join(STAGE, "v2m_completer_comparison.csv"), index=False)
print(f"completers n={int(comp.sum())}, non-completers n={int(nonc.sum())}")
print(full_tab.to_string(index=False))
