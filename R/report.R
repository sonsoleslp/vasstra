# Reading the pipeline back: what each step did, and on what basis.

# The pieces of a pipeline, from a fit or from any step object. A step keeps
# its source, so `describe()` output reaches back to the states, and a
# `states` object simply has no later steps to report.
.vasstra_pipeline_parts <- function(x) {
  if (inherits(x, "vasstra")) {
    return(list(
      states = x$states, sequences = x$sequences,
      trajectories = x$trajectories, description = x$description,
      settings = x$settings, diagnostics = x$diagnostics, fit = TRUE
    ))
  }
  description <- if (inherits(x, "vasstra_description")) x else NULL
  trajectories <- if (inherits(x, "vasstra_trajectories")) {
    x
  } else if (!is.null(description)) {
    description$source
  }
  sequences <- if (inherits(x, "vasstra_sequences")) {
    x
  } else if (!is.null(trajectories)) {
    trajectories$source
  }
  states <- if (inherits(x, "vasstra_states")) {
    x
  } else if (!is.null(sequences) && inherits(sequences$source, "vasstra_states")) {
    sequences$source
  }
  source_settings <- (states %||% sequences)$settings
  list(
    states = states, sequences = sequences, trajectories = trajectories,
    description = description,
    settings = list(
      id = source_settings$id, time = source_settings$time,
      variables = source_settings$variables,
      state = source_settings$state,
      seed = source_settings$seed, call = NULL
    ),
    diagnostics = list(
      n_subjects = sequences$diagnostics$n_subjects %||%
        states$diagnostics$n_subjects,
      n_times = sequences$diagnostics$n_times %||%
        states$diagnostics$n_times
    ),
    fit = FALSE
  )
}

# Decisions the steps recorded, refined by the call that produced the fit.
# A step cannot tell a value the user chose from one `vasstra()` passed
# through, because `vasstra()` passes every argument on; the stored call can.
.vasstra_decision_rows <- function(parts) {
  # Without a `vasstra()` call there is nothing to refine: a step called
  # directly recorded its own arguments correctly.
  named <- names(as.list(parts$settings$call))[-1L]
  # Decision name within a step, and the `vasstra()` argument that sets it.
  arguments <- c(
    engine = "engine", lpa_model = "lpa_model", n_states = "n_states",
    standardize = "standardize", missing = "indicator_missing",
    labels = "state_labels", n_trajectories = "n_trajectories",
    dissimilarity = "dissimilarity", method = "cluster_method"
  )
  collect <- function(step, decisions, overrides = character(0L)) {
    if (length(decisions) == 0L) {
      return(NULL)
    }
    rows <- lapply(names(decisions), function(name) {
      decision <- decisions[[name]]
      source <- decision$source
      argument <- if (name %in% names(overrides)) {
        overrides[[name]]
      } else {
        arguments[[name]] %||% NA_character_
      }
      # The call is the authority on what the user chose, because a step's
      # own "argument" is only a guess once `vasstra()` has relayed it. It
      # says nothing about values the package worked out for itself, so
      # those sources stand.
      relayed <- source %in% c("argument", "default")
      in_call <- !is.na(argument) && argument %in% named
      if (!is.na(argument) && relayed) {
        source <- if (in_call) "argument" else "default"
      }
      data.frame(
        step = step,
        setting = name,
        value = paste(as.character(decision$value), collapse = ", "),
        source = source,
        in_call = isTRUE(in_call),
        criterion = decision$criterion,
        score = decision$score,
        detail = decision$detail,
        stringsAsFactors = FALSE
      )
    })
    do.call(rbind, rows)
  }
  if (!isTRUE(parts$fit)) {
    arguments <- stats::setNames(rep(NA_character_, length(arguments)),
                                 names(arguments))
  }
  rows <- rbind(
    collect("1. states", parts$states$diagnostics$decisions),
    collect(
      "3. trajectories", parts$trajectories$diagnostics$decisions,
      overrides = c(labels = "trajectory_labels")
    )
  )
  if (is.null(rows)) {
    return(data.frame(
      step = character(0), setting = character(0), value = character(0),
      source = character(0), in_call = logical(0), criterion = character(0),
      score = numeric(0), detail = character(0), stringsAsFactors = FALSE
    ))
  }
  rows[!is.na(rows$setting), , drop = FALSE]
}

