# VaSSTra Tutorial: Variables, States, Sequences, Trajectories

Longitudinal engagement data have a structural problem: eight indicators
per student per course are too many dimensions to compare students on,
and averaging them across time destroys exactly the thing that matters:
how each student changes. The VaSSTra method solves this in three
compressions. Multivariate observations become a small set of
interpretable **states**; each student’s states, ordered in time, become
a **sequence**; and students whose sequences resemble each other become
**trajectories**, a person-centered summary of change that a single
regression coefficient cannot express.

This tutorial runs the complete workflow on the longitudinal engagement
data from the [VaSSTra
chapter](https://lamethods.org/book1/chapters/ch11-vasstra/ch11-vasstra.html)
of *Learning Analytics Methods and Tutorials*, in this order:

1.  The complete analysis in one call.
2.  Choosing and defending the number of states.
3.  Understanding what the states are.
4.  Sequences: how states unfold over time.
5.  Trajectories: groups of similar journeys.
6.  Describing what the trajectories mean.
7.  Relabeling without refitting.
8.  Full control: grid comparisons.

| Task | Verb |
|----|----|
| Complete analysis | [`vasstra()`](https://sonsoles.me/vasstra/reference/vasstra.md) |
| Compare cluster counts | [`evaluate()`](https://sonsoles.me/vasstra/reference/evaluate.md), [`plot()`](https://rdrr.io/r/graphics/plot.default.html) |
| Fit statistics | [`fit_indices()`](https://sonsoles.me/vasstra/reference/fit_indices.md) |
| Rename groups | [`set_labels()`](https://sonsoles.me/vasstra/reference/set_labels.md) |
| Tidy results | [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html), [`summary()`](https://rdrr.io/r/base/summary.html) |
| Individual steps | [`states()`](https://sonsoles.me/vasstra/reference/states.md) … [`describe()`](https://sonsoles.me/vasstra/reference/describe.md) |
| Explicit grids | [`state_choices()`](https://sonsoles.me/vasstra/reference/state_choices.md), [`trajectory_choices()`](https://sonsoles.me/vasstra/reference/trajectory_choices.md) |

## 1. The complete analysis in one call

The `engagement` data ship analysis-ready: 142 students at eight course
positions, with eight course-standardized indicators and attached role
metadata, so no column plumbing is needed. The chapter’s substantive
decision (three latent profiles named Disengaged, Average, and Active)
is expressed entirely by the labels: three labels mean three states,
estimated by latent profile analysis, the default state engine.
`lpa_model` is pinned to the chapter’s covariance structure, latents
`"EEI"` (tidyLPA Model 1); left out, it would be searched for and the
best-fitting structure on these data is a different one. The LCS
distance with Ward clustering follows the chapter’s trajectory analysis.

``` r

library(VaSSTra)
data("engagement", package = "VaSSTra")

fit <- vasstra(
  engagement,
  state_labels = c("Disengaged", "Average", "Active"),
  state_colors = c(Disengaged = "#e01a4f", Average = "#FFDF3C", Active = "#28a41f"),
  lpa_model = "EEI",
  dissimilarity = "lcs",
  cluster_method = "ward.D2",
  positive_states = "Active",
  negative_states = "Disengaged"
)
#> Using n_states = 3 to match the supplied labels.
#> Selected n_trajectories = 3 (lcs + ward.D2, silhouette = 0.519); see `diagnostics$selection`.
fit
#> VaSSTra Analysis
#>   142 subjects | 8 times | 3 states | 3 trajectories
#>   lcs + ward.D2 | silhouette 0.519
#>   report_methods() for the pipeline and every decision behind it
```

`state_colors` pins the state palette on the fit, so every plot below is
drawn on the chapter’s colours. A companion argument, `state_order`,
fixes the order states read in every plot; the default order is already
low-to-high, so it is left as it is. Both are optional.

The one remaining automated decision, the number of trajectories, is
reported in the message and stored with its full comparison table in the
fit, so it can be defended later rather than taken on faith. Leaving the
labels out too (`vasstra(engagement)`) automates the state count as
well; automation never selects a solution whose smallest group holds
under five percent of observations, the conventional threshold below
which latent classes are treated as spurious.

### Does this reproduce the chapter?

The method and its findings do. The three states and the three
trajectories carry the chapter’s names and its descriptions: the
disengaged group holds no Active observations at all, the average group
records the most transitions (2.38 against 1.78 and 1.83), the entropy
ordering of the chapter’s Figure 11.11 holds (0.40 and 0.37 against
0.49), and the BIC elbow that chose three profiles is the largest drop
in the series by more than a factor of two.

The exact membership counts do not reproduce, and cannot. Running the
chapter’s own code today, with its seed and its packages, gives 43, 64
and 35 students against the 41, 69 and 32 it published, because
`tidyLPA` and `mclust` have moved since. This package reaches a third
split again. The state assignments agree with the chapter’s stack on 98%
of observations (adjusted Rand index 0.94); the trajectories agree less
(0.71), for the reason the next section describes.

## 2. Choosing and defending the number of states

A fitted clustering is a claim, and the claim needs two kinds of
evidence: that the chosen count beats its neighbors, and that the chosen
solution is internally sound.
[`evaluate()`](https://sonsoles.me/vasstra/reference/evaluate.md)
provides both in one object: a candidate table across counts and a
per-group quality table for the fitted solution.

``` r

evaluation <- evaluate(fit)
evaluation
#> VaSSTra clustering evaluation: states (lpa)
#>   Fitted: 3 states | silhouette 0.261
#>   Candidates:
#>  n_states method lpa_model silhouette      bic      aic classification_entropy
#>         2    lpa       EEI      0.351 21678.97 21553.09                  0.903
#>         3    lpa       EEI      0.261 20119.53 19948.33                  0.894
#>         4    lpa       EEI      0.203 19362.05 19145.53                  0.893
#>         5    lpa       EEI      0.175 19007.44 18745.60                  0.902
#>         6    lpa       EEI      0.180 18600.29 18293.14                  0.887
#>  min_size max_size size_ratio eligible  best fitted
#>       509      627      1.232     TRUE FALSE  FALSE
#>       258      549      2.128     TRUE FALSE   TRUE
#>       152      416      2.737     TRUE  TRUE  FALSE
#>        33      381     11.545    FALSE FALSE  FALSE
#>        32      352     11.000    FALSE FALSE  FALSE
#>   Fitted states:
#>       state   n proportion silhouette
#>  Disengaged 258      0.227      0.326
#>     Average 549      0.483      0.232
#>      Active 329      0.290      0.259
#>   latents' own evaluation of the lpa model: as.data.frame(x, what = "enumeration" | "classification"), plot(x, type = "enumeration" | "diagnostics").
#> 
#> VaSSTra clustering evaluation: trajectories (lcs + ward.D2)
#>   Fitted: 3 trajectories | silhouette 0.519
#>   Candidates:
#>  n_trajectories dissimilarity  method silhouette mean_within_distance min_size
#>               2           lcs ward.D2      0.456                6.230       41
#>               3           lcs ward.D2      0.519                4.505       23
#>               4           lcs ward.D2      0.376                4.155       23
#>               5           lcs ward.D2      0.372                3.768       21
#>               6           lcs ward.D2      0.402                3.512       11
#>  max_size size_ratio eligible  best fitted
#>       101      2.463     TRUE FALSE  FALSE
#>        78      3.391     TRUE  TRUE   TRUE
#>        48      2.087     TRUE FALSE  FALSE
#>        41      1.952     TRUE FALSE  FALSE
#>        41      3.727     TRUE FALSE  FALSE
#>   Fitted trajectories:
#>    trajectory  n proportion mean_within_distance silhouette
#>  Trajectory 1 41      0.289                3.990      0.622
#>  Trajectory 2 78      0.549                5.171      0.411
#>  Trajectory 3 23      0.162                3.162      0.701
```

``` r

plot(evaluation)
```

![](vasstra-tutorial_files/figure-html/evaluate-plot-1.png)

The two rows of panels answer different questions. The trajectory
selection curve peaks at the fitted three groups (silhouette 0.52
against 0.46 and 0.38 for two and four), so the automated choice is also
the local optimum, the strongest position a selection can be in. The
state curve instead *declines* from two: with LPA the count was fixed by
the three labels, and the panel makes the cost of that substantive
choice visible (0.26 at three against 0.35 at two) instead of hiding it.
The silhouette-by-group bars then locate where cohesion comes from: the
two flanking groups are the most compact (0.62 and 0.70), while the
large middle trajectory (0.41) is the first place to look when judging
whether three groups over-merge distinct journeys.

The states are a latent profile model fitted with latents, so their
evaluation also carries latents’ own view of the same comparison: its
information criteria across the candidate numbers of profiles, and the
classification diagnostics of the fitted model.

``` r

plot(evaluation, type = "enumeration")
```

![](vasstra-tutorial_files/figure-html/evaluate-latents-1.png)

BIC keeps falling through all five candidates (two to six profiles, from
21679 to 18600), with no elbow, and the fitted model classifies sharply:
relative entropy 0.894, and even the least certain profile assigns its
members with an average posterior of 0.945.

For the model-based evidence reviewers expect,
[`fit_indices()`](https://sonsoles.me/vasstra/reference/fit_indices.md)
returns latents’ complete information-criterion family as one tidy row:
the same content as tidyLPA’s fit table, under latents’ `_groups` and
`_individual` conventions (the same BIC here, since this single-level
model counts the 1136 observations either way).

``` r

fit_indices(fit)
#> VaSSTra fit indices: states (lpa, from latents)
#>  log_likelihood n_parameters      aic      kic bic_groups bic_individual
#>        -9940.17           34 19948.33 19985.33   20119.53       20119.53
#>  sabic_groups sabic_individual caic_groups caic_individual awe_groups
#>      20011.54         20011.54    20153.53        20153.53   20725.76
#>  awe_individual icl_groups icl_individual clc_groups clc_individual
#>        20725.76   20384.56       20384.56   20145.36       20145.36
```

With `compare = TRUE` it returns latents’ candidate table, which adds
the classification-quality columns that usually have to be assembled by
hand. Two of them carry the interpretation. `profile_entropy` (0.89)
says the posterior classification is sharp overall. `avepp_min` (0.94)
says even the *worst* class assigns its members with high confidence.
Entropy summarizes the whole matrix and `avepp_min` guards its weakest
class, so reporting both prevents a good average from hiding a bad
class. The criterion family (AIC through CLC) is there for the
comparison:

``` r

fit_indices(fit, compare = TRUE)
#> VaSSTra fit indices: states (lpa, from latents)
#>  candidate n_profiles n_group_classes model log_likelihood n_parameters
#>  profiles2          2               1   EEI      -10751.54           25
#>  profiles3          3               1   EEI       -9940.17           34
#>  profiles4          4               1   EEI       -9529.77           43
#>  profiles5          5               1   EEI       -9320.80           52
#>  profiles6          6               1   EEI       -9085.57           61
#>       aic      kic bic_groups bic_individual sabic_groups sabic_individual
#>  21553.09 21581.09   21678.97       21678.97     21599.56         21599.56
#>  19948.33 19985.33   20119.53       20119.53     20011.54         20011.54
#>  19145.53 19191.53   19362.05       19362.05     19225.47         19225.47
#>  18745.60 18800.60   19007.44       19007.44     18842.27         18842.27
#>  18293.14 18357.14   18600.29       18600.29     18406.53         18406.53
#>  caic_groups caic_individual awe_groups awe_individual icl_groups
#>     21703.97        21703.97   22082.14       22082.14   21831.25
#>     20153.53        20153.53   20725.76       20725.76   20384.56
#>     19405.05        19405.05   20131.85       20131.85   19700.33
#>     19059.44        19059.44   19886.96       19886.96   19365.12
#>     18661.29        18661.29   19673.79       19673.79   19061.64
#>  icl_individual clc_groups clc_individual profile_entropy group_entropy
#>        21831.25   21655.37       21655.37            0.90            NA
#>        20384.56   20145.36       20145.36            0.89            NA
#>        19700.33   19397.82       19397.82            0.89            NA
#>        19365.12   18999.29       18999.29            0.90            NA
#>        19061.64   18632.49       18632.49            0.89            NA
#>  avepp_min avepp_max avepp_mean avepp_below group_avepp_min group_avepp_max
#>       0.97      0.97       0.97           0              NA              NA
#>       0.94      0.95       0.95           0              NA              NA
#>       0.93      0.97       0.94           0              NA              NA
#>       0.92      0.98       0.95           0              NA              NA
#>       0.88      0.98       0.93           0              NA              NA
#>  group_avepp_mean group_avepp_below converged boundary
#>                NA                NA      TRUE    FALSE
#>                NA                NA      TRUE    FALSE
#>                NA                NA      TRUE    FALSE
#>                NA                NA      TRUE    FALSE
#>                NA                NA      TRUE    FALSE
#>  min_standardized_eigenvalue min_gaussian_mass n_best_replicated warnings error
#>                         0.40            511.86                25           <NA>
#>                         0.24            259.43                25           <NA>
#>                         0.16            157.47                25           <NA>
#>                         0.13             33.84                 7           <NA>
#>                         0.13             33.09                25           <NA>
```

Every criterion keeps falling through six classes, steeply at first and
then more slowly, but never reaching a minimum. This is precisely why
the chapter’s three profiles rest on interpretability and the
classification-quality columns rather than on a BIC minimum. The
evaluation’s candidate table makes that argument honest: the `best` flag
marks what the criterion picks among eligible solutions (four profiles
here; five and six fail the five-percent floor), `fitted` marks what was
chosen, and the two need not agree.

## 3. Understanding what the states are

The states are only useful if they can be named, and naming requires
knowing how the profiles differ. The overview draws the four state views
together; each answers one question.

``` r

plot(fit, which = "states", type = "all")
```

![](vasstra-tutorial_files/figure-html/state-all-1.png)

The profile lines answer *what makes each state itself*: Active sits
around one standard deviation above course average on every indicator,
Disengaged about one below, Average on the line. Engagement here is a
level, not a trade-off between, say, forum and lecture activity, which
is exactly what justifies ordered labels. The bars carry the same means
but grouped by indicator, which is the view for spotting whether any
single indicator breaks the ordering (none does). The heatmap adds the
exact magnitudes the lines only sketch: Disengaged is most extreme on
session count (−1.29) and least on lecture views (−0.84). The sizes
panel grounds prevalence: Average is the plurality (48%), and no state
is rare enough to question.

## 4. Sequences: how states unfold over time

The default sequence view is the heatmap: every aligned sequence as one
row, rows ordered by similarity, so persistence shows as long unbroken
bands and instability as speckle. It is the one view that keeps all 142
individual journeys visible at once.

``` r

plot(fit, which = "sequences")
```

![](vasstra-tutorial_files/figure-html/sequences-heatmap-1.png)

Two further views split the temporal question the heatmap compresses.
The distribution answers the *aggregate* question (does the composition
of the cohort drift over the eight positions), while the index plot
answers the *individual* one, row by row in the heatmap’s similarity
order. The distinction matters because a flat distribution can hide
heavy individual churn.

``` r

plot(fit, which = "sequences", type = "distribution")
```

![](vasstra-tutorial_files/figure-html/sequences-1.png)

``` r

plot(fit, which = "sequences", type = "index")
```

![](vasstra-tutorial_files/figure-html/sequences-2.png)

## 5. Trajectories: groups of similar journeys

Grouping the sequences (LCS distance, Ward linkage) yields three
trajectories of 41, 78, and 23 students. The grouped index plot is the
core evidence that the groups mean something: one group is dominated by
Active rows throughout, one by Disengaged, and the largest mixes Average
with excursions. These are visibly different journeys, not arbitrary
partitions of similar ones.

``` r

plot(fit, type = "index")
```

![](vasstra-tutorial_files/figure-html/trajectories-1.png)

The three groups line up with the three states, so we can name them now
by the state each mostly holds.
[`set_labels()`](https://sonsoles.me/vasstra/reference/set_labels.md)
renames in place: every later table, sequence, and plot follows, and no
fitted value changes.

``` r

fit <- set_labels(
  fit,
  trajectories = c("Mostly active", "Mostly average", "Mostly disengaged")
)
```

``` r

plot(fit, type = "distribution")
```

![](vasstra-tutorial_files/figure-html/trajectories-distribution-1.png)

Passing several views in `type` composes them into one figure with **one
row per trajectory and one column per view**, so each group’s transition
network sits beside the sequences it summarises and their changing
composition. This is the standard per-cluster VaSSTra display in one
call. A shared legend labels every panel at once, and the transition
column requires the suggested `cograph` package.

``` r

plot(fit, type = c( "index", "distribution","transition"))
```

![](vasstra-tutorial_files/figure-html/trajectories-grid-1.png)

The rows now read as whole stories. The Active group’s network is
dominated by the Active self-loop and its distribution stays green, and
the Disengaged group mirrors it in red. The mixed middle group shows the
busiest network: the many off-diagonal transitions that its higher
entropy and mobility counts quantify in the next section.

## 6. Describing what the trajectories mean

The per-trajectory summary turns those pictures into numbers, one row
per trajectory.

``` r

as.data.frame(fit, unit = "trajectory")
#>          trajectory  n proportion mean_within_distance n_observed unique_states
#> 1     Mostly active 41  0.2887324             3.990244          8      1.853659
#> 2    Mostly average 78  0.5492958             5.171495          8      2.000000
#> 3 Mostly disengaged 23  0.1619718             3.162055          8      1.826087
#>   transitions   entropy complexity volatility integrative_potential
#> 1    1.780488 0.4027585  0.3146649  0.4361208             0.7940379
#> 2    2.384615 0.4860182  0.3972898  0.5036630             0.1103989
#> 3    1.826087 0.3719437  0.3067999  0.4347826             0.0000000
#>   negative_exposure
#> 1       0.005420054
#> 2       0.160968661
#> 3       0.838164251
```

The two time-weighted columns exist because `positive_states` and
`negative_states` were declared in the fit: integrative potential is the
late-weighted share of time in Active, negative exposure the same for
Disengaged. Here they separate the groups almost completely (0.79 versus
0.11 versus 0.00 for integrative potential). Later time points count
more, so these indices read as *where the student is heading*, which raw
state proportions cannot say. Entropy and transition counts add the
stability dimension: the large middle group is the most mixed in state
and also the most mobile.

Per-student indices for downstream modeling (one row per student with
trajectory membership, entropy, complexity, and both exposure indices)
come from the same fit:

``` r

head(as.data.frame(fit))
#>    user_id        trajectory n_observed unique_states transitions   entropy
#> 1 D2C5F64E     Mostly active          8             3           3 0.9850568
#> 2 D7E3D0DC     Mostly active          8             3           4 0.8194484
#> 3 2926CF64 Mostly disengaged          8             1           0 0.0000000
#> 4 985AFF35 Mostly disengaged          8             2           2 0.6021808
#> 5 F89100C7    Mostly average          8             2           3 0.6309298
#> 6 AB944042 Mostly disengaged          8             2           2 0.3429510
#>   complexity volatility integrative_potential negative_exposure
#> 1  0.6497440  0.7142857             0.4166667        0.08333333
#> 2  0.6842925  0.7857143             0.5833333        0.08333333
#> 3  0.0000000  0.1666667             0.0000000        1.00000000
#> 4  0.4147911  0.4761905             0.0000000        0.55555556
#> 5  0.5199985  0.5476190             0.3888889        0.00000000
#> 6  0.3130271  0.4761905             0.0000000        0.88888889
```

## 7. Relabeling without refitting

Interpretation happens *after* fitting, so labels stay assignable at any
point without refitting, which is exactly what Section 5 did once the
groups were visible.
[`set_labels()`](https://sonsoles.me/vasstra/reference/set_labels.md)
renames in place, propagating the names through every table, sequence,
and plot, including the recorded positive and negative states, and
changing no fitted value. A full vector renames every group; a named
vector renames only what it names, which is handy for refining a single
label after a closer look:

``` r

# rename only one group, by name
fit <- set_labels(fit, trajectories = c("Mostly average" = "Fluctuating"))
```

The named trajectories now flow through every summary of the fit:

``` r

summary(fit)
#>          trajectory  n proportion mean_within_distance n_observed unique_states
#> 1     Mostly active 41  0.2887324             3.990244          8      1.853659
#> 2    Mostly average 78  0.5492958             5.171495          8      2.000000
#> 3 Mostly disengaged 23  0.1619718             3.162055          8      1.826087
#>   transitions   entropy complexity volatility integrative_potential
#> 1    1.780488 0.4027585  0.3146649  0.4361208             0.7940379
#> 2    2.384615 0.4860182  0.3972898  0.5036630             0.1103989
#> 3    1.826087 0.3719437  0.3067999  0.4347826             0.0000000
#>   negative_exposure
#> 1       0.005420054
#> 2       0.160968661
#> 3       0.838164251
```

## 8. Full control: grid comparisons

Everything above is also four explicit steps,
[`states()`](https://sonsoles.me/vasstra/reference/states.md),
[`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md),
[`trajectories()`](https://sonsoles.me/vasstra/reference/trajectories.md)
and [`describe()`](https://sonsoles.me/vasstra/reference/describe.md),
each with the same automated defaults. That is the route to take when
intermediate objects are needed, when states come from another method
(enter at
[`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md) with
a state column), or when a method between stages is under comparison;
[`vignette("explicit-steps")`](https://sonsoles.me/vasstra/articles/explicit-steps.md)
runs the four one at a time and inspects each result.

When the clustering method is itself in question,
[`state_choices()`](https://sonsoles.me/vasstra/reference/state_choices.md)
and
[`trajectory_choices()`](https://sonsoles.me/vasstra/reference/trajectory_choices.md)
fit the full grid and return one tidy row per candidate (the print lists
the recommended ones; [`summary()`](https://rdrr.io/r/base/summary.html)
gives the full table). Nothing is selected silently. Recommendations are
marked within each method (silhouette for hard clustering, BIC for LPA,
since model-based criteria only compare within LPA), and the inspected
candidate is fitted with
[`fit_state_choice()`](https://sonsoles.me/vasstra/reference/fit_state_choice.md):

``` r

state_options <- state_choices(engagement, n_states = 2:4,
                               method = c("lpa", "kmeans"))
state_options
#> VaSSTra state choices
#>   6 candidates | 6 successful | 2 recommended
#>  candidate_id n_states method lpa_model recommendation_criterion silhouette
#>             1        2 kmeans      <NA>               silhouette  0.3519794
#>             6        4    lpa       EEI                      bic  0.2031976
#>       bic min_size eligible
#>        NA      519     TRUE
#>  19362.05      152     TRUE
plot(state_options, metric = "silhouette")
```

![](vasstra-tutorial_files/figure-html/choices-1.png)

``` r

states <- fit_state_choice(state_options, n_states = 3, method = "lpa",
                           labels = c("Disengaged", "Average", "Active"))
```

The choice plot and
[`evaluate()`](https://sonsoles.me/vasstra/reference/evaluate.md) show
the same silhouette on the same scale, so the method comparison here and
the count comparison there compose into one argument. Method overview
and formal background: the [VaSSTra
chapter](https://lamethods.org/book1/chapters/ch11-vasstra/ch11-vasstra.html).
