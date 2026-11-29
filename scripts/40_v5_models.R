#!/usr/bin/env Rscript
# 40_v5_models.R -- v5 pre-submission analyses (Amendment F continuation):
#   A. Routine-readings (1-3) blood-pressure audit: primary (readings 2-4) vs mean of
#      readings 1-3 vs mean of all available readings, on one identical sample.
#   B. Joint exposure-definition sensitivity: laboratory-defined diabetes
#      (A1C >= 6.5% or medication) combined with self-told or treat-aware hypertension,
#      versus the primary definition (told diabetes + measured hypertension),
#      all on one identical sample.
#
# Outputs: sr5_bp_routine_readings.csv, sr5_joint_definitions.csv

suppressMessages({library(survey); library(splines)})

OUT <- "C:/ops2/output"
if (!file.exists(file.path(OUT, "nhanes_ext_diq_joint.csv"))) OUT <- "H:/眼科论文/眼科2/analysis/output"
d <- read.csv(file.path(OUT, "nhanes_ext_diq_joint.csv"))
cat("[load]", nrow(d), "rows\n")

d$educ3f <- factor(d$educ3)
bb <- as.data.frame(ns(d$age, df = 4)); names(bb) <- paste0("ag", 1:4); d <- cbind(d, bb)
covars <- "ag1+ag2+ag3+ag4+male+educ3f+smoke"

fit_or <- function(form, dat, term) {
  des <- svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~wt, data = dat, nest = TRUE)
  f <- reformulate(c(form, strsplit(covars, "+", fixed = TRUE)[[1]]), response = "cataract")
  m <- svyglm(f, des, family = quasibinomial())
  b <- unname(coef(m)[term]); s <- unname(sqrt(vcov(m)[term, term]))
  data.frame(OR = round(exp(b), 2),
             lo = round(exp(b - qt(0.975, df.residual(m)) * s), 2),
             hi = round(exp(b + qt(0.975, df.residual(m)) * s), 2),
             p = signif(summary(m)$coefficients[term, "Pr(>|t|)"], 3))
}

# ---- A. routine-readings (1-3) BP audit --------------------------------------------
d$s1 <- !is.na(d$BPXSY1) & d$BPXSY1 > 0
d$s23 <- rowSums(cbind(!is.na(d$BPXSY2) & d$BPXSY2 > 0,
                       !is.na(d$BPXSY3) & d$BPXSY3 > 0), na.rm = TRUE) > 0
meanpos <- function(m) {
  apply(m, 1, function(x) { x <- x[!is.na(x) & x > 0]; if (length(x)) mean(x) else NA })
}
sys123 <- meanpos(cbind(d$BPXSY1, d$BPXSY2, d$BPXSY3))
dia123 <- meanpos(cbind(d$BPXDI1, d$BPXDI2, d$BPXDI3))
d$htn123 <- ifelse(!is.na(sys123) & sys123 >= 140, 1,
             ifelse(!is.na(dia123) & dia123 >= 90, 1,
              ifelse(is.na(sys123) & is.na(dia123), NA, 0)))

cat("\n=== A. Routine-readings (1-3) vs primary (2-4) ===\n")
cat("SY1 valid & SY2-3 both invalid:", sum(d$s1 & !d$s23), "\n")
keep_bp <- !is.na(d$htn123) & !is.na(d$hypertension) & !is.na(d$obesity) & !is.na(d$diabetes)
cat("identical-sample n:", sum(keep_bp), "; HTN prevalence primary:",
    round(100 * mean(d$hypertension[keep_bp]), 1), "%; 1-3 readings:",
    round(100 * mean(d$htn123[keep_bp]), 1), "%\n")
a1 <- data.frame(definition = "primary (readings 2-4)", fit_or("CMM3", d[keep_bp, ], "CMM3"))
d$CMM3_123 <- d$diabetes + d$htn123 + d$obesity
a2 <- data.frame(definition = "routine readings 1-3", fit_or("CMM3_123", d[keep_bp, ], "CMM3_123"))
bpout <- rbind(a1, a2)
print(bpout, row.names = FALSE)
write.csv(bpout, file.path(OUT, "sr5_bp_routine_readings.csv"), row.names = FALSE)

# ---- B. joint exposure-definition sensitivity --------------------------------------
d$D_lab <- as.numeric((!is.na(d$diabetes) & d$diabetes == 1) |
                        (!is.na(d$insulin) & d$insulin == 1) |
                        (!is.na(d$pills) & d$pills == 1) | (!is.na(d$a1c65) & d$a1c65 == 1))
d$htn_treat <- as.numeric((!is.na(d$hypertension) & d$hypertension == 1) |
                            (!is.na(d$BPQ020) & d$BPQ020 == 1) |
                            (!is.na(d$BPQ040A) & d$BPQ040A == 1))
d$htn_treat[is.na(d$hypertension)] <- NA   # keep primary-definition missingness
d$htn_told <- ifelse(is.na(d$BPQ020), NA, as.numeric(d$BPQ020 == 1))

keep_joint <- !is.na(d$diabetes) & !is.na(d$insulin) & !is.na(d$pills) & !is.na(d$a1c65) &
  !is.na(d$BPQ020) & !is.na(d$BPQ040A) & !is.na(d$hypertension) & !is.na(d$obesity)
cat("\n=== B. Joint exposure-definition sensitivity (identical sample n =", sum(keep_joint), ") ===\n")
dd <- d[keep_joint, ]
dd$CMM3_prim  <- dd$diabetes + dd$hypertension + dd$obesity
dd$CMM3_joint_treat <- dd$D_lab + dd$htn_treat + dd$obesity
dd$CMM3_joint_told  <- dd$D_lab + dd$htn_told  + dd$obesity
rows <- rbind(
  data.frame(definition = "primary (told D + measured HTN)",
             D_pct = round(100 * mean(dd$diabetes), 1), H_pct = round(100 * mean(dd$hypertension), 1),
             fit_or("CMM3_prim", dd, "CMM3_prim")),
  data.frame(definition = "laboratory D + self-told HTN",
             D_pct = round(100 * mean(dd$D_lab), 1), H_pct = round(100 * mean(dd$htn_told), 1),
             fit_or("CMM3_joint_told", dd, "CMM3_joint_told")),
  data.frame(definition = "laboratory D + treat-aware HTN",
             D_pct = round(100 * mean(dd$D_lab), 1), H_pct = round(100 * mean(dd$htn_treat), 1),
             fit_or("CMM3_joint_treat", dd, "CMM3_joint_treat")))
print(rows, row.names = FALSE)
write.csv(rows, file.path(OUT, "sr5_joint_definitions.csv"), row.names = FALSE)
cat("\n[done]\n")
