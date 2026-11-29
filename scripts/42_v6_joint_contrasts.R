#!/usr/bin/env Rscript
# 42_v6_joint_contrasts.R -- v6 addition (Amendment F continuation):
# Direct coefficient-difference tests (beta_D - beta_H, beta_D - beta_O) under the
# JOINT exposure definitions of Table S20 Panel B, on the same identical sample,
# so that "diabetes' predominance is not an artefact of a single exposure definition"
# is supported by direct contrast evidence, not only by stable count ORs.
#
# Output: sr6_joint_contrasts.csv

suppressMessages({library(survey); library(splines)})

OUT <- "C:/ops2/output"
if (!file.exists(file.path(OUT, "nhanes_ext_diq_joint.csv"))) OUT <- "H:/眼科论文/眼科2/analysis/output"
d <- read.csv(file.path(OUT, "nhanes_ext_diq_joint.csv"))
cat("[load]", nrow(d), "rows\n")

d$educ3f <- factor(d$educ3)
bb <- as.data.frame(ns(d$age, df = 4)); names(bb) <- paste0("ag", 1:4); d <- cbind(d, bb)
covars <- c("ag1", "ag2", "ag3", "ag4", "male", "educ3f", "smoke")

d$D_lab <- as.numeric((!is.na(d$diabetes) & d$diabetes == 1) |
                        (!is.na(d$insulin) & d$insulin == 1) |
                        (!is.na(d$pills) & d$pills == 1) | (!is.na(d$a1c65) & d$a1c65 == 1))
d$htn_treat <- as.numeric((!is.na(d$hypertension) & d$hypertension == 1) |
                            (!is.na(d$BPQ020) & d$BPQ020 == 1) |
                            (!is.na(d$BPQ040A) & d$BPQ040A == 1))
d$htn_treat[is.na(d$hypertension)] <- NA
d$htn_told <- ifelse(is.na(d$BPQ020), NA, as.numeric(d$BPQ020 == 1))

keep <- !is.na(d$diabetes) & !is.na(d$insulin) & !is.na(d$pills) & !is.na(d$a1c65) &
  !is.na(d$BPQ020) & !is.na(d$BPQ040A) & !is.na(d$hypertension) & !is.na(d$obesity)
dd <- d[keep, ]
cat("[info] joint identical sample n =", nrow(dd), "; events =", sum(dd$cataract), "\n")

contrast_row <- function(m, survey, defn, i, j) {
  b <- coef(m); V <- vcov(m)
  cv <- rep(0, length(b)); cv[i] <- 1; cv[j] <- -1
  est <- sum(cv * b); se <- sqrt(as.numeric(t(cv) %*% V %*% cv))
  chi2 <- (est / se)^2; dfres <- df.residual(m)
  p <- pf(chi2, 1, dfres, lower.tail = FALSE)
  data.frame(survey = survey, definition = defn, contrast = paste0("beta_D - beta_",
             ifelse(grepl("hypertension|htn", names(b)[j]), "H", "O")),
             OR_ratio = round(exp(est), 2),
             lo = round(exp(est - qt(0.975, dfres) * se), 2),
             hi = round(exp(est + qt(0.975, dfres) * se), 2),
             F1 = round(chi2, 2), df1 = 1, df2 = dfres, p = signif(p, 3))
}

run_model <- function(m, survey, defn, terms) {
  b <- coef(m)
  hi <- grep("hypertension|htn", terms, value = TRUE)
  oi <- grep("obesity", terms, value = TRUE)
  di <- grep("^diabetes$|^D_lab$", terms, value = TRUE)
  rbind(contrast_row(m, survey, defn, which(names(b) == di), which(names(b) == hi)),
        contrast_row(m, survey, defn, which(names(b) == di), which(names(b) == oi)))
}

m1 <- svyglm(reformulate(c("diabetes", "hypertension", "obesity", covars), "cataract"),
             svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~wt, data = dd, nest = TRUE),
             family = quasibinomial())
m2 <- svyglm(reformulate(c("D_lab", "htn_told", "obesity", covars), "cataract"),
             svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~wt, data = dd, nest = TRUE),
             family = quasibinomial())
m3 <- svyglm(reformulate(c("D_lab", "htn_treat", "obesity", covars), "cataract"),
             svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~wt, data = dd, nest = TRUE),
             family = quasibinomial())

out <- rbind(
  run_model(m1, "NHANES S2", "primary (told D + measured HTN)", c("diabetes", "hypertension", "obesity")),
  run_model(m2, "NHANES S2", "laboratory D + self-told HTN", c("D_lab", "htn_told", "obesity")),
  run_model(m3, "NHANES S2", "laboratory D + treat-aware HTN", c("D_lab", "htn_treat", "obesity")))
cat("\n=== Joint-definition component-contrast tests ===\n")
print(out, row.names = FALSE)
write.csv(out, file.path(OUT, "sr6_joint_contrasts.csv"), row.names = FALSE)
cat("\n[done]\n")
