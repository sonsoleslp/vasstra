# Shared palette and panel styling for VaSSTra base-graphics plots.

.vasstra_palette <- function(n) {
  stopifnot(is.numeric(n), length(n) == 1L, n >= 1L)
  base_colors <- c(
    "#0072B2", "#D55E00", "#009E73", "#CC79A7",
    "#E69F00", "#56B4E9", "#999999", "#F0E442"
  )
  if (n <= length(base_colors)) {
    return(base_colors[seq_len(n)])
  }
  grDevices::hcl.colors(n, "Dark 3")
}

# Group colours for an evaluation panel. Trajectory groups get a palette
# distinct from the state palette, so the two evaluation rows are not read as
# corresponding groupings; states keep the shared VaSSTra palette.
.vasstra_unit_palette <- function(unit, n) {
  stopifnot(is.numeric(n), length(n) == 1L, n >= 1L)
  if (identical(unit, "trajectories")) {
    base_colors <- c(
      "#7570B3", "#E7298A", "#E6AB02", "#66A61E", "#A6761D", "#666666"
    )
    if (n <= length(base_colors)) {
      return(base_colors[seq_len(n)])
    }
    return(grDevices::hcl.colors(n, "Dark 3"))
  }
  .vasstra_palette(n)
}

# Resolve the palette for a plot in `states` order: an explicit `colors`
# argument wins; otherwise a palette stored on the fit (named by state) is
# reused; otherwise the default VaSSTra palette.
.vasstra_resolve_palette <- function(colors, stored, states) {
  if (!is.null(colors)) {
    return(colors)
  }
  default <- .vasstra_palette(length(states))
  if (is.null(stored)) {
    return(default)
  }
  # Fill any state the stored palette does not name (e.g. a "Missing" band)
  # from the default palette.
  resolved <- unname(stored[states])
  resolved[is.na(resolved)] <- default[is.na(resolved)]
  resolved
}

.vasstra_accent <- "#0072B2"
.vasstra_accent_secondary <- "#D55E00"

# Nestimate's sequence_plot() sorts states alphabetically and assigns
# `state_colors` positionally to that order, ignoring factor levels. VaSSTra
# takes colors in its own state order, so they must be re-aligned by name or
# every state is drawn in another state's color.
.vasstra_sequence_colors <- function(colors, states, sequence_data) {
  if (is.null(colors)) {
    return(NULL)
  }
  stopifnot(is.character(states), length(colors) == length(states))
  named <- stats::setNames(as.character(colors), states)
  observed <- sort(unique(as.character(unlist(
    sequence_data,
    use.names = FALSE
  ))))
  observed <- observed[!is.na(observed)]
  unname(named[observed])
}

# Apply the shared axis and title style; callers restore the returned value.
.vasstra_style_par <- function() {
  graphics::par(
    mgp = c(2.4, 0.6, 0),
    tcl = -0.25,
    las = 1,
    bty = "L",
    cex.axis = 0.9,
    col.axis = "grey25",
    col.lab = "grey15",
    font.main = 1,
    cex.main = 1.1,
    col.main = "grey10"
  )
}

.vasstra_grid_horizontal <- function() {
  limits <- graphics::par("usr")
  graphics::abline(
    h = pretty(limits[3:4], n = 5L),
    col = "grey92",
    lwd = 0.8
  )
}

# Nudge overlapping label positions apart while preserving their order.
.vasstra_spread_positions <- function(values, gap) {
  stopifnot(is.numeric(values), is.numeric(gap), length(gap) == 1L)
  if (length(values) <= 1L) {
    return(values)
  }
  ordered_index <- order(values)
  sorted <- values[ordered_index]
  spread <- Reduce(
    function(done, value) c(done, max(value, done[[length(done)]] + gap)),
    sorted[-1L],
    init = sorted[[1L]]
  )
  result <- numeric(length(values))
  result[ordered_index] <- spread
  result
}

