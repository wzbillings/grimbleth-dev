# Convert mantle results to a tibble

Convert mantle results to a tibble

## Usage

``` r
# S3 method for class 'grimbleth_mantle_sim'
as_tibble(x, ..., component = c("temperature", "elevation", "velocity"))
```

## Arguments

- x:

  A `grimbleth_mantle_sim` object.

- ...:

  Unused.

- component:

  One of `"temperature"`, `"elevation"`, or `"velocity"`.

## Value

A tibble in long form.
