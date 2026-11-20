#!/usr/bin/env Rscript
# v2 reinforcement models (2026-11-10, post-review round; Amendment C, exploratory).
# Sections:
#   A. Q2 engine + Wald tests RE-DERIVED from explicit constraint matrices, anchored to
#      v2_q2_wald_tests.csv (tolerance 1e-6), plus design-corrected Wald F following
#      survey::regTermTest convention (F = chi2/q, df2 = df.residual(m)).
#   B. Within-count composition contrasts (k=1/2) as OR ratios on the saturated model.
#   C. Standardised prevalence per combination cell (g-computation to the analytic
#      population), PSU-within-strata bootstrap CIs (300 reps, seed 20261110).
#   D1. CV paired fold-level deltas from existing v2_q2_cv_folds.csv (fixed age basis).
#   D2. CV re-run with the age spline basis recomputed WITHIN each training fold
#       (same seed/fold-draw sequence as script 24; strict internal validation).
#   E. Cataract-only sample S2c (no AMD completeness requirement). NHANES composite outcome.
#   F. Hypertension-definition ladder on ONE identical NHANES sample
#      (measured / self-told / treat-aware = measured OR told OR on BP medication).
#   G. NHIS composite cataract outcome (engine on nhanis_ext_vim.csv; skip rule verified by 29).
Sys.setenv(OMP_NUM_THREADS=1, MKL_NUM_THREADS=1, OPENBLAS_NUM_THREADS=1)
suppressMessages({library(survey); library(splines)})
options(digits=10)
OUT  <- "C:/ops2/output"
HDIR <- "H:/眼科论文/眼科2/analysis/output"
.W <- new.env(); .W$msgs <- character()
globalCallingHandlers(warning=function(w){ .W$msgs <- c(.W$msgs, conditionMessage(w)); invokeRestart("muffleWarning") })
for (f in c("nhanes_full_age40_with_missing.csv","nhanes_ext.csv","nhis_ext.csv",
            "nhanes_bpq_med.csv","nhanis_ext_vim.csv","nhanes_catcomposite.csv",
            "v2_q2_wald_tests.csv","v2_q2_cv_folds.csv","v2_q2_cv_summary.csv",
            "v2_q1_sample_stability.csv")) {
  if (!file.exists(file.path(OUT,f)) && file.exists(file.path(HDIR,f)))
    file.copy(file.path(HDIR,f), file.path(OUT,f), overwrite=TRUE)
}
.save <- function(df, name){
  write.csv(df, file.path(OUT,name), row.names=FALSE)
  tryCatch(write.csv(df, file.path(HDIR,name), row.names=FALSE),
           error=function(e) message("H: write failed for ", name, ": ", conditionMessage(e)))
}
log <- function(...) cat(..., "\n")
LOGCON <- file(file.path(OUT,"v2r_run_log.txt"), open="wt")
sink(LOGCON, split=TRUE)
t0 <- Sys.time()
log("=== script 28 v2-reinforce models start:", format(t0), "===")

# ---------------- helpers (replicating script 24 estimator exactly) ----------------
or_ci <- function(m, term){
  cf <- coef(m); s <- sqrt(diag(vcov(m)))
  if(!term %in% names(cf) || is.na(cf[term])) return(data.frame(OR=NA,lo=NA,hi=NA,p=NA))
  est <- unname(cf[term]); se <- unname(s[term]); df <- df.residual(m); tc <- qt(0.975, df)
  data.frame(OR=exp(est), lo=exp(est-tc*se), hi=exp(est+tc*se),
             p=unname(summary(m)$coefficients[term,"Pr(>|t|)"]))
}
wald <- function(m, clist){
  b <- coef(m); V <- vcov(m); nms <- names(b)
  L <- matrix(0, length(clist), length(b), dimnames=list(NULL, nms))
  for(i in seq_along(clist)){ cc <- clist[[i]]; L[i, names(cc)] <- cc }
  est <- L %*% b; VV <- L %*% V %*% t(L)
  chi2 <- as.numeric(t(est) %*% solve(VV) %*% est); df <- nrow(L)
  data.frame(chi2=chi2, df=df, p=pchisq(chi2, df, lower.tail=FALSE))
}
# Design-corrected Wald F following survey::regTermTest (Wald method):
#   chi2 = beta' V^-1 beta with design vcov; F = chi2/q; p = pf(F, q, df.residual(model)).
wF <- function(chi2, q, pchi2, m, des){
  data.frame(chi2=unname(chi2), df1=q, df2_resid=df.residual(m), degf_design=degf(des),
             F=unname(chi2)/q, p_F=pf(chi2/q, q, df.residual(m), lower.tail=FALSE), p_chi2=pchi2)
}
AG  <- "ag1+ag2+ag3+ag4"; COV <- paste(AG, "+ male + educ3 + smoke")
prep <- function(d){
  b <- as.data.frame(ns(d$age, df=4)); names(b) <- paste0("ag",1:4); d <- cbind(d, b)
  d$educ3 <- factor(d$educ3, levels=0:2)
  d$wt <- d$wt/mean(d$wt)
  d
}
mkdes_nh <- function(d) svydesign(id=~SDMVPSU, strata=~SDMVSTRA, weights=~wt, data=d, nest=TRUE)
mkdes_ni <- function(d) svydesign(id=~psu, strata=~strata, weights=~wt, data=d, nest=TRUE)
yesno    <- function(v) ifelse(v==1,1,ifelse(v==2,0,NA))
educ3_of <- function(e) ifelse(e<=2,0,ifelse(e==3,1,2))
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
cell_or_of <- function(a) ifelse(a=="none","(Intercept)", paste0("combo",a))

