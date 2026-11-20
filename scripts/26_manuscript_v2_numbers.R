#!/usr/bin/env Rscript
# Manuscript-v2 numbers (plan amendment A 2026-11-10). All post-rejection exploratory.
# Estimator: survey::svyglm, Taylor linearisation, t-based CIs (same as published v1 machinery).
# Sections: T1 | main+Holm(+fam1 check) | meta | dose | age | IPC | self-report | prevalence | shares
Sys.setenv(OMP_NUM_THREADS=1, MKL_NUM_THREADS=1, OPENBLAS_NUM_THREADS=1)
suppressMessages({library(survey); library(splines)})
OUT <- "C:/ops2/output"
HDIR <- "H:/眼科论文/眼科2/analysis/output"
options(digits=10)
.W <- new.env(); .W$msgs <- character()
globalCallingHandlers(warning=function(w){ .W$msgs <- c(.W$msgs, conditionMessage(w)); invokeRestart("muffleWarning") })

# ensure staged inputs
for (f in c("nhanes_full_age40_with_missing.csv","nhanes_analytic_age40_complete.csv","nhanes_ext.csv",
            "nhanes_ext_selfrep.csv","nhis_ext.csv")) {
  if (!file.exists(file.path(OUT,f)) & file.exists(file.path(HDIR,f)))
    file.copy(file.path(HDIR,f), OUT)
}
.save <- function(df, name){
  write.csv(df, file.path(OUT,name), row.names=FALSE)
  tryCatch(write.csv(df, file.path(HDIR,name), row.names=FALSE), error=function(e) message("H: write failed for ",name))
}

AG <- "ag1+ag2+ag3+ag4"; COV <- paste(AG, "+ male + educ3 + smoke")
prep <- function(d){
  b <- as.data.frame(ns(d$age, df=4)); names(b) <- paste0("ag",1:4); d <- cbind(d, b)
  d$educ3 <- factor(d$educ3, levels=0:2); d$wt <- d$wt/mean(d$wt); d
}
mkdes_nh <- function(d) svydesign(id=~SDMVPSU, strata=~SDMVSTRA, weights=~wt, data=d, nest=TRUE)
mkdes_ni <- function(d) svydesign(id=~psu, strata=~strata, weights=~wt, data=d, nest=TRUE)
or_ci <- function(m, term){
  cf <- coef(m); s <- sqrt(diag(vcov(m)))
  est <- unname(cf[term]); se <- unname(s[term]); df <- df.residual(m); tc <- qt(0.975, df)
  data.frame(OR=exp(est), lo=exp(est-tc*se), hi=exp(est+tc*se), se=se,
             p=unname(summary(m)$coefficients[term,"Pr(>|t|)"]))
}
getbse <- function(des, y, spec, term="CMM3"){
  m <- svyglm(as.formula(paste(y,"~",spec)), des, family=quasibinomial())
  c(logOR=unname(coef(m)[term]), se=unname(sqrt(diag(vcov(m)))[term]),
    df=df.residual(m), p=unname(summary(m)$coefficients[term,"Pr(>|t|)"]))
}
wald <- function(m, nms){
  b <- coef(m); V <- vcov(m)
  L <- matrix(0, length(nms), length(b), dimnames=list(NULL, names(b))); L[, nms] <- 0
  for(i in seq_along(nms)) L[i, nms[i]] <- 1
  est <- L %*% b; VV <- L %*% V %*% t(L)
  chi2 <- as.numeric(t(est) %*% solve(VV) %*% est); df <- nrow(L)
  data.frame(chi2=chi2, df=df, p=pchisq(chi2, df, lower.tail=FALSE))
}

