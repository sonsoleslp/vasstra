# Plot Trajectory-Clustering Choices

Draws a compact Nestimate model-selection plot from
[`trajectory_choices()`](https://sonsoles.me/vasstra/reference/trajectory_choices.md).
Each line is one distance-method combination. A ring marks the optimal
eligible value of the plotted metric within each group; hollow points
mark candidates that fail the requested size constraints.

## Usage

``` r
# S3 method for class 'vasstra_trajectory_choices'
plot(
  x,
  metric = c("silhouette", "mean_within_distance", "min_size", "size_ratio"),
  colors = NULL,
  main = NULL,
  groups = NULL,
  show_legend = TRUE,
  ...
)
```

## Arguments

- x:

  A `vasstra_trajectory_choices` object.

- metric:

  One of `"silhouette"`, `"mean_within_distance"`, `"min_size"`, or
  `"size_ratio"`.

- colors:

  Optional colors, one per displayed distance-method pair.

- main:

  Optional plot title.

- groups:

  Optional character vector of distance-method labels to display, such
  as `"lcs + ward.D2"`.

- show_legend:

  Show the group and marker legends.

- ...:

  Additional arguments passed to
  [`graphics::plot()`](https://rdrr.io/r/graphics/plot.default.html).

## Value

The tidy candidate data used in the plot, invisibly.

## Examples

``` r
# Each candidate count is a separate clustering, so a small panel keeps
# this quick; it reads the same on a real cohort.
set.seed(1)
data <- expand.grid(student = 1:14, course = 1:4)
level <- rep(c(2, 9, 16), length.out = nrow(data))
data$views <- level + rnorm(nrow(data), sd = 0.4)
data$duration <- level * 3 + rnorm(nrow(data), sd = 0.4)
sequences <- sequences(states(data, n_states = 3,
                               lpa_model = "EEI", n_start = 5L))
#> Detected id = "student", time = "course", variables = 2 numeric indicators.
options <- trajectory_choices(sequences, n_trajectories = 2:3)
plot(options)
```