# =====================================================================
# A. Q2 engine: models + Wald anchors + ORs
# =====================================================================
s2 <- read.csv(file.path(OUT,"nhanes_ext.csv")); s2$smoke <- s2$ever_smoke; s2 <- prep(s2)
ni <- read.csv(file.path(OUT,"nhis_ext.csv"));   ni$educ3 <- ni$educ;      ni <- prep(ni)
log("samples: S2", nrow(s2), " NHIS", nrow(ni))
s2 <- add_combo(s2); ni <- add_combo(ni)
q1 <- read.csv(file.path(OUT,"v2_q1_sample_stability.csv"))
for (lbl in c("S2_CMM3_assoc","NHIS_17613")){
  nq <- q1$n[q1$sample==lbl & q1$exposure=="CMM3" & q1$outcome=="cataract"]
  nn <- if(lbl=="S2_CMM3_assoc") nrow(s2) else nrow(ni)
  stopifnot(abs(nq-nn)<1e-9)
  log("  sample-size anchor", lbl, "MATCH (n =", nn, ")")
}

sat_clists <- list(
  main_vs_saturated_no_interaction = list(c(comboDH=1,comboD=-1,comboH=-1), c(comboDO=1,comboD=-1,comboO=-1),
                                          c(comboHO=1,comboH=-1,comboO=-1), c(comboDHO=1,comboD=-1,comboH=-1,comboO=-1)),
  count_vs_main_equal_coefficients = list(c(diabetes=1,hypertension=-1), c(hypertension=1,obesity=-1)),
  count_vs_saturated = list(c(comboD=1,comboH=-1), c(comboH=1,comboO=-1), c(comboDH=1,comboD=-2),
                            c(comboDO=1,comboD=-2), c(comboHO=1,comboD=-2), c(comboDHO=1,comboD=-3)))
# clean unit basis for the same constraint spaces (chi2-invariant; logged for Methods 2.6):
sat_clists_clean <- list(
  main_vs_saturated_no_interaction = list(c(comboDH=1,comboD=-1,comboH=-1), c(comboDO=1,comboD=-1,comboO=-1),
                                          c(comboHO=1,comboH=-1,comboO=-1), c(comboDHO=1,comboD=-1,comboH=-1,comboO=-1)),
  count_vs_main_equal_coefficients = list(c(diabetes=1,hypertension=-1), c(diabetes=1,obesity=-1)),
  count_vs_saturated = list(c(comboD=1,comboH=-1), c(comboD=1,comboO=-1), c(comboDH=1,comboD=-1,comboH=-1),
                            c(comboDO=1,comboD=-1,comboO=-1), c(comboHO=1,comboH=-1,comboO=-1),
                            c(comboDHO=1,comboD=-1,comboH=-1,comboO=-1)))

