test_that("mantle simulation returns finite fields with expected dimensions", {
  grid <- new_simulation_grid(12, 8)
  sim <- simulate_mantle_convection(
    grid,
    mantle_params(rayleigh = 5, time_step = 0.01),
    n_steps = 5,
    save_every = 2,
    seed = 10
  )

  expect_s3_class(sim, "grimbleth_mantle_sim")
  expect_equal(dim(sim$temperature), c(8, 12, 4))
  expect_equal(dim(sim$elevation), c(4, 12))
  expect_equal(dim(sim$velocity$u), c(8, 12))
  expect_equal(dim(sim$velocity$w), c(8, 12))
  expect_equal(dim(sim$streamfunction), c(8, 12))
  expect_equal(sim$saved_steps, c(0L, 2L, 4L, 5L))
  expect_true(all(is.finite(sim$temperature)))
  expect_true(all(is.finite(sim$elevation)))
})

test_that("short runs save their initial and final states", {
  sim <- simulate_mantle_convection(
    new_simulation_grid(8, 6),
    mantle_params(rayleigh = 0, perturbation_sd = 0),
    n_steps = 5
  )

  expect_equal(sim$saved_steps, c(0L, 5L))
  expect_equal(dim(sim$temperature), c(6, 8, 2))
})

test_that("mantle simulation is deterministic for a fixed seed", {
  grid <- new_simulation_grid(10, 7)
  params <- mantle_params(rayleigh = 8, time_step = 0.01)

  first <- simulate_mantle_convection(grid, params, 4, 2, seed = 99)
  second <- simulate_mantle_convection(grid, params, 4, 2, seed = 99)

  expect_identical(first$temperature, second$temperature)
  expect_identical(first$elevation, second$elevation)
})

test_that("thermal boundary conditions are respected", {
  grid <- new_simulation_grid(10, 8)
  params <- mantle_params(
    rayleigh = 0,
    thermal_diffusivity = 0.05,
    time_step = 0.01,
    bottom_temperature = 1,
    top_temperature = 0
  )
  sim <- simulate_mantle_convection(grid, params, 3, 1, seed = 1)

  for (snapshot in seq_len(dim(sim$temperature)[3])) {
    field <- sim$temperature[, , snapshot]
    expect_equal(field[1, ], rep(1, grid$nx), tolerance = 1e-12)
    expect_equal(field[, 1], field[, 2], tolerance = 1e-12)
    expect_equal(field[, grid$nx], field[, grid$nx - 1L], tolerance = 1e-12)
  }
  expect_gte(min(sim$temperature), -0.1)
  expect_lte(max(sim$temperature), 1.1)
})

test_that("surface cooling lowers a warm upper boundary", {
  grid <- new_simulation_grid(8, 6)
  initial <- matrix(0.5, nrow = grid$nz, ncol = grid$nx)
  initial[1, ] <- 1
  initial[grid$nz, ] <- 0.8
  params <- mantle_params(
    rayleigh = 0,
    thermal_diffusivity = 0,
    surface_cooling = 1,
    time_step = 0.05,
    perturbation_sd = 0
  )
  sim <- simulate_mantle_convection(
    grid, params, 1, 1,
    initial_temperature = initial
  )

  expect_lt(mean(sim$temperature[grid$nz, , 2]), 0.8)
})

test_that("warm anomalies rise and cold anomalies sink", {
  grid <- new_simulation_grid(15, 11)
  base <- outer(seq(1, 0, length.out = grid$nz), rep(1, grid$nx))
  center_z <- 6L
  center_x <- 8L
  warm <- cold <- base
  warm[center_z, center_x] <- warm[center_z, center_x] + 0.5
  cold[center_z, center_x] <- cold[center_z, center_x] - 0.5
  params <- mantle_params(
    rayleigh = 20,
    thermal_diffusivity = 0,
    surface_cooling = 0,
    time_step = 0.001,
    perturbation_sd = 0,
    uplift_rate = 0,
    thermal_uplift_rate = 0
  )

  warm_sim <- simulate_mantle_convection(
    grid, params, 1, 1,
    initial_temperature = warm
  )
  cold_sim <- simulate_mantle_convection(
    grid, params, 1, 1,
    initial_temperature = cold
  )

  expect_gt(warm_sim$velocity$w[center_z, center_x], 0)
  expect_lt(cold_sim$velocity$w[center_z, center_x], 0)
})

test_that("large requested steps trigger reported adaptive substeps", {
  grid <- new_simulation_grid(8, 6)
  params <- mantle_params(
    rayleigh = 0,
    thermal_diffusivity = 1,
    time_step = 1,
    perturbation_sd = 0
  )

  expect_warning(
    sim <- simulate_mantle_convection(grid, params, 1, 1),
    "internal substeps"
  )
  expect_gt(sim$diagnostics$max_substeps_used, 1)
})

test_that("successive streamfunction solves use a warm start", {
  grid <- new_simulation_grid(15, 11)
  initial <- outer(seq(1, 0, length.out = grid$nz), rep(1, grid$nx))
  initial[6, 8] <- initial[6, 8] + 0.25
  params <- mantle_params(
    rayleigh = 10,
    thermal_diffusivity = 0,
    surface_cooling = 0,
    time_step = 1e-10,
    perturbation_sd = 0,
    poisson_tolerance = 1e-8,
    poisson_max_iter = 2000,
    uplift_rate = 0,
    thermal_uplift_rate = 0,
    elevation_smoothing = 0,
    erosion_rate = 0
  )
  sim <- simulate_mantle_convection(
    grid,
    params,
    n_steps = 2,
    save_every = 2,
    initial_temperature = initial
  )

  iterations <- sim$diagnostics$poisson_iterations
  expect_gte(length(iterations), 3)
  expect_lt(iterations[[2]], iterations[[1]])
})
