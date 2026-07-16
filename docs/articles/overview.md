# Simulation Overview

## Purpose

`grimbleth` builds a fictional data-generating world for teaching
epidemiology, statistics, and R programming. The motivating story is a
study in Caldwych, where investigators want to know whether grimbleth in
municipal drinking water causes excess cases of Klaron’s gortensia.

The fictional framing is deliberate. The goal is to give students enough
structure to reason from study design and data-generating assumptions,
without importing real-world assumptions about a specific exposure,
disease, country, or health system.

## Repository Organization

This package is now the single home for the project. Earlier planning
split the work into a development diary, a tools package, and a final
dataset pipeline. Those roles are consolidated here:

- package functions implement reusable simulation pieces;
- vignettes explain the modeling workflow and the choices behind it;
- pkgdown publishes the package reference and narrative documentation;
- a future data pipeline will produce the final simulated course
  dataset.

If the teaching material later grows into a full course website with
exercises, slides, instructor notes, and student-facing assignments,
that website can be split out then. Until that happens, keeping one
package-centered repository keeps code, documentation, and generated
data aligned.

## Current End-To-End Shape

The intended workflow moves from physical setting to epidemiologic
observation. Only the first terrain and climate pieces are currently
implemented.

| Stage | Status | Purpose |
|----|----|----|
| Terrain foundation | Implemented | Simulate a two-dimensional mantle cross-section and derive a one-dimensional surface elevation profile. |
| Rainfall | Implemented | Convert terrain into directional orographic rainfall with moisture depletion and optional noise. |
| Water level and hydrology | Draft | Decide ocean or lake levels, drainage structure, river networks, and groundwater movement. |
| Biomes and settlement | Draft | Use elevation, rainfall, temperature, and hydrology to place habitable regions, cities, and political units. |
| Covariates | Draft | Generate city-level, regional, and demographic features needed for the teaching study. |
| Grimbleth exposure | Draft | Model baseline grimbleth levels, transport, runoff, dilution, and municipal water concentrations. |
| Klaron’s gortensia outcome | Draft | Generate disease risk from grimbleth and other multifactorial causes. |
| Observation process | Draft | Simulate case ascertainment, municipal sampling, measurement error, aggregation, and study data release. |
| Course dataset pipeline | Draft | Build the reproducible pipeline that creates the final data products for courses. |

## First Implemented Workflow

The first release links mantle behavior, surface elevation, and
rainfall:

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

The result is small, reproducible, and inspectable:

``` r
names(landscape)
#>  [1] "grid"            "params"          "temperature"     "elevation"      
#>  [5] "rainfall"        "moisture"        "velocity"        "streamfunction" 
#>  [9] "saved_steps"     "saved_times"     "diagnostics"     "metadata"       
#> [13] "mantle"          "rainfall_result"
landscape$diagnostics
#> $substeps_per_step
#>  [1] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
#> [39] 1 1
#> 
#> $total_substeps
#> [1] 40
#> 
#> $max_substeps_used
#> [1] 1
#> 
#> $poisson_failures
#> [1] 0
#> 
#> $max_poisson_iterations
#> [1] 77
#> 
#> $poisson_iterations
#>  [1] 77 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16
#> [26] 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16 16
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

``` r
plot_elevation(landscape)
```

![](overview_files/figure-html/overview-plots-1.png)

``` r
plot_rainfall(landscape)
```

![](overview_files/figure-html/overview-plots-2.png)

## Scientific Boundaries

The current terrain and climate models are intentionally educational.
They are mechanistic enough to produce structured synthetic data, but
they are not calibrated geophysics, atmospheric physics, hydrology, or
epidemiology.

That boundary is part of the design: each vignette should make the
assumptions visible enough for students and instructors to discuss them,
change them, or replace them with more appropriate components.