# ---------------- load ----------------
s2  <- read.csv(file.path(OUT,"nhanes_ext.csv"));         s2$smoke <- s2$ever_smoke; s2 <- prep(s2)
s2s <- read.csv(file.path(OUT,"nhanes_ext_selfrep.csv")); s2s$smoke <- s2s$smoke; s2s$educ3 <- s2s$educ3; s2s <- prep(s2s)
ni  <- read.csv(file.path(OUT,"nhis_ext.csv"));           ni$educ3 <- ni$educ; ni <- prep(ni)
s0  <- read.csv(file.path(OUT,"nhanes_analytic_age40_complete.csv")); s0 <- s0[s0$educ %in% 1:5,]
s0$CMM3 <- s0$diabetes+s0$hypertension+s0$obesity; s0$CMM4 <- s0$CMM
s0$cataract <- s0$cataract_surg; s0$amd <- s0$amd_self; s0$smoke <- s0$ever_smoke
s0$educ3 <- ifelse(s0$educ<=2,0,ifelse(s0$educ==3,1,2)); s0 <- prep(s0)
s2$agegrp <- factor(cut(s2$age, c(39,59,69,200), labels=c("40-59","60-69","70+")), levels=c("40-59","60-69","70+"))
ni$agegrp <- factor(cut(ni$age, c(39,59,69,200), labels=c("40-59","60-69","70+")), levels=c("40-59","60-69","70+"))
d2 <- mkdes_nh(s2); dni <- mkdes_ni(ni); ds2s <- mkdes_nh(s2s)
cat("samples: S2",nrow(s2)," S2self",nrow(s2s)," NHIS",nrow(ni)," S0",nrow(s0),"\n")

# ---------------- 1. Table 1 on S2 (+ NHIS reproduction check) ----------------
t1row <- function(des, d, label, extra_dys=TRUE){
  a  <- svymean(~age, des); ac <- confint(a, df=degf(des))
  mal <- svymean(~male, des)
  ed  <- svymean(~factor(educ3), des)
  rows <- list(
    data.frame(cohort=label, variable="Age (weighted mean, y)", value=as.numeric(coef(a)), lo=ac[1], hi=ac[2]),
    data.frame(cohort=label, variable="Male", value=100*as.numeric(coef(mal)), lo=NA, hi=NA))
  for(i in 1:3) rows[[length(rows)+1]] <- data.frame(cohort=label, variable=paste0("Education level ",c("<HS","HS",">HS")[i]),
                                                    value=100*ed[i], lo=NA, hi=NA)
  for(v in c("diabetes","hypertension","obesity","cataract","amd")){
    mv <- svymean(as.formula(paste0("~",v)), des)
    rows[[length(rows)+1]] <- data.frame(cohort=label, variable=v, value=100*as.numeric(coef(mv)), lo=NA, hi=NA)
  }
  if(extra_dys){
    dy <- svymean(~dyslipidemia, des, na.rm=TRUE)
    rows[[length(rows)+1]] <- data.frame(cohort=label, variable="dyslipidemia (available-case)",
                                        value=100*as.numeric(coef(dy)), lo=NA, hi=NA)
    rows[[length(rows)+1]] <- data.frame(cohort=label, variable="dyslipidemia available n (unweighted)",
                                        value=sum(!is.na(d$dyslipidemia)), lo=NA, hi=NA)
  }
  crpv <- if ("LBXCRP" %in% names(d)) suppressWarnings(median(d$LBXCRP, na.rm=TRUE)) else NA_real_
  rows[[length(rows)+1]] <- data.frame(cohort=label, variable="CRP median mg/dL (unweighted, available)",
                                      value=crpv, lo=NA, hi=NA)
  rows[[length(rows)+1]] <- data.frame(cohort=label, variable="n (unweighted)", value=nrow(d), lo=NA, hi=NA)
  do.call(rbind, rows)
}
t1 <- rbind(t1row(d2, s2, "NHANES_S2"),
            suppressWarnings(t1row(dni, ni, "NHIS", extra_dys=FALSE)))
.save(t1, "v2m_table1.csv")
cat("== Table 1 (S2 + NHIS check) ==\n"); print(t1, row.names=FALSE, digits=6)

# ---------------- 2. primary estimates S2/NHIS + Holm family 2 + anchors ----------------
rows <- list()
for(nn in c("NHANES_S2","NHIS")){
  dd <- if(nn=="NHANES_S2") d2 else dni
  dat <- if(nn=="NHANES_S2") s2 else ni
  for(y in c("cataract","amd")){
    r <- getbse(dd, y, paste("CMM3 +",COV))
    rows[[length(rows)+1]] <- data.frame(cohort=nn, outcome=y, n=nrow(dat), events=sum(dat[[y]]),
      logOR=r["logOR"], se=r["se"], df=r["df"], OR=exp(r["logOR"]),
      lo=exp(r["logOR"]-qt(0.975,r["df"])*r["se"]), hi=exp(r["logOR"]+qt(0.975,r["df"])*r["se"]),
      p_raw=r["p"], row.names=NULL)
  }
}
main <- do.call(rbind, rows); main$p_holm4 <- p.adjust(main$p_raw, method="holm")
# anchors against today's frozen v2 outputs (must match exactly; v2 values computed independently)
afile <- if (file.exists(file.path(OUT,"v2_q1_sample_stability.csv"))) file.path(OUT,"v2_q1_sample_stability.csv") else file.path(HDIR,"v2_q1_sample_stability.csv")
v2ref <- read.csv(afile)
chk <- function(or,c,y){ v <- v2ref$OR[v2ref$sample==c & v2ref$exposure=="CMM3" & v2ref$outcome==y]
  d <- abs(or-v); cat(sprintf("ANCHOR %s/%s: %.10f vs v2 %.10f -> %s\n", c,y,or,v,ifelse(d<1e-6,"PASS","FAIL"))) }
