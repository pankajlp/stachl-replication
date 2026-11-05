source("common.R"); set.seed(777)
cat("NA counts age/gender/education:", sum(is.na(cl$age)), sum(is.na(cl$gender)), sum(is.na(cl$education)), " class edu:", class(cl$education), "\n")
X = as.data.frame(cl[feats]); p = length(feats)
kp = names(which(sapply(X, function(v) length(unique(v[!is.na(v)])) > 1)))
rfcv = function(y, X) { f = sample(rep(1:10, length.out=length(y))); pr = numeric(length(y))
  for (i in 1:10) { d = imp2max(X[f!=i,], X[f==i,]); pr[f==i] = predict(ranger(x=d$tr, y=y[f!=i], num.trees=500, mtry=floor(.2*p), min.node.size=20, num.threads=8, seed=sample.int(1e8,1)), d$te)$predictions }
  list(f=f, pr=pr) }
fm = function(z, y) median(sapply(1:10, function(i) cor(z$pr[z$f==i], y[z$f==i])))
cat("\nShuffled labels, 10 reps\n")
for (t in c("O","A","E2.Sociableness")) { ok = !is.na(cl[[t]]); y = cl[[t]][ok]; Xo = X[ok,kp]
  s = sapply(1:10, function(r) { yy = sample(y); fm(rfcv(yy, Xo), yy) })
  cat(sprintf("%-18s mean %.3f sd %.3f min %.3f max %.3f\n", t, mean(s), sd(s), min(s), max(s))) }
cat("\nDemographics vs phone features (10-fold, out-of-fold)\n")
dm = data.frame(age=cl$age, gender=cl$gender, education=suppressWarnings(as.numeric(as.character(cl$education))))
for (j in names(dm)) dm[[j]][is.na(dm[[j]])] = median(dm[[j]], na.rm=TRUE)
for (t in c("E2.Sociableness","E","ES4.Self.consciousness","C2.Love.of.order","C","E4.Dynamism","O2.Openness.to.aesthetics","O","ES","A")) {
  ok = !is.na(cl[[t]]); y = cl[[t]][ok]; D = dm[ok,]; z = rfcv(y, X[ok,kp]); dp = numeric(length(y))
  for (i in 1:10) dp[z$f==i] = predict(lm(y~., cbind(y=y, D)[z$f!=i,]), D[z$f==i,])
  rd = median(sapply(1:10, function(i) cor(dp[z$f==i], y[z$f==i])))
  pc = cor(resid(lm(z$pr ~ dp)), resid(lm(y ~ dp)))
  cat(sprintf("%-26s phone r %.3f  demo-only r %.3f  phone partial r given demo %.3f\n", t, fm(z,y), rd, pc)) }
cat("DONE\n")
