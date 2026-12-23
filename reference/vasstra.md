# Run the Complete VaSSTra Workflow

A one-call wrapper around
[`states()`](https://sonsoles.me/vasstra/reference/states.md),
[`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md),
[`trajectories()`](https://sonsoles.me/vasstra/reference/trajectories.md),
and [`describe()`](https://sonsoles.me/vasstra/reference/describe.md).
Every argument has a working default, so `vasstra(data)` runs a complete
analysis: subject, time, and indicator roles come from explicit
arguments, attached role metadata, or common column names, and the
numbers of states and trajectories are selected automatically unless
given. Every automated decision is reported with a message and recorded
in the fit.

## Usage

``` r
vasstra(
  data,
  id = NULL,
  time = NULL,
  variables = NULL,
  state = NULL,
  n_states = "auto",
  n_trajectories = "auto",
  state_labels = NULL,
  state_order = NULL,
  state_colors = NULL,
  trajectory_labels = NULL,
  state_name = "state",
  standardize = NULL,
  indicator_missing = NULL,
  sequence_missing = c("error", "explicit", "keep"),
  missing_label = "Missing",
  time_levels = NULL,
  dissimilarity = c("hamming", "osa", "lv", "dl", "lcs", "qgram", "cosine", "jaccard",
    "jw"),
  cluster_method = c("pam", "ward.D2", "ward.D", "complete", "average", "single",
    "mcquitty", "median", "centroid"),
  backend = c("Nestimate", "base"),
  positive_states = NULL,
  negative_states = NULL,
  omega = 1,
  n_start = 25L,
  seed = 123L,
  engine = NULL,
  lpa_model = "auto",
  state_method = NULL
)
```

## Arguments

- data:

  A longitudinal data frame.

- id:

  Subject identifier column. May be omitted when the data carry VaSSTra
  role metadata or use a common identifier name.

- time:

  Time or ordering column. May be omitted when the data carry VaSSTra
  role metadata or use a common time name.

- variables:

  State indicators. Use either `variables` or `state`, but not both.
  When both are omitted, the numeric non-role columns are used (columns
  ending in `_z` are preferred when present).

- state:

  Existing state column. Use either `state` or `variables`.

- n_states:

  Number of states when `variables` is supplied: one number, a candidate
  vector such as `2:4` to compare and fit the recommended count, or
  `"auto"` (default). Supplied `state_labels` determine the count under
  `"auto"`.

- n_trajectories:

  Number of trajectory groups: one number, a candidate vector to
  compare, or `"auto"` (default). Supplied `trajectory_labels` determine
  the count under `"auto"`. A two-level engine estimates this count
  together with the states.

- state_labels:

  Optional labels ordered from low to high profile.

- state_order:

  Optional character vector giving the order the states should appear in
  every plot (stacking, legends, transition nodes, flow nodes). It must
  list exactly the same states as `state_labels` (or the observed
  states, for precomputed input), rearranged. When supplied, the state
  column becomes a factor in this order. Useful when the cluster
  discovery order does not match the order that reads best.

- state_colors:

  Optional state palette stored on the fit and reused by every plot
  without repeating `colors`. Either a named vector
  (`c(Low = "grey", High = "red", ...)`, matched by state name and
  robust to `state_order` and renaming) or one colour per state in state
  order. An explicit `colors` argument to a plot still overrides it.

- trajectory_labels:

  Optional labels for stable trajectory groups.

- state_name:

  Output column name when states are estimated.

- standardize:

  State-indicator standardization: `"time"` (within each time point),
  `"subject"` (within each subject, relative to their own baseline),
  `"global"`, or `"none"`. Analysis-ready package data may provide its
  own default.

- indicator_missing:

  Indicator missingness policy passed to step 1: `"error"`, `"median"`,
  or `"fiml"` for the model engines. Analysis-ready package data may
  provide its own default.

- sequence_missing:

  Structural sequence-gap policy passed to step 2.

- missing_label:

  Explicit missing-state label.

- time_levels:

  Explicit chronological values when needed.

- dissimilarity:

  Sequence distance passed to
  [`trajectories()`](https://sonsoles.me/vasstra/reference/trajectories.md).

- cluster_method:

  Trajectory clustering method. With a two-level engine it defaults to
  `"model"`, the model's own trajectory classes.

- backend:

  Clustering backend: `"Nestimate"` (default) or `"base"`.

- positive_states:

  Optional states considered positive.

- negative_states:

  Optional states considered negative.

- omega:

  Later-time weighting exponent for step 4.

- n_start:

  Number of random starts of k-means or of a model engine.

- seed:

  Reproducible base seed.

- engine:

  The state engine passed to
  [`states()`](https://sonsoles.me/vasstra/reference/states.md): `"lpa"`
  (default), `"lca"`, `"multilpa"`, `"multilca"`, `"lta"`, a clustering
  method, or a fitted latents model.

- lpa_model:

  Covariance structure of the numeric indicators for the model engines,
  as one or more of mclust's fourteen codes. The default `"auto"`
  compares all fourteen and keeps the best-fitting one; see
  [`states()`](https://sonsoles.me/vasstra/reference/states.md).

- state_method:

  Superseded by `engine`; still accepted.

## Value

A `vasstra` object containing all four fitted step objects.

## Details

The `engine` decides how states, and possibly trajectories, are
estimated. With `"lpa"` (default), `"lca"` or a clustering engine, step
1 estimates states and step 3 clusters the state sequences. With a
two-level engine (`"multilpa"`, `"multilca"`, `"lta"`), one latents
model estimates the states and the trajectory classes together, and step
3 uses its classes unless `dissimilarity` or `cluster_method` is given.
A fitted latents model passed as `engine` supplies its states (and, for
a two-level model, its trajectory classes) as estimated. See
[`states()`](https://sonsoles.me/vasstra/reference/states.md) for the
engines.

## Examples

``` r
set.seed(1)
data <- expand.grid(student = 1:15, course = 1:4)
latent <- ceiling(data$student / 5)
data$views <- latent * 5 + rnorm(nrow(data), sd = 0.4)
data$duration <- latent * 10 + rnorm(nrow(data), sd = 0.4)

# Roles are detected and both counts are selected, here from two
# candidates each. The covariance structure is named only to keep the
# example quick; left out, it is searched for as well.
fit <- vasstra(data, n_states = 2:3, n_trajectories = 2:3,
               lpa_model = "EEI", n_start = 5L)
#> Detected id = "student", time = "course", variables = 2 numeric indicators.
#> Selected n_states = 3 (lpa, bic = -184.086); see `diagnostics$selection`.
#> Selected n_trajectories = 3 (hamming + pam, silhouette = 1.000); see `diagnostics$selection`.
fit
#> VaSSTra Analysis
#>   15 subjects | 4 times | 3 states | 3 trajectories
#>   hamming + pam | silhouette 1.000
#>   report_methods() for the pipeline and every decision behind it

# Labels imply the state count; other choices named explicitly.
fit <- vasstra(
  data,
  state_labels = c("Low", "Average", "High"),
  n_trajectories = 2:3,
  lpa_model = "EEI",
  n_start = 5L,
  positive_states = "High",
  negative_states = "Low"
)
#> Detected id = "student", time = "course", variables = 2 numeric indicators.
#> Using n_states = 3 to match the supplied labels.
#> Selected n_trajectories = 3 (hamming + pam, silhouette = 1.000); see `diagnostics$selection`.
fit
#> VaSSTra Analysis
#>   15 subjects | 4 times | 3 states | 3 trajectories
#>   hamming + pam | silhouette 1.000
#>   report_methods() for the pipeline and every decision behind it
```
