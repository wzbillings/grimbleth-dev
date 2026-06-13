#' grimblethsim: Stylized terrain and climate simulation
#'
#' The package provides a reproducible educational model for a thermal
#' convection cross-section, surface elevation, and orographic rainfall.
#'
#' @keywords internal
#' @useDynLib grimblethsim, .registration = TRUE
#' @importFrom Rcpp sourceCpp
#' @importFrom tibble as_tibble
"_PACKAGE"

utils::globalVariables(c("column", "temperature", "z"))
