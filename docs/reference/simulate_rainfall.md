# Simulate topography-sensitive rainfall

Moisture is swept from the upwind edge across a surface profile or
matrix. Positive upwind slopes enhance precipitation, and precipitation
progressively depletes the moisture proxy to create a rain shadow. For
matrices, rows are west-to-east transects and columns are south-to-north
transects.

## Usage

``` r
simulate_rainfall(heightmap, params = rainfall_params(), seed = NULL)
```

## Arguments

- heightmap:

  Numeric elevation profile or matrix.

- params:

  An object returned by
  [`rainfall_params()`](https://wzbillings.github.io/grimbleth/reference/rainfall_params.md).

- seed:

  Optional non-negative integer seed for rainfall noise. Seeded calls
  preserve the caller's random-number state.

## Value

An object of class `grimbleth_rainfall` containing rainfall, incoming
moisture, the heightmap, settings, and seed.

## Examples

``` r
terrain <- c(0, 0.5, 1.5, 2, 1, 0)
simulate_rainfall(terrain, rainfall_params(wind = "east"), seed = 1)
#> <grimbleth_rainfall> 6-cell profile; wind = east
```
