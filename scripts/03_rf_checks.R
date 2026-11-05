# Simplified RF: fixed hyperparameters rather than the paper's 80-draw nested tuning. Imputation (2*max) is fit on training folds only, as in the paper.
source("common.R"); set.seed(20261102)
tg = c("E2.Sociableness","E","ES4.Self.consciousness","C2.Love.of.order","C","E4.Dynamism","O2.Openness.to.aesthetics","O","ES","A")
X = as.data.frame(cl[feats]); p = length(feats); N = 500; TH = 8
drop_const = function(tr) names(which(sapply(tr, function(v) length(unique(v[!is.na(v)])) > 1)))
fitpred = function(Xtr, y, Xte) { k = drop_const(Xtr); d = imp2max(Xtr[k], Xte[k])
  predict(ranger(x=d$tr, y=y, num.trees=N, mtry=floor(.2*p), min.node.size=20, num.threads=TH, seed=sample.int(1e8,1)), d$te)$predictions }
cvrun = function(y, X, reps) { res = list(); for (r in 1:reps) { f = sample(rep(1:10, length.out=length(y))); pr = numeric(length(y))
    for (i in 1:10) pr[f==i] = fitpred(X[f!=i,], y[f!=i], X[f==i,])
    res[[r]] = list(fold=sapply(1:10, function(i) cor(pr[f==i], y[f==i])), pred=pr) }; res }
rsq = function(p, y, m) 1 - sum((y-p)^2)/sum((y-m)^2)
out = list()
for (t in tg) { ok = !is.na(cl[[t]]); y = cl[[t]][ok]; Xo = X[ok,]; s = study[ok]; t0 = Sys.time()
  a = cvrun(y, Xo, 3); med = median(unlist(lapply(a, `[[`, "fold")))
  pm = rowMeans(sapply(a, `[[`, "pred"))
  within = sapply(unique(s), function(u) cor(pm[s==u], y[s==u]))
  sh = cvrun(sample(y), Xo, 1); shuf = median(sh[[1]]$fold)
  loso = sapply(unique(s), function(u) { pr = fitpred(Xo[s!=u,], y[s!=u], Xo[s==u,]); c(r=cor(pr, y[s==u]), rsq=rsq(pr, y[s==u], mean(y[s!=u]))) })
  demo = data.frame(age=cl$age[ok], gender=cl$gender[ok], education=as.numeric(cl$education[ok])); demo$education[is.na(demo$education)] = median(demo$education, na.rm=TRUE)
  dr = c(); for (r in 1:5) { f = sample(rep(1:10, length.out=length(y))); for (i in 1:10) { m = lm(y~., data=cbind(y=y, demo)[f!=i,]); dr = c(dr, cor(predict(m, demo[f==i,]), y[f==i])) } }
  row = data.frame(target=t, cv_med_r=med, shuffled_r=shuf, within_s1=within["study1"], within_s2=within["study2"], within_s3=within["study3"],
    loso_r_s1=loso["r","study1"], loso_r_s2=loso["r","study2"], loso_r_s3=loso["r","study3"],
    loso_rsq_s1=loso["rsq","study1"], loso_rsq_s2=loso["rsq","study2"], loso_rsq_s3=loso["rsq","study3"], demo_r=median(dr), mins=as.numeric(difftime(Sys.time(), t0, units="mins")))
  out[[t]] = row; print(row, digits=3, row.names=FALSE); flush.console(); saveRDS(do.call(rbind,out), "rf_checks.RDS") }
cat("DONE\n")