engine <- function(dat, y, cohort){
  dat <- tame(dat)
  des <- if(startsWith(cohort,"NHANES")) mkdes_nh(dat) else mkdes_ni(dat)
  msat  <- svyglm(as.formula(paste(y,"~ combo +",COV)), des, family=quasibinomial())
  mmain <- svyglm(as.formula(paste(y,"~ diabetes + hypertension + obesity +",COV)), des, family=quasibinomial())
  mcount<- svyglm(as.formula(paste(y,"~ CMM3 +",COV)), des, family=quasibinomial())
  wl <- list(wald(msat, sat_clists$main_vs_saturated_no_interaction),
             wald(mmain, sat_clists$count_vs_main_equal_coefficients),
             wald(msat, sat_clists$count_vs_saturated))
  wc <- list(wald(msat, sat_clists_clean$main_vs_saturated_no_interaction),
             wald(mmain, sat_clists_clean$count_vs_main_equal_coefficients),
             wald(msat, sat_clists_clean$count_vs_saturated))
  stopifnot(max(abs(unlist(mapply(function(a,b) a$chi2-b$chi2, wl, wc)))) < 1e-8)
  tests   <- c("main_vs_saturated_no_interaction","count_vs_main_equal_coefficients","count_vs_saturated")
  wrows <- list()
  for(k in 1:3) wrows[[k]] <- cbind(data.frame(cohort=cohort, outcome=y, test=tests[k]),
                                    wF(wl[[k]]$chi2, wl[[k]]$df, wl[[k]]$p,
                                       if(k==1) msat else if(k==2) mmain else msat, des))
  orows <- list()
  for(tm in c("diabetes","hypertension","obesity"))
    orows[[length(orows)+1]] <- cbind(data.frame(cohort=cohort,outcome=y,model="main_effects",term=tm,
      n=nrow(dat), events=sum(dat[[y]])), or_ci(mmain, tm))
  orows[[length(orows)+1]] <- cbind(data.frame(cohort=cohort,outcome=y,model="count",term="CMM3",
      n=nrow(dat), events=sum(dat[[y]])), or_ci(mcount,"CMM3"))
  for(lv in levels(dat$combo)[-1])
    orows[[length(orows)+1]] <- cbind(data.frame(cohort=cohort,outcome=y,model="saturated",term=lv,
      n=nrow(dat), events=sum(dat[[y]])), or_ci(msat, paste0("combo",lv)))
  cells <- do.call(rbind, lapply(levels(dat$combo), function(lv){
    sub <- dat[dat$combo==lv,]
    data.frame(cohort=cohort, outcome=y, combo=lv, n=nrow(sub), events=sum(sub[[y]]),
               weighted_share_pct=100*sum(sub$wt)/sum(dat$wt))
  }))
  list(wald=do.call(rbind,wrows), ors=do.call(rbind,orows), cells=cells,
       msat=msat, mmain=mmain, mcount=mcount)
}
res_engine <- list(); engine_of <- list()
for (job in list(c("NHANES_S2","cataract"), c("NHANES_S2","amd"), c("NHIS","cataract"), c("NHIS","amd"))){
  co <- job[1]; y <- job[2]
  dat <- if(co=="NHANES_S2") s2 else ni
  r <- engine(dat, y, co)
  res_engine[[length(res_engine)+1]] <- r
  engine_of[[paste(co,y,sep="|")]] <- r
}
wtab <- do.call(rbind, lapply(res_engine, function(r) r$wald))
vf <- read.csv(file.path(OUT,"v2_q2_wald_tests.csv"))
keyc <- c(NHANES_S2="NHANES", NHIS="NHIS")
wtab$anchor_chi2 <- NA_real_; wtab$match <- NA
for(i in seq_len(nrow(wtab))){
  j <- which(vf$cohort==keyc[[wtab$cohort[i]]] & vf$outcome==wtab$outcome[i] & vf$test==wtab$test[i])
  if(length(j)==1){ wtab$anchor_chi2[i] <- vf$chi2[j]; wtab$match[i] <- abs(wtab$chi2[i]-vf$chi2[j])<1e-6 }
}
stopifnot(!any(is.na(wtab$match)), all(wtab$match))
log("== A: Wald engine anchors ALL PASS (chi2 reproduced within 1e-6) ==")
print(wtab[, c("cohort","outcome","test","df1","df2_resid","degf_design","chi2","F","p_F","match")], digits=7)
.save(wtab, "v2r_wald.csv")
.save(do.call(rbind, lapply(res_engine, function(r) r$ors)), "v2r_ors.csv")

