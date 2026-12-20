# `report_methods()` must survive every shape of fit and, more than that,
# tell the truth about which decisions the call made and which the package
# did. A report that merely prints is not enough: an unreported step reads
# as if it never ran.

report_cases <- function() {
  set.seed(11)
  panel <- expand.grid(student = 1:24, course = 1:4)
  panel$views <- rep(c(2, 9, 17), length.out = nrow(panel)) +
    stats::rnorm(nrow(panel), sd = 0.6)
  panel$sessions <- panel$views * 2 + stats::rnorm(nrow(panel), sd = 0.6)
  panel$duration <- panel$views * 3 + stats::rnorm(nrow(panel), sd = 0.6)
  variables <- c("views", "sessions", "duration")
  gappy <- panel
  gappy$views[c(3L, 20L)] <- NA
  states <- allow_failed_starts(suppressMessages(states(
    panel, "student", "course", variables, n_states = 3, lpa_model = "EEI"
  )))
  precomputed <- data.frame(
    student = panel$student, course = panel$course,
    band = as.data.frame(states)$state
  )
  list(
    automatic = function() (vasstra(panel, "student", "course", variables,
                              lpa_model = "EEI")),
    fixed = function() (vasstra(panel, "student", "course", variables,
                          n_states = 3, lpa_model = "EEI",
                          n_trajectories = 2)),
    labelled = function() (vasstra(panel, "student", "course", variables,
                             lpa_model = "EEI",
                             state_labels = c("L", "M", "H"),
                             trajectory_labels = c("one", "two"),
                             n_trajectories = 2)),
    hard = function() (vasstra(panel, "student", "course", variables,
                         engine = "kmeans", n_states = 3,
                         n_trajectories = 2)),
    two_level = function() (vasstra(panel, "student", "course", variables,
                              engine = "lta", n_states = 2,
                              n_trajectories = 2, n_start = 3L)),
    candidates = function() (vasstra(panel, "student", "course", variables,
                               n_states = 2:3, lpa_model = "EEI",
                               n_trajectories = 2:3)),
    imputed = function() (vasstra(gappy, "student", "course", variables,
                            n_states = 3, lpa_model = "EEI",
                            indicator_missing = "median",
                            n_trajectories = 2)),
    from_states = function() (vasstra(precomputed, id = "student", time = "course",
                                state = "band", n_trajectories = 2))
  )
}

test_that("every pipeline shape reports every step it ran", {
  cases <- report_cases()
  for (name in names(cases)) {
    fit <- allow_failed_starts(suppressMessages(cases[[name]]()))
    report <- report_methods(fit)
    expect_s3_class(report, "vasstra_methods")
    text <- paste(capture.output(print(report)), collapse = "\n")
    expect_match(text, "VaSSTra pipeline", info = name)
    rows <- as.data.frame(report)
    expect_true(nrow(rows) > 0L, info = name)
    # Step 3 always runs, so it is always reported.
    expect_true("n_trajectories" %in% rows$setting, info = name)
    if (is.null(fit$states)) {
      # A fit that entered at step 2 says so rather than printing nothing.
      expect_match(text, "began at step 2", info = name)
    } else {
      expect_true(all(c("engine", "n_states") %in% rows$setting), info = name)
    }
    expect_true(
      all(rows$source %in% c("argument", "labels", "selected", "default",
                             "model", "not applicable")),
      info = name
    )
    # A selected value must carry the criterion and score that chose it.
    selected <- rows[rows$source == "selected", , drop = FALSE]
    if (nrow(selected) > 0L) {
      expect_true(all(nzchar(selected$criterion)), info = name)
      expect_true(all(is.finite(selected$score)), info = name)
    }
  }
})

test_that("the report attributes each decision to the right place", {
  set.seed(11)
  panel <- expand.grid(student = 1:24, course = 1:4)
  panel$views <- rep(c(2, 9, 17), length.out = nrow(panel)) +
    stats::rnorm(nrow(panel), sd = 0.6)
  panel$sessions <- panel$views * 2 + stats::rnorm(nrow(panel), sd = 0.6)
  panel$duration <- panel$views * 3 + stats::rnorm(nrow(panel), sd = 0.6)
  variables <- c("views", "sessions", "duration")

  named <- allow_failed_starts(suppressMessages(vasstra(
    panel, "student", "course", variables, n_states = 3, lpa_model = "VVI",
    dissimilarity = "lcs", cluster_method = "ward.D2", n_trajectories = 2
  )))
  rows <- as.data.frame(report_methods(named))
  value <- function(rows, setting, column = "source") {
    rows[[column]][rows$setting == setting][[1L]]
  }
  for (setting in c("n_states", "lpa_model", "dissimilarity", "method",
                    "n_trajectories")) {
    expect_identical(value(rows, setting), "argument", info = setting)
  }

  # The same settings, left alone, must not be reported as the call's.
  automatic <- allow_failed_starts(suppressMessages(vasstra(
    panel, "student", "course", variables, lpa_model = "EEI"
  )))
  rows <- as.data.frame(report_methods(automatic))
  expect_identical(value(rows, "n_states"), "selected")
  expect_identical(value(rows, "n_trajectories"), "selected")
  expect_identical(value(rows, "dissimilarity"), "default")
  expect_identical(value(rows, "standardize"), "default")

  # Labels fix a count, and that is a different basis from naming it.
  labelled <- allow_failed_starts(suppressMessages(vasstra(
    panel, "student", "course", variables, lpa_model = "EEI",
    state_labels = c("L", "M", "H"), n_trajectories = 2
  )))
  rows <- as.data.frame(report_methods(labelled))
  expect_identical(value(rows, "n_states"), "labels")
  expect_identical(value(rows, "n_states", "value"), "3")
})

