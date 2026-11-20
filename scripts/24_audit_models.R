#!/usr/bin/env Rscript
# Post-rejection audit models (plan frozen 2026-11-10, analysis_plan_postrejection_2026-11-10.md).
# Q1 sample stability / Q2 disease composition vs count / Q3 SES-access ladder / Q5 gradable selection.
# All analyses are post-hoc exploratory. Estimator: survey::svyglm Taylor linearisation, t-based CIs.
suppressMessages({library(survey); library(splines)})
OUT <- "C:/ops2/output"
options(digits=10)
.WARN <- new.env(); .WARN$msgs <- character()
globalCallingHandlers(warning=function(w){ .WARN$msgs <- c(.WARN$msgs, conditionMessage(w)); invokeRestart("muffleWarning") })

# ---------------- helpers ----------------
or_ci <- function(m, term){
  cf <- coef(m); s <- sqrt(diag(vcov(m)))
  if(!term %in% names(cf)) return(data.frame(OR=NA,lo=NA,hi=NA,p=NA))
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
wauc <- function(y, p, w){
  pos <- p[y==1]; wp <- w[y==1]; neg <- p[y==0]; wn <- w[y==0]
  if(length(pos)==0 || length(neg)==0) return(NA_real_)
  r <- outer(pos, neg, function(a,b) as.numeric(a>b) + 0.5*as.numeric(a==b))
  sum(outer(wp, wn) * r) / (sum(wp)*sum(wn))
}
AG <- "ag1+ag2+ag3+ag4"; COV <- paste(AG, "+ male + educ3 + smoke")
prep <- function(d){
  d$ag <- NULL
  b <- as.data.frame(ns(d$age, df=4)); names(b) <- paste0("ag",1:4); d <- cbind(d, b)
  d$educ3 <- factor(d$educ3, levels=0:2)
  d$wt <- d$wt/mean(d$wt)
  d
}
mkdes_nh <- function(d) svydesign(id=~SDMVPSU, strata=~SDMVSTRA, weights=~wt, data=d, nest=TRUE)
mkdes_ni <- function(d) svydesign(id=~psu, strata=~strata, weights=~wt, data=d, nest=TRUE)

# ---------------- load ----------------
s0 <- read.csv(file.path(OUT,"nhanes_analytic_age40_complete.csv")); s0 <- s0[s0$educ %in% 1:5,]
s0$CMM3 <- s0$diabetes+s0$hypertension+s0$obesity; s0$CMM4 <- s0$CMM
s0$cataract <- s0$cataract_surg; s0$amd <- s0$amd_self; s0$smoke <- s0$ever_smoke
s0$educ3 <- ifelse(s0$educ<=2,0,ifelse(s0$educ==3,1,2)); s0 <- prep(s0)
s1 <- read.csv(file.path(OUT,"nhanes_assoc_cmm4.csv")); s1 <- s1[s1$educ %in% 1:5,]
s1$CMM3 <- s1$diabetes+s1$hypertension+s1$obesity; s1$CMM4 <- s1$CMM
s1$cataract <- s1$cataract_surg; s1$amd <- s1$amd_self; s1$smoke <- s1$ever_smoke
s1$educ3 <- ifelse(s1$educ<=2,0,ifelse(s1$educ==3,1,2)); s1 <- prep(s1)
s2 <- read.csv(file.path(OUT,"nhanes_ext.csv")); s2$smoke <- s2$ever_smoke; s2 <- prep(s2)
s2$race4 <- factor(s2$race4, levels=0:3)
ni <- read.csv(file.path(OUT,"nhis_ext.csv")); ni$educ3 <- ni$educ; ni <- prep(ni)
ni$race4 <- factor(ni$race4, levels=0:3)
cat("samples: S0", nrow(s0), "S1", nrow(s1), "S2", nrow(s2), "NHIS", nrow(ni), "\n")

# ---------------- Q1: anchor + sample stability ----------------
q1 <- list()
fit1 <- function(dat, des, sample, expo, y){
  m <- svyglm(as.formula(paste(y,"~",expo,"+",COV)), des, family=quasibinomial())
  cbind(data.frame(sample=sample, exposure=expo, outcome=y, n=nrow(dat), events=sum(dat[[y]])), or_ci(m, expo))
}
d0 <- mkdes_nh(s0); d1 <- mkdes_nh(s1); d2 <- mkdes_nh(s2); dni <- mkdes_ni(ni)
for(y in c("cataract","amd")){
  q1[[length(q1)+1]] <- fit1(s0,d0,"S0_published_CC","CMM3",y)
  q1[[length(q1)+1]] <- fit1(s1,d1,"S1_CMM4_assoc","CMM3",y)
  q1[[length(q1)+1]] <- fit1(s2,d2,"S2_CMM3_assoc","CMM3",y)
  q1[[length(q1)+1]] <- fit1(s0,d0,"S0_published_CC","CMM4",y)
  q1[[length(q1)+1]] <- fit1(s1,d1,"S1_CMM4_assoc","CMM4",y)
}
q1[[length(q1)+1]] <- fit1(ni,dni,"NHIS_17613","CMM3","cataract")
q1[[length(q1)+1]] <- fit1(ni,dni,"NHIS_17613","CMM3","amd")
q1 <- do.call(rbind,q1); write.csv(q1, file.path(OUT,"v2_q1_sample_stability.csv"), row.names=FALSE)
print(q1, row.names=FALSE)
anchor <- q1$OR[q1$sample=="S0_published_CC" & q1$exposure=="CMM3" & q1$outcome=="cataract"]
cat(sprintf("ANCHOR S0 CMM3-cataract OR=%.4f (published 1.21): %s\n", anchor,
    ifelse(abs(anchor-1.21)<0.01,"PASS","FAIL")))

# ---------------- Q2: composition vs count ----------------
combo_levels <- c("none","D","H","O","DH","DO","HO","DHO")
add_combo <- function(d){
  pat <- paste0(d$diabetes, d$hypertension, d$obesity)
  d$combo <- factor(combo_levels[match(pat, c("000","100","010","001","110","101","011","111"))], levels=combo_levels)
  d
}
s2 <- add_combo(s2); ni <- add_combo(ni)
d2 <- mkdes_nh(s2); dni <- mkdes_ni(ni)

q2cells <- list(); q2or <- list(); q2wald <- list()
for(cohort in c("NHANES","NHIS")){
  dat <- if(cohort=="NHANES") s2 else ni; des <- if(cohort=="NHANES") d2 else dni
  for(y in c("cataract","amd")){
    # cell descriptive stats
    sv <- svyby(as.formula(paste0("~",y)), ~combo, des, svymean, na.rm=TRUE)
    for(lv in combo_levels){
      sub <- dat[dat$combo==lv,]
      q2cells[[length(q2cells)+1]] <- data.frame(cohort=cohort, outcome=y, combo=lv,
        n=nrow(sub), events=sum(sub[[y]]), weighted_share_pct=100*sum(sub$wt)/sum(dat$wt),
        weighted_prev=unname(coef(sv)[match(lv, combo_levels)]), sparse=(nrow(sub)<50 | sum(sub[[y]])<10))
    }
    # models
    msat <- svyglm(as.formula(paste(y,"~ combo +",COV)), des, family=quasibinomial())
    mmain <- svyglm(as.formula(paste(y,"~ diabetes + hypertension + obesity +",COV)), des, family=quasibinomial())
    mcount <- svyglm(as.formula(paste(y,"~ CMM3 +",COV)), des, family=quasibinomial())
    for(lv in combo_levels[-1])
      q2or[[length(q2or)+1]] <- cbind(data.frame(cohort=cohort,outcome=y,model="saturated",term=lv), or_ci(msat,paste0("combo",lv)))
    for(tm in c("diabetes","hypertension","obesity"))
      q2or[[length(q2or)+1]] <- cbind(data.frame(cohort=cohort,outcome=y,model="main_effects",term=tm), or_ci(mmain,tm))
    q2or[[length(q2or)+1]] <- cbind(data.frame(cohort=cohort,outcome=y,model="count",term="CMM3"), or_ci(mcount,"CMM3"))
    # Wald tests
    q2wald[[length(q2wald)+1]] <- cbind(data.frame(cohort=cohort,outcome=y,test="main_vs_saturated_no_interaction"),
      wald(msat, list(c(comboDH=1,comboD=-1,comboH=-1), c(comboDO=1,comboD=-1,comboO=-1),
                      c(comboHO=1,comboH=-1,comboO=-1), c(comboDHO=1,comboD=-1,comboH=-1,comboO=-1))))
    q2wald[[length(q2wald)+1]] <- cbind(data.frame(cohort=cohort,outcome=y,test="count_vs_main_equal_coefficients"),
      wald(mmain, list(c(diabetes=1,hypertension=-1), c(hypertension=1,obesity=-1))))
    q2wald[[length(q2wald)+1]] <- cbind(data.frame(cohort=cohort,outcome=y,test="count_vs_saturated"),
      wald(msat, list(c(comboD=1,comboH=-1), c(comboH=1,comboO=-1), c(comboDH=1,comboD=-2),
                      c(comboDO=1,comboD=-2), c(comboHO=1,comboD=-2), c(comboDHO=1,comboD=-3))))
  }
}
write.csv(do.call(rbind,q2cells), file.path(OUT,"v2_q2_combination_cells.csv"), row.names=FALSE)
write.csv(do.call(rbind,q2or), file.path(OUT,"v2_q2_combination_ors.csv"), row.names=FALSE)
write.csv(do.call(rbind,q2wald), file.path(OUT,"v2_q2_wald_tests.csv"), row.names=FALSE)
print(do.call(rbind,q2wald), row.names=FALSE)

# ---------------- Q2b: cross-validated incremental predictive value ----------------
specs <- list(base=COV, count=paste("CMM3 +",COV), components=paste("diabetes + hypertension + obesity +",COV),
              saturated=paste("combo +",COV))
cvrows <- list()
set.seed(20261110)
for(cohort in c("NHANES","NHIS")){
  dat <- if(cohort=="NHANES") s2 else ni
  folds <- sample(rep(1:10, length.out=nrow(dat)))
  dat$folds <- folds
  des_cv <- if(cohort=="NHANES") mkdes_nh(dat) else mkdes_ni(dat)
  for(y in c("cataract","amd")){
    for(nm in names(specs)){
      for(k in 1:10){
        tr <- subset(des_cv, folds!=k); te <- dat[folds==k,]
        m <- svyglm(as.formula(paste(y,"~",specs[[nm]])), tr, family=quasibinomial())
        p <- as.numeric(predict(m, newdata=te, type="response")); p <- pmin(pmax(p,1e-7),1-1e-7)
        lp <- log(p/(1-p))
        cs <- tryCatch(unname(coef(glm(te[[y]] ~ lp, weights=te$wt, family=quasibinomial()))["lp"]), error=function(e) NA)
        cvrows[[length(cvrows)+1]] <- data.frame(cohort=cohort, outcome=y, model=nm, fold=k,
          auc=wauc(te[[y]],p,te$wt), brier=sum(te$wt*(te[[y]]-p)^2)/sum(te$wt), cal_slope=cs)
      }
    }
  }
}
cv <- do.call(rbind,cvrows); write.csv(cv, file.path(OUT,"v2_q2_cv_folds.csv"), row.names=FALSE)
cvsum <- do.call(rbind, lapply(split(cv, list(cv$cohort,cv$outcome,cv$model), drop=TRUE), function(x)
  data.frame(cohort=x$cohort[1], outcome=x$outcome[1], model=x$model[1],
             auc_mean=mean(x$auc), auc_sd=sd(x$auc), brier_mean=mean(x$brier), cal_slope_mean=mean(x$cal_slope,na.rm=TRUE))))
write.csv(cvsum, file.path(OUT,"v2_q2_cv_summary.csv"), row.names=FALSE)
print(cvsum, row.names=FALSE)

# ---------------- Q2c: standardised predicted prevalence (cataract) ----------------
std_rows <- list()
for(cohort in c("NHANES","NHIS")){
  dat <- if(cohort=="NHANES") s2 else ni; des <- if(cohort=="NHANES") d2 else dni
  mcount <- svyglm(as.formula(paste("cataract ~ CMM3 +",COV)), des, family=quasibinomial())
  mcomp  <- svyglm(as.formula(paste("cataract ~ diabetes + hypertension + obesity +",COV)), des, family=quasibinomial())
  for(k in 0:3){
    nd <- dat; nd$CMM3 <- k
    pc <- as.numeric(predict(mcount, newdata=nd, type="response")); sc <- weighted.mean(pc, dat$wt)
    # components model: standardise to observed weighted pattern mix within count==k
    ink <- dat[dat$CMM3==k,]; pats <- unique(ink[,c("diabetes","hypertension","obesity")])
    sp <- 0
    for(i in seq_len(nrow(pats))){
      nd2 <- dat; nd2$diabetes <- pats$diabetes[i]; nd2$hypertension <- pats$hypertension[i]; nd2$obesity <- pats$obesity[i]
      pp <- as.numeric(predict(mcomp, newdata=nd2, type="response"))
      fw <- sum(ink$wt[ink$diabetes==pats$diabetes[i] & ink$hypertension==pats$hypertension[i] & ink$obesity==pats$obesity[i]])/sum(ink$wt)
      sp <- sp + fw*weighted.mean(pp, dat$wt)
    }
    std_rows[[length(std_rows)+1]] <- data.frame(cohort=cohort, CMM3=k, std_prev_count=sc, std_prev_components=sp)
  }
}
std <- do.call(rbind,std_rows)
std$diff_count_vs0 <- ave(std$std_prev_count, std$cohort, FUN=function(x) x - x[1])
std$diff_components_vs0 <- ave(std$std_prev_components, std$cohort, FUN=function(x) x - x[1])
write.csv(std, file.path(OUT,"v2_q2_standardised_prevalence.csv"), row.names=FALSE)
print(std, row.names=FALSE)

# ---------------- Q3: SES / access ladder ----------------
q3 <- list()
lad_nh <- list(M2=c(), M4="race4", M5=c("race4","pir5"), M6=c("race4","pir5","insured"))
lad_ni <- list(M2=c(), M4="race4", M5=c("race4","pir5"), M5_uncapped=c("race4","povrat"),
               M6=c("race4","pir5","insured"), M7_eyeexam=c("race4","pir5","insured","eyeexam"))
for(cohort in c("NHANES","NHIS")){
  dat0 <- if(cohort=="NHANES") s2 else ni
  lad <- if(cohort=="NHANES") lad_nh else lad_ni
  for(nm in names(lad)){
    extra <- lad[[nm]]
    dat <- dat0
    if(length(extra)) dat <- dat[complete.cases(dat[,extra,drop=FALSE]),]
    des <- if(cohort=="NHANES") mkdes_nh(dat) else mkdes_ni(dat)
    rhs <- paste(c("CMM3", COV, extra), collapse=" + ")
    for(y in c("cataract","amd")){
      m <- svyglm(as.formula(paste(y,"~",rhs)), des, family=quasibinomial())
      q3[[length(q3)+1]] <- cbind(data.frame(cohort=cohort, model=nm, outcome=y, n=nrow(dat),
        events=sum(dat[[y]])), or_ci(m,"CMM3"))
    }
  }
}
q3 <- do.call(rbind,q3); write.csv(q3, file.path(OUT,"v2_q3_ses_access_ladder.csv"), row.names=FALSE)
print(q3, row.names=FALSE)

# ---------------- Q5: gradable selection + objective AMD on enlarged sample ----------------
g <- read.csv(file.path(OUT,"nhanes_gradable.csv"))
g$race4 <- factor(g$race4, levels=0:3); g$wt <- g$wt/mean(g$wt)
dg <- svydesign(id=~SDMVPSU, strata=~SDMVSTRA, weights=~wt, data=g, nest=TRUE)
sel <- list()
for(v in c("age","male","diabetes","hypertension","obesity","cataract","CMM3")){
  sb <- svyby(as.formula(paste0("~",v)), ~gradable, dg, svymean, na.rm=TRUE)
  sel[[length(sel)+1]] <- data.frame(var=v, non_gradable=unname(coef(sb)[1]), gradable=unname(coef(sb)[2]))
}
sel <- do.call(rbind,sel)
write.csv(sel, file.path(OUT,"v2_q5_gradable_selection.csv"), row.names=FALSE)
cat("gradable n:", sum(g$gradable==1), " non-gradable n:", sum(g$gradable==0), "\n"); print(sel, row.names=FALSE)
# objective AMD, primary covariates, enlarged gradable sample
ge <- g[g$gradable==1 & g$educ %in% 1:5 & !is.na(g$ever_smoke),]
ge$educ3 <- factor(ifelse(ge$educ<=2,0,ifelse(ge$educ==3,1,2))); ge$smoke <- ge$ever_smoke
b <- as.data.frame(ns(ge$age, df=4)); names(b) <- paste0("ag",1:4); ge <- cbind(ge,b)
dge <- svydesign(id=~SDMVPSU, strata=~SDMVSTRA, weights=~wt, data=ge, nest=TRUE)
obj <- list()
for(y in c("amd_obj_any","amd_obj_late")){
  m <- svyglm(as.formula(paste(y,"~ CMM3 +",COV)), dge, family=quasibinomial())
  obj[[length(obj)+1]] <- cbind(data.frame(outcome=y, n=nrow(ge), events=sum(ge[[y]], na.rm=TRUE)), or_ci(m,"CMM3"))
}
obj <- do.call(rbind,obj); write.csv(obj, file.path(OUT,"v2_q5_objective_amd_enlarged.csv"), row.names=FALSE)
print(obj, row.names=FALSE)
if(length(.WARN$msgs)) write.csv(as.data.frame(table(.WARN$msgs)), file.path(OUT,"v2_warnings.csv"), row.names=FALSE)
cat("V2 AUDIT MODELS DONE\n")