#' Report the Pipeline a Fit Followed
#'
#' Prints the whole analysis as it ran: the data and the roles it used, each
#' of the four steps with the options that applied, and every automated
#' decision with the basis for it, so a fit can be described without reading
#' its settings back by hand.
#'
#' Each setting is marked by where its value came from: `argument` when the
#' call named it, `labels` when labels fixed a count, `selected` when the
#' package compared candidates (the criterion and its value are reported),
#' `model` when a two-level engine estimated it, and `default` otherwise.
#'
#' @param x A `vasstra` fit, or any step object: the result of [states()],
#'   [sequences()], [trajectories()] or [describe()]. A step object reports
#'   the steps that have run and says which are still to come, and reaches
#'   back through its source, so a description reports the whole chain.
#'
#' @return An object of class `vasstra_methods`, which prints the report and
#'   carries the same decisions as a data frame in `$decisions`, one row per
#'   setting.
#'
#' @seealso [evaluate()] for the comparison behind a selected count, and
#'   [fit_indices()] for the fit statistics themselves.
#'
#' @examples
#' data("engagement", package = "VaSSTra")
#' fit <- vasstra(engagement, n_states = 3, n_trajectories = 3,
#'                lpa_model = "EEI", n_start = 5L)
#' report_methods(fit)
#' @export
report_methods <- function(x) {
  if (!inherits(x, c("vasstra", "vasstra_states", "vasstra_sequences",
                     "vasstra_trajectories", "vasstra_description"))) {
    stop(
      paste0(
        "`x` must be a vasstra fit or a step result from states(), ",
        "sequences(), trajectories() or describe()."
      ),
      call. = FALSE
    )
  }
  parts <- .vasstra_pipeline_parts(x)
  structure(
    list(
      decisions = .vasstra_decision_rows(parts),
      settings = parts$settings,
      diagnostics = parts$diagnostics,
      states = parts$states,
      sequences = parts$sequences,
      trajectories = parts$trajectories,
      description = parts$description,
      partial = !isTRUE(parts$fit),
      versions = c(
        VaSSTra = as.character(utils::packageVersion("VaSSTra")),
        latents = tryCatch(
          as.character(utils::packageVersion("latents")),
          error = function(condition) NA_character_
        ),
        Nestimate = tryCatch(
          as.character(utils::packageVersion("Nestimate")),
          error = function(condition) NA_character_
        )
      )
    ),
    class = c("vasstra_methods", "list")
  )
}

# One decision as a sentence clause: "3 (selected by BIC = 15819.43)".
.vasstra_decision_phrase <- function(row) {
  basis <- switch(
    row$source,
    argument = "set by the call",
    labels = "fixed by the labels",
    selected = if (is.na(row$score)) {
      sprintf("selected by %s", toupper(row$criterion))
    } else {
      # Fixed notation, not `format()`, so a document that sets
      # `options(digits =)` cannot silently truncate the criterion.
      sprintf(
        "selected by %s = %s", toupper(row$criterion),
        formatC(row$score, format = "f",
                digits = if (abs(row$score) >= 100) 2L else 3L)
      )
    },
    model = "estimated by the model",
    default = "the default",
    `not applicable` = "not applicable",
    row$source
  )
  if (!is.na(row$detail) && nzchar(row$detail)) {
    basis <- paste0(basis, ", ", row$detail)
  }
  # A count a two-level model estimates can also have been fixed by the
  # call; both are worth saying.
  if (isTRUE(row$in_call) && !identical(row$source, "argument")) {
    basis <- paste0(basis, "; the call asked for this value")
  }
  basis
}

