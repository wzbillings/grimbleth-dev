#' Create a rectangular simulation grid
#'
#' Coordinates use arbitrary simulation units. The vertical coordinate starts
#' at the hot lower boundary (`z = 0`) and increases toward the surface.
#'
#' @param nx Number of horizontal grid cells. Must be at least 3.
#' @param nz Number of vertical grid cells. Must be at least 3.
#' @param dx Horizontal grid spacing.
#' @param dz Vertical grid spacing.
#'
#' @return An object of class `grimbleth_grid`.
#' @examples
#' grid <- new_simulation_grid(nx = 32, nz = 16)
#' grid
#' @export
new_simulation_grid <- function(nx, nz, dx = 1, dz = 1) {
  nx <- check_whole_number(nx, "nx", minimum = 3L)
  nz <- check_whole_number(nz, "nz", minimum = 3L)
  dx <- check_number(dx, "dx", lower = 0, inclusive = FALSE)
  dz <- check_number(dz, "dz", lower = 0, inclusive = FALSE)

  structure(
    list(
      nx = nx,
      nz = nz,
      dx = dx,
      dz = dz,
      x = seq.int(0, nx - 1L) * dx,
      z = seq.int(0, nz - 1L) * dz
    ),
    class = "grimbleth_grid"
  )
}

#' @export
print.grimbleth_grid <- function(x, ...) {
  cat(
    sprintf(
      "<grimbleth_grid> %d x %d cells; dx = %g, dz = %g\n",
      x$nx, x$nz, x$dx, x$dz
    )
  )
  invisible(x)
}
