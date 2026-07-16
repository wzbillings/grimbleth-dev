# Orographic Rainfall

## Role In The Simulation

Rainfall is the second implemented environmental layer in `grimbleth`.
It turns terrain into a simple moisture pattern that later stages can
use for hydrology, settlement, exposure transport, and disease-risk
covariates.

The model is intentionally small. Moisture is swept from the upwind
edge, positive upwind slopes enhance rainfall, and rainfall depletes the
remaining moisture proxy. This is not a weather model, but it creates
interpretable windward and leeward structure.

## One-Dimensional Terrain

A one-dimensional elevation profile can come from the mantle model or
from any numeric vector.

``` r
terrain <- c(0, 0.1, 0.4, 1.0, 1.6, 1.2, 0.7, 0.3, 0.1, 0)

rain <- rainfall_params(
  base_rainfall = 1,
  wind = "east",
  orographic_strength = 2,
  depletion_rate = 0.08,
  noise_sd = 0
)

rain
#> <grimbleth_rainfall_params> wind = east; base rainfall = 1
```

``` r
rainfall <- simulate_rainfall(terrain, rain)
rainfall
#> <grimbleth_rainfall> 10-cell profile; wind = east
```

``` r
rainfall_data <- tibble::as_tibble(rainfall)
rainfall_data
#> # A tibble: 10 × 4
#>        x elevation rainfall moisture
#>    <int>     <dbl>    <dbl>    <dbl>
#>  1     0       0      1        1    
#>  2     1       0.1    1.11     0.923
#>  3     2       0.4    1.34     0.839
#>  4     3       1      1.62     0.738
#>  5     4       1.6    1.36     0.619
#>  6     5       1.2    0.519    0.519
#>  7     6       0.7    0.479    0.479
#>  8     7       0.3    0.442    0.442
#>  9     8       0.1    0.408    0.408
#> 10     9       0      0.377    0.377
```

``` r
plot_rainfall(rainfall)
```

![](orographic-rainfall_files/figure-html/rainfall-plot-1.png)

## Wind Direction

For profiles, wind can move eastward or westward. Reversing the wind
reverses which side receives the first moisture supply.

``` r
eastward <- simulate_rainfall(
  terrain,
  rainfall_params(wind = "east", orographic_strength = 2, depletion_rate = 0.08)
)

westward <- simulate_rainfall(
  terrain,
  rainfall_params(wind = "west", orographic_strength = 2, depletion_rate = 0.08)
)

data.frame(
  x = seq_along(terrain) - 1L,
  terrain = terrain,
  eastward = eastward$rainfall,
  westward = westward$rainfall
)
#>    x terrain  eastward  westward
#> 1  0     0.0 1.0000000 0.3768153
#> 2  1     0.1 1.1077396 0.4081992
#> 3  2     0.4 1.3417888 0.4421969
#> 4  3     1.0 1.6232939 0.4790262
#> 5  4     1.6 1.3613235 0.9957955
#> 6  5     1.2 0.5189229 1.2984188
#> 7  6     0.7 0.4790262 1.3495709
#> 8  7     0.3 0.4421969 1.1740652
#> 9  8     0.1 0.4081992 1.1077396
#> 10 9     0.0 0.3768153 1.0000000
```

## Seeded Noise

Optional multiplicative lognormal noise is useful when a perfectly
smooth rainfall profile would make later examples feel too
deterministic. Seeded calls preserve reproducibility.

``` r
noisy_a <- simulate_rainfall(
  terrain,
  rainfall_params(wind = "east", noise_sd = 0.05),
  seed = 2026
)

noisy_b <- simulate_rainfall(
  terrain,
  rainfall_params(wind = "east", noise_sd = 0.05),
  seed = 2026
)

identical(noisy_a$rainfall, noisy_b$rainfall)
#> [1] TRUE
```

## Matrix Terrain

Matrix terrain supports two-dimensional examples. Rows are west-to-east
transects and columns are south-to-north transects, so the wind can move
east, west, north, or south.

``` r
heightmap <- outer(
  seq(-1, 1, length.out = 20),
  seq(-1, 1, length.out = 16),
  function(x, y) exp(-3 * (x^2 + y^2))
)

matrix_rainfall <- simulate_rainfall(
  heightmap,
  rainfall_params(wind = "north", depletion_rate = 0.04)
)

dim(matrix_rainfall$rainfall)
#> [1] 20 16
head(tibble::as_tibble(matrix_rainfall))
#> # A tibble: 6 × 5
#>     row column elevation rainfall moisture
#>   <int>  <int>     <dbl>    <dbl>    <dbl>
#> 1     1      1   0.00248    1        1    
#> 2     2      1   0.00451    0.965    0.961
#> 3     3      1   0.00767    0.929    0.923
#> 4     4      1   0.0122     0.895    0.887
#> 5     5      1   0.0182     0.862    0.851
#> 6     6      1   0.0254     0.829    0.818
```

``` r
plot_rainfall(matrix_rainfall)
```

![](orographic-rainfall_files/figure-html/matrix-rainfall-plot-1.png)

## Connecting Mantle And Rainfall

Most users will call
[`simulate_landscape()`](https://wzbillings.github.io/grimbleth/reference/simulate_landscape.md)
for the first implemented workflow. It runs mantle convection, passes
the final elevation profile into the rainfall model, and returns a
combined object with component results.

``` r
landscape <- simulate_landscape(
  grid = new_simulation_grid(nx = 32, nz = 16),
  mantle = mantle_params(rayleigh = 8, time_step = 0.005),
  rainfall = rainfall_params(wind = "east", noise_sd = 0.03),
  n_steps = 40,
  save_every = 10,
  seed = 2026
)

landscape
#> <grimbleth_sim> 32 x 16 mantle grid; 5 snapshots; east wind
```

``` r
plot_elevation(landscape)
```

![](orographic-rainfall_files/figure-html/landscape-rainfall-1.png)

``` r
plot_rainfall(landscape)
```

![](orographic-rainfall_files/figure-html/landscape-rainfall-2.png)

``` r
head(tibble::as_tibble(landscape, component = "rainfall"))
#> # A tibble: 6 × 4
#>       x  elevation rainfall moisture
#>   <dbl>      <dbl>    <dbl>    <dbl>
#> 1     0  0.000105     0.972    1    
#> 2     1  0.000105     0.868    0.887
#> 3     2 -0.0000359    0.773    0.787
#> 4     3 -0.0000560    0.714    0.698
#> 5     4  0.0000679    0.654    0.619
#> 6     5 -0.0000128    0.561    0.549
```

## Next Uses

Rainfall is currently the last implemented environmental layer. Planned
stages will use terrain and rainfall to define water bodies, drainage,
groundwater, biomes, settlement, grimbleth transport, and finally
epidemiologic observation.
