# Report the Pipeline a Fit Followed

Prints the whole analysis as it ran: the data and the roles it used,
each of the four steps with the options that applied, and every
automated decision with the basis for it, so a fit can be described
without reading its settings back by hand.

## Usage

``` r
report_methods(x)
```

## Arguments

- x:

  A `vasstra` fit, or any step object: the result of
  [`states()`](https://sonsoles.me/vasstra/reference/states.md),
  [`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md),
  [`trajectories()`](https://sonsoles.me/vasstra/reference/trajectories.md)
  or [`describe()`](https://sonsoles.me/vasstra/reference/describe.md).
  A step object reports the steps that have run and says which are still
  to come, and reaches back through its source, so a description reports
  the whole chain.

## Value

An object of class `vasstra_methods`, which prints the report and
carries the same decisions as a data frame in `$decisions`, one row per
setting.

## Details

Each setting is marked by where its value came from: `argument` when the
call named it, `labels` when labels fixed a count, `selected` when the
package compared candidates (the criterion and its value are reported),
`model` when a two-level engine estimated it, and `default` otherwise.

## See also

[`evaluate()`](https://sonsoles.me/vasstra/reference/evaluate.md) for
the comparison behind a selected count, and
[`fit_indices()`](https://sonsoles.me/vasstra/reference/fit_indices.md)
for the fit statistics themselves.

## Examples

``` r
data("engagement", package = "VaSSTra")
fit <- vasstra(engagement, n_states = 3, n_trajectories = 3,
               lpa_model = "EEI", n_start = 5L)
report_methods(fit)
#> VaSSTra pipeline
#> 
#>   Data          142 subjects, 8 time points, 8 indicators
#>   Roles         id = user_id, time = sequence_position
#> 
#>   Step 1  variables to states
#>     engine         lpa                    (the default)
#>     lpa_model      EEI                    (set by the call)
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
