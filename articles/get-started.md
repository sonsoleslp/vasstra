# Getting started with VaSSTra

VaSSTra turns repeated multivariate measurements into states, state
sequences, and groups of similar trajectories. The whole analysis is one
call, and every part of it can also be run as an explicit step.

This guide uses the built-in `engagement` data: 142 students measured on
eight indicators at eight course positions, from the [VaSSTra
chapter](https://lamethods.org/book1/chapters/ch11-vasstra/ch11-vasstra.html)
of *Learning Analytics Methods and Tutorials*. It ships analysis-ready,
and records its own roles as metadata; the call below names them anyway,
because your data will not carry them.

``` r

library(VaSSTra)
data("engagement", package = "VaSSTra")
```

## A complete call

[`vasstra()`](https://sonsoles.me/vasstra/reference/vasstra.md) needs
three roles: the **subject** (`id`), the **time** column (`time`), and
the numeric **indicators** (`variables`). Named in full, with the two
counts named as well, the whole analysis is this:

``` r

indicators <- c(
  "course_view_count_z", "forum_consume_count_z", "forum_contribute_count_z",
  "lecture_view_count_z", "course_view_regularity_z", "session_count_z",
  "total_duration_z", "active_days_z"
)

fit <- vasstra(
  engagement,
  id             = "user_id",            # one row per subject and time point
  time           = "sequence_position",  # the ordering column
  variables      = indicators,           # the numeric measurements
  n_states       = 3,
  n_trajectories = 3
)
#> Selected lpa_model = "VEE" (lpa, bic = 15819.430).
```

That is the call to copy for your own data, and nothing in it is magic:
each argument names a column or a count. Everything after this section
is a way of writing less of it. The `engagement` data carry all three
roles as attached metadata, so they can be omitted here, and a data
frame without metadata falls back to detection: the numeric columns that
are not the `id` or `time` become the indicators (columns ending in
`"_z"` are preferred when present, so a mix of raw and standardized
columns picks the standardized set). Name them when you want a
particular subset, as here, where only the three activity-volume
indicators are kept:

``` r

fit_three <- vasstra(
  engagement,
  id             = "user_id",
  time           = "sequence_position",
  variables      = c("session_count_z", "total_duration_z", "active_days_z"),
  n_states       = 3,
  n_trajectories = 3
)
#> Selected lpa_model = "EEE" (lpa, bic = 7020.937).
```

Columns that follow a common convention are detected even without `id`
and `time` (`id`: `id`, `student`, `subject`, `actor`, …; `time`:
`time`, `week`, `wave`, `session`, …); anything else raises a clear
error asking you to supply that role. Two more notes: pass `time_levels`
when `time` is a character or unordered factor so the chronology is
explicit, and use `state` instead of `variables` when the data already
carry a categorical state column (the analysis then starts at
[`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md)).

## What the fit contains

``` r

fit
#> VaSSTra Analysis
#>   142 subjects | 8 times | 3 states | 3 trajectories
#>   hamming + pam | silhouette 0.322
#>   report_methods() for the pipeline and every decision behind it
```

Unnamed states are called `State 1` to `State k` in increasing order of
their indicator profile, so `State 1` is the least active profile here
and `State 3` the most;
[`set_labels()`](https://sonsoles.me/vasstra/reference/set_labels.md)
renames them after inspection, and `state_labels` names them in the
call.

The print shows the result;
[`report_methods()`](https://sonsoles.me/vasstra/reference/report_methods.md)
reads the pipeline back: the roles, every option that applied, and the
basis of each setting, including any choice automation made and the
criterion that settled it. It is the quickest way to write a methods
section, or to check that an analysis did what you assumed.

``` r

report_methods(fit)
#> VaSSTra pipeline
#> 
#>   Data          142 subjects, 8 time points, 8 indicators
#>   Roles         id = user_id, time = sequence_position
#> 
#>   Step 1  variables to states
#>     engine         lpa                    (the default)
#>     lpa_model      VEE                    (selected by BIC = 15819.43, compared 14 structures)
#>     standardize    none                   (the default)
#>     missing        median                 (the default)
#>     n_states       3                      (set by the call)
#>     labels                                (the default)
#> 
#>   Step 2  states to sequences
#>     aligned        142 sequences of length 8
#>     gaps           none: every subject was observed at every time point
#> 
#>   Step 3  sequences to trajectories
#>     dissimilarity  hamming                (the default)
#>     method         pam                    (the default)
#>     n_trajectories 3                      (set by the call)
#> 
#>   Step 4  describing the trajectories
#>     positive       none declared, so the exposure indices are NaN
#>     negative       none declared
#> 
#>   Seed          123
#>   Packages      VaSSTra 0.5.0, latents 1.1.9, Nestimate 1.2.0
```

Every setting carries its basis in brackets: *set by the call*, *fixed
by the labels* when naming groups settled a count, *selected by* a
criterion with the value that settled it, or *the default*.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) on the
report returns the same decisions, one row each, for a methods table.
The step functions report this way too, so an analysis run step by step
can be read back from its
[`describe()`](https://sonsoles.me/vasstra/reference/describe.md)
result.

Name any decision to take it over; automation only fills what you omit.
A candidate vector such as `n_states = 2:4` compares exactly those
counts and fits the recommended one, and labels are the shortest way to
fix a count, since three labels mean three groups. Two more arguments
settle how the states display: `state_order` sets the order they read
in, and `state_colors` sets their palette. Both are stored on the fit,
so every plot, table and network follows them.

``` r

fit <- vasstra(
  engagement,
  trajectory_labels = c("Mostly average", "Mostly active"),
  dissimilarity = "lcs",
  cluster_method = "ward.D2",
  positive_states = "State 3",
  negative_states = "State 1"
)
```

## Evaluate the clustering

[`evaluate()`](https://sonsoles.me/vasstra/reference/evaluate.md)
compares the fitted numbers of states and trajectories against the
alternative counts and reports per-cluster quality. Printing shows both
tables; plotting draws the selection curve, per-cluster silhouette
widths, and group sizes. Because the states here come from a latent
profile model, the evaluation also carries latents’ own comparison and
classification diagnostics: `plot(evaluation, type = "enumeration")` and
`type = "diagnostics"` draw them (see the [Engines
article](https://sonsoles.me/vasstra/articles/engines.html)).

``` r

evaluation <- evaluate(fit)
```

``` r

plot(evaluation)
```

![](get-started_files/figure-html/evaluate-plot-1.png)

The same verb works on a single step, with any candidate range:

``` r

state_evaluation <- evaluate(fit$states, n_states = 2:5)
summary(state_evaluation)
#>     state   n proportion silhouette
#> 1 State 1  85      0.075       0.54
#> 2 State 2 788      0.694       0.11
#> 3 State 3 263      0.232      -0.15
```

## Tidy fit indices

[`fit_indices()`](https://sonsoles.me/vasstra/reference/fit_indices.md)
reports the fit statistics of the selected clustering as one tidy row,
or one row per compared candidate with `compare = TRUE`. For a latent
profile model these are latents’ tables unchanged: the complete
information-criterion family, and with `compare = TRUE` the candidates’
entropy and average posterior probabilities as well. Hard-clustering
methods report their own objectives instead, with the columns that do
not apply dropped.

``` r

fit_indices(fit)
#> VaSSTra fit indices: states (lpa, from latents)
#>  log_likelihood n_parameters   aic   kic bic_groups bic_individual sabic_groups
#>           -7685           64 15497 15564      15819          15819        15616
#>  sabic_individual caic_groups caic_individual awe_groups awe_individual
#>             15616       15883           15883      17459          17459
#>  icl_groups icl_individual clc_groups clc_individual
#>       16816          16816      16366          16366
fit_indices(fit, compare = TRUE)
#> VaSSTra fit indices: states (lpa, from latents)
#>  candidate n_profiles n_group_classes model log_likelihood n_parameters   aic
#>  profiles2          2               1   VEE          -7735           54 15577
#>  profiles3          3               1   VEE          -7685           64 15497
#>  profiles4          4               1   VEE          -7654           74 15456
#>  profiles5          5               1   VEE          -7632           84 15432
#>  profiles6          6               1   VEE          -7602           94 15392
#>    kic bic_groups bic_individual sabic_groups sabic_individual caic_groups
#>  15634      15849          15849        15678            15678       15903
#>  15564      15819          15819        15616            15616       15883
#>  15533      15829          15829        15593            15593       15903
#>  15519      15855          15855        15588            15588       15939
#>  15489      15865          15865        15567            15567       15959
#>  caic_individual awe_groups awe_individual icl_groups icl_individual clc_groups
#>            15903      17232          17232      16690          16690      16310
#>            15883      17459          17459      16816          16816      16366
#>            15903      17529          17529      16786          16786      16266
#>            15939      18126          18126      17283          17283      16692
#>            15959      18232          18232      17288          17288      16627
#>  clc_individual profile_entropy group_entropy avepp_min avepp_max avepp_mean
#>           16310            0.47            NA      0.80      0.85       0.83
#>           16366            0.60            NA      0.77      0.82       0.80
#>           16266            0.70            NA      0.77      0.84       0.80
#>           16692            0.61            NA      0.73      0.87       0.78
#>           16627            0.65            NA      0.74      0.86       0.79
#>  avepp_below group_avepp_min group_avepp_max group_avepp_mean group_avepp_below
#>            0              NA              NA               NA                NA
#>            2              NA              NA               NA                NA
#>            2              NA              NA               NA                NA
#>            4              NA              NA               NA                NA
#>            4              NA              NA               NA                NA
#>  converged boundary min_standardized_eigenvalue min_gaussian_mass
#>       TRUE    FALSE                        0.06               362
#>       TRUE    FALSE                        0.04                90
#>       TRUE    FALSE                        0.03                26
#>       TRUE    FALSE                        0.03                35
#>       TRUE    FALSE                        0.03                19
#>  n_best_replicated warnings error
#>                 25           <NA>
#>                 25           <NA>
#>                  9           <NA>
#>                  1           <NA>
#>                 17           <NA>
fit_indices(fit, step = "trajectories", compare = TRUE)
#> VaSSTra fit indices: trajectories (hamming + pam)
#>  n_trajectories dissimilarity method silhouette mean_within_distance min_size
#>               2       hamming    pam       0.35                  3.2       27
#>               3       hamming    pam       0.32                  3.0       22
#>               4       hamming    pam       0.24                  2.8       21
#>               5       hamming    pam       0.26                  2.5       13
#>               6       hamming    pam       0.26                  2.4       13
#>  max_size size_ratio eligible  best fitted
#>       115        4.3     TRUE  TRUE  FALSE
#>        97        4.4     TRUE FALSE   TRUE
#>        73        3.5     TRUE FALSE  FALSE
#>        64        4.9     TRUE FALSE  FALSE
#>        52        4.0     TRUE FALSE  FALSE
```

## Name groups after inspecting them

[`set_labels()`](https://sonsoles.me/vasstra/reference/set_labels.md)
renames fitted states or trajectories in place (nothing is refitted, no
value changes), and the new names flow through every table, sequence,
and plot. Rename everything with a full vector, or only some groups by
name.

``` r

fit <- set_labels(
  fit,
  trajectories = c("Mostly average", "Mostly active", "Unsettled")
)
summary(fit)
#>       trajectory  n proportion mean_within_distance n_observed unique_states
#> 1 Mostly average 97       0.68                  2.6          8           1.8
#> 2  Mostly active 22       0.15                  3.5          8           2.1
#> 3      Unsettled 23       0.16                  4.2          8           2.5
#>   transitions entropy complexity volatility integrative_potential
#> 1         2.0    0.37       0.32       0.45                   NaN
#> 2         3.2    0.61       0.52       0.59                   NaN
#> 3         3.2    0.71       0.56       0.65                   NaN
#>   negative_exposure
#> 1               NaN
#> 2               NaN
#> 3               NaN
```

Names are worth choosing from the fit rather than assumed. The first two
groups are named for the state they mostly sit in, but the third is not
a level: it spreads across all three states and carries the highest
entropy, the most states visited and the highest volatility of the
three, so it is named for being unsettled.

The two exposure indices are `NaN` here because this fit declared no
`positive_states` or `negative_states`; naming them in
[`vasstra()`](https://sonsoles.me/vasstra/reference/vasstra.md) fills
both.

## State plots

The fit keeps each step’s object, so plotting `fit$states` draws the
state views: profile, bar, heatmap, size and per-variable plots, plus a
combined overview, none of which needs a plotting dependency.

``` r

plot(fit$states, type = "all")
```

![](get-started_files/figure-html/state-plots-1.png)

``` r

plot(fit$states, type = "profile")
```

![](get-started_files/figure-html/state-profile-1.png)

## Sequence and trajectory plots

Sequence index, distribution, and heatmap plots are rendered by
Nestimate; flow and transition views use cograph:

``` r

plot(fit$trajectories, type = "index")
```

![](get-started_files/figure-html/sequence-plot-1.png)

``` r

plot(fit$trajectories, type = "distribution")
```

![](get-started_files/figure-html/sequence-plot-2.png)

## Compare candidates in full detail

When automation should be replaced by an explicit comparison,
[`state_choices()`](https://sonsoles.me/vasstra/reference/state_choices.md)
and
[`trajectory_choices()`](https://sonsoles.me/vasstra/reference/trajectory_choices.md)
fit a grid across methods and counts and return one tidy row per
candidate. Nothing is selected silently; pass the inspected
`candidate_id` to fit.

``` r

state_options <- state_choices(
  engagement,
  n_states = 2:4,
  method = c("kmeans", "pam", "ward.D2")
)
state_options
#> VaSSTra state choices
#>   9 candidates | 9 successful | 3 recommended
#>  candidate_id n_states  method lpa_model recommendation_criterion silhouette
#>             1        2  kmeans      <NA>               silhouette       0.35
#>             4        2     pam      <NA>               silhouette       0.35
#>             7        2 ward.D2      <NA>               silhouette       0.33
#>  bic min_size eligible
#>   NA      519     TRUE
#>   NA      543     TRUE
#>   NA      483     TRUE
plot(state_options, metric = "silhouette")
```

![](get-started_files/figure-html/state-choices-1.png)

``` r

chosen_states <- fit_state_choice(
  state_options,
  n_states = 3,
  method = "kmeans"
)
```

`fit_state_choice(state_options)` with no selection fits the recommended
candidate; `candidate_id` remains available for exact row selection.

Average silhouette is the common diagnostic across all methods; larger
values indicate better-separated groups. Recommendations identify the
best eligible candidate separately for each method rather than declaring
one algorithm universally best. Model-engine candidates (LPA and the
other latents engines) are recommended by BIC, with AIC, silhouette, or
the negated ICL (larger is better) available through `lpa_criterion`.

``` r

trajectory_options <- trajectory_choices(
  sequences(chosen_states),
  n_trajectories = 2:4,
  dissimilarity = c("hamming", "lcs"),
  method = c("pam", "ward.D2")
)
trajectory_options
#> VaSSTra trajectory choices (Nestimate)
#>   12 candidates | 4 recommended distance-method solutions
#>  candidate_id n_trajectories dissimilarity  method silhouette min_size eligible
#>             2              3       hamming     pam       0.44       35     TRUE
#>             5              3           lcs     pam       0.53       27     TRUE
#>             8              3       hamming ward.D2       0.39       33     TRUE
#>            11              3           lcs ward.D2       0.47       40     TRUE
plot(trajectory_options, metric = "silhouette")
```

![](get-started_files/figure-html/trajectory-choices-1.png)

Recommendations are made within each distance-method pair because mean
within-trajectory distances are only comparable within one
dissimilarity.

## Where to go next

[`vasstra()`](https://sonsoles.me/vasstra/reference/vasstra.md) is a
thin wrapper over four exported steps,
[`states()`](https://sonsoles.me/vasstra/reference/states.md),
[`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md),
[`trajectories()`](https://sonsoles.me/vasstra/reference/trajectories.md)
and [`describe()`](https://sonsoles.me/vasstra/reference/describe.md),
and each one runs on its own with these same defaults. Run them
explicitly when you want the intermediate objects, when you want to swap
a method between stages, or when the states already exist and the
analysis should start at
[`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md):
[`vignette("explicit-steps")`](https://sonsoles.me/vasstra/articles/explicit-steps.md)
works through all four. A model fitted with latents can be passed as
`engine`; see the [Engines
article](https://sonsoles.me/vasstra/articles/engines.html).

States default to latent profiles fitted with the `latents` package,
under whichever covariance structure fits best, and `latents` supplies
the other mixture-model engines too (see the [Engines
article](https://sonsoles.me/vasstra/articles/engines.html)). Base R
supplies k-means and hierarchical clustering, `cluster` supplies PAM,
CLARA, FANNY and DIANA, and `Nestimate` supplies the sequence distances,
the trajectory clustering and the sequence plots. No `TraMineR`
dependency is required. The [Clustering algorithms
article](https://sonsoles.me/vasstra/articles/clustering-algorithms.html)
lists every state and trajectory method.