chk(main$OR[main$cohort=="NHANES_S2" & main$outcome=="cataract"], "S2_CMM3_assoc","cataract")
chk(main$OR[main$cohort=="NHANES_S2" & main$outcome=="amd"],     "S2_CMM3_assoc","amd")
chk(main$OR[main$cohort=="NHIS" & main$outcome=="cataract"],     "NHIS_17613","cataract")
chk(main$OR[main$cohort=="NHIS" & main$outcome=="amd"],          "NHIS_17613","amd")
.save(main, "v2m_main_estimates.csv")
cat("== Main estimates + Holm family 2 ==\n"); print(main, row.names=FALSE)

# ---------------- 2b. family 1 (published CMM4-with-PIR on S0) check for A4 ----------------
f1 <- list()
for(y in c("cataract","amd")){
  r <- getbse(mkdes_nh(s0), y, paste("CMM4 +",COV,"+ pir"), "CMM4")
  f1[[length(f1)+1]] <- data.frame(outcome=y, OR=exp(r["logOR"]),
    lo=exp(r["logOR"]-qt(0.975,r["df"])*r["se"]), hi=exp(r["logOR"]+qt(0.975,r["df"])*r["se"]),
    p_raw=r["p"], row.names=NULL)
}
f1 <- do.call(rbind,f1); f1$p_holm2 <- p.adjust(f1$p_raw, method="holm")
.save(f1, "v2m_family1_published_check.csv")
oldf1 <- read.csv(file.path(OUT,"sr2_holm_family1_cmm4.csv"))
cat("== Family-1 (S0, CMM4+PIR) published check ==\n"); print(cbind(f1, old_OR=c(oldf1$OR[1],oldf1$OR[2]))[c(1,2)], row.names=FALSE)

# ---------------- 3. two-survey meta (published FE/HKSJ recipe) on S2 ----------------
meta_audit <- function(sub, label){
  b <- sub$logOR; se <- sub$se; v <- se^2; k <- length(b)
  wf <- 1/v; mu_f <- sum(wf*b)/sum(wf); se_f <- sqrt(1/sum(wf))
  Q <- sum(wf*(b-mu_f)^2); df <- k-1
  tau2 <- max(0,(Q-df)/(sum(wf)-sum(wf^2)/sum(wf)))
  wr <- 1/(v+tau2); mu_r <- sum(wr*b)/sum(wr); q2 <- max(1,Q/df); se_hk <- sqrt(q2/sum(wr))
  tcrit <- qt(0.975, max(1,df))
  data.frame(outcome=label, k=k, logOR_NHANES=b[1], se_NHANES=se[1], logOR_NHIS=b[2], se_NHIS=se[2],
    weight_fe_NHANES=wf[1]/sum(wf), weight_fe_NHIS=wf[2]/sum(wf),
    weight_re_NHANES=wr[1]/sum(wr), weight_re_NHIS=wr[2]/sum(wr),
    OR_fe=exp(mu_f), fe_lo=exp(mu_f-1.96*se_f), fe_hi=exp(mu_f+1.96*se_f), p_fe=2*pnorm(-abs(mu_f/se_f)),
    OR_re_hk=exp(mu_r), re_lo=exp(mu_r-tcrit*se_hk), re_hi=exp(mu_r+tcrit*se_hk),
    p_re_hk=2*pt(-abs(mu_r/se_hk),df=max(1,df)), tau2=tau2, Q=Q, df_het=df,
    p_het=pchisq(Q,df,lower.tail=FALSE), I2=max(0,(Q-df)/Q)*100, t_crit_used=tcrit)
}
ma <- rbind(meta_audit(main[main$outcome=="cataract",],"cataract"),
            meta_audit(main[main$outcome=="amd",],"amd"))
