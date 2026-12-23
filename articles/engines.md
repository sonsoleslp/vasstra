# Engines: Mixture Models for States and Trajectories

VaSSTra estimates states first and groups the state sequences second.
The `engine` decides how. A clustering engine (k-means, PAM,
hierarchical) assigns every observation to one state. A mixture-model
engine, fitted with the latents package, estimates how probable each
state is for every observation, so the uncertainty of a state is kept
rather than discarded. Two-level mixture models go one step further:
they estimate the states and the trajectory groups in one model.

| Engine | Indicators | Trajectories |
|----|----|----|
| `"lpa"` (default) | numeric, optionally with categorical ones | clustered from the state sequences |
| `"lca"` | categorical | clustered from the state sequences |
| `"multilpa"`, `"multilca"` | numeric / categorical | classes of subjects with their own mix of states |
| `"lta"` | numeric or categorical | classes of subjects with their own transitions |
| `"kmeans"`, `"pam"`, `"ward.D2"`, … | numeric | clustered from the state sequences |

``` r

library(VaSSTra)
data("engagement", package = "VaSSTra")
```

## Latent profiles as states

The default engine is latent profile analysis. Each state is a profile
with its own mean on every indicator, and the engagement data’s metadata
names the eight course-standardized indicators.

``` r

states <- states(engagement, n_states = 3, lpa_model = "EEI",
                 labels = c("Disengaged", "Average", "Active"))
states
#> VaSSTra Step 1: Variables -> States
#>   1136 rows | 142 subjects | 8 times | 3 states | lpa
#>   Log likelihood -9940.167 | BIC 20119.533 | relative entropy 0.894
#>   State sizes: Disengaged=258, Average=549, Active=329
```

Every observation keeps its probability of each state. `uncertainty` is
what the most probable state leaves unexplained:

``` r

head(as.data.frame(states, what = "posteriors"))
#>    user_id sequence_position      state  uncertainty  posterior_1  posterior_2
#> 1 D2C5F64E                 1 Disengaged 1.212157e-06 9.999988e-01 1.212157e-06
#> 2 D2C5F64E                 2 Disengaged 4.440892e-16 1.000000e+00 3.843028e-16
#> 3 D2C5F64E                 3    Average 3.966338e-01 3.966338e-01 6.033662e-01
#> 4 D2C5F64E                 4     Active 1.902056e-09 3.527578e-29 1.902056e-09
#> 5 D2C5F64E                 5     Active 2.220446e-16 1.109007e-43 1.508566e-16
#> 6 D2C5F64E                 6     Active 2.532288e-01 4.539145e-12 2.532288e-01
#>    posterior_3
#> 1 2.990798e-22
#> 2 1.318540e-40
#> 3 2.750171e-10
#> 4 1.000000e+00
#> 5 1.000000e+00
#> 6 7.467712e-01
```

## Missing values without imputation

The engagement data carry 24 missing values from three singleton
courses, which are filled with within-time medians by default for every
engine (the data’s metadata asks for it). A model engine can instead use
whatever each observation has (`missing = "fiml"`):

``` r

states(engagement, n_states = 3, missing = "fiml")
#> Selected lpa_model = "VEE" (lpa, bic = 15805.218).
#> VaSSTra Step 1: Variables -> States
#>   1136 rows | 142 subjects | 8 times | 3 states | lpa
#>   Log likelihood -7677.565 | BIC 15805.218 | relative entropy 0.601
#>   State sizes: State 1=86, State 2=803, State 3=247
```

## States and trajectories in one model

With `"multilpa"`, students belong to classes that differ in how often
they are in each state. Those classes are the trajectories, estimated
with the states, so step 3 takes them from the model instead of
clustering:

``` r

by_mix <- vasstra(
  engagement,
  engine = "multilpa",
  n_states = 3,
  n_trajectories = 3,
  state_labels = c("Disengaged", "Average", "Active"),
  trajectory_labels = c("Mostly active", "Mostly average", "Mostly disengaged"),
  n_start = 10L
)
by_mix
#> VaSSTra Analysis
#>   142 subjects | 8 times | 3 states | 3 trajectories
#>   multilpa model | trajectory relative entropy 0.913 | silhouette on hamming 0.541
#>   report_methods() for the pipeline and every decision behind it
as.data.frame(by_mix, unit = "trajectory")
#>          trajectory  n proportion mean_within_distance average_posterior
#> 1     Mostly active 48  0.3380282             2.304965         0.9714620
#> 2    Mostly average 62  0.4366197             2.516658         0.9448690
#> 3 Mostly disengaged 32  0.2253521             2.923387         0.9753217
#>   n_observed unique_states transitions   entropy complexity volatility
#> 1          8      1.729167    1.625000 0.3342820  0.2754669  0.4042659
#> 2          8      1.854839    1.693548 0.3742087  0.2942449  0.4301075
#> 3          8      1.843750    2.000000 0.4133724  0.3363015  0.4501488
#>   integrative_potential negative_exposure
#> 1                   NaN               NaN
#> 2                   NaN               NaN
#> 3                   NaN               NaN
```

