check_whole_number <- function(x, name, minimum = 1L) {
  valid <- length(x) == 1L &&
    !is.na(x) &&
    is.finite(x) &&
    x >= minimum &&
    x <= .Machine$integer.max &&
    x == floor(x)
  if (!valid) {
    stop(sprintf("`%s` must be a whole number of at least %d.", name, minimum), call. = FALSE)
  }
  as.integer(x)
}

check_number <- function(x, name, lower = -Inf, inclusive = TRUE) {
  valid <- length(x) == 1L && !is.na(x) && is.finite(x)
  if (inclusive) {
    valid <- valid && x >= lower
  } else {
    valid <- valid && x > lower
  }
  if (!valid) {
    requirement <- if (lower == 0 && inclusive) {
      "non-negative"
    } else if (lower == 0 && !inclusive) {
      "positive"
    } else if (inclusive) {
      sprintf("at least %s", lower)
    } else {
      sprintf("greater than %s", lower)
    }
    stop(sprintf("`%s` must be finite and %s.", name, requirement), call. = FALSE)
  }
  as.numeric(x)
}

check_seed <- function(seed) {
  if (is.null(seed)) {
    return(NULL)
  }
  check_whole_number(seed, "seed", minimum = 0L)
}

with_seed <- function(seed, code) {
  if (is.null(seed)) {
    return(force(code))
  }

  had_seed <- exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  if (had_seed) {
    old_seed <- get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  }
  on.exit({
    if (had_seed) {
      assign(".Random.seed", old_seed, envir = .GlobalEnv)
    } else if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
      rm(".Random.seed", envir = .GlobalEnv)
    }
  }, add = TRUE)

  set.seed(seed)
  force(code)
}
