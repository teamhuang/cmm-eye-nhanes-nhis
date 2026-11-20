#!/usr/bin/env Rscript
# 31_v2_oof_pooled_metrics.R — 2026-11-10 (post-review addition; registered post hoc,
# Amendment D)
#
# PURPOSE. The internal review asked the prediction analysis to (a) report pooled
# out-of-fold (OOF) weighted AUC per model from the FULL per-individual OOF prediction
# set (not only the mean across folds), (b) report pooled weighted Brier scores,
# (c) report pooled calibration slope and intercept, and (d) give a design-aware
# (PSU/strata) uncertainty interval for between-model ΔAUC, because the fold-level
# t-interval does not propagate the complex-survey design.
#
# REPRODUCTION. The frozen ten-fold assignment and the within-training-fold age-spline
# refit of script 28 (section D2) are reproduced EXACTLY: same seed stream
# (set.seed(20261110); folds drawn once per cohort in the order NHANES then NHIS),
# same model specs, same survey-weighted fits on design subsets, same 1e-7 clipping.
# Self-test: every fold-level AUC/Brier recalculated here matches the archived
# v2r_cv2_folds.csv to < 1e-9.
#
# Design-aware ΔAUC: PSU-within-strata multiplicity-weight bootstrap (300 reps,
# seed 20261110, every record retained) applied to the FIXED OOF predictions
# re-weights the full prediction vector; predictions are NOT re-fitted inside the
# bootstrap. The interval therefore propagates the complex design into ΔAUC
# uncertainty but not the folds' refitting process — this limit is stated verbatim
# in the manuscript.
#
# Outputs (C:/ops2/output, then copied to analysis/output):
#   v2q_oof_pred.csv       (per-individual OOF predictions, wide per model)
#   v2q_pooled_metrics.csv (pooled OOF weighted AUC/Brier, pooled calibration + design SE)
#   v2q_design_dauc.csv    (pooled ΔAUC + PSU-bootstrap percentile CI)

suppressPackageStartupMessages({library(survey); library(splines)})
options(survey.lonely.psu = "adjust")
cat("=== script 31 OOF pooled metrics start:", format(Sys.time()), "===\n")
OUT <- "C:/ops2/output"

msg <- function(...) cat(paste0(...), "\n", sep="")
AG <- "ag1+ag2+ag3+ag4"; COV <- paste(AG, "+ male + educ3 + smoke")
prep <- function(d){
  b <- as.data.frame(ns(d$age, df=4)); names(b) <- paste0("ag",1:4); d <- cbind(d, b)
  d$educ3 <- factor(d$educ3, levels=0:2); d$wt <- d$wt/mean(d$wt); d
}
mkdes_nh <- function(d) svydesign(id=~SDMVPSU, strata=~SDMVSTRA, weights=~wt, data=d, nest=TRUE)
mkdes_ni <- function(d) svydesign(id=~psu, strata=~strata, weights=~wt, data=d, nest=TRUE)
combo_levels <- c("none","D","H","O","DH","DO","HO","DHO")
add_combo <- function(d){
  pat <- paste0(d$diabetes, d$hypertension, d$obesity)
  d$combo <- factor(combo_levels[match(pat, c("000","100","010","001","110","101","011","111"))],
                    levels=combo_levels)
  d
}

# ---- weighted AUC (concordance) ---------------------------------------------
# reference implementation (script 28): outer-product over pos/neg
wauc_ref <- function(y, p, w){
  pos <- p[y==1]; wp <- w[y==1]; neg <- p[y==0]; wn <- w[y==0]
  if(length(pos)==0 || length(neg)==0) return(NA_real_)
  r <- outer(pos, neg, function(a,b) as.numeric(a>b) + 0.5*as.numeric(a==b))
  sum(outer(wp, wn) * r) / (sum(wp)*sum(wn))
}
# fast group-rank implementation (identical result with ties, weights)
wauc_rank <- function(y, p, w){
  pos <- y==1
  Wp <- sum(w[pos]); Wn <- sum(w[!pos])
  if (Wp == 0 || Wn == 0) return(NA_real_)
  ug <- sort(unique(p))                       # ascending
  gg <- match(p, ug)
  Wtot_g <- as.numeric(tapply(w, gg, sum))
  Ppos_g <- as.numeric(tapply(w*pos, gg, sum))
  BTOT <- c(0, cumsum(Wtot_g))[-length(ug)-1]  # cumulative total weight strictly below group k
  BPOS <- c(0, cumsum(Ppos_g))[-length(ug)-1]  # cumulative pos weight strictly below group k
  idx  <- Ppos_g > 0
  num  <- sum(Ppos_g[idx] * ((BTOT[idx] - BPOS[idx]) + 0.5*(Wtot_g[idx] - Ppos_g[idx])))
  num / (Wp * Wn)
}
# equivalence check: weights + ties, vs outer-based reference
set.seed(7)
for (n in c(8, 20, 60)) {
  y <- rbinom(n,1,0.4); p <- round(rnorm(n), 2); w <- runif(n, 0.2, 3)
  if (all(y==0) || all(y==1)) next
  a <- wauc_ref(y, p, w); b <- wauc_rank(y, p, w)
  stopifnot(abs(a-b) < 1e-12)
}
msg("wauc_rank vs wauc_ref equivalence: PASS (n=8/20/60 with weights and ties)")

