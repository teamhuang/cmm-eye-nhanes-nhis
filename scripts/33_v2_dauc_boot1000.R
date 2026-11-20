#!/usr/bin/env Rscript
# 33_v2_dauc_boot1000.R — 2026-11-20 (Q1 pre-submission revision; registered post hoc,
# Amendment E)
#
# PURPOSE. Raise the design-aware ΔAUC bootstrap from 300 to 1,000 resamples, count
# failed resamples, and quantify 300-vs-1000 interval stability. Uses the FROZEN pooled
# out-of-fold predictions in v2q_oof_pred.csv (script 31), so no model is refitted here;
# the first 300 replicates reproduce the archived v2q_design_dauc.csv intervals exactly
# because the RNG stream is unchanged.
#
# Outputs (C:/ops2/output, then copied to analysis/output):
#   v2t_dauc_1000.csv        ΔAUC point estimates + 1,000-rep percentile intervals
#   v2t_dauc_stability.csv   300-rep vs 1,000-rep interval stability

suppressPackageStartupMessages({library(survey)})
cat("=== script 33 dAUC bootstrap 1000 start:", format(Sys.time()), "===\n")
OUT <- "C:/ops2/output"
msg <- function(...) cat(paste0(...), "\n", sep="")

wauc_rank <- function(y, p, w){
  pos <- y==1
  Wp <- sum(w[pos]); Wn <- sum(w[!pos])
  if (Wp == 0 || Wn == 0) return(NA_real_)
  ug <- sort(unique(p)); gg <- match(p, ug)
  Wtot_g <- as.numeric(tapply(w, gg, sum))
  Ppos_g <- as.numeric(tapply(w*pos, gg, sum))
  BTOT <- c(0, cumsum(Wtot_g))[-length(ug)-1]
  BPOS <- c(0, cumsum(Ppos_g))[-length(ug)-1]
  idx  <- Ppos_g > 0
  num  <- sum(Ppos_g[idx] * ((BTOT[idx] - BPOS[idx]) + 0.5*(Wtot_g[idx] - Ppos_g[idx])))
  num / (Wp * Wn)
}

d <- read.csv(file.path(OUT,"v2q_oof_pred.csv"))
msg("OOF rows:", nrow(d))
modnames <- c("base","count","components","saturated")
reps <- 1000
out <- NULL; stab <- NULL
for(co in sort(unique(d$cohort))) for(yy in sort(unique(d$outcome[d$cohort==co]))){
  dd <- d[d$cohort==co & d$outcome==yy, ]
  stratv <- as.integer(dd$strata); psuv <- as.integer(dd$psu)
  y <- dd$y; wt <- dd$wt
  P <- sapply(modnames, function(nm) dd[[paste0("p_",nm)]])
  baseA <- setNames(vapply(modnames, function(nm)
    wauc_rank(y, pmin(pmax(dd[[paste0("p_",nm)]],1e-7),1-1e-7), wt), numeric(1)), modnames)
  set.seed(20261110)
  sl <- sort(unique(stratv))
  bootA <- matrix(NA_real_, reps, length(modnames), dimnames=list(NULL, modnames))
  n_fail <- 0L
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
    if(sum(w[y==1]) == 0 || sum(w[y==0]) == 0){ n_fail <- n_fail + 1L; next }
    v <- vapply(modnames, function(nm) wauc_rank(y, pmin(pmax(P[,nm],1e-7),1-1e-7), w), numeric(1))
    if(all(is.finite(v))) bootA[r, ] <- v else n_fail <- n_fail + 1L
    if (r %% 250 == 0) cat(sprintf("  %s %s bootstrap %d/%d (%d failed)\n", co, yy, r, reps, n_fail))
  }
  bm <- bootA[complete.cases(bootA[,1]), , drop=FALSE]
  msg("  %s %s: n_boot = %d / %d (failed = %d)", co, yy, nrow(bm), reps, n_fail)
  ci <- function(x) quantile(x, c(0.025, 0.975))
  for(pr in list(c("count","base"), c("components","count"), c("saturated","count"), c("components","base"))){
    pt <- baseA[pr[1]] - baseA[pr[2]]
    dv <- bm[,pr[1]] - bm[,pr[2]]
    c300 <- ci(dv[1:300]); c1000 <- ci(dv)
    out <- rbind(out, data.frame(cohort=co, outcome=yy,
      comparison=paste(pr[1],"minus",pr[2]), dauc_pooled=pt,
      lo=unname(c1000[1]), hi=unname(c1000[2]), n_boot=nrow(bm), n_fail=n_fail))
    stab <- rbind(stab, data.frame(cohort=co, outcome=yy,
      comparison=paste(pr[1],"minus",pr[2]), dauc_pooled=pt,
      lo300=unname(c300[1]), hi300=unname(c300[2]),
      lo1000=unname(c1000[1]), hi1000=unname(c1000[2]),
      width_ratio=(c1000[2]-c1000[1])/(c300[2]-c300[1]),
      sd_ratio=sd(dv)/sd(dv[1:300]),
      sig_agree=as.integer((c300[1]>0 || c300[2]<0) == (c1000[1]>0 || c1000[2]<0))))
  }
}
write.csv(out, file.path(OUT,"v2t_dauc_1000.csv"), row.names=FALSE)
write.csv(stab, file.path(OUT,"v2t_dauc_stability.csv"), row.names=FALSE)
msg("wrote v2t_dauc_1000.csv / v2t_dauc_stability.csv")
print(out, digits=5)
cat("=== script 33 done:", format(Sys.time()), "===\n")
