# The four explicit steps

[`vasstra()`](https://sonsoles.me/vasstra/reference/vasstra.md) runs the
whole workflow in one call, but that call is a thin wrapper over four
functions, one per stage of the method, and each is exported and runs on
its own:

1.  [`states()`](https://sonsoles.me/vasstra/reference/states.md) turns
    the **variables** into **states**.
2.  [`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md)
    arranges each subject’s states into a **sequence**.
3.  [`trajectories()`](https://sonsoles.me/vasstra/reference/trajectories.md)
    groups similar sequences into **trajectories**.
4.  [`describe()`](https://sonsoles.me/vasstra/reference/describe.md)
    turns the trajectories into a tidy description.

Run them explicitly when you want the intermediate objects, when you
want to inspect or swap a method between stages, or when you already
hold states from another tool and want to enter the pipeline partway.

The four were called
[`step1_states()`](https://sonsoles.me/vasstra/reference/vasstra-former-names.md),
[`step2_sequences()`](https://sonsoles.me/vasstra/reference/vasstra-former-names.md),
[`step3_trajectories()`](https://sonsoles.me/vasstra/reference/vasstra-former-names.md)
and
[`step4_describe()`](https://sonsoles.me/vasstra/reference/vasstra-former-names.md)
before VaSSTra 0.5.0. Those names still call the renamed functions
unchanged, so existing scripts keep working, but they will be removed in
the next release: see
[`?"vasstra-former-names"`](https://sonsoles.me/vasstra/reference/vasstra-former-names.md).

## The whole pipeline

Each step takes the previous step’s result as its first argument, so the
four chain directly. Every step also fills in the same automated
defaults [`vasstra()`](https://sonsoles.me/vasstra/reference/vasstra.md)
uses and reports each decision as it makes it:

``` r

state_fit        <- states(engagement,
                           labels = c("Disengaged", "Average", "Active"))
sequence_fit     <- sequences(state_fit)
trajectory_fit   <- trajectories(sequence_fit, n_trajectories = 3)
description      <- describe(trajectory_fit,
                             positive_states = "Active",
                             negative_states = "Disengaged")
```

Because the first argument is always the previous result, the native
pipe reads the same way:

``` r

description <- engagement |>
  states(labels = c("Disengaged", "Average", "Active")) |>
  sequences() |>
  trajectories(n_trajectories = 3) |>
  describe(positive_states = "Active", negative_states = "Disengaged")
```

The sections below run the same four steps one at a time, inspecting
each result.

## Step 1: states from variables

[`states()`](https://sonsoles.me/vasstra/reference/states.md) groups the
observations (one subject at one time point, described by several
indicators) into a small set of states. It detects the subject, time,
and indicator roles, standardizes the indicators, and selects the number
of states unless labels or a count fix it. Here three labels fix and
name three states.

``` r

state_fit <- states(engagement, labels = c("Disengaged", "Average", "Active"))
#> Using n_states = 3 to match the supplied labels.
#> Selected lpa_model = "VEE" (lpa, bic = 15819.430).
state_fit
#> VaSSTra Step 1: Variables -> States
#>   1136 rows | 142 subjects | 8 times | 3 states | lpa
#>   Log likelihood -7684.586 | BIC 15819.430 | relative entropy 0.601
#>   State sizes: Disengaged=85, Average=788, Active=263
```

The result supports the full range of state views (see the [Plot review
article](https://sonsoles.me/vasstra/articles/plot-review.html)), and
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) returns
the per-observation states:

``` r

plot(state_fit, type = "profile")
```

![](explicit-steps_files/figure-html/step1-plot-1.png)

``` r

head(as.data.frame(state_fit))
#>    user_id course_id sequence_position course_view_count forum_consume_count
#> 1 D2C5F64E  C6107FC4                 1               150                 251
#> 2 D2C5F64E  4C3F37F0                 2                98                  84
#> 3 D2C5F64E  E54A52A3                 3               254                 354
#> 4 D2C5F64E  AB7EC624                 4               332                 825
#> 5 D2C5F64E  B0E95213                 5               386                 960
#> 6 D2C5F64E  3DE2A32B                 6               261                1026
#>   forum_contribute_count lecture_view_count course_view_regularity
#> 1                     79                132                   0.42
#> 2                     17                108                   0.26
#> 3                     34                284                   0.29
#> 4                    185                256                   0.63
#> 5                    233                356                   0.74
#> 6                    208                154                   0.37
#>   session_count total_duration active_days course_view_count_z
#> 1           121          53330          12               -1.13
#> 2            53          14465           5               -2.03
#> 3           159          64324          12                0.52
#> 4           287         122821          19                1.88
#> 5           321         148792          23                2.78
#> 6           212         121008          15                0.60
#>   forum_consume_count_z forum_contribute_count_z lecture_view_count_z
#> 1                  -1.9                   -1.836                -1.07
#> 2                  -2.7                   -2.790                -1.51
#> 3                  -1.2                   -2.387                 1.35
#> 4                   1.3                   -0.049                 0.99
#> 5                   2.1                    1.109                 2.97
#> 6                   2.5                    0.528                -0.67
#>   course_view_regularity_z session_count_z total_duration_z active_days_z
#> 1                    -0.79           -1.30            -1.22         -1.09
#> 2                    -1.54           -2.26            -2.61         -2.42
#> 3                    -1.24           -0.47            -0.71         -0.82
#> 4                     1.58            1.89             1.71          0.78
#> 5                     1.53            2.51             2.87          1.49
#> 6                    -0.78            0.48             1.59         -0.21
#>        state
#> 1 Disengaged
#> 2 Disengaged
#> 3     Active
#> 4     Active
#> 5     Active
#> 6     Active
```

The states come from a latent profile model, the default `engine`, which
is why the print shows a log-likelihood, a BIC, and a relative entropy.
Its covariance structure is searched for too, which is the second
decision in the output above; naming one in `lpa_model` skips that
search. Another latents engine (`"lca"`, `"multilpa"`, `"multilca"`,
`"lta"`), a model you fitted yourself, or a hard-clustering engine such
as `engine = "kmeans"` can estimate the states instead; the [Engines
article](https://sonsoles.me/vasstra/articles/engines.html) covers the
choices and the diagnostics each one adds.

## Step 2: sequences from states

[`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md)
reshapes the per-observation states into one aligned sequence per
subject, the object every sequence and trajectory plot is built on.

``` r

sequence_fit <- sequences(state_fit)
plot(sequence_fit)
```

![](explicit-steps_files/figure-html/step2-1.png)

This is also the **entry point when states come from elsewhere**. Pass a
data frame whose rows carry a categorical state column (from latent
class analysis, a hand-coded scheme, or any other source); the state
column is detected automatically, or named with `state`:

``` r

sequence_fit <- sequences(
  my_data,
  id = "student", time = "week", state = "state"
)
```

## Step 3: trajectories from sequences

[`trajectories()`](https://sonsoles.me/vasstra/reference/trajectories.md)
measures how similar the sequences are (a `dissimilarity`) and groups
the resulting distances (a clustering `method`), selecting the number of
groups unless you fix it. The [Clustering algorithms
article](https://sonsoles.me/vasstra/articles/clustering-algorithms.html)
covers the choices; the chapter analysis uses LCS distance with Ward
linkage.

``` r

trajectory_fit <- trajectories(sequence_fit,
                               dissimilarity = "lcs", method = "ward.D2")
#> Selected n_trajectories = 3 (lcs + ward.D2, silhouette = 0.455); see `diagnostics$selection`.
plot(trajectory_fit, type = "index")
```

![](explicit-steps_files/figure-html/step3-1.png)

## Step 4: describe the trajectories

[`describe()`](https://sonsoles.me/vasstra/reference/describe.md)
summarises each trajectory. Declaring `positive_states` and
`negative_states` adds the time-weighted exposure indices (integrative
potential and negative exposure), which read as where a student is
heading rather than where they have been.
[`summary()`](https://rdrr.io/r/base/summary.html) returns one row per
trajectory:

``` r

description <- describe(trajectory_fit,
                        positive_states = "Active",
                        negative_states = "Disengaged")
summary(description)
#>     trajectory   n proportion mean_within_distance n_observed unique_states
#> 1 Trajectory 1  25       0.18                  5.2          8           2.2
#> 2 Trajectory 2 107       0.75                  3.9          8           1.9
#> 3 Trajectory 3  10       0.07                  4.8          8           2.2
#>   transitions entropy complexity volatility integrative_potential
#> 1         2.8    0.62       0.48       0.56                 0.633
#> 2         2.2    0.41       0.36       0.48                 0.154
#> 3         3.2    0.63       0.53       0.60                 0.019
#>   negative_exposure
#> 1             0.028
#> 2             0.036
#> 3             0.647
```

[`data.frame()`](https://rdrr.io/r/base/data.frame.html) returns the
per-subject indices for downstream modelling (trajectory membership,
state counts and transitions, entropy, complexity, volatility, and both
exposure indices):

``` r

head(data.frame(description))
#>    user_id   trajectory n_observed unique_states transitions entropy complexity
#> 1 D2C5F64E Trajectory 1          8             3           2    0.95       0.52
#> 2 D7E3D0DC Trajectory 2          8             2           2    0.34       0.31
#> 3 2926CF64 Trajectory 3          8             2           3    0.63       0.52
#> 4 985AFF35 Trajectory 2          8             3           6    0.89       0.87
#> 5 F89100C7 Trajectory 2          8             2           1    0.34       0.22
#> 6 AB944042 Trajectory 2          8             2           4    0.60       0.59
#>   volatility integrative_potential negative_exposure
#> 1       0.64                 0.500             0.083
#> 2       0.48                 0.083             0.000
#> 3       0.55                 0.000             0.611
#> 4       0.93                 0.472             0.056
#> 5       0.40                 0.222             0.000
#> 6       0.62                 0.000             0.417
```

## When to run the steps explicitly

- **Intermediate results**: inspect or plot a stage before moving on,
  for example comparing state counts or relabeling groups.
- **A method mid-pipeline**: change the state engine or the
  dissimilarity without redoing the rest by hand.
- **Entering partway**: start at
  [`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md)
  when the states already exist.
- **Transparency**: each decision is reported by the step that makes it.

For the one-call equivalent and the arguments shared across the steps,
see
[`vignette("get-started")`](https://sonsoles.me/vasstra/articles/get-started.md);
[`vasstra()`](https://sonsoles.me/vasstra/reference/vasstra.md) runs
exactly this pipeline.
