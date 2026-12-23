# State Transition Table

The transition counts behind the flow and network views, as a tidy data
frame. By default every consecutive move is aggregated over time (the
numbers
[`transition_plot()`](https://sonsoles.me/vasstra/reference/transition_plot.md)
draws); `by_time = TRUE` instead returns one block per consecutive time
pair, matching the alluvial
[`flow_plot()`](https://sonsoles.me/vasstra/reference/flow_plot.md).

## Usage

``` r
transition_table(x, ...)

# S3 method for class 'vasstra_sequences'
transition_table(x, by_time = FALSE, ...)

# S3 method for class 'vasstra_trajectories'
transition_table(x, by_time = FALSE, group = NULL, ...)

# S3 method for class 'vasstra'
transition_table(x, ...)
```

## Arguments

- x:

  A `vasstra_sequences`, `vasstra_trajectories`, or `vasstra` object.

- ...:

  Not used.

- by_time:

  Return per-time-step transitions (`TRUE`) or the time-aggregated table
  (`FALSE`, default).

- group:

  Optional trajectory label restricting the table to one trajectory's
  subjects.

## Value

A tidy data frame. Aggregated: `from`, `to`, `count`, and `probability`
(row-normalized within `from`). With `by_time = TRUE`, also `from_time`
and `to_time`, with `probability` normalized within each
`(from_time, from)`.

## See also

[`transition_plot()`](https://sonsoles.me/vasstra/reference/transition_plot.md)
and [`flow_plot()`](https://sonsoles.me/vasstra/reference/flow_plot.md)
to draw these movements,
[`transition_centrality()`](https://sonsoles.me/vasstra/reference/transition_centrality.md)
for network centralities.

## Examples

``` r
data("engagement", package = "VaSSTra")
fit <- vasstra(engagement, n_states = 3, n_trajectories = 3,
               lpa_model = "EEI", n_start = 5L)
transition_table(fit)
#>      from      to count probability
#> 1 State 1 State 1   148 0.654867257
#> 2 State 2 State 1    75 0.156250000
#> 3 State 3 State 1     1 0.003472222
#> 4 State 1 State 2    73 0.323008850
#> 5 State 2 State 2   333 0.693750000
#> 6 State 3 State 2    75 0.260416667
#> 7 State 1 State 3     5 0.022123894
#> 8 State 2 State 3    72 0.150000000
#> 9 State 3 State 3   212 0.736111111
transition_table(fit, by_time = TRUE)
#>    from_time to_time    from      to count probability
#> 1          1       2 State 1 State 1    18  0.52941176
#> 2          1       2 State 2 State 1    15  0.22058824
#> 3          1       2 State 3 State 1     0  0.00000000
#> 4          1       2 State 1 State 2    14  0.41176471
#> 5          1       2 State 2 State 2    42  0.61764706
#> 6          1       2 State 3 State 2     8  0.20000000
#> 7          1       2 State 1 State 3     2  0.05882353
#> 8          1       2 State 2 State 3    11  0.16176471
#> 9          1       2 State 3 State 3    32  0.80000000
#> 10         2       3 State 1 State 1    22  0.66666667
#> 11         2       3 State 2 State 1    12  0.18750000
#> 12         2       3 State 3 State 1     1  0.02222222
#> 13         2       3 State 1 State 2    11  0.33333333
#> 14         2       3 State 2 State 2    43  0.67187500
#> 15         2       3 State 3 State 2    13  0.28888889
#> 16         2       3 State 1 State 3     0  0.00000000
#> 17         2       3 State 2 State 3     9  0.14062500
#> 18         2       3 State 3 State 3    31  0.68888889
#> 19         3       4 State 1 State 1    21  0.60000000
#> 20         3       4 State 2 State 1     6  0.08955224
#> 21         3       4 State 3 State 1     0  0.00000000
#> 22         3       4 State 1 State 2    12  0.34285714
#> 23         3       4 State 2 State 2    53  0.79104478
#> 24         3       4 State 3 State 2    12  0.30000000
#> 25         3       4 State 1 State 3     2  0.05714286
#> 26         3       4 State 2 State 3     8  0.11940299
#> 27         3       4 State 3 State 3    28  0.70000000
#> 28         4       5 State 1 State 1    18  0.66666667
#> 29         4       5 State 2 State 1    12  0.15584416
#> 30         4       5 State 3 State 1     0  0.00000000
#> 31         4       5 State 1 State 2     9  0.33333333
#> 32         4       5 State 2 State 2    49  0.63636364
#> 33         4       5 State 3 State 2    12  0.31578947
#> 34         4       5 State 1 State 3     0  0.00000000
#> 35         4       5 State 2 State 3    16  0.20779221
#> 36         4       5 State 3 State 3    26  0.68421053
#> 37         5       6 State 1 State 1    21  0.70000000
#> 38         5       6 State 2 State 1    13  0.18571429
#> 39         5       6 State 3 State 1     0  0.00000000
#> 40         5       6 State 1 State 2     9  0.30000000
#> 41         5       6 State 2 State 2    47  0.67142857
#> 42         5       6 State 3 State 2    13  0.30952381
#> 43         5       6 State 1 State 3     0  0.00000000
#> 44         5       6 State 2 State 3    10  0.14285714
#> 45         5       6 State 3 State 3    29  0.69047619
#> 46         6       7 State 1 State 1    22  0.64705882
#> 47         6       7 State 2 State 1    11  0.15942029
#> 48         6       7 State 3 State 1     0  0.00000000
#> 49         6       7 State 1 State 2    12  0.35294118
#> 50         6       7 State 2 State 2    47  0.68115942
#> 51         6       7 State 3 State 2     6  0.15384615
#> 52         6       7 State 1 State 3     0  0.00000000
#> 53         6       7 State 2 State 3    11  0.15942029
#> 54         6       7 State 3 State 3    33  0.84615385
#> 55         7       8 State 1 State 1    26  0.78787879
#> 56         7       8 State 2 State 1     6  0.09230769
#> 57         7       8 State 3 State 1     0  0.00000000
#> 58         7       8 State 1 State 2     6  0.18181818
#> 59         7       8 State 2 State 2    52  0.80000000
#> 60         7       8 State 3 State 2    11  0.25000000
#> 61         7       8 State 1 State 3     1  0.03030303
#> 62         7       8 State 2 State 3     7  0.10769231
#> 63         7       8 State 3 State 3    33  0.75000000
```