.save(ma, "v2m_meta_audit.csv")
cat("== Meta (S2 + NHIS) ==\n"); print(ma[,c("outcome","OR_fe","fe_lo","fe_hi","weight_fe_NHANES","OR_re_hk","re_lo","re_hi","I2")], row.names=FALSE)

# ---------------- 4. dose-response per-level + trend + departure ----------------
dl <- list()
for(nn in c("NHANES_S2","NHIS")){
  dd <- if(nn=="NHANES_S2") d2 else dni; dat <- if(nn=="NHANES_S2") s2 else ni
  dat2 <- dat; dat2$CMMsq <- dat2$CMM3^2
  des2 <- if(nn=="NHANES_S2") mkdes_nh(dat2) else mkdes_ni(dat2)
  fdat <- dat2; fdat$CMM3f <- factor(fdat$CMM3, levels=0:3)
  desf <- if(nn=="NHANES_S2") mkdes_nh(fdat) else mkdes_ni(fdat)
  for(y in c("cataract","amd")){
    m <- svyglm(as.formula(paste(y,"~ CMM3f +",COV)), desf, family=quasibinomial())
    for(lv in 1:3){
      t <- paste0("CMM3f",lv); dfx <- df.residual(m)
      rows[[1]] <- data.frame(cohort=nn, outcome=y, level=paste0(lv," vs 0"),
        OR=exp(unname(coef(m)[t])), lo=exp(unname(coef(m)[t])-qt(0.975,dfx)*sqrt(diag(vcov(m)))[t]),
        hi=exp(unname(coef(m)[t])+qt(0.975,dfx)*sqrt(diag(vcov(m)))[t]),
        p=unname(summary(m)$coefficients[t,"Pr(>|t|)"]), row.names=NULL)
      dl[[length(dl)+1]] <- rows[[1]]
    }
    lin <- getbse(dd, y, paste("CMM3 +",COV))
    mq  <- svyglm(as.formula(paste(y,"~ CMM3 + CMMsq +",COV)), des2, family=quasibinomial())
    dl[[length(dl)+1]] <- data.frame(cohort=nn, outcome=y, level="linear_trend_per_condition",
      OR=exp(lin["logOR"]), lo=exp(lin["logOR"]-qt(0.975,lin["df"])*lin["se"]),
      hi=exp(lin["logOR"]+qt(0.975,lin["df"])*lin["se"]), p=lin["p"], row.names=NULL)
    dl[[length(dl)+1]] <- data.frame(cohort=nn, outcome=y, level="departure_from_linear",
      OR=NA, lo=NA, hi=NA, p=unname(summary(mq)$coefficients["CMMsq","Pr(>|t|)"]), row.names=NULL)
  }
}
dose <- do.call(rbind, dl); .save(dose, "v2m_dose_levels.csv")
cat("== Dose (S2 + NHIS) ==\n"); print(dose, row.names=FALSE)

# ---------------- 5. age strata + interaction + cross-survey z ----------------
strl <- list()
for(nn in c("NHANES_S2","NHIS")){
  dat <- if(nn=="NHANES_S2") s2 else ni
  for(lv in levels(dat$agegrgp <- dat$agegrp)){
    sub <- dat[dat$agegrp==lv,]
    if(nn=="NHANES_S2"){ sub <- prep(sub); des <- mkdes_nh(sub) } else { ni2 <- prep(sub); des <- mkdes_ni(ni2); sub <- ni2 }
    r <- getbse(des, "cataract", paste("CMM3 +",COV))
    strl[[length(strl)+1]] <- data.frame(cohort=nn, agegrp=lv, n=nrow(sub), events=sum(sub$cataract),
      logOR=r["logOR"], OR=exp(r["logOR"]), lo=exp(r["logOR"]-qt(0.975,r["df"])*r["se"]),
      hi=exp(r["logOR"]+qt(0.975,r["df"])*r["se"]), p=r["p"], row.names=NULL)
  }
}
strs <- do.call(rbind,strl)
inter <- list()
for(nn in c("NHANES_S2","NHIS")){
  dd <- if(nn=="NHANES_S2") d2 else dni
  m <- svyglm(cataract ~ CMM3*agegrp + age + male + educ3 + smoke, dd, family=quasibinomial())
  nms <- grep("CMM3:", names(coef(m)), value=TRUE, fixed=TRUE)
  w <- wald(m, nms)
  inter[[length(inter)+1]] <- data.frame(cohort=nn, chi2=w$chi2, df=w$df, p=w$p, row.names=NULL)
}
# cross-survey youngest-vs-oldest z (S2 NHANES vs NHIS)
am <- list()
for(nn in c("NHANES_S2","NHIS")){
  dd <- if(nn=="NHANES_S2") d2 else dni
  m <- svyglm(cataract ~ CMM3*agegrp + age + male + educ3 + smoke, dd, family=quasibinomial())
  cnames <- grep("CMM3:agegrp70", names(coef(m)), value=TRUE)
  b <- unname(coef(m)[cnames]); s <- unname(sqrt(diag(vcov(m))[cnames]))
  am[[nn]] <- list(delta=-b, se=s)
}
z <- (am[["NHANES_S2"]]$delta - am[["NHIS"]]$delta)/sqrt(am[["NHANES_S2"]]$se^2 + am[["NHIS"]]$se^2)
ci0 <- data.frame(cohort="cross_survey", chi2=NA, df=NA, p=NA,
                  delta_NHANES=am[["NHANES_S2"]]$delta, se_NHANES=am[["NHANES_S2"]]$se,
                  delta_NHIS=am[["NHIS"]]$delta, se_NHIS=am[["NHIS"]]$se, z_cross=z, p_cross=2*pnorm(-abs(z)), row.names=NULL)
