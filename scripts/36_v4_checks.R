#!/usr/bin/env Rscript
# 36_v4_checks.R -- v4 pre-submission checks (Amendment F continuation):
#   A. Direct coefficient-difference tests in the mutually adjusted main-effects model
#      (H0: beta_D = beta_H and H0: beta_D = beta_O), NHANES S2 and NHIS.
#   B. Diabetes-duration ordinal trend within diabetics (age-adjusted).
#   C. Inverse-probability-of-completion weighting diagnostics (weight distribution,
#      effective sample size, covariate balance before/after weighting).
#   D. Blood-pressure reading-selection audit: primary definition (mean of BPXSY2-4)
#      vs alternative (mean of ALL available readings incl. the first).
#
# Conventions follow 35_v3_extra_models.R. Outputs: sr4_*.csv

suppressMessages({library(survey); library(splines)})

OUT <- "C:/ops2/output"
if (!file.exists(file.path(OUT, "nhanes_ext_diq.csv"))) OUT <- "H:/眼科论文/眼科2/analysis/output"

# ---------------------------------------------------------------- data
d <- read.csv(file.path(OUT, "nhanes_ext_diq.csv"))
d2 <- d[!is.na(d$CMM3) & !is.na(d$cataract) & !is.na(d$age) & !is.na(d$male) &
          !is.na(d$educ3) & !is.na(d$smoke) &
          !is.na(d$diabetes) & !is.na(d$hypertension) & !is.na(d$obesity), ]
d2$educ3f <- factor(d2$educ3)
bb <- as.data.frame(ns(d2$age, df = 4)); names(bb) <- paste0("ag", 1:4); d2 <- cbind(d2, bb)

# duration bands must exist BEFORE the design object is built (design stores a data copy)
ok_dia <- d2$diabetes == 1 & !is.na(d2$dur_yrs)
d2$band_num <- NA_real_
d2$band_num[d2$diabetes == 0] <- 0
d2$band_num[ok_dia] <- as.numeric(cut(d2$dur_yrs[ok_dia], c(0, 10, 20, Inf), right = FALSE))
d2$dscore <- d2$band_num

cat("[S2] n =", nrow(d2), "events =", sum(d2$cataract), "\n")
des_nhanes <- svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~wt, data = d2, nest = TRUE)

nh <- read.csv(file.path(OUT, "nhis_analytic.csv"))
nh$educf <- factor(nh$educ)
b2 <- as.data.frame(ns(nh$age, df = 4)); names(b2) <- paste0("ag", 1:4); nh <- cbind(nh, b2)
cat("[NHIS] n =", nrow(nh), "events =", sum(nh$cataract), "\n")
des_nhis <- svydesign(id = ~psu, strata = ~strata, weights = ~wt, data = nh, nest = TRUE)

fit_me <- function(des) svyglm(cataract ~ diabetes + hypertension + obesity + ag1+ag2+ag3+ag4+male+educf+smoke, des, family = quasibinomial())
fit_me_nhanes <- function(des) svyglm(cataract ~ diabetes + hypertension + obesity + ag1+ag2+ag3+ag4+male+educ3f+smoke, des, family = quasibinomial())

# ---- A. direct coefficient-difference tests ----------------------------------------
contrast_row <- function(m, name, i, j) {
  b <- coef(m); V <- vcov(m)
  cv <- rep(0, length(b)); cv[i] <- 1; cv[j] <- -1
  est <- sum(cv * b); se <- sqrt(as.numeric(t(cv) %*% V %*% cv))
  chi2 <- (est / se)^2; dfres <- df.residual(m)
  p <- pf(chi2, 1, dfres, lower.tail = FALSE)
  data.frame(survey = name, contrast = "beta_D - beta_H", OR_ratio = round(exp(est), 2),
             lo = round(exp(est - qt(0.975, dfres) * se), 2),
             hi = round(exp(est + qt(0.975, dfres) * se), 2),
             F1 = round(chi2, 2), df1 = 1, df2 = dfres, p = signif(p, 3))
}
run_contrasts <- function(m, name) {
  b <- coef(m)
  r1 <- contrast_row(m, name, which(names(b) == "diabetes"), which(names(b) == "hypertension"))
  r2 <- contrast_row(m, name, which(names(b) == "diabetes"), which(names(b) == "obesity"))
  r2$contrast <- "beta_D - beta_O"
  rbind(r1, r2)
}
mA <- fit_me_nhanes(des_nhanes)
mN <- fit_me(des_nhis)
contr <- rbind(run_contrasts(mA, "NHANES S2"), run_contrasts(mN, "NHIS 2023"))
cat("\n=== A. Direct coefficient-difference tests (mutually adjusted main-effects model) ===\n")
print(contr, row.names = FALSE)
write.csv(contr, file.path(OUT, "sr4_component_contrasts.csv"), row.names = FALSE)

# ---- B. duration ordinal trend within diabetics -------------------------------------
des_db <- subset(des_nhanes, diabetes == 1 & !is.na(dur_yrs))
m_score <- svyglm(cataract ~ dscore + ag1+ag2+ag3+ag4+male+educ3f+smoke,
                  subset(des_nhanes, diabetes == 1 & !is.na(dscore)), family = quasibinomial())