# One evaluation panel: the selection curve of the compared metric.
.vasstra_evaluation_curve <- function(x, color, main, ...) {
  stopifnot(inherits(x, "vasstra_evaluation"))
  candidates <- x$candidates
  counts <- candidates[[x$size_column]]
  values <- candidates$silhouette
  finite <- is.finite(values)
  y_limits <- range(values[finite])
  if (diff(y_limits) == 0) {
    y_limits <- y_limits + c(-0.05, 0.05)
  } else {
    y_limits <- y_limits + diff(y_limits) * c(-0.1, 0.18)
  }
  graphics::plot(
    NA_real_,
    NA_real_,
    xlim = range(counts),
    ylim = y_limits,
    xaxt = "n",
    xlab = sprintf("Number of %s", x$unit),
    ylab = "Average silhouette",
    main = main,
    ...
  )
  .vasstra_grid_horizontal()
  graphics::axis(1, at = sort(unique(counts)))
  ordered <- order(counts)
  graphics::lines(
    counts[ordered],
    values[ordered],
    col = color,
    lwd = 2.2
  )
  graphics::points(
    counts[ordered],
    values[ordered],
    pch = 19,
    col = color,
    cex = 0.95
  )
  best <- candidates$best & finite
  if (any(best)) {
    graphics::points(
      counts[best],
      values[best],
      pch = 21,
      bg = NA,
      col = color,
      lwd = 1.8,
      cex = 1.8
    )
  }
  fitted_rows <- candidates$fitted & finite
  if (any(fitted_rows)) {
    graphics::points(
      counts[fitted_rows],
      values[fitted_rows],
      pch = 19,
      col = .vasstra_accent_secondary,
      cex = 1.15
    )
    graphics::points(
      counts[fitted_rows],
      values[fitted_rows],
      pch = 21,
      bg = NA,
      col = .vasstra_accent_secondary,
      lwd = 1.8,
      cex = 1.8
    )
    graphics::text(
      counts[fitted_rows],
      values[fitted_rows],
      labels = "fitted",
      pos = 3,
      offset = 0.75,
      cex = 0.8,
      col = .vasstra_accent_secondary
    )
  }
  invisible(candidates)
}

# One evaluation panel: mean silhouette width per fitted cluster.
.vasstra_evaluation_silhouette <- function(x, colors, main, ...) {
  stopifnot(inherits(x, "vasstra_evaluation"))
  clusters <- x$clusters
  labels <- as.character(clusters[[1L]])
  values <- clusters$silhouette
  x_limits <- range(c(0, values, x$fitted$silhouette))
  x_limits <- x_limits + diff(x_limits) * c(0, 0.22)
  positions <- graphics::barplot(
    rev(values),
    names.arg = rev(labels),
    horiz = TRUE,
    col = rev(colors),
    border = NA,
    xlim = x_limits,
    xlab = "Mean silhouette width",
    main = main,
    ...
  )
  graphics::abline(
    v = x$fitted$silhouette,
    col = "grey40",
    lty = 3,
    lwd = 1.2
  )
  inside <- rev(values) > 0.3 * max(x_limits)
  graphics::text(
    x = rev(values),
    y = positions,
    labels = formatC(rev(values), format = "f", digits = 2),
    pos = ifelse(inside, 2L, 4L),
    cex = 0.8,
    col = ifelse(inside, "white", "grey25"),
    xpd = TRUE
  )
  invisible(clusters)
}

# One evaluation panel: fitted cluster sizes with counts and percentages.
.vasstra_evaluation_sizes <- function(x, colors, main, ...) {
  stopifnot(inherits(x, "vasstra_evaluation"))
  clusters <- x$clusters
  labels <- as.character(clusters[[1L]])
  counts <- clusters$n
  positions <- graphics::barplot(
    counts,
    names.arg = labels,
    col = colors,
    border = NA,
    ylim = c(0, max(counts) * 1.22),
    ylab = "Group size",
    main = main,
    ...
  )
  graphics::text(
    x = positions,
    y = counts,
    labels = sprintf("%d (%.0f%%)", counts, 100 * clusters$proportion),
    pos = 3,
    cex = 0.8,
    col = "grey25",
    xpd = TRUE
  )
  invisible(clusters)
}

# Which state each of the model's profiles became, as a named character
# vector indexed by the profile number. VaSSTra orders and names the states
# itself, so the model's numbering is not the plotted order.
.vasstra_profile_state_map <- function(x) {
  stopifnot(inherits(x, "vasstra_states"))
  assignments <- x$model$vasstra_assignments
  profile_order <- x$model$vasstra_profile_order
  labels <- as.data.frame(x)[[x$settings$state]]
  if (is.null(assignments) || is.null(profile_order) ||
      length(assignments) != length(labels)) {
    return(NULL)
  }
  counts <- table(index = as.character(assignments), state = labels)
  by_index <- stats::setNames(
    colnames(counts)[max.col(counts, ties.method = "first")],
    rownames(counts)
  )
  # `vasstra_assignments` counts in VaSSTra's state order; the engine numbers
  # its profiles differently, and `vasstra_profile_order` is that mapping.
  indices <- as.character(seq_along(profile_order))
  if (!all(indices %in% names(by_index))) {
    return(NULL)
  }
  stats::setNames(unname(by_index[indices]), as.character(profile_order))
}