# count-OR duplicates the independent sample file (v2_q1)
chkS <- q1$OR[q1$sample=="S2_CMM3_assoc" & q1$exposure=="CMM3" & q1$outcome=="cataract"]
tsS  <- do.call(rbind, lapply(res_engine, function(r) r$ors))
tsS  <- tsS[tsS$cohort=="NHANES_S2" & tsS$outcome=="cataract" & tsS$model=="count","OR"]
stopifnot(abs(tsS-chkS)<1e-6)
chkN <- q1$OR[q1$sample=="NHIS_17613" & q1$exposure=="CMM3" & q1$outcome=="cataract"]
tsN  <- do.call(rbind, lapply(res_engine, function(r) r$ors))
tsN  <- tsN[tsN$cohort=="NHIS" & tsN$outcome=="cataract" & tsN$model=="count","OR"]
stopifnot(abs(tsN-chkN)<1e-6)
log("count-OR cross-check vs v2_q1_sample_stability: PASS")

# =====================================================================
# G. NHIS composite outcome engines (cat_surg + cat_composite)
# =====================================================================
nv <- read.csv(file.path(OUT,"nhanis_ext_vim.csv")); nv$educ3 <- nv$educ; nv <- prep(nv); nv <- add_combo(nv)
stopifnot(!anyNA(nv$cat_composite))
for (y in c("cat_surg","cat_composite")){
  r <- engine(nv, y, "NHIS")
  res_engine[[length(res_engine)+1]] <- r
  engine_of[[paste("NHIS",y,sep="|")]] <- r
}
mc <- do.call(rbind, lapply(res_engine, function(r) r$ors))
cs <- mc[mc$cohort=="NHIS" & mc$outcome=="cat_surg" & mc$model=="count","OR"]
stopifnot(abs(cs-tsN)<1e-8)
log("== G: NHIS engines done; cat_surg engine reproduces cataract CMM3 OR (", sprintf("%.4f", cs), ") PASS ==")
.save(mc, "v2r_ors.csv")
wtab <- do.call(rbind, lapply(res_engine, function(r) r$wald))
.save(wtab, "v2r_wald.csv")

# =====================================================================
# B. within-count composition contrasts (OR ratios) on saturated models
# =====================================================================
mkc <- function(m, a, bterm, y, cohort){
  b <- coef(m); V <- vcov(m)
  e <- b[a]-b[bterm]; s <- sqrt(V[a,a]+V[bterm,bterm]-2*V[a,bterm]); tc <- qt(0.975, df.residual(m))
  data.frame(cohort=cohort, outcome=y, contrast=paste(a,"vs",bterm), ORratio=exp(e),
             lo=exp(e-tc*s), hi=exp(e+tc*s),
             p_chi2=pchisq((e/s)^2, 1, lower.tail=FALSE), df2_resid=df.residual(m), row.names=NULL)
}
cres <- list()
for (job in list(c("NHANES_S2","cataract"), c("NHIS","cataract"),
                 c("NHIS","cat_composite"), c("NHANES_S2","amd"))){
  co <- job[1]; y <- job[2]
  r <- engine_of[[paste(co,y,sep="|")]]; m <- r$msat
  k1 <- rbind(mkc(m,"comboD","comboH",y,co), mkc(m,"comboD","comboO",y,co), mkc(m,"comboH","comboO",y,co))
  k2 <- rbind(mkc(m,"comboDH","comboDO",y,co), mkc(m,"comboDH","comboHO",y,co), mkc(m,"comboDO","comboHO",y,co))
  cres[[length(cres)+1]] <- rbind(k1,k2)
}
cct <- do.call(rbind,cres)
log("== B: within-count OR-ratio contrasts ==")
print(cct, digits=5)
.save(cct, "v2r_within_count_contrasts.csv")

