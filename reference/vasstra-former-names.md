# Former Names of the Steps

The four steps were called `step1_states()`, `step2_sequences()`,
`step3_trajectories()` and `step4_describe()` before VaSSTra 0.5.0. The
old names call
[`states()`](https://sonsoles.me/vasstra/reference/states.md),
[`sequences()`](https://sonsoles.me/vasstra/reference/sequences.md),
[`trajectories()`](https://sonsoles.me/vasstra/reference/trajectories.md)
and [`describe()`](https://sonsoles.me/vasstra/reference/describe.md)
unchanged, so existing code keeps working; they will be removed in the
next release.

## Usage

``` r
step1_states(...)

step2_sequences(...)

step3_trajectories(...)

step4_describe(...)
```

## Arguments

- ...:

  Arguments passed to the renamed function.

## Value

What the renamed function returns.

## Examples

``` r
set.seed(1)
data <- expand.grid(student = 1:12, course = 1:3)
data$views <- rep(c(2, 8, 16), length.out = nrow(data)) + rnorm(36, sd = 0.4)
data$duration <- data$views * 3 + rnorm(36, sd = 0.4)
step1_states(data, "student", "course", c("views", "duration"),
             n_states = 3, engine = "kmeans")
#> VaSSTra Step 1: Variables -> States
#>   36 rows | 12 subjects | 3 times | 3 states | kmeans
#>   Average silhouette: 0.932
#>   State sizes: State 1=12, State 2=12, State 3=12
```
