# Simulate mantle convection, surface elevation, and rainfall

This convenience wrapper runs the compiled mantle model and then applies
the rainfall model to the final elevation profile.

## Usage

``` r
simulate_landscape(
  grid = new_simulation_grid(64, 32),
  mantle = mantle_params(),
  rainfall = rainfall_params(),
  n_steps = 200L,
  save_every = 20L,
  seed = NULL
)
```

## Arguments

- grid:

  A grid from
  [`new_simulation_grid()`](https://wzbillings.github.io/grimbleth/reference/new_simulation_grid.md).

- mantle:

  Parameters from
  [`mantle_params()`](https://wzbillings.github.io/grimbleth/reference/mantle_params.md).

- rainfall:

  Parameters from
  [`rainfall_params()`](https://wzbillings.github.io/grimbleth/reference/rainfall_params.md).
  One-dimensional terrain supports east or west wind.

- n_steps:

  Number of mantle time steps.

- save_every:

  Mantle snapshot interval.

- seed:

  Optional seed. Rainfall uses the next integer seed so its random
  stream is separate from the initial thermal perturbation.

## Value

An object of class `grimbleth_sim` with direct access to temperature,
elevation, rainfall, moisture, velocity, metadata, and component
results.

## Examples

``` r
result <- simulate_landscape(
  grid = new_simulation_grid(12, 8),
  mantle = mantle_params(rayleigh = 4, time_step = 0.005),
  n_steps = 5,
  save_every = 5,
  seed = 1
)
result
#> <grimbleth_sim> 12 x 8 mantle grid; 2 snapshots; east wind
```