# Which trajectory each of the model's group classes became, as a character
# vector named by the class number. VaSSTra relabels the classes by their
# modal-state signature (see `.vasstra_relabel_assignments()`), so the two
# numberings are a permutation of one another, not the same order.
.vasstra_class_trajectory_map <- function(states, trajectories) {
  if (!inherits(states, "vasstra_states") ||
      !inherits(trajectories, "vasstra_trajectories")) {
    return(NULL)
  }
  membership <- trajectories$membership
  # The membership frame is the subject column followed by `trajectory`; the
  # trajectory settings do not repeat the id, so take it from the states.
  id <- states$settings$id
  if (is.null(membership) || is.null(membership$trajectory) ||
      is.null(id) || !id %in% names(membership)) {
    return(NULL)
  }
  classes <- tryCatch(
    .vasstra_fit_trajectory_classes(states$model, membership[[id]])$classes,
    error = function(condition) NULL
  )
  if (is.null(classes) || length(classes) != nrow(membership)) {
    return(NULL)
  }
  counts <- table(class = as.character(classes),
                  trajectory = as.character(membership$trajectory))
  map <- stats::setNames(
    colnames(counts)[max.col(counts, ties.method = "first")],
    rownames(counts)
  )
  # Carry the fit's own trajectory order, so the blocks read in it.
  attr(map, "order") <- levels(membership$trajectory)
  map
}

# latents' own sequence view, restyled with VaSSTra's state names, state
# order, palette and trajectory names. Only the two-level engines carry the
# subject grouping it needs: `lpa()` and `lca()` take no `id`, so their rows
# would each be one observation rather than one subject's sequence.
.vasstra_latents_sequence_plot <- function(x, colors = NULL,
                                           trajectory_labels = NULL,
                                           cell_labels = TRUE,
                                           main = NULL, subtitle = NULL) {
  stopifnot(inherits(x, "vasstra_states"))
  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("`type = \"sequences\"` needs the ggplot2 package.", call. = FALSE)
  }
  if (!isTRUE(x$settings$engine %in% .vasstra_two_level_engines())) {
    stop(
      paste0(
        "`type = \"sequences\"` draws latents' view, which needs a two-level ",
        "engine (multilpa, multilca or lta) because the single-level models ",
        "carry no subject. Use `plot(fit$sequences)` for VaSSTra's own ",
        "sequence views."
      ),
      call. = FALSE
    )
  }
  plot <- latents::plot_sequences(
    x$model, cell_labels = cell_labels, main = main, subtitle = subtitle
  )
  map <- .vasstra_profile_state_map(x)
  if (is.null(map)) {
    return(plot)
  }
  frame <- as.data.frame(x)
  states <- levels(frame[[x$settings$state]])
  shares <- round(100 * prop.table(table(frame[[x$settings$state]])))
  named <- stats::setNames(
    sprintf("%s (%d%%)", states, as.integer(shares[states])), states
  )
  data <- plot$data
  cell_state <- unname(map[as.character(data$profile)])
  data$profile_label <- factor(
    unname(named[cell_state]), levels = unname(named)
  )
  # The printed number is the model's profile; renumber it to the plotted
  # state order so cells and legend agree.
  if (!is.null(data$cell_text)) {
    numbered <- !is.na(cell_state) & grepl("^[0-9]+$", data$cell_text)
    data$cell_text[numbered] <-
      as.character(match(cell_state[numbered], states))
  }
  if (!is.null(trajectory_labels) && !is.null(data$class_label)) {
    # `trajectory_labels` is named by the model's class number, because
    # VaSSTra's trajectory order is a permutation of the model's.
    current <- levels(data$class_label)
    numbers <- sub("^[^0-9]*([0-9]+).*$", "\\1", current)
    renamed <- unname(trajectory_labels[numbers])
    if (!anyNA(renamed) && !anyDuplicated(renamed)) {
      levels(data$class_label) <- renamed
      order <- attr(trajectory_labels, "order")
      if (!is.null(order) && all(renamed %in% order)) {
        data$class_label <- factor(
          as.character(data$class_label),
          levels = order[order %in% renamed]
        )
      }
    }
  }
  plot$data <- data
  palette <- .vasstra_resolve_palette(colors, x$state_colors, states)
  plot$scales$scales <- Filter(
    function(scale) !("fill" %in% scale$aesthetics), plot$scales$scales
  )
  plot +
    ggplot2::scale_fill_manual(
      values = stats::setNames(unname(palette), unname(named)), name = NULL
    ) +
    ggplot2::labs(x = x$settings$time)
}
