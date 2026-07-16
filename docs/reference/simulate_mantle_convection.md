# Simulate a stylized mantle convection cross-section

The compiled core evolves temperature with first-order upwind advection
and centered diffusion. A Darcy–Boussinesq-style streamfunction
approximation creates an incompressible velocity field in which warm
anomalies rise and cool anomalies sink. The upper boundary loses heat
through a linearized radiative cooling term. This is an educational
model in arbitrary units, not a validated mantle dynamics solver.

## Usage

``` r
simulate_mantle_convection(
  grid,
  params = mantle_params(),
  n_steps = 200L,
  save_every = 20L,
  seed = NULL,
  initial_temperature = NULL,
  initial_elevation = NULL
)
```

## Arguments

- grid:

  A grid from
  [`new_simulation_grid()`](https://wzbillings.github.io/grimbleth/reference/new_simulation_grid.md).

- params:

  Parameters from
  [`mantle_params()`](https://wzbillings.github.io/grimbleth/reference/mantle_params.md).

- n_steps:

  Number of requested outer time steps.

- save_every:

  Snapshot interval in outer steps. Step zero and the final step are
  always saved.

- seed:

  Optional non-negative integer seed for the initial perturbation.

- initial_temperature:

  Optional `nz` by `nx` temperature matrix, with the hot lower boundary
  in row 1.

- initial_elevation:

  Optional numeric elevation profile of length `nx`.

## Value

An object of class `grimbleth_mantle_sim`.

## Examples

``` r
grid <- new_simulation_grid(12, 8)
result <- simulate_mantle_convection(
  grid,
  mantle_params(rayleigh = 4, time_step = 0.005),
  n_steps = 5,
  save_every = 5,
  seed = 1
)
result
#> <grimbleth_mantle_sim> 12 x 8 grid; 2 saved states; 5 internal steps
```
