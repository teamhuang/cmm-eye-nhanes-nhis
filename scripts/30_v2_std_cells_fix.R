#!/usr/bin/env Rscript
# 30_v2_std_cells_fix.R — 2026-11-10 (post-review P0 correction; registered post hoc)
#
# PURPOSE. Review flagged an internal inconsistency: standardised (g-computed) NHANES
# `none` cell = 3.86% and `D` cell = 52.41% although the same sample's observed weighted
# prevalences are 8.06% / 25.5% and the saturated model's D-vs-none OR is 2.50.
# ROOT CAUSE (script 28 -> boot_std_cells -> fit_std + cell_or_of): the own-cell term of
# the REFERENCE level ("none") was coded "(Intercept)". In R treatment coding the
# reference level has no own coefficient (its effect is folded into the intercept), so
# the old code (i) subtracted the intercept from every reference-cell person's linear
# predictor and (ii) added it back as if it were the "none" cell effect for every target
# evaluation — stripping the baseline for none-persons and doubling the intercept for
# all others. This script reproduces the archived buggy values exactly (audit evidence),
# then computes CORRECTED standardised cells:
#   eta0_i   = eta_i - tau_own_i,  tau["none"] = 0   (treatment coding)
#   p(x)_i   = plogis(eta0_i + tau_x)
#   std_x    = sum(w * p(x)) / sum(w)
# and cross-validates every cell against the canonical implementation
#   predict(m, newdata = data with combo set to x for ALL rows, type="response").
# Bootstrap unchanged: PSU-within-strata multiplicity weights, 300 reps, seed 20261110,
# all records retained. NOT affected by the bug (verified): Wald/F engine and anchors,
# saturated ORs (Table 3), within-count OR-ratio contrasts, script-24 count/components
# standardised prevalences, CV tables.
#
# Outputs (C:/ops2/output, then copied to analysis/output):
#   v2r_std_cells_fixed.csv, v2r_std_diffs_fixed.csv, v2r_std_bug_evidence.csv

suppressPackageStartupMessages({library(survey); library(splines)})
cat("=== script 30 v2 std-cell fix start:", format(Sys.time()), "===\n")
OUT <- "C:/ops2/output"

msg <- function(...) cat(paste0(...), "\n", sep="")

# ---- helpers verbatim from script 28 (identical samples and covariates) ----
AG <- "ag1+ag2+ag3+ag4"; COV <- paste(AG, "+ male + educ3 + smoke")
prep <- function(d){
  b <- as.data.frame(ns(d$age, df=4)); names(b) <- paste0("ag",1:4); d <- cbind(d, b)
  d$educ3 <- factor(d$educ3, levels=0:2)
  d$wt <- d$wt/mean(d$wt)
  d
}
mkdes_nh <- function(d) svydesign(id=~SDMVPSU, strata=~SDMVSTRA, weights=~wt, data=d, nest=TRUE)
mkdes_ni <- function(d) svydesign(id=~psu, strata=~strata, weights=~wt, data=d, nest=TRUE)
tame <- function(d){
  lv <- unique(as.character(d$combo))
  if(!all(levels(d$combo) %in% lv)) d$combo <- droplevels(d$combo)
  d$educ3 <- droplevels(d$educ3)
  d
}
combo_levels <- c("none","D","H","O","DH","DO","HO","DHO")
add_combo <- function(d){
  pat <- paste0(d$diabetes, d$hypertension, d$obesity)
  d$combo <- factor(combo_levels[match(pat, c("000","100","010","001","110","101","011","111"))],
                    levels=combo_levels)
  d
}

# ---- FIXED g-computation ----
tau_own_vec <- function(b, lev){
  out <- numeric(length(lev)); idx <- lev != "none"
  out[idx] <- unname(b[paste0("combo", lev[idx])])
  out
}
tau_of <- function(b, a) if (a=="none") 0 else unname(b[[paste0("combo",a)]])
fit_std_fixed <- function(md, d){
  b   <- coef(md)
  eta <- as.numeric(predict(md, type="link"))
  lev <- as.character(d$combo)
  w   <- if("wt2" %in% names(d)) d$wt2 else d$wt
  eta0 <- eta - tau_own_vec(b, lev)
  sapply(combo_levels, function(a) sum(w * plogis(eta0 + tau_of(b, a))) / sum(w))
}
# canonical cross-check: everyone set to cell a
std_via_newdata <- function(md, d, a){
  d2 <- d; d2$combo <- factor(a, levels=levels(d$combo))
  w  <- if("wt2" %in% names(d)) d2$wt2 else d2$wt
  sum(w * as.numeric(predict(md, type="response", newdata=d2))) / sum(w)
}
# OLD (buggy) implementation, point only — reproduces the archived values (audit evidence)
fit_std_buggy <- function(md, d, a){
  b   <- coef(md)
  eta <- as.numeric(predict(md, type="link"))
  lev <- as.character(d$combo)
  tau0c <- ifelse(lev=="none", b[["(Intercept)"]], unname(b[paste0("combo", lev)]))
  taut  <- if (a=="none") b[["(Intercept)"]] else unname(b[[paste0("combo",a)]])
  sum(d$wt * plogis(eta - tau0c + taut)) / sum(d$wt)
}

