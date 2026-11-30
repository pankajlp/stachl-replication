# Replication check: Stachl et al. (2020, PNAS)

"Predicting personality from patterns of behavior collected with smartphones"
doi 10.1073/pnas.1920484117. Materials: https://osf.io/kqjhr (Personality_Prediction_rev2.zip)

Pankaj Kumar, checked 2026-11-02. Independent work.

## Bottom line

The paper holds up. We found no data-processing bug, and the main results reproduced. They also held in a stricter test the paper didn't run: training on two studies and predicting the third.

It's a positive replication, and a useful one: the main claim survives a test the paper didn't run.

## Why this paper

| Candidate | Public data | Public code | Result |
|---|---|---|---|
| Stachl 2020 PNAS | Yes, features only | Yes | Picked |
| CrossCheck relapse papers | Yes, partly (Kaggle) | None found | Reported scores are already weak (Wang 2020: precision 26.8%, recall 28.4%), so there's no strong claim to test |
| WESAD 99.27% LOSO (Mim et al., NeurIPS 2025 affinity poster) | Yes | None found | Can't inspect the pipeline |
| StudentLife depression papers | Yes | None confirmed | No strong claim with confirmed code found |
| Fisher/Soyster person-specific models | Not confirmed | Not confirmed | Closest in style to Beck, but open materials couldn't be confirmed |

These searches were not exhaustive, so "none found" doesn't mean none exists. We found no published reanalysis of Stachl, but that search was also limited.

## What we checked

| Check | Result |
|---|---|
| Published numbers vs shipped results | Match (Sociableness r = .40, Extraversion r = .37) |
| "57% of dimensions" (20 of 35) | Reproduced exactly: 20 significant, using their corrected t-test and Holm correction |
| Feature-to-label join | Clean: 624 of 624 rows match, no duplicates |
| Label or ID leakage into features | None found: no self-report or ID columns are used as predictors |
| Tuning leakage | None found in the code: nested CV, imputation inside folds |
| Shuffled labels | Near zero: means of -.05 to .04 over 10 runs for O, A and Sociableness |
| Study membership as a confound | Rejected: explains about 2% of any trait at most, and study-only scores don't track published scores (r = .006) |
| Demographics | Don't explain it, with the exceptions below |

I expected pooling to be the weak spot, because the phone features identify the study with 99% accuracy. That hypothesis was wrong.

## Rerun and held-out study results

All values are random forest correlations with self-report. CV is the rerun's median fold r over 3 repeats. Held-out means trained on two studies and tested on the third.

| Target | Published | Rerun CV | Held-out mean | Held-out range | Held-out R2 (mean) | Demographics only |
|---|---|---|---|---|---|---|
| Sociableness | .40 | .41 | .40 | .35 to .44 | .14 | .19 |
| Extraversion | .37 | .38 | .34 | .33 to .36 | .12 | .08 |
| Self-consciousness | .32 | .32 | .30 | .25 to .33 | .09 | .07 |
| Love of order | .31 | .29 | .23 | .17 to .30 | .05 | .07 |
| Conscientiousness | .31 | .31 | .17 | .07 to .30 | .02 | .05 |
| Dynamism | .29 | .29 | .25 | .24 to .26 | .07 | .09 |
| Openness to aesthetics | .29 | .30 | .24 | .21 to .27 | .05 | .22 |
| Openness | .29 | .27 | .24 | .20 to .29 | .06 | .11 |
| Emotional stability | .11 | .12 | .11 | .03 to .16 | -.01 | .24 |
| Agreeableness | .05 | .00 | .06 | .03 to .08 | -.01 | .04 |

## What's worth reporting

1. **Extraversion generalizes best.** Sociableness and Extraversion barely drop on held-out studies, which is stronger evidence than the paper itself gave.
2. **Conscientiousness is less stable.** It falls from .31 to .17, and held-out R2 is about zero for study 1 (-.03) and study 3 (.02). It still looks significant in pooled CV, so that claim needs more caution.
3. **Age, gender and education beat the phone for emotional stability** (.24 vs about .10), and match it for openness to aesthetics (.22). Phone data adds nothing beyond demographics for emotional stability (partial r = .01). The paper already reports that domain as not predicted, so this doesn't contradict it.
4. **Effects are modest.** The best model explains about 13% of variance. "57% predicted" means better than guessing the mean, not accurate at the individual level.

Minor note: the near-zero-variance filter and outlier removal ran on the full sample before CV. They don't use labels, so any effect should be small. We didn't measure it.

## Limits

- The rerun used a simplified forest: fixed settings (500 trees, mtry 20% of features, min node size 20), not their 80-draw nested tuning.
- Rerun, shuffle, held-out and demographic checks covered 10 of the 35 targets. The significance count covered all 35.
- Held-out runs reuse the shipped feature set, and its filters saw all three studies, so that test is slightly less strict than a truly new study.
- Raw logs are private. We could read the feature extraction code but not run it, so a bug before `features.RDS` couldn't be detected.
- All three studies are German PhoneStudy samples. Held-out study doesn't mean a new population, phone market or time period.
- Held-out study results have no significance test, and the held-out and CV R2 are computed differently, so compare them loosely.

## Files

Scripts are in `scripts/`. Run with `Rscript --vanilla <script>` from that folder. Set `OSF_DIR` to the `data/modeling` folder of the unzipped OSF bundle (osf.io/kqjhr) if it is not at `../upstream/extracted/Personality_Prediction/OSF-Repo/data/modeling`. Needs ranger and the packages each script loads.

- `01_integrity.R`: join checks and published results
- `02_study_confound.R`: study-only baseline and study classifier
- `03_rf_checks.R`: rerun, within-study and held-out study tests (`rf_checks.RDS`)
- `04_significance.R`: corrected t-tests and the 20 of 35 count
- `05_followup.R`: shuffled labels, 10 repeats. Its demographics step fails, use 06.
- `06_demographics.R`: demographics vs phone features

## Sources

- https://pmc.ncbi.nlm.nih.gov/articles/PMC7395458
- https://osf.io/kqjhr
- https://arxiv.org/pdf/2106.11487
- https://staff.itee.uq.edu.au/jaga/proceedings/percom2020/papers/p50-wang.pdf
- https://nips.cc/virtual/2025/132980
- https://arxiv.org/pdf/2609.22622
- https://www.cell.com/patterns/pdfExtended/S2666-3899(23)00159-9
