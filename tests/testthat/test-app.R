# The Shiny app ships with the package but nothing exercised it, so a change
# to its server could only be caught by running it by hand.

test_that("the app fits and sizes the overview panel by trajectory count", {
  skip_if_not_installed("shiny")
  skip_if_not_installed("DT")
  skip_if_not_installed("bslib")
  data("engagement", package = "VaSSTra")
  variables <- attributes(engagement)$vasstra$variables
  app <- shiny::shinyAppFile(
    system.file("shiny", "vasstra_app", "app.R", package = "VaSSTra")
  )
  expect_s3_class(app, "shiny.appobj")

  captured <- list()
  shiny::testServer(app, {
    session$setInputs(
      data_source = "engagement", id = "user_id",
      time = "sequence_position", variables = variables, seed = 123,
      auto_all = FALSE, engine = "kmeans", n_states = "3",
      n_trajectories = "3", dissimilarity = "hamming",
      cluster_method = "pam", standardize = "none",
      state_labels = "", trajectory_labels = "",
      positive_states = character(0), negative_states = character(0),
      run = 1
    )
    fit <- fit_rv()
    captured$trajectories <<- nrow(fit$trajectories$cluster_summary)
    captured$height <<- .fit_grid_height(fit)
    captured$ui <<- paste(as.character(output$fit_grid_ui), collapse = " ")
    # The panel holds one row per trajectory, so its height has to follow
    # that count rather than a fixed number of pixels.
    captured$taller <<- .fit_grid_height(fit) <
      .fit_grid_height(local({
        bigger <- fit
        bigger$trajectories$cluster_summary <-
          fit$trajectories$cluster_summary[c(1, 1, 1, 1, 1, 1), , drop = FALSE]
        bigger
      }))
  })

  expect_identical(captured$trajectories, 3L)
  expect_gt(captured$height, 700)
  expect_match(captured$ui, "fit_grid")
  expect_true(captured$taller)
})
