suppressMessages({library(dplyr); library(ranger)})
root = Sys.getenv("OSF_DIR", "../upstream/extracted/Personality_Prediction/OSF-Repo/data/modeling")
sr = read.csv2(file.path(root, "selfreports/OCEAN.csv"), stringsAsFactors = FALSE)
cl = readRDS(file.path(root, "clusterdata.RDS"))
k = function(d) paste(d$age, d$gender, d$O, d$C, d$E, d$A, d$ES, d$E2.Sociableness)
study = sr$study[match(k(cl), k(sr))]
targets = c("O","C","E","A","ES", grep("^(ES|E|O|C|A)[1-6]\\.", colnames(cl), value = TRUE))
selfrep = c("age","gender","education",targets)
feats = setdiff(colnames(cl), selfrep)
imp2max = function(tr, te) { for (j in colnames(tr)) { m = max(tr[[j]], na.rm=TRUE); v = if (is.finite(m)) 2*m else 0
  tr[[j]][is.na(tr[[j]])] = v; te[[j]][is.na(te[[j]])] = v }; list(tr=tr, te=te) }
