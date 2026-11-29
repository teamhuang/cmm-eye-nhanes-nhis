#!/usr/bin/env Rscript
# 35_v3_extra_models.R -- design-based models for the v3 diabetes-definition ladder and
# diabetes-duration sensitivity analyses (companion to 34_v3_diq_build.py).
#
# Outputs:
#   sr3_diabetes_definition_ladder.csv -- CMM3 -> cataract OR under four diabetes definitions
#                                         (one identical sample, n reported)
#   sr3_duration_analysis.csv          -- duration-band model outputs + weighted descriptive
#
# Conventions follow 16_selfhtn_sensitivity.R (survey-weighted quasibinomial logit,
# age ns(df=4) + male + educ3 + smoke; Taylor linearisation).

suppressMessages({library(survey); library(splines)})

OUT <- "C:/ops2/output"
if (!file.exists(file.path(OUT, "nhanes_ext_diq.csv"))) OUT <- "H:/眼科论文/眼科2/analysis/output"
d <- read.csv(file.path(OUT, "nhanes_ext_diq.csv"))
cat("[load] nhanes_ext_diq.csv:", nrow(d), "rows\n")

# ---- S2 analytic sample (complete CMM3 components + outcome + core covariates) ----
d2 <- d[!is.na(d$CMM3) & !is.na(d$cataract) & !is.na(d$age) & !is.na(d$male) &
          !is.na(d$educ3) & !is.na(d$smoke) &
          !is.na(d$diabetes) & !is.na(d$hypertension) & !is.na(d$obesity), ]
cat("[info] S2 candidate n =", nrow(d2), "(events =", sum(d2$cataract), "); manuscript S2 = 6031 (791)\n")
if (nrow(d2) != 6031) cat("[warn] n differs from manuscript S2 -- check completeness rules before use.\n")

d2$educ3f <- factor(d2$educ3)
bb <- as.data.frame(ns(d2$age, df = 4)); names(bb) <- paste0("ag", 1:4)
d2 <- cbind(d2, bb)
covars <- "ag1+ag2+ag3+ag4+male+educ3f+smoke"

fit_or <- function(m, term) {
  b <- unname(coef(m)[term]); s <- unname(sqrt(vcov(m)[term, term]))
  data.frame(OR = round(exp(b), 2),
             lo = round(exp(b - qt(0.975, df.residual(m)) * s), 2),
             hi = round(exp(b + qt(0.975, df.residual(m)) * s), 2),
             p = signif(unname(summary(m)$coefficients[term, "Pr(>|t|)"]), 3))
}

# ---- A. Diabetes-definition ladder (one identical sample) --------------------------
# All rungs are fitted on ONE identical sample with all definition inputs non-missing
# (diabetes, insulin DIQ050, pills DID070, A1C LBXGH), mirroring the hypertension ladder.
# Rungs: told (primary) | told+medication | told+meds+A1C>=6.5 | laboratory (A1C>=6.5 or meds)
d2$has_pills <- !is.na(d2$pills) & d2$pills == 1
d2$has_ins   <- !is.na(d2$insulin) & d2$insulin == 1
d2$has_a1c   <- !is.na(d2$a1c65) & d2$a1c65 == 1
d2$dx_told   <- !is.na(d2$diabetes) & d2$diabetes == 1
keep_identical <- !is.na(d2$diabetes) & !is.na(d2$insulin) & !is.na(d2$pills) & !is.na(d2$a1c65) &
  !is.na(d2$hypertension) & !is.na(d2$obesity)
cat("[info] identical-sample rungs n =", sum(keep_identical), "\n")

defs <- list(
  "D told (primary)"         = d2$dx_told,
  "D told + medication"      = d2$dx_told | d2$has_ins | d2$has_pills,
  "D told + meds + A1C>=6.5" = d2$dx_told | d2$has_ins | d2$has_pills | d2$has_a1c,
  "D laboratory (A1C>=6.5 or meds)" = d2$has_a1c | d2$has_ins | d2$has_pills
)
ladder <- do.call(rbind, lapply(names(defs), function(nm){
  dd <- d2[keep_identical, ]
  dd$Dx <- as.numeric(defs[[nm]][keep_identical])
  dd$CMM3x <- dd$Dx + dd$hypertension + dd$obesity
  des <- svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~wt, data = dd, nest = TRUE)
  m <- svyglm(as.formula(paste("cataract ~ CMM3x +", covars)), des, family = quasibinomial())
  out <- fit_or(m, "CMM3x")
  data.frame(definition = nm, n = nrow(dd), events = sum(dd$cataract),
             diabetes_pct = round(100 * mean(dd$Dx), 1), out)
}))
cat("\n=== A. Diabetes-definition ladder (CMM3 -> cataract) ===\n")
print(ladder, row.names = FALSE)
write.csv(ladder, file.path(OUT, "sr3_diabetes_definition_ladder.csv"), row.names = FALSE)