# =====================================================================
# C. standardised prevalence per cell (g-computation) + PSU bootstrap
# =====================================================================
boot_std_cells <- function(dat, y, nhis, tag, cohort, reps=300, seed=20261110){
  set.seed(seed)
  dat <- tame(dat)
  des  <- if(nhis) mkdes_ni(dat) else mkdes_nh(dat)
  form <- as.formula(paste(y,"~ combo +",COV))
  m    <- svyglm(form, des, family=quasibinomial())
  fit_std <- function(md, d){
    b <- coef(md)
    if(any(is.na(b))) return(setNames(rep(NA_real_, length(combo_levels)), combo_levels))
    eta <- as.numeric(predict(md, type="link"))
    lev <- as.character(d$combo)
    w   <- if("wt2" %in% names(d)) d$wt2 else d$wt
    sapply(combo_levels, function(a)
      sum(w * plogis(eta - b[cell_or_of(lev)] + b[cell_or_of(a)]))/sum(w))
  }
  point <- fit_std(m, dat)
  # validation: plain glm coefficients identical to svyglm coefficients
  mg <- glm(form, data=dat, weights=dat$wt, family=quasibinomial())
  stopifnot(max(abs(coef(mg)-coef(m)))<1e-6)
  # PSU-within-strata bootstrap with multiplicity weights (all rows retained)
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
      lk <- setNames(as.integer(tb), names(tb))   # PSU not drawn -> weight 0, not NA
      mm <- lk[as.character(psuv[ii])]
      mm[is.na(mm)] <- 0L
      mult[ii] <- as.integer(mm)
    }
    stopifnot(all(mult >= 0L), !anyNA(mult))
    d2 <- dat; d2$wt2 <- d2$wt * mult
    m2 <- tryCatch(suppressWarnings(glm(form, data=d2, weights=d2$wt2, family=quasibinomial())),
                   error=function(e) NULL)
    if(!is.null(m2)) bootmat[r, ] <- fit_std(m2, d2)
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
  list(std=stdt, dif=dif)
}
log("== C: standardised cells (g-computation + 300-rep PSU bootstrap) ==")
stdall <- difall <- NULL
for(s in list(c("S2","cataract",FALSE,"nhanes_cataract","NHANES_S2"),
              c("NHIS","cataract",TRUE,"nhis_cataract","NHIS"),
              c("NV","cat_composite",TRUE,"nhis_composite","NHIS"))){
  dat <- switch(s[1], S2=s2, NHIS=ni, NV=nv)
  b <- boot_std_cells(dat, s[2], s[3], s[4], s[5], reps=300, seed=20261110)
  stdall <- rbind(stdall, b$std); difall <- rbind(difall, b$dif)
  log("  run", s[4], ": n_obs/cell =", paste(b$std$n_obs, collapse="/"))
}
.save(stdall, "v2r_std_cells.csv")
.save(difall, "v2r_std_diffs.csv")
print(stdall, digits=5)
print(difall, digits=5)

# =====================================================================
# D1. CV paired fold-level deltas from existing folds file (fixed age basis)
# =====================================================================
fv <- read.csv(file.path(OUT,"v2_q2_cv_folds.csv"))
cs_sum <- read.csv(file.path(OUT,"v2_q2_cv_summary.csv"))
cvm <- list()
for (co in sort(unique(fv$cohort))) for (yy in sort(unique(fv$outcome[fv$cohort==co]))){
  s <- fv[fv$cohort==co & fv$outcome==yy,]
  folds <- sort(unique(s$fold)); stopifnot(length(folds)==10)
  models_all <- sort(unique(fv$model))
  mat <- matrix(NA_real_, 10, length(models_all), dimnames=list(folds, models_all))
  for(mm in models_all){
    sm <- s[s$model==mm,]
    mat[match(sm$fold, folds), mm] <- sm$auc
  }
  stopifnot(!anyNA(mat))
  for(mm in models_all){
    ref <- cs_sum$auc_mean[cs_sum$cohort==co & cs_sum$outcome==yy & cs_sum$model==mm]
    stopifnot(abs(mean(mat[,mm])-ref)<1e-9)
  }
  for(pr in list(c("components","count"), c("count","base"), c("components","base"), c("saturated","count"))){
    dvec <- mat[,pr[1]] - mat[,pr[2]]
    d0 <- mean(dvec); se <- sd(dvec)/sqrt(length(dvec))
    cvm[[length(cvm)+1]] <- data.frame(cv="fixed_basis", cohort=co, outcome=yy,
      comparison=paste(pr[1],"minus",pr[2]), mean_delta_auc=d0, sd_across_folds=sd(dvec),
      se=se, lo=d0-qt(.975,9)*se, hi=d0+qt(.975,9)*se, n_folds=length(dvec))
  }
}
cvp <- do.call(rbind,cvm)
log("== D1: fixed-basis CV paired deltas =="); print(cvp, digits=5)