boot_std_cells_fixed <- function(dat, y, nhis, tag, cohort, reps=300, seed=20261110){
  set.seed(seed)
  dat <- tame(dat)
  des <- if(nhis) mkdes_ni(dat) else mkdes_nh(dat)
  form <- as.formula(paste(y,"~ combo +",COV))
  m    <- svyglm(form, des, family=quasibinomial())
  b    <- coef(m)
  stopifnot(!any(is.na(b)))
  # ---- fit identity: saturated coefficients anchor to the archived ORs ----
  key <- if (y=="cataract") "cataract" else "cat_composite"
  ors <- read.csv(file.path(OUT,"v2r_ors.csv"))
  bn  <- names(b)[grepl("^combo", names(b))]
  co  <- setNames(unname(b[bn]), sub("^combo","", bn))
  ref <- ors[ors$cohort==cohort & ors$outcome==key & ors$model=="saturated" & ors$term %in% names(co),]
  dl  <- max(abs(log(ref$OR) - co[ref$term]))
  stopifnot(nrow(ref) == length(co), dl < 1e-5)
  msg("  OR-anchor vs v2r_ors.csv: PASS (max |log-OR diff| = %.2e, %d cells)", dl, nrow(ref))
  # ---- point estimates: algebraic path vs canonical newdata path ----
  point  <- fit_std_fixed(m, dat)
  pointc <- vapply(combo_levels, function(a) std_via_newdata(m, dat, a), numeric(1))
  mdx    <- max(abs(point - pointc))
  stopifnot(mdx < 1e-7)
  msg("  newdata-path cross-validation: PASS (max abs diff = %.2e)", mdx)
  msg("  FIXED std %%: %s", paste(sprintf("%s=%.2f", combo_levels, 100*point), collapse="  "))
  # ---- buggy reproduction (root-cause evidence) ----
  bug <- vapply(combo_levels, function(a) fit_std_buggy(m, dat, a), numeric(1))
  olds <- read.csv(file.path(OUT,"v2r_std_cells.csv"))
  dbx  <- max(abs(olds$std_prev_pct[olds$tag==tag] - 100*bug))
  stopifnot(dbx < 1e-5)
  msg("  BUG REPRODUCED with old formula: max abs diff vs archived = %.2e (root cause established)", dbx)
  # ---- plausibility invariants (ranged; fail loudly if outside) ----
  none_pct <- 100*point[["none"]]
  inv <- switch(tag,
    "nhanes_cataract" = c(8.3, 10.0),
    "nhis_cataract"   = c(13.8, 16.5),
    "nhis_composite"  = c(21.0, 34.0))
  stopifnot(none_pct >= inv[1], none_pct <= inv[2])
  msg("  INVARIANT std(none) = %.2f%% in [%s, %s]: PASS", none_pct, inv[1], inv[2])
  # ---- PSU-within-strata bootstrap (multiplicity weights; recipe as script 28) ----
  stratv <- as.integer(dat[[if(nhis) "strata" else "SDMVSTRA"]])
  psuv   <- as.integer(dat[[if(nhis) "psu" else "SDMVPSU"]])
  sl <- sort(unique(stratv))
  bootmat <- matrix(NA_real_, reps, length(combo_levels), dimnames=list(NULL, combo_levels))
  for(r in seq_len(reps)){
    mult <- integer(nrow(dat))
    for(slv in sl){
      ii <- which(stratv==slv); ps <- sort(unique(psuv[ii]))
      drawn <- sample(ps, length(ps), replace=TRUE)
      tb <- table(drawn)
      lk <- setNames(as.integer(tb), names(tb))
      mm <- lk[as.character(psuv[ii])]
      mm[is.na(mm)] <- 0L
      mult[ii] <- as.integer(mm)
    }
    stopifnot(all(mult >= 0L), !anyNA(mult))
    d2 <- dat; d2$wt2 <- d2$wt * mult
    m2 <- tryCatch(suppressWarnings(glm(form, data=d2, weights=d2$wt2, family=quasibinomial())),
                   error=function(e) NULL)
    if(!is.null(m2)) bootmat[r, ] <- fit_std_fixed(m2, d2)
    if (r %% 100 == 0) cat(sprintf("  bootstrap %d/%d\n", r, reps))
  }
  bm <- bootmat[complete.cases(bootmat[,1]), , drop=FALSE]
  nb <- nrow(bm)
  ncell <- sapply(combo_levels, function(a) sum(dat$combo==a))
  stdt <- data.frame(tag=tag, cohort=cohort, outcome=y, cell=combo_levels,
                     n_obs=as.integer(ncell), std_prev_pct=100*point,
                     boot_sd_pct=100*apply(bm,2,sd), lo=100*apply(bm,2,quantile,0.025),
                     hi=100*apply(bm,2,quantile,0.975), n_boot=nb, seed=seed, reps=reps)
  dif <- NULL
  add <- function(k, a, b_, lab){
    bs <- bm[,a]-bm[,b_]
    dif <<- rbind(dif, data.frame(tag=tag, cohort=cohort, outcome=y, comparison=lab, count=k,
      std_diff_pp=100*(point[a]-point[b_]), boot_sd_pp=100*sd(bs),
      lo=100*quantile(bs,0.025), hi=100*quantile(bs,0.975), n_boot=nb))
  }
  add(1,"D","H","D vs H"); add(1,"D","O","D vs O"); add(1,"H","O","H vs O")
  add(2,"DH","DO","DH vs DO"); add(2,"DH","HO","DH vs HO"); add(2,"DO","HO","DO vs HO")
  # ---- root-cause evidence table ----
  ev <- data.frame(tag=tag, outcome=y, cell=combo_levels, buggy_pct=100*bug,
                   archived_pct=olds$std_prev_pct[olds$tag==tag])
  msg("  bootstrap n_boot =", nb)
  list(std=stdt, dif=dif, ev=ev)
}

