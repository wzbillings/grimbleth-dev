as_mantle_result <- function(x) {
  if (inherits(x, "grimbleth_sim")) {
    return(x$mantle)
  }
  if (!inherits(x, "grimbleth_mantle_sim")) {
    stop("`x` must be a mantle or combined Grimbleth simulation.", call. = FALSE)
  }
  x
}

snapshot_index <- function(x, snapshot) {
  if (identical(snapshot, "initial")) {
    return(1L)
  }
  if (identical(snapshot, "final")) {
    return(length(x$saved_steps))
  }
  if (length(snapshot) != 1L || is.na(snapshot) || !snapshot %in% x$saved_steps) {
    stop("`snapshot` must be 'initial', 'final', or a saved step number.", call. = FALSE)
  }
  match(snapshot, x$saved_steps)
}

#' Plot a temperature snapshot
#'
#' @param x A mantle or combined simulation.
#' @param snapshot `"initial"`, `"final"`, or a saved step number.
#'
#' @return A `ggplot` object.
#' @export
plot_temperature <- function(x, snapshot = "final") {
  x <- as_mantle_result(x)
  index <- snapshot_index(x, snapshot)
  field <- x$temperature[, , index, drop = FALSE]
  grid <- x$grid
  saved_step <- x$saved_steps[[index]]
  data <- tibble::tibble(
    x = rep(grid$x, each = grid$nz),
    z = rep(grid$z, times = grid$nx),
    temperature = as.vector(field)
  )

  ggplot2::ggplot(data, ggplot2::aes(x = x, y = z, fill = temperature)) +
    ggplot2::geom_raster() +
    ggplot2::scale_fill_viridis_c() +
    ggplot2::coord_equal(expand = FALSE) +
    ggplot2::labs(
      title = sprintf("Temperature at step %d", saved_step),
      x = "Horizontal position",
      y = "Height above lower boundary",
      fill = "Temperature"
    ) +
    ggplot2::theme_minimal()
}

#' Plot a surface elevation snapshot
#'
#' @param x A mantle or combined simulation.
#' @param snapshot `"initial"`, `"final"`, or a saved step number.
#'
#' @return A `ggplot` object.
#' @export
plot_elevation <- function(x, snapshot = "final") {
  x <- as_mantle_result(x)
  index <- snapshot_index(x, snapshot)
  grid <- x$grid
  saved_step <- x$saved_steps[[index]]
  elevation <- x$elevation[index, ]
  data <- tibble::tibble(
    x = grid$x,
    elevation = elevation
  )

  ggplot2::ggplot(data, ggplot2::aes(x = x, y = elevation)) +
    ggplot2::geom_hline(yintercept = 0, colour = "grey75") +
    ggplot2::geom_line(linewidth = 0.8, colour = "#6a3d2f") +
    ggplot2::labs(
      title = sprintf("Surface elevation at step %d", saved_step),
      x = "Horizontal position",
      y = "Elevation"
    ) +
    ggplot2::theme_minimal()
}

#' Plot simulated rainfall
#'
#' @param x A rainfall or combined simulation.
#'
#' @return A `ggplot` object.
#' @export
plot_rainfall <- function(x) {
  rainfall <- if (inherits(x, "grimbleth_sim")) x$rainfall_result else x
  if (!inherits(rainfall, "grimbleth_rainfall")) {
    stop("`x` must be a rainfall or combined Grimbleth simulation.", call. = FALSE)
  }
  data <- as_tibble.grimbleth_rainfall(rainfall)

  if (is.null(dim(rainfall$rainfall))) {
    if (inherits(x, "grimbleth_sim")) {
      data$x <- x$grid$x
    }
    return(
      ggplot2::ggplot(data, ggplot2::aes(x = x, y = rainfall)) +
        ggplot2::geom_area(fill = "#4f9bc6", alpha = 0.45) +
        ggplot2::geom_line(linewidth = 0.8, colour = "#24658a") +
        ggplot2::labs(
          title = sprintf("Rainfall with %sward wind", rainfall$params$wind),
          x = "Horizontal position",
          y = "Rainfall"
        ) +
        ggplot2::theme_minimal()
    )
  }

  ggplot2::ggplot(data, ggplot2::aes(x = column, y = row, fill = rainfall)) +
    ggplot2::geom_raster() +
    ggplot2::scale_fill_viridis_c() +
    ggplot2::coord_equal(expand = FALSE) +
    ggplot2::labs(
      title = sprintf("Rainfall with %sward wind", rainfall$params$wind),
      x = "Column",
      y = "Row",
      fill = "Rainfall"
    ) +
    ggplot2::theme_minimal()
}
