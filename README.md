
<!-- README.md is generated from README.Rmd. Please edit that file -->

# VaSSTra <img src="man/figures/logo.png" align="right" height="138" alt="" />

`VaSSTra` turns longitudinal multivariate data into interpretable
states, sequences, and trajectory groups. The whole analysis is one
call, every part of it is also a simple explicit step, and every
automated decision is reported and recorded.

## The method

**VaSSTra** utilizes a combination of person-based methods (to capture
the latent states) along with life events methods to model the
longitudinal process. In doing so, **VaSSTra** effectively leverages the
benefits of both families of methods in mapping the patterns of
longitudinal temporal dynamics. The method has three main steps that can
be summarized as (1) identifying latent **S**tates from **Va**riables,
(2) modeling states as **S**equences, and (3) identifying
**Tra**jectories within sequences. The three steps are depicted in the
figure and described in detail below:

<figure>
<img src="man/figures/vasstra.png"
alt="The VaSSTra method: variables are clustered into states, each subject’s states over time form a sequence, and similar sequences are grouped into trajectories." />
<figcaption aria-hidden="true">The VaSSTra method: variables are
clustered into states, each subject’s states over time form a sequence,
and similar sequences are grouped into trajectories.</figcaption>
</figure>

## Package features

- **State engines:** latent profile, latent class, two-level and latent
  transition models from the `latents` package (the two-level ones
  estimate the trajectories too), or k-means, PAM, CLARA, FANNY, DIANA,
  and hierarchical linkages.
- **Trajectory clustering:** nine sequence distances with PAM or
  hierarchical linkages.
- **Standardization:** within time, within subject, global, or none.
- **Evaluation metrics:** silhouette, BIC and the full
  information-criterion family, entropy, and posterior probabilities.
- **Plots:** state, sequence, and trajectory views, the combined grid,
  evaluation panels, and flow and transition networks via `cograph`.
- **Tidy outputs:** per subject, observation, state profile, or
  trajectory, plus transition tables and centralities.
- **Automation** with every decision reported, and an interactive Shiny
  app.

## Installation

``` r
install.packages("VaSSTra")

# The development version:
# install.packages("pak")
# pak::pak("sonsoleslp/vasstra")
```

## One call

`vasstra()` runs the whole workflow in one call. Name the subject, the
time column and the numeric indicators, and it reports every decision it
makes on its own:

``` r
library(VaSSTra)
data("engagement", package = "VaSSTra")

vasstra(
  engagement,
  id        = "user_id",
  time      = "sequence_position",
  variables = grep("_z$", names(engagement), value = TRUE)
)
#> Selected n_states = 3, lpa_model = "VEE" (lpa, bic = 15819.430); see `diagnostics$selection`.
#> Selected n_trajectories = 2 (hamming + pam, silhouette = 0.349); see `diagnostics$selection`.
#> VaSSTra Analysis
#>   142 subjects | 8 times | 3 states | 2 trajectories
#>   hamming + pam | silhouette 0.349
#>   report_methods() for the pipeline and every decision behind it
```

The `engagement` data record those roles as metadata, so
`vasstra(engagement)` alone fits the same model; a data frame without
metadata falls back to detecting columns that follow a common
convention, and names any it cannot find.

States are estimated by latent profile analysis, fitted with `latents`,
by default; `engine` switches to another mixture model or to k-means,
PAM, or hierarchical clustering. Automatic selection compares 2 through
6 candidates and, unless `lpa_model` names one, every mclust covariance
structure. Here it settles on three states under the `"VEE"` structure.
Naming the states fixes the count instead, and naming any other decision
takes it over. This is the fit the figure below is drawn from:

``` r
fit <- vasstra(
  engagement,
  state_labels  = c("Disengaged", "Average", "Active"),
  # The palette of the method figure above: amber, blue, green.
  state_colors  = c(Disengaged = "#E2A02C", Average = "#0565A6", Active = "#009469"),
  dissimilarity = "lcs",
  cluster_method = "ward.D2",
  positive_states = "Active",
  negative_states = "Disengaged",
  trajectory_labels = c("Mostly active", "Mostly average", "Mostly disengaged")
)
```

## What you get

One fit describes each trajectory three ways at once: the sequences it
groups, how its state composition unfolds over time, and the transition
network it follows, all on a shared palette and state order.

``` r
plot(fit, type = c("index", "distribution", "transition"))
```

<img src="man/figures/README-overview-1.png" alt="Per-trajectory grid of sequence index plots, state distributions, and transition networks." width="100%" />

## Engines

The `engine` decides how states, and possibly trajectories, are
estimated:

| Engine | Indicators | Trajectories |
|----|----|----|
| `"lpa"` (default) | numeric, optionally with categorical ones | clustered from the state sequences |
| `"lca"` | categorical | clustered from the state sequences |
| `"multilpa"`, `"multilca"` | numeric / categorical | classes of subjects with their own mix of states, from the same model |
| `"lta"` | numeric or categorical | classes of subjects with their own transitions, from the same model |
| `"kmeans"`, `"pam"`, `"clara"`, `"fanny"`, `"diana"`, `"ward.D2"`, … | numeric | clustered from the state sequences |

The mixture models keep each observation’s posterior probabilities,
accept `indicator_missing = "fiml"` instead of imputation, and add
`latents`’ own evaluation to the usual one: `fit_indices()` returns
latents’ criteria, and `plot(evaluate(fit), type = "enumeration")` or
`type = "diagnostics"` draws latents’ plots. A model fitted directly
with `latents` can be passed as `engine`. See the [Engines
article](https://sonsoles.me/vasstra/articles/engines.html).

## Interactive app

`launch_app()` opens a Shiny application (requires the suggested `shiny`
and `DT` packages) that runs the whole workflow interactively: load
data, map roles, fit, inspect every tab, rename groups, and export the
tidy tables.

``` r
VaSSTra::launch_app()
```

## Dependencies

`latents` fits the mixture-model engines, including the default latent
profile analysis, base R provides k-means and hierarchical clustering,
`cluster` provides PAM, CLARA, FANNY and DIANA, and `Nestimate` provides
sequence distances, trajectory clustering, and all sequence plots.
`cograph` is suggested, not required, and renders the flow and
transition plots.

Method overview: [VaSSTra
chapter](https://lamethods.org/book1/chapters/ch11-vasstra/ch11-vasstra.html).
