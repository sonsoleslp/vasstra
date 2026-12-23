# Clustering Algorithms in VaSSTra

VaSSTra clusters **twice**, and they are different problems that call
for different algorithms:

1.  **States** (step 1) group *multivariate observations* (one student
    at one time point, described by several indicators) into a small set
    of interpretable profiles.
2.  **Trajectories** (step 3) group *whole sequences* (one student’s
    ordered string of states over time) into groups of similar journeys.

The first is ordinary multivariate clustering on a numeric matrix; the
second is clustering on a matrix of pairwise *sequence distances*. This
article explains the algorithms VaSSTra offers for each, when to reach
for them, and how the automated selection chooses.

![The two clustering problems VaSSTra solves. Step 1 groups multivariate
observations into states, by a latent profile or latent class model, or
by partitioning or hierarchical clustering. Step 3 groups whole
sequences, first by a dissimilarity between them and then by clustering
those distances with PAM or an agglomerative linkage; the two-level
engines instead fit the states and the trajectories in one
model.](images/clustering-algorithms.svg)

The two clustering problems VaSSTra solves. Step 1 groups multivariate
observations into states, by a latent profile or latent class model, or
by partitioning or hierarchical clustering. Step 3 groups whole
sequences, first by a dissimilarity between them and then by clustering
those distances with PAM or an agglomerative linkage; the two-level
engines instead fit the states and the trajectories in one model.

## States: from indicators to profiles

[`states()`](https://sonsoles.me/vasstra/reference/states.md) (and
`vasstra(..., variables = )`) turns the standardized indicator matrix
into `n_states` profiles. The `engine` argument picks the algorithm;
states are then ordered from the lowest to the highest average
standardized profile, so the labels read low-to-high.

### Latent profile analysis (the default)