b <- coef(m_score)["dscore"]; s <- sqrt(vcov(m_score)["dscore", "dscore"]); dfres <- df.residual(m_score)
trend <- data.frame(model = "ordinal duration score within diabetics (per band step)",
                    OR = round(exp(b), 2), lo = round(exp(b - qt(0.975, dfres) * s), 2),
                    hi = round(exp(b + qt(0.975, dfres) * s), 2),
                    p = signif(summary(m_score)$coefficients["dscore", "Pr(>|t|)"], 3))
cat("\n=== B. Duration ordinal trend (age-adjusted, within diabetics) ===\n")
print(trend, row.names = FALSE)
write.csv(trend, file.path(OUT, "sr4_duration_trend.csv"), row.names = FALSE)

# ---- C. IPW diagnostics --------------------------------------------------------------
fb <- read.csv(file.path(OUT, "nhanes_full_age40_with_missing.csv"))
fb <- fb[fb$RIDSTATR == 2 & fb$WTMEC2YR > 0 & !is.na(fb$WTMEC2YR), ]          # examined base
fb$complete <- fb$SEQN %in% d2$SEQN                                            # S2 membership
fb$race4 <- ifelse(fb$RIDRETH1 %in% c(1, 2), "Hispanic",
             ifelse(fb$RIDRETH1 == 3, "NH White",
              ifelse(fb$RIDRETH1 == 4, "NH Black", "Other")))
fb$race4 <- factor(fb$race4, levels = c("Hispanic", "NH White", "NH Black", "Other"))
cyc_hi <- max(unique(fb$SDDSRVYR))                    # later cycle (empirical codes 4/5)
fb$cycle7v <- as.numeric(fb$SDDSRVYR == cyc_hi)
fb$male <- as.numeric(fb$RIAGENDR == 1)
des_fb <- svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~WTMEC2YR, data = fb, nest = TRUE)
mcomp <- svyglm(complete ~ age + male + race4 + cycle7v, des_fb, family = quasibinomial())
fb$p_comp <- predict(mcomp, newdata = fb, type = "response")   # probability of completing
fb$ipw <- ifelse(fb$complete, 1, 1 / pmax(fb$p_comp, 1e-6))    # inverse probability of completion
q99 <- quantile(fb$ipw, 0.99); fb$ipw_t <- pmin(fb$ipw, q99)
ess <- function(w) sum(w)^2 / sum(w^2)
ess_comp <- ess(fb$wt[fb$complete]); ess_ipw <- ess(fb$ipw_t)
wstats <- data.frame(
  n_examined = nrow(fb), n_complete = sum(fb$complete),
  weight_median_noncompleters = round(median(fb$ipw_t[!fb$complete]), 2),
  weight_p95_noncompleters = round(quantile(fb$ipw_t[!fb$complete], 0.95), 2),
  weight_max = round(max(fb$ipw_t), 2), trim_cut = round(q99, 2),
  ESS_completers = round(ess_comp), ESS_ipw_fullbase = round(ess_ipw))

# covariate balance: weighted combined population vs completers (SMD)
bal <- do.call(rbind, lapply(c("age", "male", "race4NH White", "race4NH Black", "race4Other", "cycle7"), function(v) {
  fb$w0 <- ifelse(fb$complete, fb$wt, 0)              # completers only
  fb$w1 <- fb$wt * fb$ipw_t                            # weighted pseudo-population
  wm <- function(x, w) sum(x * w) / sum(w)
  # binary/model-matrix columns
  fb$race4NHW <- as.numeric(fb$race4 == "NH White"); fb$race4NHB <- as.numeric(fb$race4 == "NH Black")
  fb$race4O <- as.numeric(fb$race4 == "Other")
  vv <- c(age = fb$age, male = fb$male, race4NHWhite = fb$race4NHW, race4NHBlack = fb$race4NHB,
          race4Other = fb$race4O, cycle7 = fb$cycle7v)
  x <- switch(v,
    age = fb$age, male = fb$male, `race4NH White` = fb$race4NHW,
    `race4NH Black` = fb$race4NHB, `race4Other` = fb$race4O, cycle7 = fb$cycle7v)
  m0 <- wm(x[fb$complete], fb$wt[fb$complete]); v0 <- wm(x[fb$complete]^2, fb$wt[fb$complete]) - m0^2
  m1 <- wm(x, fb$w1); v1 <- wm(x^2, fb$w1) - m1^2
  smd <- (m1 - m0) / sqrt((v0 + v1) / 2)
  data.frame(covariate = v, mean_completers = round(m0, 3), mean_ipw_combined = round(m1, 3),
             SMD = round(smd, 3))
}))
cat("\n=== C. IPW diagnostics ===\n"); print(wstats, row.names = FALSE); print(bal, row.names = FALSE)
write.csv(wstats, file.path(OUT, "sr4_ipw_diagnostics.csv"), row.names = FALSE)
write.csv(bal, file.path(OUT, "sr4_ipw_balance.csv"), row.names = FALSE)