ints <- do.call(rbind,inter); ints$delta_NHANES <- NA; ints$se_NHANES <- NA; ints$delta_NHIS <- NA; ints$se_NHIS <- NA; ints$z_cross <- NA; ints$p_cross <- NA
agtab <- rbind(ints, ci0)
.save(strs, "v2m_age_strata.csv"); .save(agtab, "v2m_age_interaction.csv")
cat("== Age strata (cataract) ==\n"); print(strs, row.names=FALSE)
cat("== Age interaction ==\n"); print(agtab, row.names=FALSE)

# ---------------- 6. IPC sensitivity on S2 base (recipe of round-2 §8) ----------------
full <- read.csv(file.path(OUT,"nhanes_full_age40_with_missing.csv"))
s2_ids <- s2$SEQN; if(!"SEQN" %in% names(s2)) s2_ids <- read.csv(file.path(OUT,"nhanes_ext.csv"))$SEQN
full$inc_s2 <- full$SEQN %in% s2_ids
desfull <- svydesign(id=~SDMVPSU, strata=~SDMVSTRA, weights=~WTMEC2YR, data=full, nest=TRUE)
ipm <- svyglm(inc_s2 ~ ns(age,df=4) + RIAGENDR + RIDRETH1 + SDDSRVYR, design=desfull, family=quasibinomial())
full$p_inc_s2 <- predict(ipm, type="response")
m2 <- merge(s2, full[,c("SEQN","p_inc_s2")], by="SEQN", all.x=TRUE)
m2$ipc_w <- m2$wt/m2$p_inc_s2
des_ipc <- svydesign(id=~SDMVPSU, strata=~SDMVSTRA, weights=~ipc_w, data=m2, nest=TRUE)
ipc <- list()
for(y in c("cataract","amd")){
  imm <- svyglm(as.formula(paste(y,"~ CMM3 +",COV)), des_ipc, family=quasibinomial())
  r   <- getbse(des_ipc, y, paste("CMM3 +",COV))
  ipc[[length(ipc)+1]] <- data.frame(outcome=y, OR_cc=main$OR[main$cohort=="NHANES_S2" & main$outcome==y],
    OR_ipcw=exp(r["logOR"]), lo=exp(r["logOR"]-qt(0.975,r["df"])*r["se"]),
    hi=exp(r["logOR"]+qt(0.975,r["df"])*r["se"]), p=r["p"], row.names=NULL)
}
ipc <- do.call(rbind,ipc)
wr <- m2$ipc_w/mean(m2$ipc_w)
r <- wr[order(wr)]
diag_ipc <- data.frame(ratio_median=median(wr), ratio_p95=quantile(wr,0.95), ratio_max=max(wr),
  ess=sum(wr)^2/sum(wr^2), n=length(wr), ess_cc=(sum(s2$wt))^2/sum(s2$wt^2), row.names=NULL)
