mantle_component_tibble <- function(x, component) {
  grid <- x$grid
  n_saved <- length(x$saved_steps)
  saved_steps <- x$saved_steps
  saved_times <- x$saved_times
  temperature <- x$temperature
  elevation <- x$elevation
  velocity <- x$velocity

  if (component == "temperature") {
    return(tibble::tibble(
      x = rep(rep(grid$x, each = grid$nz), times = n_saved),
      z = rep(grid$z, times = grid$nx * n_saved),
      step = rep(saved_steps, each = grid$nx * grid$nz),
      time = rep(saved_times, each = grid$nx * grid$nz),
      temperature = as.vector(temperature)
    ))
  }
  if (component == "elevation") {
    return(tibble::tibble(
      x = rep(grid$x, times = n_saved),
      step = rep(saved_steps, each = grid$nx),
      time = rep(saved_times, each = grid$nx),
      elevation = as.vector(t(elevation))
    ))
  }

  tibble::tibble(
    x = rep(grid$x, each = grid$nz),
    z = rep(grid$z, times = grid$nx),
    u = as.vector(velocity$u),
    w = as.vector(velocity$w)
  )
}

#' Convert mantle results to a tibble
#'
#' @param x A `grimbleth_mantle_sim` object.
#' @param ... Unused.
#' @param component One of `"temperature"`, `"elevation"`, or `"velocity"`.
#'
#' @return A tibble in long form.
#' @export
as_tibble.grimbleth_mantle_sim <- function(
    x, ...,
    component = c("temperature", "elevation", "velocity")) {
  component <- match.arg(component)
  mantle_component_tibble(x, component)
}

#' Convert rainfall results to a tibble
#'
#' @param x A `grimbleth_rainfall` object.
#' @param ... Unused.
#'
#' @return A tibble in long form.
#' @export
as_tibble.grimbleth_rainfall <- function(x, ...) {
  heightmap <- x$heightmap
  rainfall <- x$rainfall
  moisture <- x$moisture
  if (is.null(dim(x$rainfall))) {
    return(tibble::tibble(
      x = seq_along(rainfall) - 1L,
      elevation = as.numeric(heightmap),
      rainfall = as.numeric(rainfall),
      moisture = as.numeric(moisture)
    ))
  }

  nr <- nrow(x$rainfall)
  nc <- ncol(x$rainfall)
  tibble::tibble(
    row = rep(seq_len(nr), times = nc),
    column = rep(seq_len(nc), each = nr),
    elevation = as.vector(heightmap),
    rainfall = as.vector(rainfall),
    moisture = as.vector(moisture)
  )
}

#' Convert a combined landscape result to a tibble
#'
#' @param x A `grimbleth_sim` object.
#' @param ... Unused.
#' @param component One of `"temperature"`, `"elevation"`, `"velocity"`, or
#'   `"rainfall"`.
#'
#' @return A tibble in long form.
#' @export
as_tibble.grimbleth_sim <- function(
    x, ...,
    component = c("temperature", "elevation", "velocity", "rainfall")) {
  component <- match.arg(component)
  if (component == "rainfall") {
    result <- as_tibble.grimbleth_rainfall(x$rainfall_result)
    result$x <- x$grid$x
    return(result)
  }
  mantle_component_tibble(x$mantle, component)
}