# ---- D. blood-pressure reading-selection audit ---------------------------------------
# BPXSY1-4 / BPXDI1-4 raw readings are merged by 37_v4_bp_merge.py (python, pyreadstat).
bp_path <- file.path(OUT, "nhanes_ext_diq_bp.csv")
if (!file.exists(bp_path)) {
  cat("[warn] ", bp_path, " missing -- run 37_v4_bp_merge.py first; skipping part D.\n")
} else {
  dbp <- read.csv(bp_path)
  dbp$s1 <- !is.na(dbp$BPXSY1) & dbp$BPXSY1 > 0
  dbp$s234 <- rowSums(cbind(!is.na(dbp$BPXSY2) & dbp$BPXSY2 > 0,
                            !is.na(dbp$BPXSY3) & dbp$BPXSY3 > 0,
                            !is.na(dbp$BPXSY4) & dbp$BPXSY4 > 0), na.rm = TRUE) > 0
  dbp$d1234 <- rowSums(cbind(!is.na(dbp$BPXDI1) & dbp$BPXDI1 > 0,
                             !is.na(dbp$BPXDI2) & dbp$BPXDI2 > 0,
                             !is.na(dbp$BPXDI3) & dbp$BPXDI3 > 0,
                             !is.na(dbp$BPXDI4) & dbp$BPXDI4 > 0), na.rm = TRUE) > 0
  sys_mean_all <- apply(cbind(dbp$BPXSY1, dbp$BPXSY2, dbp$BPXSY3, dbp$BPXSY4), 1,
                        function(x) { x <- x[!is.na(x) & x > 0]; if (length(x)) mean(x) else NA })
  dia_mean_all <- apply(cbind(dbp$BPXDI1, dbp$BPXDI2, dbp$BPXDI3, dbp$BPXDI4), 1,
                        function(x) { x <- x[!is.na(x) & x > 0]; if (length(x)) mean(x) else NA })
  dbp$htn_all <- ifelse(!is.na(sys_mean_all) & sys_mean_all >= 140, 1,
                 ifelse(!is.na(dia_mean_all) & dia_mean_all >= 90, 1,
                  ifelse(is.na(sys_mean_all) & is.na(dia_mean_all), NA, 0)))
  dbp$htn_prim <- dbp$hypertension
  cat("\n=== D. BP reading-selection audit ===\n")
  cat("only-first-reading valid (SY1 valid, SY2-4 all invalid):",
      sum(dbp$s1 & !dbp$s234), "\n")
  cat("agreement primary vs all-readings (both computable): \n")
  keep <- !is.na(dbp$htn_prim) & !is.na(dbp$htn_all)
  print(table(primary = dbp$htn_prim[keep], all = dbp$htn_all[keep]))
  cat("prevalence: primary", round(100 * mean(dbp$htn_prim[keep]), 1), "%; all-readings",
      round(100 * mean(dbp$htn_all[keep]), 1), "%\n")
  dbp$educ3f <- factor(dbp$educ3)
  bb2 <- as.data.frame(ns(dbp$age, df = 4)); names(bb2) <- paste0("ag", 1:4); dbp <- cbind(dbp, bb2)
  dbp$CMM3_prim <- dbp$diabetes + dbp$hypertension + dbp$obesity
  dbp$CMM3_all <- dbp$diabetes + dbp$htn_all + dbp$obesity
  fit_bp <- function(form, dat) {
    des <- svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~wt, data = dat, nest = TRUE)
    f <- reformulate(c(form, "ag1", "ag2", "ag3", "ag4", "male", "educ3f", "smoke"),
                     response = "cataract")
    m <- svyglm(f, des, family = quasibinomial())
    b <- unname(coef(m)[form]); s <- unname(sqrt(vcov(m)[form, form]))
    c(OR = round(exp(b), 2), lo = round(exp(b - qt(0.975, df.residual(m)) * s), 2),
      hi = round(exp(b + qt(0.975, df.residual(m)) * s), 2),
      p = signif(summary(m)$coefficients[form, "Pr(>|t|)"], 3))
  }
  keep_ident <- !is.na(dbp$htn_prim) & !is.na(dbp$htn_all) & !is.na(dbp$obesity) & !is.na(dbp$diabetes)
  r1 <- fit_bp("CMM3_prim", dbp[keep_ident, ])
  r2 <- fit_bp("CMM3_all",  dbp[keep_ident, ])
  r3 <- fit_bp("CMM3_all",  dbp[!is.na(dbp$htn_all) & !is.na(dbp$obesity) & !is.na(dbp$diabetes), ])
  bpout <- rbind(data.frame(definition = "primary (mean BPXSY2-4), identical sample", n = sum(keep_ident), t(r1)),
                 data.frame(definition = "all available readings, identical sample", n = sum(keep_ident), t(r2)),
                 data.frame(definition = "all available readings, full S2", n = sum(!is.na(dbp$htn_all) & !is.na(dbp$obesity) & !is.na(dbp$diabetes)), t(r3)))
  print(bpout, row.names = FALSE)
  write.csv(bpout, file.path(OUT, "sr4_bp_audit.csv"), row.names = FALSE)
}
cat("\n[done]\n")
