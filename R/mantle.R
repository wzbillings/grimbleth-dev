initialize_temperature <- function(grid, params, seed, initial_temperature) {
  if (!is.null(initial_temperature)) {
    if (!is.matrix(initial_temperature) ||
        !identical(dim(initial_temperature), c(grid$nz, grid$nx)) ||
        !is.numeric(initial_temperature) || any(!is.finite(initial_temperature))) {
      stop(
        sprintf("`initial_temperature` must be a finite %d by %d numeric matrix.", grid$nz, grid$nx),
        call. = FALSE
      )
    }
    temperature <- unname(initial_temperature)
  } else {
    profile <- seq(
      params$bottom_temperature,
      params$top_temperature,
      length.out = grid$nz
    )
    temperature <- outer(profile, rep(1, grid$nx))
    if (params$perturbation_sd > 0) {
      taper <- sin(pi * seq(0, 1, length.out = grid$nz))
      noise <- with_seed(
        seed,
        matrix(stats::rnorm(grid$nx * grid$nz), grid$nz, grid$nx)
      )
      temperature <- temperature + params$perturbation_sd * noise * taper
    }
  }

  temperature[1, ] <- params$bottom_temperature
  temperature[, 1] <- temperature[, 2]
  temperature[, grid$nx] <- temperature[, grid$nx - 1L]
  temperature
}

#' Simulate a stylized mantle convection cross-section
#'
#' The compiled core evolves temperature with first-order upwind advection and
#' centered diffusion. A Darcy--Boussinesq-style streamfunction approximation
#' creates an incompressible velocity field in which warm anomalies rise and
#' cool anomalies sink. The upper boundary loses heat through a linearized
#' radiative cooling term. This is an educational model in arbitrary units, not
#' a validated mantle dynamics solver.
#'
#' @param grid A grid from [new_simulation_grid()].
#' @param params Parameters from [mantle_params()].
#' @param n_steps Number of requested outer time steps.
#' @param save_every Snapshot interval in outer steps. Step zero and the final
#'   step are always saved.
#' @param seed Optional non-negative integer seed for the initial perturbation.
#' @param initial_temperature Optional `nz` by `nx` temperature matrix, with the
#'   hot lower boundary in row 1.
#' @param initial_elevation Optional numeric elevation profile of length `nx`.
#'
#' @return An object of class `grimbleth_mantle_sim`.
#' @examples
#' grid <- new_simulation_grid(12, 8)
#' result <- simulate_mantle_convection(
#'   grid,
#'   mantle_params(rayleigh = 4, time_step = 0.005),
#'   n_steps = 5,
#'   save_every = 5,
#'   seed = 1
#' )
#' result
#' @export
simulate_mantle_convection <- function(
    grid,
    params = mantle_params(),
    n_steps = 200L,
    save_every = 20L,
    seed = NULL,
    initial_temperature = NULL,
    initial_elevation = NULL) {
  if (!inherits(grid, "grimbleth_grid")) {
    stop("`grid` must be created by `new_simulation_grid()`.", call. = FALSE)
  }
  if (!inherits(params, "grimbleth_mantle_params")) {
    stop("`params` must be created by `mantle_params()`.", call. = FALSE)
  }
  n_steps <- check_whole_number(n_steps, "n_steps", 1L)
  save_every <- check_whole_number(save_every, "save_every", 1L)
  seed <- check_seed(seed)
  if (params$elevation_depth_cells > grid$nz - 2L) {
    stop("`elevation_depth_cells` must not exceed `grid$nz - 2`.", call. = FALSE)
  }

  temperature <- initialize_temperature(grid, params, seed, initial_temperature)
  if (is.null(initial_elevation)) {
    initial_elevation <- numeric(grid$nx)
  }
  if (!is.numeric(initial_elevation) || length(initial_elevation) != grid$nx ||
      any(!is.finite(initial_elevation))) {
    stop(sprintf("`initial_elevation` must contain %d finite values.", grid$nx), call. = FALSE)
  }

  intermediate_steps <- if (save_every <= n_steps) {
    seq.int(save_every, n_steps, by = save_every)
  } else {
    integer()
  }
  saved_steps <- sort(unique(c(0L, intermediate_steps, n_steps)))
  core <- cpp_mantle_simulation(
    temperature = temperature,
    elevation = as.numeric(initial_elevation),
    dx = grid$dx,
    dz = grid$dz,
    params = unclass(params),
    save_steps = saved_steps
  )

  if (core$diagnostics$max_substeps_used > 1L) {
    warning(
      sprintf(
        "Stability control used up to %d internal substeps per requested step.",
        core$diagnostics$max_substeps_used
      ),
      call. = FALSE
    )
  }
  if (core$diagnostics$poisson_failures > 0L) {
    warning(
      sprintf(
        "The streamfunction solver reached its iteration limit %d time(s).",
        core$diagnostics$poisson_failures
      ),
      call. = FALSE
    )
  }

  span <- params$bottom_temperature - params$top_temperature
  tolerance <- max(1e-8, 0.1 * span)
  if (core$diagnostics$min_temperature < params$top_temperature - tolerance ||
      core$diagnostics$max_temperature > params$bottom_temperature + tolerance) {
    warning(
      "Temperature moved outside the configured boundary range by more than 10%.",
      call. = FALSE
    )
  }

  structure(
    list(
      grid = grid,
      params = params,
      seed = seed,
      saved_steps = saved_steps,
      saved_times = saved_steps * params$time_step,
      temperature = core$temperature,
      elevation = core$elevation,
      velocity = list(u = core$u, w = core$w),
      streamfunction = core$streamfunction,
      diagnostics = core$diagnostics
    ),
    class = "grimbleth_mantle_sim"
  )
}

#' @export
print.grimbleth_mantle_sim <- function(x, ...) {
  cat(sprintf(
    "<grimbleth_mantle_sim> %d x %d grid; %d saved states; %d internal steps\n",
    x$grid$nx,
    x$grid$nz,
    length(x$saved_steps),
    x$diagnostics$total_substeps
  ))
  invisible(x)
}
