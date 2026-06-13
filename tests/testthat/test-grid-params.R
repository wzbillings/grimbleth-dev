test_that("simulation grids expose validated coordinates", {
  grid <- new_simulation_grid(nx = 6, nz = 4, dx = 2, dz = 3)

  expect_s3_class(grid, "grimbleth_grid")
  expect_equal(grid$nx, 6L)
  expect_equal(grid$nz, 4L)
  expect_equal(grid$x, seq(0, 10, by = 2))
  expect_equal(grid$z, seq(0, 9, by = 3))
  expect_error(new_simulation_grid(2, 4), "at least 3")
  expect_error(new_simulation_grid(4, 4, dx = 0), "positive")
})

test_that("grid dimensions beyond the integer range fail cleanly", {
  expect_error(
    new_simulation_grid(as.double(.Machine$integer.max) + 1, 4),
    "whole number"
  )
})

test_that("parameter constructors validate and classify settings", {
  mantle <- mantle_params(time_step = 0.02, rayleigh = 80)
  rain <- rainfall_params(wind = "west", noise_sd = 0.1)

  expect_s3_class(mantle, "grimbleth_mantle_params")
  expect_s3_class(rain, "grimbleth_rainfall_params")
  expect_equal(mantle$time_step, 0.02)
  expect_equal(mantle$rayleigh, 80)
  expect_equal(rain$wind, "west")
  expect_error(mantle_params(thermal_diffusivity = -1), "non-negative")
  expect_error(rainfall_params(wind = "up"), "wind")
})