s2 <- read.csv(file.path(OUT,"nhanes_ext.csv")); s2$smoke <- s2$ever_smoke; s2 <- prep(s2)
ni <- read.csv(file.path(OUT,"nhis_ext.csv"));   ni$educ3 <- ni$educ;      ni <- prep(ni)
nv <- read.csv(file.path(OUT,"nhanis_ext_vim.csv")); nv$educ3 <- nv$educ; nv <- prep(nv)
s2 <- add_combo(s2); ni <- add_combo(ni); nv <- add_combo(nv)
stopifnot(!anyNA(nv$cat_composite))
msg("samples: S2", nrow(s2), " NHIS", nrow(ni), " NV", nrow(nv))

specs <- list(c("S2","cataract",FALSE,"nhanes_cataract","NHANES_S2"),
              c("NHIS","cataract",TRUE,"nhis_cataract","NHIS"),
              c("NV","cat_composite",TRUE,"nhis_composite","NHIS"))
stdall <- difall <- evall <- NULL
for (s in specs){
  dat <- switch(s[1], S2=s2, NHIS=ni, NV=nv)
  msg("== tag:", s[4], "outcome:", s[2], "==")
  r <- boot_std_cells_fixed(dat, s[2], s[3], s[4], s[5], reps=300, seed=20261110)
  stdall <- rbind(stdall, r$std); difall <- rbind(difall, r$dif); evall <- rbind(evall, r$ev)
}
write.csv(stdall, file.path(OUT,"v2r_std_cells_fixed.csv"), row.names=FALSE)
write.csv(difall, file.path(OUT,"v2r_std_diffs_fixed.csv"), row.names=FALSE)
write.csv(evall,  file.path(OUT,"v2r_std_bug_evidence.csv"), row.names=FALSE)
msg("wrote v2r_std_cells_fixed.csv / v2r_std_diffs_fixed.csv / v2r_std_bug_evidence.csv")
print(stdall, digits=5)
print(difall, digits=4)
print(evall, digits=5)
cat("=== script 30 v2 std-cell fix done:", format(Sys.time()), "===\n")
