# Mantle convection and elevation parameters

All values use arbitrary simulation units. Defaults favor fast, stable
teaching examples rather than physical calibration.

## Usage

``` r
mantle_params(
  thermal_diffusivity = 0.1,
  rayleigh = 20,
  surface_cooling = 0.2,
  bottom_temperature = 1,
  top_temperature = 0,
  time_step = 0.01,
  perturbation_sd = 0.01,
  poisson_tolerance = 1e-06,
  poisson_max_iter = 500L,
  sor_omega = 1.5,
  cfl_safety = 0.4,
  max_substeps = 10000L,
  uplift_rate = 0.05,
  thermal_uplift_rate = 0.02,
  elevation_smoothing = 0.05,
  erosion_rate = 0.002,
  elevation_depth_cells = 3L
)
```

## Arguments

- thermal_diffusivity:

  Thermal diffusion coefficient.

- rayleigh:

  Rayleigh-like buoyancy strength.

- surface_cooling:

  Linearized surface cooling rate.

- bottom_temperature:

  Fixed lower-boundary temperature.

- top_temperature:

  Ambient temperature used by surface cooling.

- time_step:

  Requested outer time step. Stable internal substeps are selected
  automatically.

- perturbation_sd:

  Standard deviation of the initial thermal noise.

- poisson_tolerance:

  Streamfunction solver convergence tolerance.

- poisson_max_iter:

  Maximum SOR iterations per internal substep.

- sor_omega:

  SOR relaxation parameter in `(0, 2)`.

- cfl_safety:

  Stability safety factor in `(0, 1]`.

- max_substeps:

  Maximum permitted internal substeps per outer step.

- uplift_rate:

  Elevation response to near-surface vertical velocity.

- thermal_uplift_rate:

  Elevation response to near-surface thermal anomaly.

- elevation_smoothing:

  Diffusive smoothing rate for elevation.

- erosion_rate:

  Linear erosion rate applied to positive relief.

- elevation_depth_cells:

  Number of upper mantle rows averaged for uplift.

## Value

An object of class `grimbleth_mantle_params`.

## Examples

``` r
mantle_params(rayleigh = 8, time_step = 0.005)
#> <grimbleth_mantle_params> Ra-like = 8; dt = 0.005
```