#' @export
print.vasstra_methods <- function(x, ...) {
  settings <- x$settings
  rows <- x$decisions
  say <- function(setting) {
    row <- rows[rows$setting == setting, , drop = FALSE]
    if (nrow(row) == 0L) {
      return(NULL)
    }
    row <- row[1L, ]
    cat(sprintf(
      "    %-14s %-22s (%s)\n", setting, row$value,
      .vasstra_decision_phrase(row)
    ))
  }
  cat("VaSSTra pipeline\n")
  if (isTRUE(x$partial)) {
    cat("  (reported from a step result, not a complete `vasstra()` fit)\n")
  }
  cat("\n")
  cat(sprintf(
    "  Data          %s subjects, %s time points, %d indicators\n",
    x$diagnostics$n_subjects %||% "?", x$diagnostics$n_times %||% "?",
    length(settings$variables)
  ))
  cat(sprintf(
    "  Roles         id = %s, time = %s\n", settings$id, settings$time
  ))
  cat("\n  Step 1  variables to states\n")
  if (is.null(x$states)) {
    cat(sprintf(
      "    %-14s %s\n", "skipped",
      sprintf("the data carried the states in `%s`, so the analysis began at step 2",
              settings$state)
    ))
  } else {
    for (setting in c("engine", "lpa_model", "standardize", "missing",
                      "n_states", "labels")) {
      say(setting)
    }
  }
  cat("\n  Step 2  states to sequences\n")
  sequence_settings <- x$sequences$settings
  sequence_diagnostics <- x$sequences$diagnostics
  if (is.null(x$sequences)) {
    cat("    not run yet\n")
  } else {
  cat(sprintf(
    "    %-14s %d sequences of length %d\n",
    "aligned", x$diagnostics$n_subjects, x$diagnostics$n_times
  ))
  gaps <- sequence_diagnostics$n_structural_missing %||% 0L
  cat(sprintf(
    "    %-14s %s\n", "gaps",
    if (gaps == 0L) {
      "none: every subject was observed at every time point"
    } else {
      sprintf(
        "%d cell(s) of the subject-time grid, %s",
        gaps,
        switch(
          sequence_settings$missing %||% "error",
          explicit = sprintf("kept as the state \"%s\"",
                             sequence_settings$missing_label),
          keep = "left missing in the sequences",
          "refused"
        )
      )
    }
  ))
  }
  cat("\n  Step 3  sequences to trajectories\n")
  if (is.null(x$trajectories)) {
    cat("    not run yet\n")
  } else {
    for (setting in c("dissimilarity", "method", "n_trajectories")) {
      say(setting)
    }
  }
  cat("\n  Step 4  describing the trajectories\n")
  exposure <- x$description$settings
  if (is.null(x$description)) {
    cat("    not run yet\n")
  } else {
  cat(sprintf(
    "    %-14s %s\n", "positive",
    if (length(exposure$positive_states)) {
      paste(exposure$positive_states, collapse = ", ")
    } else {
      "none declared, so the exposure indices are NaN"
    }
  ))
  cat(sprintf(
    "    %-14s %s\n", "negative",
    if (length(exposure$negative_states)) {
      paste(exposure$negative_states, collapse = ", ")
    } else {
      "none declared"
    }
  ))
  }
  cat(sprintf("\n  Seed          %s\n", settings$seed %||% "unset"))
  cat(sprintf(
    "  Packages      VaSSTra %s, latents %s, Nestimate %s\n",
    x$versions[["VaSSTra"]], x$versions[["latents"]],
    x$versions[["Nestimate"]]
  ))
  invisible(x)
}

#' @export
as.data.frame.vasstra_methods <- function(x, ...) {
  x$decisions
}