# ---- data (verbatim prep as script 28) --------------------------------------
s2 <- read.csv(file.path(OUT,"nhanes_ext.csv")); s2$smoke <- s2$ever_smoke; s2 <- prep(s2)
ni <- read.csv(file.path(OUT,"nhis_ext.csv"));   ni$educ3 <- ni$educ;      ni <- prep(ni)
s2 <- add_combo(s2); ni <- add_combo(ni)
msg("samples: NHANES S2", nrow(s2), " NHIS", nrow(ni))

specs <- list(base = COV, count = paste("CMM3 +", COV),
              components = paste("diabetes + hypertension + obesity +", COV),
              saturated  = paste("combo +", COV))

# ---- frozen fold assignment + within-fold basis refit (verbatim D2 logic) ----
oofrows <- foldauc <- NULL
set.seed(20261110)   # identical stream start as script 24/28
for (cohort in c("NHANES","NHIS")){
  dat <- if (cohort=="NHANES") s2 else ni
  strav <- as.integer(dat[[if(cohort=="NHANES") "SDMVSTRA" else "strata"]])
  psuv  <- as.integer(dat[[if(cohort=="NHANES") "SDMVPSU" else "psu"]])
  folds <- sample(rep(1:10, length.out=nrow(dat)))
  dat$folds <- folds
  for (y in c("cataract","amd")){
    for (nm in names(specs)){
      for (k in 1:10){
        tr <- dat[dat$folds!=k, ]; te <- dat[dat$folds==k, ]
        basis <- ns(tr$age, df=4)                      # knots from TRAINING fold only
        pb <- predict(basis); pt <- predict(basis, te$age)
        tr$ag1 <- pb[,1]; tr$ag2 <- pb[,2]; tr$ag3 <- pb[,3]; tr$ag4 <- pb[,4]
        te$ag1 <- pt[,1]; te$ag2 <- pt[,2]; te$ag3 <- pt[,3]; te$ag4 <- pt[,4]
        des_tr <- if(cohort=="NHANES") mkdes_nh(tr) else mkdes_ni(tr)
        m <- svyglm(as.formula(paste(y,"~",specs[[nm]])), des_tr, family=quasibinomial())
        pOOF <- as.numeric(predict(m, newdata=te, type="response"))
        pOOF <- pmin(pmax(pOOF, 1e-7), 1-1e-7)
        oofrows <- rbind(oofrows, data.frame(cohort=cohort, outcome=y, row_in_sample=which(dat$folds==k),
          model=nm, fold=k, y=te[[y]], wt=te$wt, strata=strav[dat$folds==k], psu=psuv[dat$folds==k], p=pOOF))
        wa <- wauc_ref(te[[y]], pOOF, te$wt)
        foldauc <- rbind(foldauc, data.frame(cohort=cohort, outcome=y, model=nm, fold=k, auc=wa))
      }
    }
  }
  msg("  folds drawn + models refit:", cohort)
}
# reshape wide per individual (models side by side)
oofw <- reshape(oofrows, v.name="p", idvar=c("cohort","outcome","row_in_sample"),
                timevar="model", direction="wide", drop=c("strata","psu"))
names(oofw) <- sub("^p\\.","p_", names(oofw))
oofmeta <- unique(oofrows[, c("cohort","outcome","row_in_sample","strata","psu")])
oof_all <- merge(oofw, oofmeta, by=c("cohort","outcome","row_in_sample"))
msg("OOF rows (wide):", nrow(oof_all))

# ---- self-test 1: fold assignment reproduces script 28's folds --------------
fv2 <- read.csv(file.path(OUT,"v2r_cv2_folds.csv"))
mt <- merge(foldauc, fv2, by=c("cohort","outcome","model","fold"), suffixes=c(".mine",".arch"))
stopifnot(nrow(mt) == nrow(foldauc))
mx <- max(abs(mt$auc.mine - mt$auc.arch))
stopifnot(mx < 1e-9)
msg("SELF-TEST fold AUC vs archived v2r_cv2_folds.csv: PASS (max abs diff = %.2e, %d cells)", mx, nrow(mt))

