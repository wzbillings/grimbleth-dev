# Mantle Convection And Surface Formation

## Role In The Simulation

The first step in `grimbleth` is to create a spatial setting. Rather
than start from independent random terrain noise, the package uses a toy
mantle cross-section to produce structured temperature, velocity, and
surface elevation outputs.

This model is an educational surrogate. It uses arbitrary simulation
units and does not solve full mantle rheology, pressure, plate motion,
or validated geophysics. Its value is that each assumption is explicit
and inspectable.

## Grid And Parameters

Start by creating a rectangular grid. The vertical coordinate begins at
the hot lower boundary and increases toward the surface.

``` r
grid <- new_simulation_grid(nx = 32, nz = 16)
grid
#> <grimbleth_grid> 32 x 16 cells; dx = 1, dz = 1
```

Mantle parameters control diffusion, buoyancy-like circulation, surface
cooling, stability limits, and the way near-surface flow affects
elevation.

``` r
mantle <- mantle_params(
  thermal_diffusivity = 0.1,
  rayleigh = 8,
  surface_cooling = 0.2,
  time_step = 0.005,
  uplift_rate = 0.05,
  thermal_uplift_rate = 0.02,
  elevation_smoothing = 0.05,
  erosion_rate = 0.002
)

mantle
#> <grimbleth_mantle_params> Ra-like = 8; dt = 0.005
```

## Direct Mantle Simulation

[`simulate_mantle_convection()`](https://wzbillings.github.io/grimbleth/reference/simulate_mantle_convection.md)
runs the mantle step directly. It always saves the initial and final
states, plus any requested intermediate snapshots.

``` r
mantle_sim <- simulate_mantle_convection(
  grid = grid,
  params = mantle,
  n_steps = 40,
  save_every = 10,
  seed = 2026
)

mantle_sim
#> <grimbleth_mantle_sim> 32 x 16 grid; 5 saved states; 40 internal steps
mantle_sim$saved_steps
#> [1]  0 10 20 30 40
mantle_sim$saved_times
#> [1] 0.00 0.05 0.10 0.15 0.20
```

A fixed seed makes the initial perturbation reproducible:

``` r
same_again <- simulate_mantle_convection(
  grid = grid,
  params = mantle,
  n_steps = 40,
  save_every = 10,
  seed = 2026
)

identical(mantle_sim$temperature, same_again$temperature)
#> [1] TRUE
identical(mantle_sim$elevation, same_again$elevation)
#> [1] TRUE
```

## Temperature Snapshots

Temperature starts as a hot-to-cool vertical profile with a tapered
seeded perturbation. The compiled core then applies diffusion,
advection, and surface cooling.

``` r
plot_temperature(mantle_sim, snapshot = "initial")
```

![](mantle-convection_files/figure-html/temperature-initial-1.png)

``` r
plot_temperature(mantle_sim, snapshot = "final")
```

![](mantle-convection_files/figure-html/temperature-final-1.png)

Any saved step can be plotted by step number:

``` r
plot_temperature(mantle_sim, snapshot = 20)
```

![](mantle-convection_files/figure-html/temperature-intermediate-1.png)

## Surface Elevation

Near-surface vertical flow and thermal anomalies alter the elevation
profile. Smoothing and erosion keep the profile from accumulating sharp
unstable features.

``` r
plot_elevation(mantle_sim)
```

![](mantle-convection_files/figure-html/elevation-final-1.png)

``` r
elevation <- tibble::as_tibble(mantle_sim, component = "elevation")
head(elevation)
#> # A tibble: 6 × 4
#>       x  step  time elevation
#>   <dbl> <int> <dbl>     <dbl>
#> 1     0     0     0         0
#> 2     1     0     0         0
#> 3     2     0     0         0
#> 4     3     0     0         0
#> 5     4     0     0         0
#> 6     5     0     0         0
```

## Diagnostics

The model records numerical diagnostics so examples can remain
transparent. These include adaptive internal substeps, streamfunction
solver iterations, temperature range, and maximum velocity magnitude.

``` r
mantle_sim$diagnostics[c(
  "total_substeps",
  "max_substeps_used",
  "max_poisson_iterations",
  "poisson_failures",
  "max_abs_velocity",
  "min_temperature",
  "max_temperature"
)]
#> $total_substeps
#> [1] 40
#> 
#> $max_substeps_used
#> [1] 1
#> 
#> $max_poisson_iterations
#> [1] 77
#> 
#> $poisson_failures
#> [1] 0
#> 
#> $max_abs_velocity
#> [1] 0.06158439
#> 
#> $min_temperature
#> [1] -1.571651e-18
#> 
#> $max_temperature
#> [1] 1
```

The velocity field can also be inspected in tidy form:

``` r
velocity <- tibble::as_tibble(mantle_sim, component = "velocity")
head(velocity)
#> # A tibble: 6 × 4
#>       x     z     u     w
#>   <dbl> <dbl> <dbl> <dbl>
#> 1     0     0     0     0
#> 2     0     1     0     0
#> 3     0     2     0     0
#> 4     0     3     0     0
#> 5     0     4     0     0
#> 6     0     5     0     0
```

## Custom Initial Conditions

Advanced examples can supply an initial temperature matrix and elevation
profile. The matrix must be `nz` by `nx`, with the hot lower boundary in
row 1.

``` r
initial_temperature <- outer(seq(1, 0, length.out = grid$nz), rep(1, grid$nx))
initial_temperature[8, 16] <- initial_temperature[8, 16] + 0.25

initial_elevation <- 0.02 * sin(seq(0, 2 * pi, length.out = grid$nx))

custom_sim <- simulate_mantle_convection(
  grid = grid,
  params = mantle_params(
    rayleigh = 10,
    thermal_diffusivity = 0.08,
    time_step = 0.0025,
    perturbation_sd = 0
  ),
  n_steps = 20,
  save_every = 10,
  initial_temperature = initial_temperature,
  initial_elevation = initial_elevation
)

plot_elevation(custom_sim)
```

![](mantle-convection_files/figure-html/custom-initial-1.png)

## Larger Optional Run

The vignette uses small grids for fast checks. Larger grids give
circulation and surface elevation more room to develop.

``` r
large <- simulate_mantle_convection(
  grid = new_simulation_grid(nx = 128, nz = 64),
  params = mantle_params(rayleigh = 20, time_step = 0.0025),
  n_steps = 1000,
  save_every = 100,
  seed = 2026
)

plot_temperature(large, snapshot = "final")
plot_elevation(large)
```
