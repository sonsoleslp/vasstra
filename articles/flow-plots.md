# Flow Plots

A state distribution that stays flat across time is ambiguous evidence.
It is equally consistent with a cohort in which nobody moves and a
cohort in which everybody swaps places, because both leave the same
number of students in each state at each moment. The engagement data
turn out to be the second kind: the share of disengaged students stays
between about a fifth (19 percent at its lowest) and a quarter of the
cohort at every one of the eight course positions, yet almost a third of
consecutive observations are a change of state. Nothing in a
distribution plot, and nothing in a sequence plot sorted by similarity,
separates those two worlds.

[`flow_plot()`](https://sonsoles.me/vasstra/reference/flow_plot.md)
closes that gap. It draws the movement itself (how many students leave
each state, and which state they arrive in) using
[cograph](https://github.com/mohsaqr/cograph) for the rendering, and
[`transition_plot()`](https://sonsoles.me/vasstra/reference/transition_plot.md)
collapses the same movement into a network whose node sizes come from
`Nestimate`’s transition-network centralities. This vignette is the
third in the series:
[`vignette("get-started")`](https://sonsoles.me/vasstra/articles/get-started.md)
covers the interface,
[`vignette("vasstra-tutorial")`](https://sonsoles.me/vasstra/articles/vasstra-tutorial.md)
runs the complete analysis, and this one covers the views that answer
*where movement goes*, in this order:

1.  Why flows need their own view.
2.  Aggregated flows: the alluvial.
3.  Individual flows: one line per student.
4.  Flows inside a single trajectory.
5.  Controlling colour, bundling, and layout.
6.  The transition network: movement collapsed over time.

| Question | View |
|----|----|
| What is the mix at each time? | `plot(fit, which = "sequences", type = "distribution")` |
| Who resembles whom? | `plot(fit, which = "sequences")` (heatmap) |
| Where does movement go? | `flow_plot(fit)` |
| Which students move where? | `flow_plot(fit, type = "individual")` |
| How does one trajectory move? | `flow_plot(fit, group = ...)` |
| Which states attract movement overall? | `transition_plot(fit)` |
| The same, as numbers | `transition_centrality(fit)` |
| The transition counts themselves | `transition_table(fit)` |

``` r

library(VaSSTra)
data("engagement", package = "VaSSTra")

fit <- vasstra(
  engagement,
  state_labels = c("Disengaged", "Average", "Active"),
  lpa_model = "EEI",
  dissimilarity = "lcs",
  cluster_method = "ward.D2",
  trajectory_labels = c(
    "Mostly active",
    "Mostly average",
    "Mostly disengaged"
  ),
  positive_states = "Active",
  negative_states = "Disengaged"
)
#> Using n_states = 3 to match the supplied labels.
#> Using n_trajectories = 3 to match the supplied labels.
```

## 1. Why flows need their own view

The transition table is the numeric form of the same information, and it
already shows why the flat distribution is misleading.

``` r

transition_table(fit)
#>         from         to count probability
#> 1 Disengaged Disengaged   148      0.6549
#> 2    Average Disengaged    75      0.1562
#> 3     Active Disengaged     1      0.0035
#> 4 Disengaged    Average    73      0.3230
#> 5    Average    Average   333      0.6937
#> 6     Active    Average    75      0.2604
#> 7 Disengaged     Active     5      0.0221
#> 8    Average     Active    72      0.1500
#> 9     Active     Active   212      0.7361
```

Two facts drive everything below. First, persistence is high but far
from total: 693 of the 994 consecutive pairs stay put, so 30 percent are
moves. A distribution plot renders those 301 moves as a flat band,
because they cancel: 73 students leave Disengaged for Average while 75
travel the other way, and 72 move up from Average to Active against 75
coming back down. The composition is stable precisely *because* the
exchange is balanced. That is a different claim from stability, and it
has different consequences for anyone designing an intervention.

Second, the corners of the table are nearly empty. Only 5 of 994
transitions run from Disengaged straight to Active, and only 1 runs the
other way. Movement between the extremes essentially always passes
through Average, which makes the middle state a waypoint rather than an
intermediate label. That is a structural claim about the state system.
The eye reads it instantly from a flow diagram and slowly from a
nine-row table.

## 2. Aggregated flows: the alluvial

[`flow_plot()`](https://sonsoles.me/vasstra/reference/flow_plot.md)
draws one band per transition, with band width proportional to the
number of students making it, at every consecutive pair of time points
at once.

``` r

flow_plot(fit)
```

![](flow-plots_files/figure-html/alluvial-1.png)

The near-absent corner transitions appear as the missing bands: only
hair-thin threads cross the full height of the figure between the top
block and the bottom one, against the substantial ribbons joining each
block to its neighbour. The balanced exchange appears as the criss-cross
between neighbouring states, which is thick in both directions at every
step and leaves the block heights almost unchanged from column to
column. Read together with the transition table, the picture supplies
the shape and the table supplies the counts.

Bands are coloured by the state they leave, which is what makes the
outflow of a single state followable across the whole figure. Colouring
by destination answers the mirrored question (which state a given block
recruits from) and is one argument away.

``` r

flow_plot(fit, color_by = "destination")
```

![](flow-plots_files/figure-html/alluvial-destination-1.png)

The colours and the state order come from the fit, so this figure and
the sequence heatmap from the tutorial can be placed side by side
without re-reading a legend.

## 3. Individual flows: one line per student

Aggregated bands merge students who move together. The individual view
keeps them apart, drawing one line per student coloured by the state
they started in, which turns the question from *how much flow* into
*whose*.

``` r

flow_plot(fit, type = "individual")
```

![](flow-plots_files/figure-html/individual-1.png)

Colouring by first state makes early position followable to the end: the
green lines beginning in Active stay largely within the lower band,
while the orange lines that begin in Average are the ones ranging across
the full height of the figure. This is the visual counterpart of the
trajectory description’s mobility columns: the Average-heavy group
records 2.4 transitions per student against 1.8 for each of the two
extreme groups, and here that difference is the visible fanning of the
orange lines.

With 142 students the lines would overplot, so
[`flow_plot()`](https://sonsoles.me/vasstra/reference/flow_plot.md)
bundles them by default and annotates the figure with how many students
one line represents. Setting `bundle = FALSE` draws every student, which
is worth doing for small cohorts and rarely worth doing for large ones.

``` r

flow_plot(fit, type = "individual", color_by = "last")
```

![](flow-plots_files/figure-html/individual-last-1.png)

Colouring by the *final* state instead reverses the reading: it traces
where each of today’s groups came from, which is the useful direction
when the outcome is known and the question is what preceded it.

## 4. Flows inside a single trajectory

The trajectories are defined by whole-sequence similarity, so the
natural follow-up is whether a trajectory is internally uniform or only
averages to its label. Flow diagrams draw a single panel and cannot be
faceted, so `group` restricts the plot to one trajectory’s students.

``` r

flow_plot(fit, group = "Mostly average", type = "individual")
```

![](flow-plots_files/figure-html/group-average-1.png)

The label survives the check: the group is overwhelmingly a single
orange band, with orange threads of excursions into a modest Disengaged
block and a small Active block that never takes hold. Its mean
within-trajectory distance is the largest of the three (5.2 against 4.0
and 3.2), and this is what that looseness looks like: one journey with
the most frequent small departures from it, rather than a mixture of
different journeys.

``` r

flow_plot(fit, group = "Mostly disengaged")
```

![](flow-plots_files/figure-html/group-disengaged-1.png)

The most disengaged group is the tightest, and its aggregated flows show
why: the Disengaged block absorbs nearly everything at every step, with
its negative exposure of 0.84 and integrative potential of exactly zero
meaning no student in this group is ever in the Active state. The
contrast with the previous figure is the substantive result: these
trajectories differ in their movement as well as in their average level.

``` r

as.data.frame(fit, unit = "trajectory")
#>          trajectory  n proportion mean_within_distance n_observed unique_states
#> 1     Mostly active 41       0.29                  4.0          8           1.9
#> 2    Mostly average 78       0.55                  5.2          8           2.0
#> 3 Mostly disengaged 23       0.16                  3.2          8           1.8
#>   transitions entropy complexity volatility integrative_potential
#> 1         1.8    0.40       0.31       0.44                  0.79
#> 2         2.4    0.49       0.40       0.50                  0.11
#> 3         1.8    0.37       0.31       0.43                  0.00
#>   negative_exposure
#> 1            0.0054
#> 2            0.1610
#> 3            0.8382
```

## 5. Controlling colour, bundling, and layout

[`flow_plot()`](https://sonsoles.me/vasstra/reference/flow_plot.md) sets
the palette, the state order, the time labels, and a readable geometry,
and passes anything else through to cograph, so a figure destined for a
manuscript can be tuned without abandoning the wrapper.

``` r

flow_plot(
  fit,
  main = "Engagement flows across eight course positions",
  colors = c("#B3B3B3", "#4C9BE8", "#0B5394"),
  flow_alpha = 0.75,
  threshold = 3
)
```

![](flow-plots_files/figure-html/tuned-1.png)

`colors` takes one colour per state in state order and applies to
everything the figure draws, so a custom palette stays consistent
between nodes and bands. Here it is an ordered grey-to-navy ramp, which
suits an ordered state system better than the categorical default.

`threshold` suppresses flows below a given number of students, and this
data set makes the choice unusually easy to defend. Counted step by
step, the corner transitions between Disengaged and Active never exceed
two students, while the smallest transition between neighbouring states
is six. A threshold of three therefore removes every corner transition
and retains every neighbouring one, which is why the criss-cross
survives intact above while the hair-thin diagonals are gone. Thresholds
chosen without that check will quietly delete real movement, so read the
transition table before setting one.

Two arguments are specific to the individual view. `bundle` sets how
many students one line represents (`"auto"` by default, `FALSE` for
every student, or a number), and `bundle_max` sets the number of lines
above which automatic bundling starts (50 by default).

``` r

flow_plot(
  fit,
  group = "Mostly disengaged",
  type = "individual",
  bundle = FALSE
)
```

![](flow-plots_files/figure-html/bundle-1.png)

## 6. The transition network: movement collapsed over time

Every view so far keeps time on the horizontal axis. Collapsing all
seven steps into one network drops the timing and asks a different
question: across the whole course, which states attract movement and
which emit it?
[`transition_plot()`](https://sonsoles.me/vasstra/reference/transition_plot.md)
builds that network with
[`Nestimate::build_tna()`](https://pak.dynasite.org/Nestimate/reference/build_tna.html),
takes its centralities from
[`Nestimate::net_centrality()`](https://pak.dynasite.org/Nestimate/reference/net_centrality.html),
and hands the result to
[`cograph::splot()`](https://sonsoles.me/cograph/reference/splot.html),
which recognises the network and supplies the TNA styling, the labels,
and the rings showing each state’s initial probability. Node size is
in-strength (the total incoming transition weight), so the biggest node
is the state the cohort most often moves into.

``` r

transition_plot(fit)
```

![](flow-plots_files/figure-html/transition-1.png)

The same centralities are available as a table without drawing anything,
which is what makes the size comparison checkable rather than
impressionistic.

``` r

transition_centrality(fit)
#>        state InStrength OutStrength
#> 1     Active       0.17        0.26
#> 2    Average       0.58        0.31
#> 3 Disengaged       0.16        0.35
```

The transition counts behind both the flow and the network are
themselves a table.
[`transition_table()`](https://sonsoles.me/vasstra/reference/transition_table.md)
returns the moves aggregated over time (the numbers the network draws);
`by_time = TRUE` breaks them out by consecutive time pair, matching the
alluvial bands, and `group` restricts to one trajectory.

``` r

transition_table(fit)
#>         from         to count probability
#> 1 Disengaged Disengaged   148      0.6549
#> 2    Average Disengaged    75      0.1562
#> 3     Active Disengaged     1      0.0035
#> 4 Disengaged    Average    73      0.3230
#> 5    Average    Average   333      0.6937
#> 6     Active    Average    75      0.2604
#> 7 Disengaged     Active     5      0.0221
#> 8    Average     Active    72      0.1500
#> 9     Active     Active   212      0.7361
head(transition_table(fit, by_time = TRUE))
#>   from_time to_time       from         to count probability
#> 1         1       2 Disengaged Disengaged    18        0.53
#> 2         1       2    Average Disengaged    15        0.22
#> 3         1       2     Active Disengaged     0        0.00
#> 4         1       2 Disengaged    Average    14        0.41
#> 5         1       2    Average    Average    42        0.62
#> 6         1       2     Active    Average     8        0.20
```

Average’s in-strength of 0.58 is more than three times either extreme,
and that single number is the quantitative form of the waypoint result
from section 1: movement accumulates at Average rather than passing
through it. The two extremes are almost indistinguishable on this
measure (0.160 against 0.172) even though their self-transition
probabilities differ noticeably (0.65 for Disengaged against 0.74 for
Active), because in-strength excludes self-loops by default. Persistence
and attraction are genuinely different properties, and keeping them
apart is the reason for that default.

Setting `loops = TRUE` folds persistence back in, and the contrast
shrinks: the nodes come much closer in size (in-strength 1.28, 0.91 and
0.81), because every state mostly retains its own members, though
Average stays the largest.

``` r

transition_plot(fit, loops = TRUE)
```

![](flow-plots_files/figure-html/transition-loops-1.png)

`weights = "count"` swaps transition probabilities for raw counts, which
is the version to report when the absolute volume of movement matters
rather than its conditional likelihood, and `size` accepts any measure
[`Nestimate::net_centrality()`](https://pak.dynasite.org/Nestimate/reference/net_centrality.html)
offers (`measures = "all"` on
[`transition_centrality()`](https://sonsoles.me/vasstra/reference/transition_centrality.md)
lists them).

``` r

transition_plot(fit, weights = "count", size = "OutStrength")
```

![](flow-plots_files/figure-html/transition-counts-1.png)

Restricted to one trajectory, the network becomes a compact summary of
how that group moves, and a group that never reaches a state has no node
for it.

``` r

transition_plot(fit, group = "Mostly disengaged")
```

![](flow-plots_files/figure-html/transition-group-1.png)

### Sequences and network side by side

The network summarises movement but hides the data it came from, so the
conventional presentation puts the two together: the raw sequences on
the left, their transition network on the right. `sequences = TRUE`
draws both on one device, and because the panels share a palette a state
has the same colour in each.

``` r

transition_plot(fit, sequences = TRUE, group = "Mostly active")
```

![](flow-plots_files/figure-html/transition-paired-1.png)

The pairing is what makes each panel legible. The left panel shows a
green field with orange interruptions, and the right explains its shape:
Active retains 0.85 of its members from one position to the next, and
the only substantial route out of it leads to Average rather than to
Disengaged, whose node is barely present. Reading either panel alone
would leave the other half of that statement unsupported.

`sequences` also accepts `"heatmap"` or `"distribution"` for the left
panel, and the argument changes only the layout: the centralities are
identical either way.

``` r

transition_plot(fit, sequences = "heatmap", group = "Mostly disengaged")
```

![](flow-plots_files/figure-html/transition-paired-contrast-1.png)

## Where flow plots fit

The package keeps two rendering paths, and each owns a distinct
question. Nestimate renders the sequence views (heatmap, index, and
distribution), which are all organised by *subject similarity or
composition*, and it also builds the transition network and its
centralities. cograph draws the movement views: the flow diagrams,
organised by *movement between consecutive times*, and the transition
network, which discards timing altogether.

The three answers compose. The distribution establishes that the
composition is stable; the alluvial establishes that the stability is an
equilibrium rather than an absence of change; and the transition network
puts a number on where that exchange concentrates. None of the three is
a substitute for the others, and the first on its own is the one most
easily misread.

Method overview: [VaSSTra
chapter](https://lamethods.org/book1/chapters/ch11-vasstra/ch11-vasstra.html).
