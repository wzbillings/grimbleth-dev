test_that("the landscape wrapper returns all modeled components", {
  sim <- simulate_landscape(
    grid = new_simulation_grid(12, 8),
    mantle = mantle_params(rayleigh = 5, time_step = 0.01),
    rainfall = rainfall_params(noise_sd = 0.05),
    n_steps = 4,
    save_every = 2,
    seed = 123
  )

  expect_s3_class(sim, "grimbleth_sim")
  expect_equal(dim(sim$temperature), c(8, 12, 3))
  expect_equal(dim(sim$elevation), c(3, 12))
  expect_length(sim$rainfall, 12)
  expect_true(all(is.finite(sim$rainfall)))
  expect_named(sim$metadata, c("model", "version", "units", "mantle_seed", "rainfall_seed"))
})

test_that("the landscape wrapper is deterministic for a fixed seed", {
  args <- list(
    grid = new_simulation_grid(10, 7),
    mantle = mantle_params(rayleigh = 4, time_step = 0.01),
    rainfall = rainfall_params(noise_sd = 0.1),
    n_steps = 3,
    save_every = 2,
    seed = 8
  )

  first <- do.call(simulate_landscape, args)
  second <- do.call(simulate_landscape, args)

  expect_identical(first$temperature, second$temperature)
  expect_identical(first$elevation, second$elevation)
  expect_identical(first$rainfall, second$rainfall)
})

test_that("tidy coercions expose inspectable simulation values", {
  sim <- simulate_landscape(
    grid = new_simulation_grid(8, 6),
    mantle = mantle_params(rayleigh = 2, time_step = 0.01),
    n_steps = 2,
    save_every = 1,
    seed = 3
  )

  temperature <- tibble::as_tibble(sim, component = "temperature")
  elevation <- tibble::as_tibble(sim, component = "elevation")
  rainfall <- tibble::as_tibble(sim, component = "rainfall")

  expect_s3_class(temperature, "tbl_df")
  expect_equal(nrow(temperature), 8 * 6 * 3)
  expect_named(temperature, c("x", "z", "step", "time", "temperature"))
  expect_equal(nrow(elevation), 8 * 3)
  expect_named(elevation, c("x", "step", "time", "elevation"))
  expect_equal(nrow(rainfall), 8)
  expect_named(rainfall, c("x", "elevation", "rainfall", "moisture"))
})

test_that("plot helpers return ggplot objects", {
  sim <- simulate_landscape(
    grid = new_simulation_grid(8, 6),
    mantle = mantle_params(rayleigh = 2, time_step = 0.01),
    n_steps = 2,
    save_every = 1,
    seed = 3
  )

  expect_s3_class(plot_temperature(sim, snapshot = "initial"), "ggplot")
  expect_s3_class(plot_temperature(sim, snapshot = "final"), "ggplot")
  expect_s3_class(plot_elevation(sim), "ggplot")
  expect_s3_class(plot_rainfall(sim), "ggplot")
})

test_that("matrix rainfall has tidy and mapped plotting methods", {
  result <- simulate_rainfall(
    matrix(seq_len(20), 5, 4),
    rainfall_params(wind = "north")
  )
  tidy <- tibble::as_tibble(result)

  expect_equal(nrow(tidy), 20)
  expect_named(tidy, c("row", "column", "elevation", "rainfall", "moisture"))
  expect_s3_class(plot_rainfall(result), "ggplot")
})