`engine = "lpa"` fits a **Gaussian finite mixture model** with the
`latents` package, from several random starts: each state is a
multivariate Gaussian, and every observation gets a *posterior
probability* of belonging to each state rather than a hard assignment.
`lpa_model` selects the covariance structure. The default `"auto"`
compares all fourteen mclust structures and keeps the one that fits
best, so the indicators may come out correlated within a state; naming
one, such as the parsimonious `"EEI"` (equal variances, zero
covariances, tidyLPA model 1, diagonal and equal across states), fits
that structure alone. Because it is a probability model, the number of
states can be compared by **BIC**, and classification quality by entropy
and the posterior probabilities (`fit_indices(fit, compare = TRUE)`);
[`evaluate()`](https://sonsoles.me/vasstra/reference/evaluate.md) adds
latents’ own enumeration and classification diagnostics to the usual
panels. `latents` also supplies latent class analysis (`"lca"`) and the
two-level and transition models (`"multilpa"`, `"multilca"`, `"lta"`),
which estimate the trajectories together with the states (see the
[Engines article](https://sonsoles.me/vasstra/articles/engines.html)).

*Use it when* the indicators are roughly continuous and you want a
model-based solution with soft assignments and information criteria.
This is the common default in learning-analytics profile work.

``` r

fit <- vasstra(
  engagement,
  state_labels = c("Disengaged", "Average", "Active"),
  engine = "lpa",
  lpa_model = "EEI"
)
#> Using n_states = 3 to match the supplied labels.
#> Selected n_trajectories = 3 (hamming + pam, silhouette = 0.441); see `diagnostics$selection`.
fit_indices(fit)
#> VaSSTra fit indices: states (lpa, from latents)
#>  log_likelihood n_parameters   aic   kic bic_groups bic_individual sabic_groups
#>           -9940           34 19948 19985      20120          20120        20012
#>  sabic_individual caic_groups caic_individual awe_groups awe_individual
#>             20012       20154           20154      20726          20726
#>  icl_groups icl_individual clc_groups clc_individual
#>       20385          20385      20145          20145
```

### k-means

`engine = "kmeans"` minimises the total within-cluster sum of squared
Euclidean distances to cluster centroids (Hartigan–Wong). It is fast and
familiar, gives hard assignments, and assumes roughly spherical,
equal-spread clusters. It has no likelihood, so counts are compared by
silhouette rather than BIC.

*Use it when* you want a quick, hard, centroid-based partition and the
profiles are compact and similarly sized.

### Partitioning around medoids (PAM)

`engine = "pam"` (from `cluster`) is the medoid analogue of k-means:
each cluster is represented by an actual observation (its medoid), and
the algorithm minimises total distance to medoids. It is more robust to
outliers than k-means and works from pairwise distances (here Euclidean
on the standardized indicators).

*Use it when* you want k-means-style partitions but with more resistance
to outliers, or a representative real profile per state.

### CLARA and fuzzy clustering

Two more `cluster` partitioning methods sit alongside PAM.
`engine = "clara"` runs PAM on repeated samples of the data and keeps
the best medoids, so it reaches PAM-like partitions on many more
observations than PAM can handle directly. `engine = "fanny"` is
*fuzzy*: it assigns every observation a membership in each cluster
rather than a single hard label, and VaSSTra then hardens those
memberships to each observation’s nearest cluster so the rest of the
workflow sees ordinary states.

*Use `clara` when* the data are large enough that PAM is slow; *use
`fanny` when* you want a soft, membership-based grouping and are
comfortable collapsing it to hard states.

### Hierarchical clustering

VaSSTra offers both directions of hierarchical clustering. The divisive
method `engine = "diana"` (from `cluster`) starts with all observations
in one cluster and splits recursively, which can separate a few large,
clearly distinct groups more naturally than agglomeration. The
agglomerative linkages `"ward.D2"`, `"ward.D"`, `"complete"`,
`"average"`, `"single"`, `"mcquitty"`, `"median"`, and `"centroid"`
(base R `hclust`) build the tree bottom-up; all are cut at `n_states`.
**Ward** minimises the increase in within-cluster variance at each merge
and tends to give compact, balanced clusters; **complete** and
**average** control the between-cluster linkage differently; **single**
chains and is rarely what you want for profiles.

*Use it when* you want a dendrogram / nested structure, or a
deterministic linkage rule; `ward.D2` is the usual first agglomerative
choice and `diana` the divisive alternative.

### What automation does

Under `n_states = "auto"`, VaSSTra compares two through six states and
selects a recommendation (by **BIC** for the model engines, by **average
silhouette** for the hard methods). It never selects a solution whose
smallest class holds under **5%** of observations, the conventional
threshold below which a latent class is treated as spurious. Supplying
`state_labels` fixes the count directly.

## Trajectories: from sequences to groups

[`trajectories()`](https://sonsoles.me/vasstra/reference/trajectories.md)
(and [`vasstra()`](https://sonsoles.me/vasstra/reference/vasstra.md)’s
trajectory step) clusters the *aligned state sequences*. This is a
two-ingredient recipe: a **sequence dissimilarity** turns every pair of
sequences into a distance, and a **clustering method** groups the
resulting distance matrix. Both have defaults (`hamming` and `pam`) and
both can be named.

### Sequence dissimilarities

`dissimilarity` selects how two sequences are compared. The options
capture genuinely different notions of “different”, so the choice is
substantive:

| Distance | What it counts | Good when |
|----|----|----|
| `hamming` | Position-by-position mismatches on the aligned grid | Timing matters: being in a different state *at the same moment* is what separates journeys |
| `osa`, `lv`, `dl` | Edit distances: insertions, deletions, substitutions (and transpositions for `osa`/`dl`) to turn one sequence into the other | Shape matters more than exact timing; small shifts should cost little |
| `lcs` | Length of the longest common subsequence (the chapter’s default) | Shared *ordered* sub-patterns matter, regardless of gaps between them |
| `qgram` | Overlap of length-*q* substrings | Local motifs (short recurring patterns) matter |
| `cosine`, `jaccard` | Overlap of the counts (cosine) or sets (jaccard) of length-*q* substrings | Which short local patterns occur matters, not where they occur |
| `jw` | Jaro–Winkler string similarity | Prefix agreement is important |

`hamming` and `lcs` sit at the two ends most analyses use: *when*
students are in each state versus *what ordered pattern* they follow.
The chapter analysis uses `lcs`. Studer and Ritschard (2016) review how
these measures differ and what each one privileges.

### Clustering the distance matrix

`method` groups the distances: `"pam"` (medoids, outlier-resistant, a
representative sequence per group), the agglomerative linkages
`"ward.D2"` / `"ward.D"` / `"complete"` / `"average"` / `"single"` /
`"mcquitty"` / `"median"` / `"centroid"`, cut at `n_trajectories`. As
with states, **Ward** favours compact balanced groups and **PAM**
favours robustness; `ward.D2` with `lcs` follows the worked chapter’s
trajectory step.

``` r

fit <- vasstra(
  engagement,
  state_labels = c("Disengaged", "Average", "Active"),
  lpa_model = "EEI",
  dissimilarity = "lcs",
  cluster_method = "ward.D2"
)
#> Using n_states = 3 to match the supplied labels.
#> Selected n_trajectories = 3 (lcs + ward.D2, silhouette = 0.519); see `diagnostics$selection`.
fit
#> VaSSTra Analysis
#>   142 subjects | 8 times | 3 states | 3 trajectories
#>   lcs + ward.D2 | silhouette 0.519
#>   report_methods() for the pipeline and every decision behind it
```

### How firm is a trajectory membership?

Step 3 clusters sequences that step 1 produced, so a disagreement about
a few observations can move a whole student. On the `engagement` data
the states estimated here and those from the chapter’s own `tidyLPA`
code agree on 98% of observations (adjusted Rand index 0.94), yet their
trajectories agree considerably less (0.71): 23 differently assigned
observations out of 1136 move 15 of 142 students across a cut in the
dendrogram.

The groups themselves are stable — the same three types appear, with the
same sizes to within a handful of students — but which group a
*particular* borderline student lands in is not. Read trajectory
membership as a summary of a cohort rather than a fixed property of a
person, and where it matters, compare the candidates with
[`trajectory_choices()`](https://sonsoles.me/vasstra/reference/trajectory_choices.md)
and check how far the assignment survives a different state model.

### Backend

`backend = "Nestimate"` (default) computes the distances and clustering
through
[`Nestimate::build_clusters()`](https://pak.dynasite.org/Nestimate/reference/build_clusters.html),
which supports every distance and method above. `backend = "base"` is a
small internal equivalence backend that supports only the `hamming` and
`lcs` distances.

## Choosing among the candidates

Two verbs make the comparison explicit rather than automatic.
[`state_choices()`](https://sonsoles.me/vasstra/reference/state_choices.md)
and
[`trajectory_choices()`](https://sonsoles.me/vasstra/reference/trajectory_choices.md)
fit a full grid of methods and counts and return one tidy row per
candidate, with the recommendation marked within each method:
**silhouette** for the hard clusterings and **BIC** for the model
engines (compared within each engine and covariance structure). Nothing
is selected silently; you fit the inspected candidate by its id.

``` r

state_options <- state_choices(
  engagement,
  n_states = 2:5,
  method = c("kmeans", "pam", "ward.D2", "lpa")
)
plot(state_options, metric = "silhouette")
```

![](clustering-algorithms_files/figure-html/choices-1.png)

Average **silhouette width** (Rousseeuw, 1987) is the shared diagnostic:
for each unit it contrasts its average distance to its own group against
the nearest other group, so higher is better-separated. **BIC**
(Schwarz, 1978) trades model fit against the number of parameters and is
only meaningful for the likelihood-based LPA.
[`evaluate()`](https://sonsoles.me/vasstra/reference/evaluate.md) and
`plot(evaluate(fit))` show the same silhouette on the same scale, so the
method comparison here and the count comparison there compose into one
argument. For the mixture-model engines the evaluation also carries
latents’ own information criteria and classification diagnostics
(`plot(evaluate(fit), type = "enumeration")`).

## When to use what: a short guide

- **Continuous indicators, want soft assignments and information
  criteria** → LPA (default). Compare counts by BIC; check the relative
  entropy and the lowest average posterior probability (`avepp_min`).
- **Categorical indicators** → LCA (`engine = "lca"`).
- **States and trajectories in one model, with each trajectory’s
  classification certainty reported** → `"multilpa"` (trajectories
  differ in their mix of states) or `"lta"` (they differ in how students
  move between states); see the [Engines
  article](https://sonsoles.me/vasstra/articles/engines.html).
- **Quick hard partition, compact profiles** → k-means.
- **Robustness to outliers / a representative profile** → PAM.
- **Want a dendrogram or a deterministic rule** → hierarchical
  `ward.D2`.
- **Trajectories where timing separates students** →
  `dissimilarity = "hamming"`.
- **Trajectories where the ordered pattern separates students** →
  `dissimilarity = "lcs"` (the chapter default), with `ward.D2` or
  `pam`.
- **Unsure** → run
  [`state_choices()`](https://sonsoles.me/vasstra/reference/state_choices.md)
  /
  [`trajectory_choices()`](https://sonsoles.me/vasstra/reference/trajectory_choices.md)
  across a few methods and let the silhouette (and BIC, for the model
  engines) guide you.

## References

The clustering is carried out by the packages VaSSTra depends on:
`latents`, `cluster`, and `Nestimate`, together with base R’s
[`kmeans()`](https://rdrr.io/r/stats/kmeans.html) and
[`hclust()`](https://rdrr.io/r/stats/hclust.html). Their canonical
citations (from [`citation()`](https://rdrr.io/r/utils/citation.html))
and the original method papers (from the corresponding help pages) are
below, followed by the packages whose conventions VaSSTra follows
without importing them.

**Packages VaSSTra uses**

- Saqr, M., & López-Pernas, S. (2026). *latents: Multilevel Latent
  Profile, Class and Transition Models.* R package version 0.9.36.
  <https://pak.dynasite.org/latents/>. State estimation by the
  mixture-model engines (latent profile, latent class, two-level and
  latent transition models).
- Maechler, M., Rousseeuw, P., Struyf, A., Hubert, M., & Hornik, K.
  (2026). *cluster: Cluster Analysis Basics and Extensions.* R package
  version 2.1.8.3. <https://CRAN.R-project.org/package=cluster>. PAM,
  CLARA, FANNY, DIANA, and silhouette.
- Saqr, M., López-Pernas, S., & Misiejuk, K. (2026). *Nestimate: Network
  Estimation, Bootstrap, and Higher-Order Analysis.* R package version
  0.8.4. <https://github.com/mohsaqr/Nestimate>. Sequence distances and
  trajectory clustering.
- R Core Team (2025). *R: A Language and Environment for Statistical
  Computing.* R Foundation for Statistical Computing, Vienna, Austria.
  <https://www.R-project.org/>. k-means (`kmeans`) and hierarchical
  clustering (`hclust`).

**Methods**

- Hartigan, J. A., & Wong, M. A. (1979). *Algorithm AS 136: A k-means
  clustering algorithm*
  ([`?kmeans`](https://rdrr.io/r/stats/kmeans.html)).
- Ward, J. H. (1963). *Hierarchical Grouping to Optimize an Objective
  Function.* Journal of the American Statistical Association, 58(301),
  236–244.
  [doi:10.1080/01621459.1963.10500845](https://doi.org/10.1080/01621459.1963.10500845).
  The `ward.D2` implementation follows Murtagh, F., & Legendre, P.
  (2014). *Ward’s Hierarchical Agglomerative Clustering Method: Which
  Algorithms Implement Ward’s Criterion?* Journal of Classification,
  31(3), 274–295.
  [doi:10.1007/s00357-014-9161-z](https://doi.org/10.1007/s00357-014-9161-z)
  ([`?hclust`](https://rdrr.io/r/stats/hclust.html)).
- Kaufman, L., & Rousseeuw, P. J. (1990). *Finding Groups in Data: An
  Introduction to Cluster Analysis*. PAM, CLARA, FANNY, and DIANA
  (`?pam`, `?clara`, `?fanny`, `?diana`).
- Rousseeuw, P. J. (1987). *Silhouettes: a graphical aid to the
  interpretation and validation of cluster analysis.* Journal of
  Computational and Applied Mathematics, 20, 53–65.
  [doi:10.1016/0377-0427(87)90125-7](https://doi.org/10.1016/0377-0427(87)90125-7).
  (`?silhouette`).
- Schwarz, G. (1978). *Estimating the Dimension of a Model.* Annals of
  Statistics, 6(2), 461–464.
  [doi:10.1214/aos/1176344136](https://doi.org/10.1214/aos/1176344136).
  BIC.
- Studer, M., & Ritschard, G. (2016). *What Matters in Differences
  Between Life Trajectories: A Comparative Review of Sequence
  Dissimilarity Measures.* Journal of the Royal Statistical Society,
  Series A, 179(2), 481–511.
  [doi:10.1111/rssa.12125](https://doi.org/10.1111/rssa.12125). On
  choosing a sequence distance.

**Conventions VaSSTra follows (not dependencies)**

- Scrucca, L., Fraley, C., Murphy, T. B., & Raftery, A. E. (2023).
  *Model-Based Clustering, Classification, and Density Estimation Using
  mclust in R.* Chapman & Hall/CRC, ISBN 978-1032234953.
  [doi:10.1201/9781003277965](https://doi.org/10.1201/9781003277965).
  See also Scrucca, L., Fop, M., Murphy, T. B., & Raftery, A. E. (2016).
  *mclust 5: Clustering, Classification and Density Estimation Using
  Gaussian Finite Mixture Models.* The R Journal, 8(1), 289–317.
  [doi:10.32614/RJ-2016-021](https://doi.org/10.32614/RJ-2016-021). The
  covariance-structure codes (`"EEI"`, `"VVV"`, …).
- van der Loo, M. (2014). *The stringdist package for approximate string
  matching.* The R Journal, 6(1), 111–122.
  [doi:10.32614/RJ-2014-011](https://doi.org/10.32614/RJ-2014-011). The
  definitions the sequence dissimilarities follow (`osa`, `lv`, `dl`,
  `qgram`, `cosine`, `jaccard`, `jw`).
- Rosenberg, J., Beymer, P., Anderson, D., van Lissa, C. J., &
  Schmidt, J. (2018). *tidyLPA: An R package to easily carry out latent
  profile analysis (LPA) using open-source or commercial software.*
  Journal of Open Source Software, 3(30), 978.
  [doi:10.21105/joss.00978](https://doi.org/10.21105/joss.00978). The
  “model 1” naming for the `"EEI"` covariance structure.

Method overview and the substantive analysis: [VaSSTra
chapter](https://lamethods.org/book1/chapters/ch11-vasstra/ch11-vasstra.html)
of *Learning Analytics Methods and Tutorials*.