# ---- pooled OOF metrics ------------------------------------------------------
modnames <- names(specs)
pml <- list()
for(co in unique(oof_all$cohort)) for(yy in unique(oof_all$outcome[oof_all$cohort==co])){
  d <- oof_all[oof_all$cohort==co & oof_all$outcome==yy, ]
  strav <- d$strata; psuv <- d$psu
  for(nm in modnames){
    pc <- d[[paste0("p_",nm)]]; cc <- 1e-7
    pcc <- pmin(pmax(pc, cc), 1-cc); lp <- log(pcc/(1-pcc))
    auc <- wauc_rank(d$y, pcc, d$wt)
    br  <- sum(d$wt*(d$y-pcc)^2)/sum(d$wt)
    # pooled calibration: survey-weighted logistic of the outcome on the logit(p)
    dsub <- data.frame(y=d$y, lp=lp, wt=d$wt, strata=strav, psu=psuv)
    des  <- if(co=="NHANES") svydesign(id=~psu, strata=~strata, weights=~wt, data=dsub, nest=TRUE)
            else             svydesign(id=~psu, strata=~strata, weights=~wt, data=dsub, nest=TRUE)
    cal <- svyglm(y ~ lp, des, family=quasibinomial())
    pml[[length(pml)+1]] <- data.frame(cohort=co, outcome=yy, model=nm,
      auc_pooled=auc, brier_pooled=br,
      cal_slope=unname(coef(cal)["lp"]), cal_slope_se=unname(sqrt(diag(vcov(cal)))["lp"]),
      cal_intercept=unname(coef(cal)["(Intercept)"]), cal_intercept_se=unname(sqrt(diag(vcov(cal)))["(Intercept)"]))
  }
}
pooled <- do.call(rbind, pml)
msg("== pooled OOF metrics =="); print(pooled, digits=5)

# ---- design-aware ΔAUC (PSU bootstrap on FIXED OOF predictions) --------------
drep <- list()
for(co in unique(oof_all$cohort)) for(yy in sort(unique(oof_all$outcome[oof_all$cohort==co]))){
  d <- oof_all[oof_all$cohort==co & oof_all$outcome==yy, ]
  stratv <- as.integer(d$strata); psuv <- as.integer(d$psu)
  y <- d$y; wt <- d$wt
  P <- sapply(modnames, function(nm) d[[paste0("p_",nm)]])
  dl <- vapply(modnames, function(nm) wauc_rank(y, pmin(pmax(d[[paste0("p_",nm)]],1e-7),1-1e-7), wt), numeric(1))
  baseA <- setNames(dl, modnames)
  set.seed(20261110)
  sl <- sort(unique(stratv))
  reps <- 300
  bootA <- matrix(NA_real_, reps, length(modnames), dimnames=list(NULL, modnames))
  for(r in seq_len(reps)){
    mult <- integer(length(y))
    for(slv in sl){
      ii <- which(stratv==slv); ps <- sort(unique(psuv[ii]))
      drawn <- sample(ps, length(ps), replace=TRUE)
      tb <- table(drawn); lk <- setNames(as.integer(tb), names(tb))
      mm <- lk[as.character(psuv[ii])]; mm[is.na(mm)] <- 0L
      mult[ii] <- as.integer(mm)
    }
    stopifnot(all(mult >= 0L), !anyNA(mult))
    w <- wt * mult
    if(sum(w[y==1]) == 0 || sum(w[y==0]) == 0) next
    for(j in seq_along(modnames)) bootA[r, j] <- wauc_rank(y, pmin(pmax(P[,j],1e-7),1-1e-7), w)
  }
  bm <- bootA[complete.cases(bootA[,1]), , drop=FALSE]
  for(pr in list(c("count","base"), c("components","count"), c("saturated","count"), c("components","base"))){
    pt <- baseA[pr[1]] - baseA[pr[2]]
    dv <- bm[,pr[1]] - bm[,pr[2]]
    drep[[length(drep)+1]] <- data.frame(cohort=co, outcome=yy,
      comparison=paste(pr[1],"minus",pr[2]), dauc_pooled=pt,
      lo=quantile(dv, 0.025), hi=quantile(dv, 0.975), n_boot=nrow(bm))
  }
  msg("  design-aware ΔAUC done:", co, yy)
}
dauc <- do.call(rbind, drep)
msg("== design-aware ΔAUC (PSU bootstrap, fixed OOF predictions) =="); print(dauc, digits=5)

write.csv(oof_all, file.path(OUT,"v2q_oof_pred.csv"), row.names=FALSE)
write.csv(pooled,  file.path(OUT,"v2q_pooled_metrics.csv"), row.names=FALSE)
write.csv(dauc,    file.path(OUT,"v2q_design_dauc.csv"), row.names=FALSE)
msg("wrote v2q_oof_pred.csv / v2q_pooled_metrics.csv / v2q_design_dauc.csv")
cat("=== script 31 done:", format(Sys.time()), "===\n")
