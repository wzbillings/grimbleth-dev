# Convert a combined landscape result to a tibble

Convert a combined landscape result to a tibble

## Usage

``` r
# S3 method for class 'grimbleth_sim'
as_tibble(
  x,
  ...,
  component = c("temperature", "elevation", "velocity", "rainfall")
)
```

## Arguments

- x:

  A `grimbleth_sim` object.

- ...:

  Unused.

- component:

  One of `"temperature"`, `"elevation"`, `"velocity"`, or `"rainfall"`.

## Value

A tibble in long form.