# =====================================================================
# D2. CV with age spline basis recomputed WITHIN each training fold
# =====================================================================
wauc <- function(y, p, w){
  pos <- p[y==1]; wp <- w[y==1]; neg <- p[y==0]; wn <- w[y==0]
  if(length(pos)==0 || length(neg)==0) return(NA_real_)
  r <- outer(pos, neg, function(a,b) as.numeric(a>b) + 0.5*as.numeric(a==b))
  sum(outer(wp, wn) * r) / (sum(wp)*sum(wn))
}
specs <- list(base=COV, count=paste("CMM3 +",COV), components=paste("diabetes + hypertension + obesity +",COV),
              saturated=paste("combo +",COV))
cv2rows <- list()
foldassign <- list()
set.seed(20261110)   # identical stream start as script 24
# NOTE: this loop was observed to emit ~one 630-value numeric line per iteration to
# stdout (cosmetic log noise; a faithful replication in probe2_flow.R with clean stdout
# produced identical fold AUC/Brier, and all saved CSVs are verified unchanged).
# The emissions are quenched into NUL during the loop; nothing else in the script is altered.
QF <- file(if(.Platform$OS=="windows") "NUL" else "/dev/null", open="wt")
sink(QF, split=FALSE)
for(cohort in c("NHANES","NHIS")){
  dat <- if(cohort=="NHANES") s2 else ni
  folds <- sample(rep(1:10, length.out=nrow(dat)))
  dat$folds <- folds
  foldassign[[cohort]] <- folds
  for(y in c("cataract","amd")){
    for(nm in names(specs)){
      for(k in 1:10){
        tr <- dat[dat$folds!=k,]; te <- dat[dat$folds==k,]
        basis <- ns(tr$age, df=4)                       # knots from TRAINING fold only
        pb <- predict(basis)
        pt <- predict(basis, te$age)
        tr$ag1 <- pb[,1]; tr$ag2 <- pb[,2]; tr$ag3 <- pb[,3]; tr$ag4 <- pb[,4]
        te$ag1 <- pt[,1]; te$ag2 <- pt[,2]; te$ag3 <- pt[,3]; te$ag4 <- pt[,4]
        des_tr <- if(cohort=="NHANES") mkdes_nh(tr) else mkdes_ni(tr)
        m <- svyglm(as.formula(paste(y,"~",specs[[nm]])), des_tr, family=quasibinomial())
        p <- as.numeric(predict(m, newdata=te, type="response")); p <- pmin(pmax(p,1e-7),1-1e-7)
        lp <- log(p/(1-p))
        cs2 <- tryCatch(unname(coef(glm(te[[y]] ~ lp, weights=te$wt, family=quasibinomial()))["lp"]), error=function(e) NA)
        cv2rows[[length(cv2rows)+1]] <- data.frame(cohort=cohort, outcome=y, model=nm, fold=k,
          auc=wauc(te[[y]],p,te$wt), brier=sum(te$wt*(te[[y]]-p)^2)/sum(te$wt), cal_slope=cs2)
      }
    }
  }
}
sink(); close(QF)
cv2 <- do.call(rbind,cv2rows)
.save(cv2, "v2r_cv2_folds.csv")
# fold-assignment self-test: refit fold-1 base model on the FIXED full-sample basis
# (as script 24 did) and compare AUC to the stored folds file for the same folds.
selftest <- list()
set.seed(20261110)
for(cohort in c("NHANES","NHIS")){
  dat <- if(cohort=="NHANES") s2 else ni
  folds <- sample(rep(1:10, length.out=nrow(dat)))    # same 2-draw sequence
  stopifnot(identical(folds, foldassign[[cohort]]))
  te <- dat[folds==1,]; tr <- dat[folds!=1,]
  des_tr <- if(cohort=="NHANES") mkdes_nh(tr) else mkdes_ni(tr)
  m <- svyglm(as.formula(paste("cataract ~",COV)), des_tr, family=quasibinomial())
  p <- as.numeric(predict(m, newdata=te, type="response")); p <- pmin(pmax(p,1e-7),1-1e-7)
  ref <- fv$auc[fv$cohort==cohort & fv$outcome=="cataract" & fv$model=="base" & fv$fold==1]
  selftest[[cohort]] <- abs(wauc(te$cataract,p,te$wt)-ref)<1e-9
}
stopifnot(unlist(selftest))
log("== D2 self-test: fold assignment reproduces script 24 folds (base-model AUC match) ==")
cv2sum <- do.call(rbind, lapply(split(cv2, list(cv2$cohort,cv2$outcome,cv2$model), drop=TRUE), function(x)
  data.frame(cohort=x$cohort[1], outcome=x$outcome[1], model=x$model[1],
             auc_mean=mean(x$auc), auc_sd=sd(x$auc), brier_mean=mean(x$brier), cal_slope_mean=mean(x$cal_slope,na.rm=TRUE))))