test_that("the report says what became of gaps in the grid", {
  set.seed(9)
  panel <- expand.grid(student = 1:24, course = 1:4)
  panel$views <- rep(c(2, 9, 17), length.out = nrow(panel)) +
    stats::rnorm(nrow(panel), sd = 0.7)
  panel$sessions <- panel$views * 2 + stats::rnorm(nrow(panel), sd = 0.7)
  panel$duration <- panel$views * 3 + stats::rnorm(nrow(panel), sd = 0.7)
  variables <- c("views", "sessions", "duration")
  gappy <- panel[-c(1L, 26L, 51L), ]

  text <- function(fit) paste(capture.output(print(report_methods(fit))), collapse = "\n")

  # A balanced grid says so rather than staying silent.
  whole <- allow_failed_starts(suppressMessages(vasstra(
    panel, "student", "course", variables, n_states = 3, lpa_model = "EEI",
    n_trajectories = 2
  )))
  expect_match(text(whole), "gaps\\s+none")

  # Gaps turned into a state are reported with that state's name, not as
  # zero missing cells, which is what the counts alone would suggest.
  explicit <- allow_failed_starts(suppressMessages(vasstra(
    gappy, "student", "course", variables, n_states = 3, lpa_model = "EEI",
    n_trajectories = 2, sequence_missing = "explicit", missing_label = "Away"
  )))
  expect_match(text(explicit), "3 cell\\(s\\).*Away")

  kept <- allow_failed_starts(suppressMessages(vasstra(
    gappy, "student", "course", variables, n_states = 3, lpa_model = "EEI",
    n_trajectories = 2, sequence_missing = "keep"
  )))
  expect_match(text(kept), "3 cell\\(s\\).*left missing")
})

test_that("a step result reports the steps that ran and the ones that did not", {
  set.seed(4)
  panel <- expand.grid(student = 1:24, course = 1:4)
  panel$views <- rep(c(2, 9, 17), length.out = nrow(panel)) +
    stats::rnorm(nrow(panel), sd = 0.7)
  panel$sessions <- panel$views * 2 + stats::rnorm(nrow(panel), sd = 0.7)
  panel$duration <- panel$views * 3 + stats::rnorm(nrow(panel), sd = 0.7)
  variables <- c("views", "sessions", "duration")
  text <- function(object) {
    paste(capture.output(print(report_methods(object))), collapse = "\n")
  }

  state_fit <- allow_failed_starts(suppressMessages(states(
    panel, "student", "course", variables, n_states = 3, lpa_model = "EEI"
  )))
  report <- report_methods(state_fit)
  expect_s3_class(report, "vasstra_methods")
  expect_true(report$partial)
  state_text <- text(state_fit)
  # Step 1 is reported; the later steps say they have not run rather than
  # printing an empty heading, which would read as if nothing happened.
  expect_match(state_text, "n_states")
  expect_equal(lengths(regmatches(state_text, gregexpr("not run yet", state_text))),
               3L)

  sequence_fit <- suppressMessages(sequences(state_fit))
  expect_equal(
    lengths(regmatches(text(sequence_fit),
                       gregexpr("not run yet", text(sequence_fit)))),
    2L
  )

  trajectory_fit <- suppressMessages(trajectories(
    sequence_fit, n_trajectories = 2, dissimilarity = "lcs"
  ))
  expect_equal(
    lengths(regmatches(text(trajectory_fit),
                       gregexpr("not run yet", text(trajectory_fit)))),
    1L
  )

  # A description reaches back through its source, so the whole pipeline is
  # reported even though no `vasstra()` call ever existed.
  description <- suppressMessages(describe(trajectory_fit))
  whole <- text(description)
  expect_false(grepl("not run yet", whole))
  expect_match(whole, "reported from a step result")
  rows <- as.data.frame(report_methods(description))
  expect_true(all(c("n_states", "n_trajectories", "dissimilarity") %in%
                    rows$setting))
  # Called directly, a step's own record is the authority: `dissimilarity`
  # was named here and must not be reported as a default.
  expect_identical(rows$source[rows$setting == "dissimilarity"][[1L]], "argument")

  expect_error(report_methods(data.frame(x = 1)), "must be a vasstra fit")
})

test_that("the criterion keeps its precision whatever digits are set", {
  set.seed(6)
  panel <- expand.grid(student = 1:24, course = 1:4)
  panel$views <- rep(c(2, 9, 17), length.out = nrow(panel)) +
    stats::rnorm(nrow(panel), sd = 0.7)
  panel$sessions <- panel$views * 2 + stats::rnorm(nrow(panel), sd = 0.7)
  panel$duration <- panel$views * 3 + stats::rnorm(nrow(panel), sd = 0.7)
  fit <- allow_failed_starts(suppressMessages(vasstra(
    panel, "student", "course", c("views", "sessions", "duration"),
    lpa_model = "EEI"
  )))
  # A document that narrows `digits` must not silently truncate the number
  # that justified a decision.
  old <- options(digits = 2)
  on.exit(options(old), add = TRUE)
  text <- paste(capture.output(print(report_methods(fit))), collapse = "\n")
  expect_match(text, "selected by [A-Z]+ = -?[0-9]+\\.[0-9]{2,3}")
})
