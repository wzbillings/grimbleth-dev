# Rainfall model parameters

Rainfall model parameters

## Usage

``` r
rainfall_params(
  base_rainfall = 1,
  wind = "east",
  orographic_strength = 2,
  depletion_rate = 0.12,
  noise_sd = 0,
  min_rainfall = 0
)
```

## Arguments

- base_rainfall:

  Background rainfall supplied at the upwind boundary.

- wind:

  Prevailing wind direction: `"east"`, `"west"`, `"north"`, or
  `"south"`.

- orographic_strength:

  Rainfall enhancement per unit positive upwind slope.

- depletion_rate:

  Fractional atmospheric moisture loss per grid cell.

- noise_sd:

  Standard deviation of optional multiplicative lognormal noise.

- min_rainfall:

  Non-negative rainfall floor.

## Value

An object of class `grimbleth_rainfall_params`.

## Examples

``` r
rainfall_params(wind = "west", noise_sd = 0.05)
#> <grimbleth_rainfall_params> wind = west; base rainfall = 1
```