# ---- B. Diabetes-duration analysis -------------------------------------------------
# Duration bands among diabetics: <10, 10-19, >=20 years (DIQ050); non-diabetics = "none".
ok_dia <- d2$diabetes == 1 & !is.na(d2$dur_yrs)
d2$band_num <- NA_real_
d2$band_num[d2$diabetes == 0] <- 0
d2$band_num[ok_dia] <- as.numeric(cut(d2$dur_yrs[ok_dia], c(0, 10, 20, Inf), right = FALSE))
d2$band0 <- factor(d2$band_num, levels = c(0, 1, 2, 3), labels = c("none", "lt10", "10_19", "ge20"))
d2$bandw <- factor(d2$band_num, levels = c(1, 2, 3), labels = c("lt10", "10_19", "ge20"))  # diabetics only
cat("\n[info] diabetics with duration:", sum(ok_dia), "; events:", sum(d2$cataract[ok_dia]), "\n")

des_full <- svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~wt, data = d2, nest = TRUE)
des_db   <- subset(des_full, diabetes == 1 & !is.na(dur_yrs))

# B1. weighted descriptive: surgery prevalence by duration band among diabetics
desc <- svyby(~cataract, ~band0, des_db, svymean, vartype = "se")
cat("\n=== B1. Weighted surgery prevalence by diabetes duration (diabetics only) ===\n")
print(desc, row.names = FALSE)

# B2. models on the full S2 sample
# NOTE: "diabetes + band0" is rank-deficient here (every diabetic with a duration belongs to
# exactly one band, so the diabetes indicator is collinear with the three band dummies and R
# silently drops the last one). We therefore report (i) bands replacing the diabetes indicator
# and (ii) duration within diabetics only, instead of an attenuation-check model.
m_main <- svyglm(as.formula(paste("cataract ~ diabetes + hypertension + obesity +", covars)),
                 des_full, family = quasibinomial())
m_dur  <- svyglm(as.formula(paste("cataract ~ band0 + hypertension + obesity +", covars)),
                 des_full, family = quasibinomial())
# within-diabetics model (reference band: <10 years)
m_dbw  <- svyglm(as.formula(paste("cataract ~ bandw +", covars)), des_db, family = quasibinomial())

rows <- rbind(
  cbind(model = "main effects (D = told diabetes)",       term = "diabetes", fit_or(m_main, "diabetes")),
  cbind(model = "duration bands replace D (vs no diabetes)",
        term = c("band0lt10", "band010_19", "band0ge20"),
        do.call(rbind, lapply(c("band0lt10", "band010_19", "band0ge20"), function(t) fit_or(m_dur, t)))),
  cbind(model = "within diabetics (reference <10 y)",     term = c("bandw10_19", "bandwge20"),
        do.call(rbind, lapply(c("bandw10_19", "bandwge20"), function(t) fit_or(m_dbw, t))))
)
wt_dur <- regTermTest(m_dur, "band0", method = "Wald")
wt_dbw <- regTermTest(m_dbw, "bandw",  method = "Wald")
rows <- rbind(rows,
  data.frame(model = "Wald test, duration bands (m_dur)",  term = "band0",
             OR = round(wt_dur$Ftest, 2), lo = wt_dur$df, hi = NA, p = signif(wt_dur$p, 3)),
  data.frame(model = "Wald test, duration bands (m_dbw, diabetics)", term = "band",
             OR = round(wt_dbw$Ftest, 2), lo = wt_dbw$df, hi = NA, p = signif(wt_dbw$p, 3)))
cat("\n=== B2. Duration models ===\n")
print(rows, row.names = FALSE)
write.csv(rows, file.path(OUT, "sr3_duration_analysis.csv"), row.names = FALSE)
cat("\n[done] outputs written to", OUT, "\n")
