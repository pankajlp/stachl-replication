# Replication check of Stachl et al. (2020, PNAS): smartphone behaviour and personality

Pankaj Kumar, November 2026. Independent work.

A reproduction and stress test of:

> Stachl, C., Au, Q., Schoedel, R., et al. (2020). Predicting personality from patterns of behavior collected with smartphones. *PNAS*, 117(30), 17680–17687. https://doi.org/10.1073/pnas.1920484117

The authors shared their features, code and results on OSF ([osf.io/kqjhr](https://osf.io/kqjhr)), which is what made this check possible.

## Short version

**The paper holds up.**

- **No data-processing bug found.** The feature-to-label join is clean, no labels or IDs leak into the features, and tuning sits inside nested cross-validation.
- **The headline numbers reproduce**, including the "57% of dimensions" claim: 20 of 35 significant, using their corrected test and Holm correction.
- **The main results survive a stricter test the paper didn't run:** train on two of the three studies and predict the third. Sociableness (.40) and Extraversion (.34) barely drop.
- **Conscientiousness is the weak spot.** It falls from .31 to .17 on held-out studies, with held-out R² near zero for two of the three.
- **Effects are modest.** The best model explains about 13% of variance. For emotional stability, age, gender and education alone predict better than the phone data.

Every number, the checks behind them and the limits of this rerun: [FINDINGS.md](FINDINGS.md).

## Running it

1. Download `Personality_Prediction_rev2.zip` from [osf.io/kqjhr](https://osf.io/kqjhr) and unzip it.
2. Set `OSF_DIR` to its `data/modeling` folder, or unzip it to `upstream/extracted/` so the default path works.
3. From `scripts/`, run each script with `Rscript --vanilla <script>`, in order (`01_integrity.R` to `06_demographics.R`). They need `ranger` and the packages each script loads.

The authors' data is not copied here.
