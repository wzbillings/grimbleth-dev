rainfall_sweep <- function(height, params) {
  n <- length(height)
  rainfall <- numeric(n)
  moisture <- numeric(n)
  incoming <- 1

  for (i in seq_len(n)) {
    slope <- if (i == 1L) 0 else height[[i]] - height[[i - 1L]]
    enhancement <- 1 + params$orographic_strength * max(slope, 0)
    moisture[[i]] <- incoming
    rainfall[[i]] <- max(
      params$min_rainfall,
      params$base_rainfall * incoming * enhancement
    )
    incoming <- incoming * exp(-params$depletion_rate * enhancement)
  }

  list(rainfall = rainfall, moisture = moisture)
}

rainfall_matrix <- function(heightmap, params) {
  nr <- nrow(heightmap)
  nc <- ncol(heightmap)
  rainfall <- matrix(0, nr, nc)
  moisture <- matrix(0, nr, nc)

  if (params$wind %in% c("east", "west")) {
    order <- if (params$wind == "east") seq_len(nc) else rev(seq_len(nc))
    for (row in seq_len(nr)) {
      swept <- rainfall_sweep(heightmap[row, order], params)
      rainfall[row, order] <- swept$rainfall
      moisture[row, order] <- swept$moisture
    }
  } else {
    order <- if (params$wind == "north") seq_len(nr) else rev(seq_len(nr))
    for (column in seq_len(nc)) {
      swept <- rainfall_sweep(heightmap[order, column], params)
      rainfall[order, column] <- swept$rainfall
      moisture[order, column] <- swept$moisture
    }
  }

  list(rainfall = rainfall, moisture = moisture)
}

#' Simulate topography-sensitive rainfall
#'
#' Moisture is swept from the upwind edge across a surface profile or matrix.
#' Positive upwind slopes enhance precipitation, and precipitation progressively
#' depletes the moisture proxy to create a rain shadow. For matrices, rows are
#' west-to-east transects and columns are south-to-north transects.
#'
#' @param heightmap Numeric elevation profile or matrix.
#' @param params An object returned by [rainfall_params()].
#' @param seed Optional non-negative integer seed for rainfall noise. Seeded calls
#'   preserve the caller's random-number state.
#'
#' @return An object of class `grimbleth_rainfall` containing rainfall, incoming
#'   moisture, the heightmap, settings, and seed.
#' @examples
#' terrain <- c(0, 0.5, 1.5, 2, 1, 0)
#' simulate_rainfall(terrain, rainfall_params(wind = "east"), seed = 1)
#' @export
simulate_rainfall <- function(heightmap, params = rainfall_params(), seed = NULL) {
  if (!inherits(params, "grimbleth_rainfall_params")) {
    stop("`params` must be created by `rainfall_params()`.", call. = FALSE)
  }
  seed <- check_seed(seed)
  if (!is.numeric(heightmap) || length(heightmap) == 0L || any(!is.finite(heightmap))) {
    stop("`heightmap` must contain finite numeric elevations.", call. = FALSE)
  }
  if (length(dim(heightmap)) > 2L) {
    stop("`heightmap` must be a numeric profile or matrix.", call. = FALSE)
  }

  is_profile <- is.null(dim(heightmap))
  if (is_profile && !params$wind %in% c("east", "west")) {
    stop("One-dimensional profiles support only east or west wind.", call. = FALSE)
  }

  swept <- if (is_profile) {
    order <- if (params$wind == "east") seq_along(heightmap) else rev(seq_along(heightmap))
    directional <- rainfall_sweep(heightmap[order], params)
    rainfall <- moisture <- numeric(length(heightmap))
    rainfall[order] <- directional$rainfall
    moisture[order] <- directional$moisture
    list(rainfall = rainfall, moisture = moisture)
  } else {
    rainfall_matrix(heightmap, params)
  }

  if (params$noise_sd > 0) {
    multiplier <- with_seed(
      seed,
      stats::rlnorm(
        length(swept$rainfall),
        meanlog = -0.5 * params$noise_sd^2,
        sdlog = params$noise_sd
      )
    )
    swept$rainfall[] <- pmax(
      params$min_rainfall,
      swept$rainfall * multiplier
    )
  }

  structure(
    list(
      rainfall = swept$rainfall,
      moisture = swept$moisture,
      heightmap = heightmap,
      params = params,
      seed = seed
    ),
    class = "grimbleth_rainfall"
  )
}

#' @export
print.grimbleth_rainfall <- function(x, ...) {
  dimensions <- if (is.null(dim(x$rainfall))) {
    sprintf("%d-cell profile", length(x$rainfall))
  } else {
    paste(dim(x$rainfall), collapse = " x ")
  }
  cat(sprintf("<grimbleth_rainfall> %s; wind = %s\n", dimensions, x$params$wind))
  invisible(x)
}
