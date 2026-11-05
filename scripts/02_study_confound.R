source("common.R"); set.seed(1)
cat("n by study:"); print(table(study))
cat("\nStudy-only baseline: predict the training-fold mean of the person's study (10x10 CV)\n")
pub = readRDS("published_summary.RDS")
rows = lapply(targets, function(t) { ok = !is.na(cl[[t]]); y = cl[[t]][ok]; s = study[ok]; rs = c()
  for (r in 1:10) { f = sample(rep(1:10, length.out=length(y)))
    for (i in 1:10) { m = tapply(y[f!=i], s[f!=i], mean); p = m[s[f==i]]; rs = c(rs, suppressWarnings(cor(p, y[f==i]))) } }
  a = summary(lm(y ~ s)); data.frame(target=t, study_only_r=median(rs,na.rm=TRUE), anova_R2=a$r.squared,
    pub_RF_r=pub$med_r[pub$target==t & pub$algo=="ranger"]) })
out = do.call(rbind, rows); options(width=120); print(out[order(-out$pub_RF_r),], digits=3, row.names=FALSE)
cat("\ncor(study-only r, published RF r) across 35 targets:", cor(out$study_only_r, out$pub_RF_r), "\n")
cat("\nCan features identify the study? 5-fold RF classifier\n")
X = as.data.frame(cl[feats]); f = sample(rep(1:5, length.out=nrow(X))); pred = character(nrow(X))
for (i in 1:5) { d = imp2max(X[f!=i,,drop=FALSE], X[f==i,,drop=FALSE])
  fit = ranger(x=d$tr, y=factor(study[f!=i]), num.trees=500, num.threads=8); pred[f==i] = as.character(predict(fit, d$te)$predictions) }
print(table(study, pred)); cat("accuracy:", mean(pred==study), "\n")
cat("\nDemographics by study\n"); print(aggregate(cbind(age, gender, E2.Sociableness, E, O, C) ~ study, cl, mean))
cat("features:", length(feats), "\n"); saveRDS(out, "study_only.RDS")