The trajectories are named here rather than left as `Trajectory 1` to
`Trajectory 3`. These classes differ in how often their students are in
each state, so a level name fits: 83%, 82% and 77% of each class’s
observations fall in the state it is named after. Name them after
inspecting a fit, or rename afterwards with
[`set_labels()`](https://sonsoles.me/vasstra/reference/set_labels.md).
`average_posterior` is how surely the model places the students of each
trajectory. The silhouette is reported on the Hamming distance as a
yardstick that can be compared with the clustering methods.

With `"lta"`, the classes differ in how students move between states:
each class has its own transition probabilities. That changes what the
trajectory names should say. These classes are not levels of engagement,
so they are named for the movement that separates them, which the
`transitions` column above shows: *Movers* average 2.2 transitions per
student, against 1.4 and 1.3 for *Steady average* and *Steady extremes*.
Only 7% of the students in *Movers* never change state at all, against
36% and 42% in the other two. *Steady extremes* holds the students who
stay where they start at either end, 26 whose usual state is Disengaged
together with 12 whose sequence is Active throughout, which is why a
name like “mostly disengaged” would misread it.

Three classes are asked for here so that this model and `by_mix` can be
compared like for like below. Left to choose, this one would take two:
its BIC is 19355.2 at two classes against 19373.4 at three. *Steady
extremes* is what the third class costs, a group held together by
staying put rather than by a level of engagement.

``` r

by_movement <- vasstra(
  engagement,
  engine = "lta",
  n_states = 3,
  n_trajectories = 3,
  state_labels = c("Disengaged", "Average", "Active"),
  trajectory_labels = c("Movers", "Steady average", "Steady extremes"),
  n_start = 10L
)
by_movement
#> VaSSTra Analysis
#>   142 subjects | 8 times | 3 states | 3 trajectories
#>   lta model | trajectory relative entropy 0.775 | silhouette on hamming 0.286
#>   report_methods() for the pipeline and every decision behind it
as.data.frame(by_movement, unit = "trajectory")
#>        trajectory  n proportion mean_within_distance average_posterior
#> 1          Movers 46  0.3239437             3.794203         0.9216155
#> 2  Steady average 56  0.3943662             2.524675         0.9293372
#> 3 Steady extremes 40  0.2816901             4.679487         0.7930632
#>   n_observed unique_states transitions   entropy complexity volatility
#> 1          8      2.000000    2.152174 0.5078013  0.3874195  0.4870600
#> 2          8      1.785714    1.392857 0.3560474  0.2582951  0.3971088
#> 3          8      1.575000    1.250000 0.2670777  0.2145921  0.3517857
#>   integrative_potential negative_exposure
#> 1                   NaN               NaN
#> 2                   NaN               NaN
#> 3                   NaN               NaN
```

`multilpa` is the special case of `lta` in which a student’s state does
not depend on the previous one, so their BIC answers whether the order
of states matters here:

``` r

fit_indices(by_mix)
#> VaSSTra fit indices: states (multilpa, from latents)
#>  log_likelihood n_parameters      aic      kic bic_groups bic_individual
#>        -9585.23           40 19250.45 19293.45   19368.68       19451.86
#>  sabic_groups sabic_individual caic_groups caic_individual awe_groups
#>      19242.12         19324.81    19408.68        19491.86   19924.42
#>  awe_individual icl_groups icl_individual clc_groups clc_individual
#>        20090.78   19606.19       19689.37   19407.96       19407.96
fit_indices(by_movement)
#> VaSSTra fit indices: states (lta, from latents)
#>  log_likelihood n_parameters      aic      kic bic_groups bic_individual
#>        -9542.97           58 19201.93 19262.93   19373.37       19493.98
#>  sabic_groups sabic_individual caic_groups caic_individual awe_groups
#>      19189.85         19309.75    19431.37        19551.98   19905.06
#>  awe_individual icl_groups icl_individual clc_groups clc_individual
#>        20282.06   19443.62       19700.02   19156.18       19291.97
```

The model without transitions has the lower BIC, narrowly (19368.68
against 19373.37), while AIC and SABIC prefer the transition model. By
BIC, these trajectories are more about which states the students occupy
than the order in which they pass through them.

## The model’s own sequence view

A two-level model assigns every student to a class and every observation
to a state, so latents can draw the sequences itself: one row per
student, one block per class. `type = "sequences"` passes that view
through
([`latents::plot_sequences()`](https://pak.dynasite.org/latents/reference/latents-plots.html),
a ggplot) with this fit’s state names, state order, palette and
trajectory names on it, so it reads like the rest of the analysis rather
than like a separate model report.

``` r

plot(by_movement, which = "states", type = "sequences")
```

![](engines_files/figure-html/model-sequences-1.png)

The names are worth a word. latents numbers its profiles and classes as
it fitted them, while VaSSTra orders the states from the lowest profile
to the highest and names the trajectories after the sequences they
group, so the two numberings are a permutation of each other. The view
above is drawn through that mapping: each block carries the trajectory
it really is, and each colour the state it really is.

The single-level engines estimate no classes, and `lpa()` and `lca()`
take no subject at all, so this view asks for a two-level engine and
says so when it does not get one. The view to reach for there is
`plot(fit$trajectories, type = "index")`, which draws the same idea from
VaSSTra’s own sequences, one panel per trajectory, for a fit from any
engine. On a default fit clustered with LCS and Ward it separates the
levels more cleanly than the three latent transition classes above do;
see
[`vignette("plot-review")`](https://sonsoles.me/vasstra/articles/plot-review.md).

## Evaluating a model engine

[`evaluate()`](https://sonsoles.me/vasstra/reference/evaluate.md)
compares the fitted states with other numbers of states as it does for
every engine: silhouette and group sizes for each candidate, and the
fitted states’ sizes and silhouettes, drawn as the usual panels. A model
engine’s states are a latents model, so the evaluation also carries
latents’ own comparison (its enumeration of the candidates) and the
fitted model’s classification diagnostics, as latents returns and draws
them.

``` r

evaluation <- evaluate(states, n_states = 2:5)
evaluation
#> VaSSTra clustering evaluation: states (lpa)
#>   Fitted: 3 states | silhouette 0.261
#>   Candidates:
#>  n_states method lpa_model silhouette      bic      aic classification_entropy
#>         2    lpa       EEI      0.351 21678.97 21553.09                  0.903
#>         3    lpa       EEI      0.261 20119.53 19948.33                  0.894
#>         4    lpa       EEI      0.203 19362.05 19145.53                  0.893
#>         5    lpa       EEI      0.175 19007.44 18745.60                  0.902
#>  min_size max_size size_ratio eligible  best fitted
#>       509      627      1.232     TRUE FALSE  FALSE
#>       258      549      2.128     TRUE FALSE   TRUE
#>       152      416      2.737     TRUE  TRUE  FALSE
#>        33      381     11.545    FALSE FALSE  FALSE
#>   Fitted states:
#>       state   n proportion silhouette
#>  Disengaged 258      0.227      0.326
#>     Average 549      0.483      0.232
#>      Active 329      0.290      0.259
#>   latents' own evaluation of the lpa model: as.data.frame(x, what = "enumeration" | "classification"), plot(x, type = "enumeration" | "diagnostics").
```

``` r

plot(evaluation)
```

![](engines_files/figure-html/evaluate-panels-1.png)

``` r

plot(evaluation, type = "enumeration")
```

![](engines_files/figure-html/evaluate-latents-1.png)

``` r

plot(evaluation, type = "diagnostics")
```

![](engines_files/figure-html/evaluate-latents-2.png)![](engines_files/figure-html/evaluate-latents-3.png)![](engines_files/figure-html/evaluate-latents-4.png)![](engines_files/figure-html/evaluate-latents-5.png)

``` r

head(as.data.frame(evaluation, what = "enumeration"))
#>   candidate n_profiles n_group_classes model log_likelihood n_parameters
#> 1 profiles2          2               1   EEI     -10751.544           25
#> 2 profiles3          3               1   EEI      -9940.167           34
#> 3 profiles4          4               1   EEI      -9529.767           43
#> 4 profiles5          5               1   EEI      -9320.801           52
#>        aic      kic bic_groups bic_individual sabic_groups sabic_individual
#> 1 21553.09 21581.09   21678.97       21678.97     21599.56         21599.56
#> 2 19948.33 19985.33   20119.53       20119.53     20011.54         20011.54
#> 3 19145.53 19191.53   19362.05       19362.05     19225.47         19225.47
#> 4 18745.60 18800.60   19007.44       19007.44     18842.27         18842.27
#>   caic_groups caic_individual awe_groups awe_individual icl_groups
#> 1    21703.97        21703.97   22082.14       22082.14   21831.25
#> 2    20153.53        20153.53   20725.76       20725.76   20384.56
#> 3    19405.05        19405.05   20131.85       20131.85   19700.33
#> 4    19059.44        19059.44   19886.96       19886.96   19365.12
#>   icl_individual clc_groups clc_individual profile_entropy group_entropy
#> 1       21831.25   21655.37       21655.37       0.9033007            NA
#> 2       20384.56   20145.36       20145.36       0.8938216            NA
#> 3       19700.33   19397.82       19397.82       0.8925975            NA
#> 4       19365.12   18999.29       18999.29       0.9021817            NA
#>   avepp_min avepp_max avepp_mean avepp_below group_avepp_min group_avepp_max
#> 1 0.9735197 0.9739441  0.9737319           0              NA              NA
#> 2 0.9448255 0.9548858  0.9507417           0              NA              NA
#> 3 0.9274081 0.9700914  0.9421390           0              NA              NA
#> 4 0.9193350 0.9808586  0.9461884           0              NA              NA
#>   group_avepp_mean group_avepp_below converged boundary
#> 1               NA                NA      TRUE    FALSE
#> 2               NA                NA      TRUE    FALSE
#> 3               NA                NA      TRUE    FALSE
#> 4               NA                NA      TRUE    FALSE
#>   min_standardized_eigenvalue min_gaussian_mass n_best_replicated warnings
#> 1                   0.3964980         511.85856                25         
#> 2                   0.2422021         259.43104                25         
#> 3                   0.1609007         157.47180                25         
#> 4                   0.1318790          33.83621                 7         
#>   error
#> 1  <NA>
#> 2  <NA>
#> 3  <NA>
#> 4  <NA>
```

The recommended count of a model engine (`best`) is the lowest BIC among
eligible candidates, while the curve plots silhouette. latents’ plots
number the profiles in its own order, not by the VaSSTra labels.

The criteria of the fitted model are latents’ table as it is:

``` r

fit_indices(states)
#> VaSSTra fit indices: states (lpa, from latents)
#>  log_likelihood n_parameters      aic      kic bic_groups bic_individual
#>        -9940.17           34 19948.33 19985.33   20119.53       20119.53
#>  sabic_groups sabic_individual caic_groups caic_individual awe_groups
#>      20011.54         20011.54    20153.53        20153.53   20725.76
#>  awe_individual icl_groups icl_individual clc_groups clc_individual
#>        20725.76   20384.56       20384.56   20145.36       20145.36
```

## Categorical indicators

Latent class analysis takes categorical indicators. Here, three of the
raw counts are cut into three equal-width bands:

``` r

levels_data <- within(engagement, {
  views <- cut(course_view_count, 3, labels = c("low", "mid", "high"))
  forum <- cut(forum_consume_count, 3, labels = c("low", "mid", "high"))
  days <- cut(active_days, 3, labels = c("low", "mid", "high"))
})
classes <- states(
  levels_data,
  variables = c("views", "forum", "days"),
  n_states = 3,
  engine = "lca"
)
head(summary(classes))
#>     state variable category       mean sd   n
#> 1 State 1    views      low 0.89528796 NA 191
#> 2 State 2    views      low 0.09254499 NA 778
#> 3 State 3    views      low 0.00000000 NA 167
#> 4 State 1    views      mid 0.10471204 NA 191
#> 5 State 2    views      mid 0.90745501 NA 778
#> 6 State 3    views      mid 0.31736527 NA 167
plot(classes, type = "bars")
```

![](engines_files/figure-html/lca-1.png)

## A model fitted with latents

A model fitted directly with latents can be handed over as it is. Its
states, and a two-level model’s trajectory classes, are used as
estimated; `data` must be the data the model was fitted to.

``` r

indicators <- c(
  "course_view_count_z", "forum_consume_count_z", "forum_contribute_count_z",
  "lecture_view_count_z", "course_view_regularity_z", "session_count_z",
  "total_duration_z", "active_days_z"
)
model <- latents::multilpa(
  engagement, indicators, "user_id",
  n_profiles = 3, n_group_classes = 3, time = "sequence_position",
  model = "EEI", missing = "fiml", n_starts = 10, seed = 1
)
vasstra(engagement, engine = model)
#> VaSSTra Analysis
#>   142 subjects | 8 times | 3 states | 3 trajectories
#>   multilpa model | trajectory relative entropy 0.914 | silhouette on hamming 0.545
#>   report_methods() for the pipeline and every decision behind it
```
