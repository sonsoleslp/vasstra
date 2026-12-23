# Tidy Fit Indices for a Fitted Clustering

Returns the fit statistics of the selected clustering as one tidy row,
or one row per compared candidate with `compare = TRUE`. Hard clustering
methods report their own objectives (total within-cluster sum of
squares, PAM objective), silhouette, and group sizes; columns that do
not apply to the fitted method are dropped.

## Usage

``` r
fit_indices(x, ...)

# S3 method for class 'vasstra_states'
fit_indices(x, compare = FALSE, n_states = NULL, ...)

# S3 method for class 'vasstra_trajectories'
fit_indices(x, compare = FALSE, n_trajectories = NULL, ...)

# S3 method for class 'vasstra'
fit_indices(x, step = c("states", "trajectories"), compare = FALSE, ...)
```

## Arguments

- x:

  A `vasstra_states`, `vasstra_trajectories`, or complete `vasstra`
  object.

- ...:

  Method-specific arguments.

- compare:

  Return one row per compared candidate instead of only the fitted
  solution.

- n_states:

  Candidate state counts used when `compare = TRUE`. Defaults to the
  stored automatic comparison when one exists, otherwise 2 through 6.

- n_trajectories:

  Candidate trajectory counts used when `compare = TRUE`. Defaults to
  the stored automatic comparison when one exists, otherwise 2 through
  6.

- step:

  Which clustering of a complete fit to summarize: `"states"` (default)
  or `"trajectories"`.

## Value

A `vasstra_fit_indices` data frame: one row for the fitted solution, or
one row per candidate when `compare = TRUE` (with `best` and `fitted`
markers for a clustering engine; latents' candidate table, unmarked, for
a model engine).

## Details

States from a model engine, and the trajectories of a two-level engine,
report latents' tables unchanged: the fitted model's information
criteria (`latents::get_results(fit, "information_criteria")`:
log-likelihood, AIC, KIC, and BIC, SABIC, CAIC, AWE, ICL and CLC with
the groups and the individuals as sample size), or with `compare = TRUE`
the candidate table of latents' enumeration of other counts.

## Examples

``` r
set.seed(1)
data <- expand.grid(student = 1:12, course = 1:3)
level <- rep(c(2, 8, 16), length.out = nrow(data))
data$views <- level + rnorm(nrow(data), sd = 0.4)
data$duration <- level * 3 + rnorm(nrow(data), sd = 0.4)
states <- states(data, n_states = 3, lpa_model = "EEI", n_start = 5L)
#> Detected id = "student", time = "course", variables = 2 numeric indicators.
fit_indices(states)
#> VaSSTra fit indices: states (lpa, from latents)
#>  log_likelihood n_parameters     aic     kic bic_groups bic_individual
#>          101.91           10 -183.83 -170.83    -167.99        -167.99
#>  sabic_groups sabic_individual caic_groups caic_individual awe_groups
#>       -199.23          -199.23     -157.99         -157.99    -102.16
#>  awe_individual icl_groups icl_individual clc_groups clc_individual
#>         -102.16    -167.99        -167.99    -203.83        -203.83
fit_indices(states, compare = TRUE, n_states = 2:3)
#> VaSSTra fit indices: states (lpa, from latents)
#>  candidate n_profiles n_group_classes model log_likelihood n_parameters     aic
#>  profiles2          2               1   EEI         -60.80            7  135.59
#>  profiles3          3               1   EEI         101.91           10 -183.83
#>      kic bic_groups bic_individual sabic_groups sabic_individual caic_groups
#>   145.59     146.68         146.68       124.81           124.81      153.68
#>  -170.83    -167.99        -167.99      -199.23          -199.23     -157.99
#>  caic_individual awe_groups awe_individual icl_groups icl_individual clc_groups
#>           153.68     192.78         192.78     146.69         146.69     121.61
#>          -157.99    -102.16        -102.16    -167.99        -167.99    -203.83
#>  clc_individual profile_entropy group_entropy avepp_min avepp_max avepp_mean
#>          121.61               1            NA         1         1          1
#>         -203.83               1            NA         1         1          1
#>  avepp_below group_avepp_min group_avepp_max group_avepp_mean group_avepp_below
#>            0              NA              NA               NA                NA
#>            0              NA              NA               NA                NA
#>  converged boundary min_standardized_eigenvalue min_gaussian_mass
#>       TRUE    FALSE                        0.18                12
#>       TRUE    FALSE                        0.00                12
#>  n_best_replicated warnings error
#>                  5           <NA>
#>                  5           <NA>
```
