# Compare Choices for the Number and Method of States

Fits a tidy grid of state solutions. No solution is silently selected.
Hard-clustering recommendations maximize silhouette within each method;
model-engine recommendations use the explicit `lpa_criterion`, subject
to the requested size constraints. Use
[`fit_state_choice()`](https://sonsoles.me/vasstra/reference/fit_state_choice.md)
with a `candidate_id` after inspecting the table.

## Usage

``` r
state_choices(
  data,
  id = NULL,
  time = NULL,
  variables = NULL,
  n_states = 2:6,
  n_trajectories = NULL,
  method = c("lpa", "kmeans", "pam", "ward.D2"),
  lpa_model = "EEI",
  lpa_criterion = c("bic", "aic", "silhouette", "icl_native"),
  standardize = NULL,
  missing = NULL,
  time_levels = NULL,
  n_start = 25L,
  seed = 123L,
  minimum_size = 2L,
  minimum_proportion = 0,
  maximum_size_ratio = Inf
)
```

## Arguments

- data:

  A data frame with one row per subject and time point.

- id:

  Name of the subject identifier column. May be omitted when the data
  carry VaSSTra role metadata.

- time:

  Name of the time or ordering column. May be omitted when the data
  carry VaSSTra role metadata.

- variables:

  Character vector naming numeric state indicators. May be omitted when
  the data carry VaSSTra role metadata.

- n_states:

  Whole-number candidate state counts.

- n_trajectories:

  Whole-number candidate trajectory counts for the two-level engines
  (`"multilpa"`, `"multilca"`, `"lta"`), which are compared over every
  combination of states and trajectories. `NULL` (default) compares 2
  through 6.

- method:

  State engines to compare. See the `engine` argument of
  [`states()`](https://sonsoles.me/vasstra/reference/states.md).

- lpa_model:

  Optional covariance structures of the numeric indicators, as mclust
  codes, evaluated for the model engines. `"EEI"` corresponds to tidyLPA
  model 1, and `"auto"` compares all fourteen, as the automatic
  selection in
  [`states()`](https://sonsoles.me/vasstra/reference/states.md) does.

- lpa_criterion:

  Criterion used only to mark recommendations among the model engines:
  conventional `"bic"` (default) or `"aic"` (smaller is better),
  `"silhouette"` (larger is better), or `"icl_native"` (larger is
  better, the negated ICL as mclust reports it).

- standardize, missing, time_levels, n_start, seed:

  Passed to
  [`states()`](https://sonsoles.me/vasstra/reference/states.md).

- minimum_size:

  Minimum acceptable number of observations in every state.

- minimum_proportion:

  Minimum acceptable proportion in every state.

- maximum_size_ratio:

  Maximum acceptable largest-to-smallest state-size ratio.

## Value

A `vasstra_state_choices` object.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) returns
one tidy row per candidate; `$recommendations` contains one transparent
recommendation per method and LPA model. A candidate's warnings, such as
a model that did not converge, are recorded in its `warnings` column
rather than printed once per candidate.

## Examples

``` r
data <- expand.grid(student = 1:12, course = 1:3)
group <- rep(rep(1:3, each = 4), times = 3)
data$views <- group * 5 + data$course * 0.01
data$duration <- group * 10 - data$course * 0.01
choices <- state_choices(
  data,
  id = "student",
  time = "course",
  variables = c("views", "duration"),
  n_states = 2:4,
  method = c("kmeans", "pam")
)
choices
#> VaSSTra state choices
#>   6 candidates | 6 successful | 2 recommended
#>  candidate_id n_states method lpa_model recommendation_criterion silhouette bic
#>             2        3 kmeans      <NA>               silhouette          1  NA
#>             5        3    pam      <NA>               silhouette          1  NA
#>  min_size eligible
#>        12     TRUE
#>        12     TRUE
states <- fit_state_choice(
  choices,
  candidate_id = choices$recommendations$candidate_id[[1L]]
)
```
