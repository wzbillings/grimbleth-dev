#' Simulate mantle convection, surface elevation, and rainfall
#'
#' This convenience wrapper runs the compiled mantle model and then applies the
#' rainfall model to the final elevation profile.
#'
#' @param grid A grid from [new_simulation_grid()].
#' @param mantle Parameters from [mantle_params()].
#' @param rainfall Parameters from [rainfall_params()]. One-dimensional terrain
#'   supports east or west wind.
#' @param n_steps Number of mantle time steps.
#' @param save_every Mantle snapshot interval.
#' @param seed Optional seed. Rainfall uses the next integer seed so its random
#'   stream is separate from the initial thermal perturbation.
#'
#' @return An object of class `grimbleth_sim` with direct access to temperature,
#'   elevation, rainfall, moisture, velocity, metadata, and component results.
#' @examples
#' result <- simulate_landscape(
#'   grid = new_simulation_grid(12, 8),
#'   mantle = mantle_params(rayleigh = 4, time_step = 0.005),
#'   n_steps = 5,
#'   save_every = 5,
#'   seed = 1
#' )
#' result
#' @export
simulate_landscape <- function(
    grid = new_simulation_grid(64, 32),
    mantle = mantle_params(),
    rainfall = rainfall_params(),
    n_steps = 200L,
    save_every = 20L,
    seed = NULL) {
  seed <- check_seed(seed)
  mantle_result <- simulate_mantle_convection(
    grid = grid,
    params = mantle,
    n_steps = n_steps,
    save_every = save_every,
    seed = seed
  )
  rainfall_seed <- if (is.null(seed)) {
    NULL
  } else {
    as.integer((as.double(seed) + 1) %% .Machine$integer.max)
  }
  rainfall_result <- simulate_rainfall(
    heightmap = mantle_result$elevation[nrow(mantle_result$elevation), ],
    params = rainfall,
    seed = rainfall_seed
  )

  structure(
    list(
      grid = grid,
      params = list(mantle = mantle, rainfall = rainfall),
      temperature = mantle_result$temperature,
      elevation = mantle_result$elevation,
      rainfall = rainfall_result$rainfall,
      moisture = rainfall_result$moisture,
      velocity = mantle_result$velocity,
      streamfunction = mantle_result$streamfunction,
      saved_steps = mantle_result$saved_steps,
      saved_times = mantle_result$saved_times,
      diagnostics = mantle_result$diagnostics,
      metadata = list(
        model = "stylized Darcy-Boussinesq terrain and rainfall",
        version = "0.1.0",
        units = "arbitrary simulation units",
        mantle_seed = seed,
        rainfall_seed = rainfall_seed
      ),
      mantle = mantle_result,
      rainfall_result = rainfall_result
    ),
    class = "grimbleth_sim"
  )
}

#' @export
print.grimbleth_sim <- function(x, ...) {
  cat(sprintf(
    "<grimbleth_sim> %d x %d mantle grid; %d snapshots; %s wind\n",
    x$grid$nx,
    x$grid$nz,
    length(x$saved_steps),
    x$params$rainfall$wind
  ))
  invisible(x)
}
