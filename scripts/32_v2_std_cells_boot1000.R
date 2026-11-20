#!/usr/bin/env Rscript
# 32_v2_std_cells_boot1000.R — 2026-11-20 (Q1 pre-submission revision; registered post hoc,
# Amendment E)
#
# PURPOSE. The Q1 pre-submission review asked that the primary standardised-prevalence
# bootstrap be raised from 300 to >=1,000 resamples, that failed resamples be counted,
# and that interval stability be demonstrated. This script is script 30's corrected
# g-computation with reps = 1000. Because the RNG stream and per-iteration draws are
# unchanged, the first 300 replicates are IDENTICAL to the archived 300-rep run, so the
# 300-vs-1000 comparison is exact, not approximate.
#
# Outputs (C:/ops2/output, then copied to analysis/output):
#   v2t_std_cells_1000.csv   corrected standardised cells (1,000 reps)
#   v2t_std_diffs_1000.csv   within-count absolute differences (1,000 reps)
#   v2t_boot_stability.csv   300-rep vs 1,000-rep interval stability

suppressPackageStartupMessages({library(survey); library(splines)})
cat("=== script 32 std-cell bootstrap 1000 start:", format(Sys.time()), "===\n")
OUT <- "C:/ops2/output"
msg <- function(...) cat(paste0(...), "\n", sep="")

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
std_via_newdata <- function(md, d, a){
  d2 <- d; d2$combo <- factor(a, levels=levels(d$combo))
  w  <- if("wt2" %in% names(d2)) d2$wt2 else d2$wt
  sum(w * as.numeric(predict(md, type="response", newdata=d2))) / sum(w)
}

