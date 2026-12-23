## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new release.

* The spell checker flags `VaSSTra`, which is the name of the package and of
  the method it implements (Variables to States to Sequences to Trajectories).

## Method references

The method this package implements is described in Chapter 11 of *Learning
Analytics Methods and Tutorials*, which the DESCRIPTION links to:
<https://lamethods.org/book1/chapters/ch11-vasstra/ch11-vasstra.html>.

## Timing

Every step of the workflow fits a mixture model or clusters a matrix of
sequence distances, so the checks are not fast. The examples name their
covariance structure (`lpa_model = "EEI"`), use few starts, and compare two
candidate counts rather than the default two to six; the fuller comparisons
are wrapped in `\donttest{}`, and the slowest tests are guarded with
`skip_on_cran()`. On win-builder's slowest machine the examples stage runs in
101s with no example over the reporting threshold.

## Test environments

* local macOS 15 (aarch64), R 4.5.2
* win-builder, R Under development (unstable) (2026-12-21 r91136 ucrt)
* win-builder, R 4.6.2
* win-builder, R 4.5.3 (old release)

All four report the one note above.

The package was also checked against the versions of its dependencies that
are currently on CRAN (`latents` 1.1.9, `Nestimate` 1.2.0) rather than the
newer ones installed locally, with the same result and the same numbers in
the vignettes.