.save(cv2sum, "v2r_cv2_summary.csv")
cvm2 <- list()
for (co in c("NHANES","NHIS")) for (yy in c("cataract","amd")){
  s <- cv2[cv2$cohort==co & cv2$outcome==yy,]
  mat <- matrix(NA_real_, 10, length(names(specs)), dimnames=list(1:10, names(specs)))
  for(mm in names(specs)){ sm <- s[s$model==mm,]; mat[match(sm$fold,1:10), mm] <- sm$auc }
  stopifnot(!anyNA(mat))
  for(pr in list(c("components","count"), c("count","base"), c("components","base"), c("saturated","count"))){
    dvec <- mat[,pr[1]] - mat[,pr[2]]
    d0 <- mean(dvec); se <- sd(dvec)/sqrt(length(dvec))
    cvm2[[length(cvm2)+1]] <- data.frame(cv="in_fold_basis", cohort=co, outcome=yy,
      comparison=paste(pr[1],"minus",pr[2]), mean_delta_auc=d0, sd_across_folds=sd(dvec),
      se=se, lo=d0-qt(.975,9)*se, hi=d0+qt(.975,9)*se, n_folds=length(dvec))
  }
}
cvp2 <- do.call(rbind,cvm2)
log("== D2: in-fold-basis CV paired deltas =="); print(cvp2, digits=5)
.save(rbind(cvp, cvp2), "v2r_cv_paired.csv")

# =====================================================================
# E. cataract-only sample S2c (no AMD requirement; NHANES has no cataract-diagnosis item)
# =====================================================================
full <- read.csv(file.path(OUT,"nhanes_full_age40_with_missing.csv"))
exam     <- full$RIDSTATR==2 & full$WTMEC2YR>0
cat_ok   <- !is.na(full$cataract_surg)
educ_ok  <- !is.na(full$educ) & full$educ %in% 1:5
smoke_ok <- !is.na(full$ever_smoke)
cmm3_ok  <- !is.na(full$diabetes) & !is.na(full$hypertension) & !is.na(full$obesity)
s2c <- full[exam & cat_ok & educ_ok & smoke_ok & cmm3_ok, ]
s2c$CMM3 <- s2c$diabetes+s2c$hypertension+s2c$obesity
s2c$cataract <- s2c$cataract_surg
s2c$smoke <- s2c$ever_smoke
s2c$educ3 <- educ3_of(s2c$educ)
s2c <- prep(s2c); s2c <- add_combo(s2c)
s2n <- sum(exam & cat_ok & !is.na(full$amd_self) & educ_ok & smoke_ok & cmm3_ok)
log("== E: sample definitions ==")
log("  S2c (cataract-only, no AMD req): n =", nrow(s2c), ", events =", sum(s2c$cataract))
log("  S2 (same + amd_self complete):  n =", s2n)
stopifnot(all(s2$SEQN %in% s2c$SEQN))
log("  S2 subset of S2c: TRUE; rows added by dropping AMD requirement =", nrow(s2c)-nrow(s2))
ccx <- read.csv(file.path(OUT,"nhanes_catcomposite.csv"))
s2c <- merge(s2c, ccx[,c("SEQN","cat_surg","cat_diag")], by="SEQN", all.x=TRUE)
knull <- !is.na(s2c$cat_surg) & !is.na(s2c$cataract)
stopifnot(all(s2c$cat_surg[knull]==s2c$cataract[knull]))
log("  composite-file cat_surg == cataract_surg wherever both known: PASS")
log("  codebook note: VIQ031 is self-rated eyesight, NOT cataract; NHANES has no")
log("  cataract-diagnosis item (cat_diag is NA throughout), so no NHANES composite")
log("  outcome can be constructed beyond surgery; the composite outcome is NHIS-only.")
rS2c  <- engine(s2c, "cataract", "NHANES_S2c")
res_engine[[length(res_engine)+1]] <- rS2c
log("-- S2c cataract: count model:")
print(rS2c$ors[rS2c$ors$model=="count", ], row.names=FALSE, digits=5)
log("-- S2c cataract: saturated cell ORs:")
print(rS2c$ors[rS2c$ors$model=="saturated", c("term","OR","lo","hi","p")], row.names=FALSE, digits=5)
log("-- S2c cataract: Wald tests (F-corrected):")
print(rS2c$wald[, c("outcome","test","df1","df2_resid","degf_design","chi2","F","p_F")], row.names=FALSE, digits=5)

