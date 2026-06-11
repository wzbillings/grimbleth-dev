test_that("rainfall preserves profile dimensions and seeded reproducibility", {
  height <- c(0, 0.5, 1.5, 2, 1, 0)
  params <- rainfall_params(noise_sd = 0.15)

  first <- simulate_rainfall(height, params, seed = 42)
  second <- simulate_rainfall(height, params, seed = 42)

  expect_s3_class(first, "grimbleth_rainfall")
  expect_length(first$rainfall, length(height))
  expect_identical(first$rainfall, second$rainfall)
  expect_true(all(is.finite(first$rainfall)))
  expect_true(all(first$rainfall >= 0))
})

test_that("rainfall responds to prevailing wind direction", {
  height <- c(0, 0, 1, 3, 2, 1, 0)
  east <- simulate_rainfall(
    height,
    rainfall_params(wind = "east", depletion_rate = 0.08)
  )
  west <- simulate_rainfall(
    height,
    rainfall_params(wind = "west", depletion_rate = 0.08)
  )

  expect_false(isTRUE(all.equal(east$rainfall, west$rainfall)))
})

test_that("windward slopes receive more rain than leeward slopes", {
  height <- c(0, 0, 1, 2, 3, 2, 1, 0)
  result <- simulate_rainfall(
    height,
    rainfall_params(
      wind = "east",
      orographic_strength = 2,
      depletion_rate = 0.05
    )
  )

  expect_gt(mean(result$rainfall[3:5]), mean(result$rainfall[6:8]))
})

test_that("rainfall supports cardinal winds over matrices", {
  height <- outer(seq(0, 2, length.out = 5), seq(0, 1, length.out = 4), `+`)
  east <- simulate_rainfall(height, rainfall_params(wind = "east"))
  north <- simulate_rainfall(height, rainfall_params(wind = "north"))

  expect_equal(dim(east$rainfall), dim(height))
  expect_equal(dim(north$rainfall), dim(height))
  expect_false(isTRUE(all.equal(east$rainfall, north$rainfall)))
  expect_error(
    simulate_rainfall(as.numeric(height), rainfall_params(wind = "north")),
    "profiles"
  )
})

test_that("seeded rainfall does not alter the caller RNG state", {
  set.seed(99)
  before <- .Random.seed
  simulate_rainfall(1:5, rainfall_params(noise_sd = 0.2), seed = 12)

  expect_identical(.Random.seed, before)
})
