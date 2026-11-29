#!/usr/bin/env Rscript
# 46_v8_crude_or.R -- crude (unadjusted) vs adjusted estimates for STROBE item 16.
# Crude = survey-weighted models without demographic covariates:
#   (a) CMM3 count alone; (b) mutually adjusted components without covariates.
# Adjusted = the primary models already reported (age spline, sex, education, smoking).
# Output: sr8_crude_adjusted.csv

suppressMessages({library(survey); library(splines)})

OUT <- "C:/ops2/output"
if (!file.exists(file.path(OUT, "nhanes_ext_diq.csv"))) OUT <- "H:/眼科论文/眼科2/analysis/output"

d <- read.csv(file.path(OUT, "nhanes_ext_diq.csv"))
d <- d[!is.na(d$CMM3) & !is.na(d$cataract) & !is.na(d$age) & !is.na(d$male) &
         !is.na(d$educ3) & !is.na(d$smoke) &
         !is.na(d$diabetes) & !is.na(d$hypertension) & !is.na(d$obesity), ]
d$educ3f <- factor(d$educ3)
bb <- as.data.frame(ns(d$age, df = 4)); names(bb) <- paste0("ag", 1:4); d <- cbind(d, bb)
des_n <- svydesign(id = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~wt, data = d, nest = TRUE)

nh <- read.csv(file.path(OUT, "nhis_analytic.csv"))
nh$educf <- factor(nh$educ)
b2 <- as.data.frame(ns(nh$age, df = 4)); names(b2) <- paste0("ag", 1:4); nh <- cbind(nh, b2)
nh$CMM3 <- nh$diabetes + nh$hypertension + nh$obesity   # NHIS file stores 'CMM'; rebuild for clarity
des_h <- svydesign(id = ~psu, strata = ~strata, weights = ~wt, data = nh, nest = TRUE)

or_row <- function(m, survey, model, exposure) {
  b <- unname(coef(m)[exposure]); s <- unname(sqrt(vcov(m)[exposure, exposure]))
  data.frame(survey = survey, model = model, exposure = exposure,
             n = length(m$residuals), events = sum(m$y),
             OR = round(exp(b), 2),
             lo = round(exp(b - qt(0.975, df.residual(m)) * s), 2),
             hi = round(exp(b + qt(0.975, df.residual(m)) * s), 2),
             p = signif(summary(m)$coefficients[exposure, "Pr(>|t|)"], 3))
}

out <- rbind(
  or_row(svyglm(cataract ~ CMM3, des_n, family = quasibinomial()), "NHANES S2", "crude (no covariates)", "CMM3"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity, des_n, family = quasibinomial()), "NHANES S2", "mutually adjusted, no covariates", "diabetes"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity, des_n, family = quasibinomial()), "NHANES S2", "mutually adjusted, no covariates", "hypertension"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity, des_n, family = quasibinomial()), "NHANES S2", "mutually adjusted, no covariates", "obesity"),
  or_row(svyglm(cataract ~ CMM3 + ag1+ag2+ag3+ag4+male+educ3f+smoke, des_n, family = quasibinomial()), "NHANES S2", "adjusted (primary)", "CMM3"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity + ag1+ag2+ag3+ag4+male+educ3f+smoke, des_n, family = quasibinomial()), "NHANES S2", "adjusted (primary)", "diabetes"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity + ag1+ag2+ag3+ag4+male+educ3f+smoke, des_n, family = quasibinomial()), "NHANES S2", "adjusted (primary)", "hypertension"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity + ag1+ag2+ag3+ag4+male+educ3f+smoke, des_n, family = quasibinomial()), "NHANES S2", "adjusted (primary)", "obesity"),
  or_row(svyglm(cataract ~ CMM3, des_h, family = quasibinomial()), "NHIS 2023", "crude (no covariates)", "CMM3"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity, des_h, family = quasibinomial()), "NHIS 2023", "mutually adjusted, no covariates", "diabetes"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity, des_h, family = quasibinomial()), "NHIS 2023", "mutually adjusted, no covariates", "hypertension"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity, des_h, family = quasibinomial()), "NHIS 2023", "mutually adjusted, no covariates", "obesity"),
  or_row(svyglm(cataract ~ CMM3 + ag1+ag2+ag3+ag4+male+educf+smoke, des_h, family = quasibinomial()), "NHIS 2023", "adjusted (primary)", "CMM3"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity + ag1+ag2+ag3+ag4+male+educf+smoke, des_h, family = quasibinomial()), "NHIS 2023", "adjusted (primary)", "diabetes"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity + ag1+ag2+ag3+ag4+male+educf+smoke, des_h, family = quasibinomial()), "NHIS 2023", "adjusted (primary)", "hypertension"),
  or_row(svyglm(cataract ~ diabetes + hypertension + obesity + ag1+ag2+ag3+ag4+male+educf+smoke, des_h, family = quasibinomial()), "NHIS 2023", "adjusted (primary)", "obesity"))

cat("\n=== Crude vs adjusted estimates (STROBE item 16) ===\n")
print(out, row.names = FALSE)
write.csv(out, file.path(OUT, "sr8_crude_adjusted.csv"), row.names = FALSE)
cat("\n[done]\n")