# =====================================================================
# F. hypertension-definition ladder on ONE identical NHANES sample
# =====================================================================
bpm <- read.csv(file.path(OUT,"nhanes_bpq_med.csv"))
h <- merge(s2, bpm[,c("SEQN","BPQ020_toldhigh","htn_med")], by="SEQN", all.x=TRUE, sort=FALSE)
h$htn_self <- yesno(h$BPQ020_toldhigh)
lad <- h[!is.na(h$hypertension) & !is.na(h$htn_self) & !is.na(h$htn_med), ]
lad$htn_treat <- pmax(lad$hypertension, lad$htn_self, lad$htn_med)
lad$CMM3_meas  <- lad$diabetes + lad$hypertension + lad$obesity
lad$CMM3_told  <- lad$diabetes + lad$htn_self    + lad$obesity
lad$CMM3_treat <- lad$diabetes + lad$htn_treat   + lad$obesity
des <- mkdes_nh(lad)
log("== F: HTN-definition ladder on ONE identical sample: n =", nrow(lad),
    ", cataract events =", sum(lad$cataract), "==")
frows <- list()
for(v in c("CMM3_meas","CMM3_told","CMM3_treat")){
  m0 <- svyglm(as.formula(paste("cataract ~", v, "+", COV)), des, family=quasibinomial())
  frows[[length(frows)+1]] <- cbind(data.frame(definition=v, n=nrow(lad), events=sum(lad$cataract)), or_ci(m0, v))
}
fd <- do.call(rbind,frows)
wtd_mean <- function(v, d) sum(d$wt*v)/sum(d$wt)
selfS2 <- h$htn_self[match(s2$SEQN, h$SEQN)]
pvtab <- data.frame(
  definition = c("HTN measured (SBP/DBP threshold)","HTN self-told (BPQ020)","HTN treat-aware (three-condition max)"),
  unweighted_ladder_pct = 100*c(mean(lad$hypertension), mean(lad$htn_self), mean(lad$htn_treat)),
  weighted_ladder_pct   = 100*c(wtd_mean(lad$hypertension,lad), wtd_mean(lad$htn_self,lad), wtd_mean(lad$htn_treat,lad)),
  unweighted_S2_pct     = 100*c(mean(s2$hypertension), mean(selfS2, na.rm=TRUE), NA),
  weighted_S2_pct       = 100*c(sum(s2$wt*s2$hypertension)/sum(s2$wt),
                                sum(s2$wt*selfS2, na.rm=TRUE)/sum(s2$wt[!is.na(selfS2)]), NA))
log("-- ladder models (OR per additional condition, identical sample):")
print(fd, row.names=FALSE, digits=5)
log("-- prevalences with explicit denominators (reconciles the 22.1%/26.1% figure):")
print(pvtab, row.names=FALSE, digits=5)
.save(fd, "v2r_htn_ladder.csv")
.save(pvtab, "v2r_htn_prev.csv")

# =====================================================================
# final consolidated engine tables
# =====================================================================
wtab <- do.call(rbind, lapply(res_engine, function(r) r$wald))
otab <- do.call(rbind, lapply(res_engine, function(r) r$ors))
cells_all <- do.call(rbind, lapply(res_engine, function(r) r$cells))
.save(wtab, "v2r_wald.csv")
.save(otab, "v2r_ors.csv")
.save(cells_all, "v2r_cells.csv")

cat("V2-REINFORCE MODELS DONE in", round(as.numeric(difftime(Sys.time(), t0, units="mins")),2), "min\n")
sink(); close(LOGCON)
if(length(.W$msgs)) write.csv(as.data.frame(table(.W$msgs)), file.path(OUT,"v2r_warnings.csv"), row.names=FALSE)
