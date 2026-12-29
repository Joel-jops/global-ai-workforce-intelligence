# Clustering report
**Features:** nine OECD domain gaps, standardised. Many are zero-heavy (Creativity especially), which limits K-Means.

| k | Silhouette | Inertia | Smallest cluster | Mean ARI (30 x 80% subsamples) |
|---|---|---|---|---|
| 2 | 0.411 | 4427 | 364 | 0.99 |
| 3 | 0.352 | 3455 | 222 | 0.95 |
| 4 | 0.352 | 2848 | 55 | 0.95 |

**k=3 chosen for interpretability.** k=2 scores higher on silhouette but hides the difference between physical and cognitive profiles. Silhouette near 0.35 means overlapping groups, not sharp classes.

| Cluster | n | Mean total gap | Profile |
|---|---|---|---|
| Close to current AI capability | 324 | 1.50 | Small gaps overall, manipulation the largest |
| Mainly physical and sensorimotor gaps | 222 | 4.15 | Manipulation, robotics, vision |
| Mainly cognitive and social gaps | 333 | 5.40 | Problem solving, metacognition, social, language |

**Limitations:** unsupervised and exploratory; depends on features and k; PCA is a 2D projection; not a job-loss category.
