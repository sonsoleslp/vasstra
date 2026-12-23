# Plot the Evaluation of a Model Engine

A model engine's evaluation is drawn like any other: the selection
curve, per-group silhouette widths, and group sizes
([`plot.vasstra_evaluation()`](https://sonsoles.me/vasstra/reference/plot.vasstra_evaluation.md),
the default). It also carries latents' own evaluation, drawn by latents:
`type = "enumeration"` plots the information criteria across the
compared counts
([`latents::plot_enumeration()`](https://pak.dynasite.org/latents/reference/latents-plots.html),
or the criterion plot of a latent transition grid), and
`type = "diagnostics"` the fitted model's classification diagnostics
([`latents::diagnostics()`](https://pak.dynasite.org/latents/reference/diagnostics.html)).
The latents plots need the suggested ggplot2 package.

## Usage

``` r
# S3 method for class 'vasstra_model_evaluation'
plot(
  x,
  type = c("summary", "curve", "silhouette", "sizes", "enumeration", "diagnostics"),
  ...
)
```

## Arguments

- x:

  A `vasstra_model_evaluation` from
  [`evaluate()`](https://sonsoles.me/vasstra/reference/evaluate.md) on
  states or trajectories estimated by a model engine.

- type:

  One of the panels of
  [`plot.vasstra_evaluation()`](https://sonsoles.me/vasstra/reference/plot.vasstra_evaluation.md)
  (`"summary"`, the default, `"curve"`, `"silhouette"`, `"sizes"`), or
  `"enumeration"` or `"diagnostics"` for latents' plots.

- ...:

  Passed to the panel or latents plot.

## Value

For the panels, what
[`plot.vasstra_evaluation()`](https://sonsoles.me/vasstra/reference/plot.vasstra_evaluation.md)
returns. For latents' plots, the plot object visibly: a ggplot for
`"enumeration"`, a `latents_plots` list for `"diagnostics"`.

## Examples

``` r
# \donttest{
data("engagement", package = "VaSSTra")
states <- states(engagement, n_states = 3, lpa_model = "EEI",
                  n_start = 5L)
evaluation <- evaluate(states, n_states = 2:4)
plot(evaluation)

if (requireNamespace("ggplot2", quietly = TRUE)) {
  plot(evaluation, type = "enumeration")
  plot(evaluation, type = "diagnostics")
}




# }
```
