root = Sys.getenv("OSF_DIR", "../upstream/extracted/Personality_Prediction/OSF-Repo/data/modeling")
res = readRDS(file.path(root, "results/benchmark/res.RDS"))
ct = function(d, n1=562, n2=62, one=TRUE) { k=length(d); t=mean(d)/sqrt((1/k + n2/n1)*var(d)); if (one) pt(t,k-1,lower.tail=FALSE) else 2*pt(abs(t),k-1,lower.tail=FALSE) }
tab = do.call(rbind, lapply(names(res), function(p) { a = names(res[[p]]); get = function(pat) res[[p]][[grep(pat,a)]]$measures.test
  rf=get("ranger"); fl=get("featureless"); stopifnot(all(rf$iter==fl$iter))
  d=rf$rsq-fl$rsq; dm=fl$mse-rf$mse
  data.frame(target=p, med_r=median(rf$pearsonsr), med_rsq=median(rf$rsq), p_rsq_vs_base=ct(d), p_mse=ct(dm), p_2s=ct(d,one=FALSE), p_naive=t.test(d,alternative="greater")$p.value) }))
tab$adj=p.adjust(tab$p_rsq_vs_base,"holm"); tab$adj_mse=p.adjust(tab$p_mse,"holm"); tab$adj_2s=p.adjust(tab$p_2s,"holm"); tab$adj_naive=p.adjust(tab$p_naive,"holm")
options(width=130); print(tab[order(tab$p_rsq_vs_base),c(1:4,8,9,10)], digits=3, row.names=FALSE)
cat("significant at .05 (Holm): rsq 1-sided",sum(tab$adj<.05)," mse 1-sided",sum(tab$adj_mse<.05)," rsq 2-sided",sum(tab$adj_2s<.05)," uncorrected-CV t",sum(tab$adj_naive<.05),"\n")
cat("featureless median rsq:", median(unlist(lapply(res,function(x) x[[grep('featureless',names(x))]]$measures.test$rsq))),"\n")
