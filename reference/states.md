# Step 1: Turn Variables into States

Estimates a state for every subject-time observation with the chosen
`engine`. The default engine is latent profile analysis (`"lpa"`),
fitted with the latents package. The other model engines are latent
class analysis for categorical indicators (`"lca"`) and the two-level
models `"multilpa"`, `"multilca"` and `"lta"`, which also estimate
classes of subjects: those classes are the trajectories, and
[`trajectories()`](https://sonsoles.me/vasstra/reference/trajectories.md)
takes them from the model. Reproducible k-means, PAM, and hierarchical
clustering remain available as engines. States are ordered by their
average indicator level, then optionally given user-supplied labels.

## Usage

``` r
states(
  data,
  id = NULL,
  time = NULL,
  variables = NULL,
  n_states = "auto",
  labels = NULL,
  state_order = NULL,
  state_colors = NULL,
  state = "state",
  standardize = NULL,
  missing = NULL,
  time_levels = NULL,
  n_start = 25L,
  seed = 123L,
  engine = NULL,
  lpa_model = "auto",
  n_trajectories = "auto",
  method = NULL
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

  Character vector naming the state indicators: numeric for the
  clustering engines, numeric or categorical for the model engines. May
  be omitted when the data carry VaSSTra role metadata.

- n_states:

  Number of states to estimate. One number fits exactly that count,
  several numbers (for example `2:4`) compare those candidates with
  [`state_choices()`](https://sonsoles.me/vasstra/reference/state_choices.md)
  and fit the recommended count, and `"auto"` (default) compares 2
  through 6 — or simply matches `labels` when labels are supplied.
  Automatic comparison never selects a solution whose smallest state
  holds under 5 percent of the observations. Compared candidates are
  kept in `diagnostics$selection` and every automated choice is reported
  with a message.

- labels:

  Optional unique labels, ordered from the lowest to the highest average
  standardized profile.

- state_order:

  Optional character vector giving the order the states should appear in
  every plot. It must list the same labels rearranged; the state column
  is stored as a factor in this order. Defaults to the profile
  (discovery) order.

- state_colors:

  Optional state palette stored on the result and reused by every plot.
  A named vector (matched by state) or one colour per state in state
  order.

- state:

  Name of the state column created in the returned data.

- standardize:

  How to z-score the numeric indicators before estimation: `"time"`
  (default for ordinary data) standardizes within each time point,
  `"subject"` within each subject (removing every person's own mean and
  scale, so states reflect deviations from their baseline), `"global"`
  across the whole sample, and `"none"` leaves the raw values.
  Analysis-ready package data may provide its own default through
  metadata.

- missing:

  One of `"error"` (default for ordinary data), `"median"`, or, for the
  model engines, `"fiml"`. Median imputation is performed within time
  point, with the global variable median as a fallback for an entirely
  missing time point. `"fiml"` leaves the values missing and lets the
  model use whatever each observation has. Analysis-ready package data
  may provide its own default through metadata.

- time_levels:

  Explicit chronological time values. Required for character or
  unordered-factor time columns.

- n_start:

  Number of random starts: of k-means, or of the EM algorithm of a model
  engine.

- seed:

  Reproducible random seed.

- engine:

  The state engine: `"lpa"` (default), `"lca"`, `"multilpa"`,
  `"multilca"`, `"lta"`; a partitioning method — `"kmeans"`, `"pam"`,
  `"clara"` (a sampling-based PAM that scales to many observations), or
  `"fanny"` (fuzzy clustering, hardened to its nearest partition); or a
  hierarchical method — `"diana"` (divisive) and the agglomerative
  linkages `"ward.D2"`, `"ward.D"`, `"complete"`, `"average"`,
  `"single"`, `"mcquitty"`, `"median"`, `"centroid"`. Or a fitted
  latents model, whose states are used as estimated. See *Engines*. The
  clustering engines are compared by average silhouette, the model
  engines by BIC.

- lpa_model:

  Covariance structure of the numeric indicators for the model engines,
  as one or more of mclust's fourteen codes. The default `"auto"`
  compares all fourteen and keeps the structure that fits best by the
  same criterion the state count is chosen with, so the indicators may
  come out correlated within a state rather than independent. The
  structures are ranked from a reduced number of starts and the selected
  candidate is then refitted with `n_start`, which costs about 1.6 times
  a single-structure selection on the bundled data; name one code, such
  as the former default `"EEI"` (tidyLPA model 1, equal variances and
  zero covariances), to skip the search, or several to search only
  those. Ignored where no covariance structure is estimated, and the
  two-level engines keep `"EEI"` because they already sweep two count
  dimensions.

- n_trajectories:

  Number of trajectory classes, for the two-level engines only, which
  estimate them together with the states. Takes the same values as
  `n_states`; `"auto"` compares 2 through 6 jointly with the state
  counts.

- method:

  Superseded by `engine`; still accepted.

## Value

A `vasstra_states` object. Its `data` element is the original data with
a factor state column; `profiles` is a tidy state-by-indicator table
(with a `category` column, and category shares as `mean`, when some
indicators are categorical).

## Details

A fitted latents model can be passed as `engine`. Its states are used as
estimated: nothing is refitted or standardized, and `data` must be the
data the model was fitted to, row for row.

## Engines

- `"lpa"`:

  Latent profile analysis
  ([`latents::lpa()`](https://pak.dynasite.org/latents/reference/lpa.html)):
  a Gaussian mixture over the numeric indicators, with the covariance
  structure `lpa_model`. Non-numeric indicators enter as categorical
  ones.

- `"lca"`:

  Latent class analysis
  ([`latents::lca()`](https://pak.dynasite.org/latents/reference/lca.html)):
  every indicator is categorical.

- `"multilpa"`, `"multilca"`:

  The two-level models
  ([`latents::multilpa()`](https://pak.dynasite.org/latents/reference/multilpa.html),
  [`latents::multilca()`](https://pak.dynasite.org/latents/reference/multilca.html)):
  states are profiles of observations, and each subject belongs to a
  class with its own mix of states. A trajectory is then the share of
  time a subject spends in each state.

- `"lta"`:

  Latent transition analysis
  ([`latents::lta()`](https://pak.dynasite.org/latents/reference/lta.html))
  with classes of subjects: each class has its own transitions between
  states, so a trajectory is how a subject moves between them.

- `"kmeans"`, `"pam"`, `"clara"`, `"fanny"`, `"diana"`, `"ward.D2"`,
  ...:

  Hard clustering of the standardized indicators.

The model engines keep each observation's posterior probabilities, read
with `as.data.frame(x, what = "posteriors")`, and report the model's
classification diagnostics and information criteria.

## Examples

``` r
set.seed(1)
data <- expand.grid(student = 1:12, course = 1:3)
level <- rep(c(2, 8, 16), length.out = nrow(data))
data$views <- level + rnorm(nrow(data), sd = 0.4)
data$duration <- level * 3 + rnorm(nrow(data), sd = 0.4)
states <- states(
  data,
  id = "student",
  time = "course",
  variables = c("views", "duration"),
  labels = c("Low", "Average", "High")
)
#> Using n_states = 3 to match the supplied labels.
#> Selected lpa_model = "EEI" (lpa, bic = -167.994).
states
#> VaSSTra Step 1: Variables -> States
#>   36 rows | 12 subjects | 3 times | 3 states | lpa
#>   Log likelihood 101.915 | BIC -167.994 | relative entropy 1.000
#>   State sizes: Low=12, Average=12, High=12
```