ipc <- cbind(ipc, diag_ipc[1,])
# 99th-percentile weight-trimming sensitivity
cut99 <- as.numeric(quantile(m2$ipc_w, 0.99))
m2t <- m2; m2t$ipc_w <- pmin(m2t$ipc_w, cut99)
des_ipt <- svydesign(id=~SDMVPSU, strata=~SDMVSTRA, weights=~ipc_w, data=m2t, nest=TRUE)
rt <- getbse(des_ipt, "cataract", paste("CMM3 +",COV))
ipc$OR_trim99 <- exp(rt["logOR"]); ipc$lo_trim99 <- exp(rt["logOR"]-qt(0.975,rt["df"])*rt["se"]); ipc$hi_trim99 <- exp(rt["logOR"]+qt(0.975,rt["df"])*rt["se"]); ipc$cut99 <- cut99
.save(ipc, "v2m_ipc.csv")
cat("== IPC on S2 ==\n"); print(ipc, row.names=FALSE)

# ---------------- 7. measurement harmonisation on S2 (self-report recipe of script 19) ----------------
sr <- list()
variants <- list(c("measured (primary)","CMM3"), c("self-reported HTN","CMM3_selfHTN"), c("fully self-reported","CMM3_selfALL"))
for(v in variants){
  lab <- v[1]; col <- v[2]
  keep <- !is.na(s2s[[col]])
  sub <- s2s[keep,]; sub <- prep(sub); des <- mkdes_nh(sub)
  r <- getbse(des, "cataract", paste0(col," + ",COV), col)
  sr[[length(sr)+1]] <- data.frame(definition=lab, n=nrow(sub), events=sum(sub$cataract),
    OR=exp(r["logOR"]), lo=exp(r["logOR"]-qt(0.975,r["df"])*r["se"]),
    hi=exp(r["logOR"]+qt(0.975,r["df"])*r["se"]), p=r["p"], row.names=NULL)
}
sub45 <- s2s[s2s$age>=45,]; sub45 <- prep(sub45); r <- getbse(mkdes_nh(sub45), "cataract", paste("CMM3 +",COV))
sr[[length(sr)+1]] <- data.frame(definition="measured, restricted 45+", n=nrow(sub45), events=sum(sub45$cataract),
  OR=exp(r["logOR"]), lo=exp(r["logOR"]-qt(0.975,r["df"])*r["se"]),
  hi=exp(r["logOR"]+qt(0.975,r["df"])*r["se"]), p=r["p"], row.names=NULL)
sr <- do.call(rbind,sr)
prev <- data.frame(definition=c("measured HTN","self-reported HTN","measured obesity","self-reported obesity"),
  pct=c(100*mean(s2s$hypertension),100*mean(s2s$htn_self,na.rm=TRUE),100*mean(s2s$obesity),100*mean(s2s$obese_self,na.rm=TRUE)))
saveRDS(prev, file.path(OUT,"v2m_selfprev.rds"))
.save(sr, "v2m_selfrep.csv")
cat("== Self-report harmonisation (S2) ==\n"); print(sr, row.names=FALSE)
cat("== Definitions prevalence ==\n"); print(prev, row.names=FALSE)

# ---------------- 8. weighted outcome prevalence + count-level shares (both surveys) ----------------
pl <- list()
for(nn in c("NHANES_S2","NHIS")){
  dd <- if(nn=="NHANES_S2") d2 else dni; dat <- if(nn=="NHANES_S2") s2 else ni
  mc <- svymean(~cataract, dd); ma <- svymean(~amd, dd)
  sh <- svymean(~factor(CMM3), dd)
  pl[[length(pl)+1]] <- data.frame(cohort=nn, variable="cataract surgery %", value=100*as.numeric(coef(mc)), row.names=NULL)
  pl[[length(pl)+1]] <- data.frame(cohort=nn, variable="self-reported AMD %", value=100*as.numeric(coef(ma)), row.names=NULL)
  for(i in 1:4) pl[[length(pl)+1]] <- data.frame(cohort=nn, variable=paste0("CMM3=",i-1," share %"), value=100*sh[i], row.names=NULL)
  pl[[length(pl)+1]] <- data.frame(cohort=nn, variable="CMM3 mean", value=as.numeric(coef(svymean(~CMM3, dd))), row.names=NULL)
}
pl <- do.call(rbind,pl); .save(pl, "v2m_prevalence_s2.csv")
cat("== Prevalence + shares ==\n"); print(pl, row.names=FALSE)

if(length(.W$msgs)) write.csv(as.data.frame(table(.W$msgs)), file.path(OUT,"v2m_warnings.csv"), row.names=FALSE)
cat("MANUSCRIPT-V2 NUMBERS DONE\n")