boot_std_cells_1000 <- function(dat, y, nhis, tag, cohort, reps=1000, seed=20261110){
  set.seed(seed)
  dat <- tame(dat)
  des <- if(nhis) mkdes_ni(dat) else mkdes_nh(dat)
  form <- as.formula(paste(y,"~ combo +",COV))
  m    <- svyglm(form, des, family=quasibinomial())
  b    <- coef(m)
  stopifnot(!any(is.na(b)))
  # fit identity vs archived saturated ORs
  key <- if (y=="cataract") "cataract" else "cat_composite"
  ors <- read.csv(file.path(OUT,"v2r_ors.csv"))
  bn  <- names(b)[grepl("^combo", names(b))]
  co  <- setNames(unname(b[bn]), sub("^combo","", bn))
  ref <- ors[ors$cohort==cohort & ors$outcome==key & ors$model=="saturated" & ors$term %in% names(co),]
  dl  <- max(abs(log(ref$OR) - co[ref$term]))
  stopifnot(nrow(ref) == length(co), dl < 1e-5)
  msg("  OR-anchor vs v2r_ors.csv: PASS (max |log-OR diff| = %.2e, %d cells)", dl, nrow(ref))
  # point estimates: algebraic path vs canonical newdata path
  point  <- fit_std_fixed(m, dat)
  pointc <- vapply(combo_levels, function(a) std_via_newdata(m, dat, a), numeric(1))
  mdx    <- max(abs(point - pointc))
  stopifnot(mdx < 1e-7)
  msg("  newdata-path cross-validation: PASS (max abs diff = %.2e)", mdx)
  msg("  FIXED std %%: %s", paste(sprintf("%s=%.2f", combo_levels, 100*point), collapse="  "))
  # PSU-within-strata bootstrap (multiplicity weights)
  stratv <- as.integer(dat[[if(nhis) "strata" else "SDMVSTRA"]])
  psuv   <- as.integer(dat[[if(nhis) "psu" else "SDMVPSU"]])
  sl <- sort(unique(stratv))
  bootmat <- matrix(NA_real_, reps, length(combo_levels), dimnames=list(NULL, combo_levels))
  n_fail <- 0L
  t0 <- Sys.time()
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
    if(!is.null(m2)){
      v <- tryCatch(fit_std_fixed(m2, d2), error=function(e) NULL)
      if(!is.null(v) && all(is.finite(v))) bootmat[r, ] <- v else n_fail <- n_fail + 1L
    } else n_fail <- n_fail + 1L
    if (r %% 200 == 0) cat(sprintf("  bootstrap %d/%d (%.1f min elapsed, %d failed)\n",
                                   r, reps, as.numeric(difftime(Sys.time(), t0, units="mins")), n_fail))
  }
  bm <- bootmat[complete.cases(bootmat[,1]), , drop=FALSE]
  nb <- nrow(bm)
  msg("  bootstrap n_boot = %d / %d (failed = %d)", nb, reps, n_fail)
  ci <- function(x) quantile(x, c(0.025, 0.975))
  # ---- 300 vs 1000 stability: cells ----
  st <- NULL
  for(a in combo_levels){
    c300 <- ci(bm[1:300, a]); c1000 <- ci(bm[, a])
    st <- rbind(st, data.frame(tag=tag, quantity=paste0("cell:",a),
      point_pct=100*point[a], lo300=100*c300[1], hi300=100*c300[2],
      lo1000=100*c1000[1], hi1000=100*c1000[2],
      width_ratio=(c1000[2]-c1000[1])/(c300[2]-c300[1]),
      sd_ratio=sd(bm[,a])/sd(bm[1:300,a]),
      sig_agree=as.integer((c300[1]>0 || c300[2]<0) == (c1000[1]>0 || c1000[2]<0))))
  }
  # ---- cells table ----
  ncell <- sapply(combo_levels, function(a) sum(dat$combo==a))
  stdt <- data.frame(tag=tag, cohort=cohort, outcome=y, cell=combo_levels,
                     n_obs=as.integer(ncell), std_prev_pct=100*point,
                     boot_sd_pct=100*apply(bm,2,sd), lo=100*apply(bm,2,quantile,0.025),
                     hi=100*apply(bm,2,quantile,0.975), n_boot=nb, n_fail=n_fail,
                     seed=seed, reps=reps)
  # ---- diffs ----
  dif <- NULL
  add <- function(k, a, b_, lab){
    bs300 <- bm[1:300, a]-bm[1:300, b_]
    bs    <- bm[, a]-bm[, b_]
    c300 <- ci(bs300); c1000 <- ci(bs)
    dif <<- rbind(dif, data.frame(tag=tag, cohort=cohort, outcome=y, comparison=lab, count=k,
      std_diff_pp=100*(point[a]-point[b_]), boot_sd_pp=100*sd(bs),
      lo=100*c1000[1], hi=100*c1000[2], n_boot=nb, n_fail=n_fail))
    st <<- rbind(st, data.frame(tag=tag, quantity=paste0("diff:",lab),
      point_pct=100*(point[a]-point[b_]), lo300=100*c300[1], hi300=100*c300[2],
      lo1000=100*c1000[1], hi1000=100*c1000[2],
      width_ratio=(c1000[2]-c1000[1])/(c300[2]-c300[1]),
      sd_ratio=sd(bs)/sd(bs300),
      sig_agree=as.integer((c300[1]>0 || c300[2]<0) == (c1000[1]>0 || c1000[2]<0))))
  }
  add(1,"D","H","D vs H"); add(1,"D","O","D vs O"); add(1,"H","O","H vs O")
  add(2,"DH","DO","DH vs DO"); add(2,"DH","HO","DH vs HO"); add(2,"DO","HO","DO vs HO")
  list(std=stdt, dif=dif, stab=st)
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
stdall <- difall <- staball <- NULL
for (s in specs){
  dat <- switch(s[1], S2=s2, NHIS=ni, NV=nv)
  msg("== tag:", s[4], "outcome:", s[2], "==")
  r <- boot_std_cells_1000(dat, s[2], s[3], s[4], s[5], reps=1000, seed=20261110)
  stdall <- rbind(stdall, r$std); difall <- rbind(difall, r$dif); staball <- rbind(staball, r$stab)
}
write.csv(stdall, file.path(OUT,"v2t_std_cells_1000.csv"), row.names=FALSE)
write.csv(difall, file.path(OUT,"v2t_std_diffs_1000.csv"), row.names=FALSE)
write.csv(staball, file.path(OUT,"v2t_boot_stability.csv"), row.names=FALSE)
msg("wrote v2t_std_cells_1000.csv / v2t_std_diffs_1000.csv / v2t_boot_stability.csv")
print(stdall, digits=5)
print(difall, digits=4)
cat("=== script 32 done:", format(Sys.time()), "===\n")
