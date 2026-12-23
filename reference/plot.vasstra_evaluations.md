# Plot the Evaluations of a Complete Fit

Draws one row of evaluation panels per clustering step: the state
clustering on top and the trajectory clustering below. A step estimated
by a mixture-model engine also carries latents' own evaluation:
`type = "enumeration"` or `"diagnostics"` draws it for each such step
(see
[`plot.vasstra_model_evaluation()`](https://sonsoles.me/vasstra/reference/plot.vasstra_model_evaluation.md)).

## Usage

``` r
# S3 method for class 'vasstra_evaluations'
plot(x, colors = NULL, type = c("panels", "enumeration", "diagnostics"), ...)
```

## Arguments

- x:

  A `vasstra_evaluations` object from
  [`evaluate()`](https://sonsoles.me/vasstra/reference/evaluate.md) on a
  complete `vasstra` fit.

- colors:

  Optional colors recycled within each evaluation row. By default the
  state row reuses the palette pinned on the fit (`state_colors`), so it
  matches every other state plot, while the trajectory row keeps a
  distinct palette so the two groupings are not read as corresponding.

- type:

  `"panels"` (default) for the evaluation panels of every step, or
  `"enumeration"` / `"diagnostics"` for latents' plots of the steps a
  mixture-model engine estimated.

- ...:

  Additional graphical arguments passed to the panel functions.

## Value

The evaluated candidate and cluster tables, invisibly; for latents'
plots, the plot of each model step, visibly (one plot, or a list named
by step).

## Examples

``` r
# `evaluate()` refits every compared count, so a small example keeps this
# quick; it reads the same on a real cohort.
set.seed(1)
data <- expand.grid(student = 1:14, course = 1:4)
level <- rep(c(2, 9, 16), length.out = nrow(data))
data$views <- level + rnorm(nrow(data), sd = 0.4)
data$duration <- level * 3 + rnorm(nrow(data), sd = 0.4)
fit <- vasstra(data, n_states = 3, n_trajectories = 3,
               lpa_model = "EEI", n_start = 5L)
#> Detected id = "student", time = "course", variables = 2 numeric indicators.
plot(evaluate(fit, n_states = 2:3, n_trajectories = 2:3))
```
