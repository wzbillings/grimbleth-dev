#' Mantle convection and elevation parameters
#'
#' All values use arbitrary simulation units. Defaults favor fast, stable
#' teaching examples rather than physical calibration.
#'
#' @param thermal_diffusivity Thermal diffusion coefficient.
#' @param rayleigh Rayleigh-like buoyancy strength.
#' @param surface_cooling Linearized surface cooling rate.
#' @param bottom_temperature Fixed lower-boundary temperature.
#' @param top_temperature Ambient temperature used by surface cooling.
#' @param time_step Requested outer time step. Stable internal substeps are
#'   selected automatically.
#' @param perturbation_sd Standard deviation of the initial thermal noise.
#' @param poisson_tolerance Streamfunction solver convergence tolerance.
#' @param poisson_max_iter Maximum SOR iterations per internal substep.
#' @param sor_omega SOR relaxation parameter in `(0, 2)`.
#' @param cfl_safety Stability safety factor in `(0, 1]`.
#' @param max_substeps Maximum permitted internal substeps per outer step.
#' @param uplift_rate Elevation response to near-surface vertical velocity.
#' @param thermal_uplift_rate Elevation response to near-surface thermal anomaly.
#' @param elevation_smoothing Diffusive smoothing rate for elevation.
#' @param erosion_rate Linear erosion rate applied to positive relief.
#' @param elevation_depth_cells Number of upper mantle rows averaged for uplift.
#'
#' @return An object of class `grimbleth_mantle_params`.
#' @examples
#' mantle_params(rayleigh = 8, time_step = 0.005)
#' @export
mantle_params <- function(
    thermal_diffusivity = 0.1,
    rayleigh = 20,
    surface_cooling = 0.2,
    bottom_temperature = 1,
    top_temperature = 0,
    time_step = 0.01,
    perturbation_sd = 0.01,
    poisson_tolerance = 1e-6,
    poisson_max_iter = 500L,
    sor_omega = 1.5,
    cfl_safety = 0.4,
    max_substeps = 10000L,
    uplift_rate = 0.05,
    thermal_uplift_rate = 0.02,
    elevation_smoothing = 0.05,
    erosion_rate = 0.002,
    elevation_depth_cells = 3L) {
  values <- list(
    thermal_diffusivity = check_number(thermal_diffusivity, "thermal_diffusivity", 0),
    rayleigh = check_number(rayleigh, "rayleigh", 0),
    surface_cooling = check_number(surface_cooling, "surface_cooling", 0),
    bottom_temperature = check_number(bottom_temperature, "bottom_temperature"),
    top_temperature = check_number(top_temperature, "top_temperature"),
    time_step = check_number(time_step, "time_step", 0, inclusive = FALSE),
    perturbation_sd = check_number(perturbation_sd, "perturbation_sd", 0),
    poisson_tolerance = check_number(poisson_tolerance, "poisson_tolerance", 0, inclusive = FALSE),
    poisson_max_iter = check_whole_number(poisson_max_iter, "poisson_max_iter", 1L),
    sor_omega = check_number(sor_omega, "sor_omega", 0, inclusive = FALSE),
    cfl_safety = check_number(cfl_safety, "cfl_safety", 0, inclusive = FALSE),
    max_substeps = check_whole_number(max_substeps, "max_substeps", 1L),
    uplift_rate = check_number(uplift_rate, "uplift_rate", 0),
    thermal_uplift_rate = check_number(thermal_uplift_rate, "thermal_uplift_rate", 0),
    elevation_smoothing = check_number(elevation_smoothing, "elevation_smoothing", 0),
    erosion_rate = check_number(erosion_rate, "erosion_rate", 0),
    elevation_depth_cells = check_whole_number(elevation_depth_cells, "elevation_depth_cells", 1L)
  )
  if (values$sor_omega >= 2) {
    stop("`sor_omega` must be less than 2.", call. = FALSE)
  }
  if (values$cfl_safety > 1) {
    stop("`cfl_safety` must be at most 1.", call. = FALSE)
  }
  if (values$bottom_temperature <= values$top_temperature) {
    stop("`bottom_temperature` must be greater than `top_temperature`.", call. = FALSE)
  }

  structure(values, class = "grimbleth_mantle_params")
}

#' Rainfall model parameters
#'
#' @param base_rainfall Background rainfall supplied at the upwind boundary.
#' @param wind Prevailing wind direction: `"east"`, `"west"`, `"north"`, or
#'   `"south"`.
#' @param orographic_strength Rainfall enhancement per unit positive upwind slope.
#' @param depletion_rate Fractional atmospheric moisture loss per grid cell.
#' @param noise_sd Standard deviation of optional multiplicative lognormal noise.
#' @param min_rainfall Non-negative rainfall floor.
#'
#' @return An object of class `grimbleth_rainfall_params`.
#' @examples
#' rainfall_params(wind = "west", noise_sd = 0.05)
#' @export
rainfall_params <- function(
    base_rainfall = 1,
    wind = "east",
    orographic_strength = 2,
    depletion_rate = 0.12,
    noise_sd = 0,
    min_rainfall = 0) {
  choices <- c("east", "west", "north", "south")
  if (length(wind) != 1L || is.na(wind) || !wind %in% choices) {
    stop("`wind` must be one of: east, west, north, or south.", call. = FALSE)
  }
  values <- list(
    base_rainfall = check_number(base_rainfall, "base_rainfall", 0),
    wind = wind,
    orographic_strength = check_number(orographic_strength, "orographic_strength", 0),
    depletion_rate = check_number(depletion_rate, "depletion_rate", 0),
    noise_sd = check_number(noise_sd, "noise_sd", 0),
    min_rainfall = check_number(min_rainfall, "min_rainfall", 0)
  )
  if (values$depletion_rate > 1) {
    stop("`depletion_rate` must be at most 1.", call. = FALSE)
  }

  structure(values, class = "grimbleth_rainfall_params")
}

#' @export
print.grimbleth_mantle_params <- function(x, ...) {
  cat(sprintf("<grimbleth_mantle_params> Ra-like = %g; dt = %g\n", x$rayleigh, x$time_step))
  invisible(x)
}

#' @export
print.grimbleth_rainfall_params <- function(x, ...) {
  cat(sprintf("<grimbleth_rainfall_params> wind = %s; base rainfall = %g\n", x$wind, x$base_rainfall))
  invisible(x)
}
